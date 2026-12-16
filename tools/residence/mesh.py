import bpy,bmesh,numpy as np, math, mathutils as mu, struct,json
from math import pi,radians
import atlas
cache={}
def surface(path):
    m=bpy.data.materials.new('Solis | shared PBR')
    m.use_nodes=True
    graph=m.node_tree
    def add(t,x,y):
        node=graph.nodes.new('ShaderNode'+t)
        node.location=(x,y)
        return node
    bs=next(n for n in graph.nodes if n.type=='BSDF_PRINCIPLED')
    for i,(name,socket) in enumerate(zip(['ColorMap','NormalMap','RoughnessMap','MetalnessMap','Glow'],['Base Color','Normal','Roughness','Metallic','Emission Color'])):
        node=add('TexImage',-970,480-i*320)
        node.image=bpy.data.images.load(str(path/(name+'.png')),check_existing=True)
        if i in (1,2,3):node.image.colorspace_settings.name='Non-Color'
        src=node.outputs[0]
        if i==1:
            normal=add('NormalMap',-520,120)
            graph.links.new(src,normal.inputs['Color'])
            src=normal.outputs[0]
        graph.links.new(src,bs.inputs[socket])
    bs.inputs['Emission Strength'].default_value=3.6
    return m

def shape(kind,size,tile,r,seg):
    key=(kind,*size,tile,r,seg)
    if key in cache:return cache[key]
    w,h,d=size
    bm=bmesh.new()
    if kind=='Box': bmesh.ops.create_cube(bm,size=1)
    if kind=='Cylinder': bmesh.ops.create_cone(bm,cap_ends=True,segments=seg,radius1=.5,radius2=.5,depth=1)
    if kind=='Orb': bmesh.ops.create_uvsphere(bm,u_segments=seg,v_segments=7,radius=.5)
    if kind=='Leaf':
        pts=[(0,0,-.5),(-.42,0,-.22),(-.46,0,.12),(0,0,.5),(.46,0,.12),(.42,0,-.22),(0,-.58,0),(0,.22,0)]
        vs=[bm.verts.new(p) for p in pts]
        for j in range(6):
            bm.faces.new([vs[j],vs[(j+1)%6],vs[6]])
            bm.faces.new([vs[(j+1)%6],vs[j],vs[7]])
    if kind=='Ring':
        pts=[]
        for j in range(seg):
            t=2*pi*j/seg
            pts.append([bm.verts.new(((w+h*math.cos(l*pi/4))*math.cos(t),(w+h*math.cos(l*pi/4))*math.sin(t),h*math.sin(l*pi/4))) for l in range(8)])
        for j in range(seg):
            for l in range(8):
                bm.faces.new([pts[j][l],pts[j-1][l],pts[j-1][l-1],pts[j][l-1]])
    else: bmesh.ops.scale(bm,vec=(w,d,h),verts=list(bm.verts))
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    layer=bm.loops.layers.uv.new('Atlas')
    j,k=divmod(atlas.index[tile],8)
    for face in bm.faces:
        if kind in ('Ring','Orb','Cylinder'): face.smooth=abs(face.normal.z)<.999 or kind!='Cylinder'
        axis=max(range(3),key=lambda i:abs(face.normal[i]))
        p,q=[v for v in range(3) if v!=axis]
        scale=(w,d,h) if kind!='Ring' else (2*w+2*h,2*w+2*h,h*2)
        for loop in face.loops:
            co=loop.vert.co
            u,v=co[p]/scale[p],co[q]/scale[q]
            if kind=='Cylinder' and axis!=2:
                u=math.atan2(co.y,co.x)/(2*pi)
                if u<-.25 and face.normal.y>0:u+=1
                u=max(-.5,min(.5,u))
            if kind=='Box' and tile in ('Oak','Walnut','Pine') and scale[q]>scale[p]: u,v=v,-u
            loop[layer].uv=((k+.5+.92*u)/8,1-(j+.5-.92*v)/4)
    data=bpy.data.meshes.new(tile+' '+kind)
    bm.to_mesh(data);bm.free()
    cache[key]=data
    return data

def obj(name,desc,coll,mat):
    kind,pos,size,tile,r,rot,seg,label=desc
    data=shape(kind,size,tile,r,seg)
    if not data.materials:data.materials.append(mat)
    o=bpy.data.objects.new(name+' • '+label,data)
    coll.objects.link(o)
    x,y,z=pos
    o.location=(x,-z,y)
    if rot[0]=='axis':
        x,y,z=rot[1]
        o.rotation_euler=mu.Vector((x,-z,y)).to_track_quat('Z','Y').to_euler()
    else:o.rotation_euler=tuple(map(radians,(rot[0],-rot[2],rot[1])))
    if r:
        bevel=o.modifiers.new('Soft edges','BEVEL')
        bevel.width=r
        bevel.segments=seg if kind=='Box' else 2
        bevel.limit_method='ANGLE'
        bevel.angle_limit=.72
        bevel.harden_normals=True
        if seg>=2:
            normal=o.modifiers.new('Weighted highlights','WEIGHTED_NORMAL')
            normal.keep_sharp=True
    return o

def array(seq,key,n,t=np.float32):
    buf=np.empty(len(seq)*n,dtype=t)
    seq.foreach_get(key,buf)
    return buf.reshape(-1,n)
def bake(coll):
    bpy.context.view_layer.update()
    deps=bpy.context.evaluated_depsgraph_get()
    lookup={}
    out=[]
    for o in coll.objects:
        key=o.data.name
        if key not in lookup:
            me=o.evaluated_get(deps).data
            me.calc_loop_triangles()
            ids=array(me.loops,'vertex_index',1,np.int32).ravel()
            xyz=array(me.vertices,'co',3)[ids]
            normal=array(me.corner_normals,'vector',3)
            uv=array(me.uv_layers.active.data,'uv',2)
            uv[:,1]=1-uv[:,1]
            tri=array(me.loop_triangles,'loops',3,np.int32).ravel()
            lookup[key]=(xyz,normal,uv,tri)
        xyz,norm,uv,tri=lookup[key]
        rot=np.array(o.matrix_world.to_3x3()).T
        p=xyz@rot+np.array(o.location)
        n=norm@rot
        out.append(np.column_stack((p[:,0],p[:,2],-p[:,1],n[:,0],n[:,2],-n[:,1],uv))[tri])
    raw=np.concatenate(out).astype('<f4').round(6)
    assert np.isfinite(raw).all()
    tri=raw[:,:3].reshape(-1,3,3)
    good=np.linalg.norm(np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0]),axis=-1)>1e-8
    raw=raw[np.repeat(good,3)]
    vertices,idx=np.unique(raw,axis=0,return_inverse=True)
    lo,hi=vertices[:,:3].min(0),vertices[:,:3].max(0)
    center=(lo+hi)/2
    vertices[:,:3]-=center
    assert idx.size<=60000 and len(vertices)<65535,(coll.name,idx.size//3)
    return vertices,idx.astype('<u2').ravel(),center,hi-lo

def package(path,items):
    # glTF 2.0 Y up, one node per slot. The contact sheet layout never defines the in-game pivots.
    binary=bytearray()
    g=dict(asset={'version':'2.0','generator':'Rapper Tycoon / Blender kit'},scene=0,
        scenes=[{'nodes':[]}],nodes=[],meshes=[],accessors=[],bufferViews=[],images=[],textures=[])
    def view(buf):
        off=len(binary)
        binary.extend(buf)
        binary.extend(b'\0'*(-len(binary)%4))
        g['bufferViews'].append(dict(buffer=0,byteOffset=off,byteLength=len(buf)))
        return len(g['bufferViews'])-1
    def add(arr,typ,component=5126):
        acc=dict(bufferView=view(arr.tobytes()),componentType=component,type=typ,count=len(arr))
        if typ=='VEC3':acc.update(min=arr.min(0).tolist(),max=arr.max(0).tolist())
        g['accessors'].append(acc)
        return len(g['accessors'])-1
    for i,name in enumerate(['ColorMap','NormalMap','ORM','Glow']):
        data=(path/'textures'/(name+'.png')).read_bytes()
        g['images'].append(dict(name='Residence'+name,mimeType='image/png',bufferView=view(data)))
        g['textures'].append(dict(source=i))
    g['materials']=[dict(name='ResidencePBR',pbrMetallicRoughness=dict(baseColorTexture={'index':0},metallicRoughnessTexture={'index':2}),normalTexture={'index':1},emissiveTexture={'index':3},emissiveFactor=[1,1,1])]
    for i,(name,(verts,idx,_,size)) in enumerate(items.items()):
        attrib={'POSITION':add(verts[:,:3]*np.float32(.28),'VEC3'),'NORMAL':add(verts[:,3:6],'VEC3'),'TEXCOORD_0':add(verts[:,6:],'VEC2')}
        g['meshes'].append(dict(name=name,primitives=[dict(attributes=attrib,indices=add(idx,'SCALAR',5123),material=0)]))
        g['nodes'].append(dict(name=name,mesh=i,translation=[(i%9-4)*21,0,(i//9-3)*16]))
        g['scenes'][0]['nodes'].append(i)
    g['buffers']=[dict(byteLength=len(binary))]
    info=json.dumps(g,separators=(',',':')).encode()
    info+=b' '*(-len(info)%4)
    data=struct.pack('<4sIII4s',b'glTF',2,len(info)+len(binary)+28,len(info),b'JSON')+info+struct.pack('<I4s',len(binary),b'BIN\0')+binary
    (path/'ResidenceKit.glb').write_bytes(data)
