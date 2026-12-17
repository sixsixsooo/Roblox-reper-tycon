"""Blender background authoring. Share the residence mesh compiler, never touch its cache."""
from pathlib import Path
import os,sys,hashlib,json,traceback,math
import numpy as np,bpy,bmesh
base=Path(__file__).resolve().parent
root=base.parents[1]
os.chdir(root)
sys.path[:0]=[str(base),str(base.parent/'residence')]
import mesh,atlas,kit
from generate_assets_shared import lua,dump
folder=root/'assets/district'
cache=folder/'cache'
tex=folder/'textures'
for f in (folder,cache,tex,folder/'renders'):f.mkdir(exist_ok=True,parents=True)
log=(root/'district.log').open('w',encoding='utf-8')
def note(*args):print(*args,file=log,flush=True)
def digest(b):return hashlib.sha256(b).hexdigest()[:14]
def palette():
    colors={'Ivory':'E8DFD1','Plaster':'CEBBA4','Oak':'94704F','Leaf':'75A56A','Gold':'E9BC65','Metal':'343942','Forest':'28533B','Sage':'A8C94A','Glow':'FFE1A8','Pink':'DB65AD','Stone':'C4B5A5'}
    extra={'Rug':('Sky','49C9E5',.25,0,'lit'),'Velvet':('Violet','9460DD',.27,0,'lit'),
        'Check':('Ice','AAE6FF',.27,0,'lit'),'Paper':('Plum','593470',.42,0,'chalk'),
        'Parquet':('Asphalt','343942',.87,0,'cement'),'Worn':('Pool','5ABDCB',.21,.16,'vein'),
        'Linen':('Sand','F9E4BB',.56,0,'stone'),'Beige':('Grass','70984F',.83,0,'cement'),
        'Taupe':('Dirt','AF8262',.98,0,'cement'),'Zinc':('Zinc','727886',.31,.48,'brush')}
    atlas.tiles=[extra.get(k,(k,colors.get(k,c),r,m,t)) for k,c,r,m,t in atlas.tiles]
    atlas.index={a[0]:i for i,a in enumerate(atlas.tiles)}
    marker=tex/'palette.log'
    key=digest((repr(atlas.tiles)+Path(atlas.__file__).read_text()).encode())
    if not marker.exists() or marker.read_text()!=key:(tex/'atlas.log').write_text('')
    atlas.make(tex)
    marker.write_text(key)
    return key
normal_shape=mesh.shape
special={}
def unique_shape(kind,size,tile,r,seg):
    if type(kind)==str:return normal_shape(kind,size,tile,r,seg)
    key=(kind,*size,tile)
    if key in special:return special[key]
    bm=bmesh.new()
    if kind[0]=='text':
        curve=bpy.data.curves.new('Typeface','FONT')
        curve.body=kind[1]
        curve.extrude=.023
        curve.offset=.011
        curve.resolution_u=4
        curve.space_character=1.07
        ob=bpy.data.objects.new('Lettering',curve)
        bpy.context.scene.collection.objects.link(ob)
        bpy.context.view_layer.update()
        bm.from_mesh(ob.to_mesh())
        ob.to_mesh_clear()
        bpy.data.objects.remove(ob,do_unlink=True)
        bpy.data.curves.remove(curve)
        xyz=np.array([(v.co.x,-v.co.z,v.co.y) for v in bm.verts])
        low,high=xyz.min(0),xyz.max(0)
        xyz=(xyz-(low+high)*.5)/(high-low)*np.array([size[0],size[2],size[1]])
        for v,p in zip(bm.verts,xyz):v.co=p
        bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=.0001)
    else:
        vs=[bm.verts.new((x,-z,y)) for x,y,z in kind[1]]
        for f in kind[2]:bm.faces.new([vs[j] for j in f])
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    bm.normal_update()
    uv=bm.loops.layers.uv.new('District')
    i,j=divmod(atlas.index[tile],8)
    xyz=np.array([v.co[:] for v in bm.verts])
    low,high=xyz.min(0),xyz.max(0)
    for f in bm.faces:
        p,q=sorted(range(3),key=lambda a:abs(f.normal[a]))[:2]
        for l in f.loops:
            coord=(np.array(l.vert.co[:])-low)/np.maximum(high-low,1e-5)
            l[uv].uv=((j+.05+.90*coord[p])/8,1-(i+.95-.9*coord[q])/4)
    data=bpy.data.meshes.new(kind[0])
    bm.to_mesh(data);bm.free()
    special[key]=data
    return data
def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version=0
    note('Blender',bpy.app.version)
    color=palette()
    mesh.shape=unique_shape
    import design
    if (base/'street.py').exists():import street
    material=mesh.surface(tex)
    revision=digest((Path(mesh.__file__).read_text()+Path(__file__).read_text().split('def main():')[0]).encode())
    meshes={};specs={};libraries={}
    for name,item in kit.assets.items():
        fontVersion='atlas-font-v2' if any(s[0][0]=='text' for s in item['shapes']) else ''
        key=digest((revision+fontVersion+repr(item['shapes'])).encode())
        file=cache/(name+'-'+key+'.npz')
        source=file.with_suffix('.blend')
        if not file.exists() or not source.exists():
            c=bpy.data.collections.new(name)
            bpy.context.scene.collection.children.link(c)
            for s in item['shapes']:
                o=mesh.obj(name,s,c,material)
                # Font curves ship with their own generated UVs. Export just
                # the authored PBR atlas so the glyphs sample the intended tile.
                if s[0][0]=='text':
                    layers=o.data.uv_layers
                    while len(layers)>1:layers.remove(layers[0])
            data=mesh.bake(c)
            bpy.data.libraries.write(str(source),{c},compress=True,fake_user=True)
            np.savez_compressed(file,*data)
            bpy.context.scene.collection.children.unlink(c)
            note('built',name,data[1].size//3)
        else:
            with np.load(file) as a:data=tuple(a[k] for k in a.files)
        libraries[name]=source
        meshes[name]=data
        verts,indices,center,size=data
        assert np.min(np.linalg.norm(verts[:,3:6],axis=1))>.96,name
        assert verts[:,6:].min()>=-.005 and verts[:,6:].max()<=1.005,name
        specs[name]=dict(version=key,center=center.round(4).tolist(),size=size.round(4).tolist(),triangles=len(indices)//3,helpers=item['helpers'])
    note('Valid meshes',len(meshes))
    import plan
    plan.save()
    if '--draft' in sys.argv:return
    book=folder/'District.blend'
    prefab=folder/'DistrictKit.glb'
    stamp=digest((repr(specs)+color).encode())
    marker=cache/'kit.log'
    if not (book.exists() and prefab.exists() and marker.exists() and marker.read_text()==stamp):
        mesh.package(folder,meshes)
        (folder/'ResidenceKit.glb').replace(prefab)
        bpy.ops.wm.read_factory_settings(use_empty=True)
        material=mesh.surface(tex)
        material.name='Sunset • shared PBR'
        for i,(name,path) in enumerate(libraries.items()):
            with bpy.data.libraries.load(str(path)) as (_,dst):dst.collections=[name]
            c=dst.collections[0]
            c.name=name
            for obj in c.objects:obj.data.materials[0]=material
            c.use_fake_user=True
            o=bpy.data.objects.new(name+' • pivot',None)
            o.instance_type='COLLECTION'
            o.instance_collection=c
            o.location=((i%5-2)*105,-(i//5)*105,0)
            bpy.context.scene.collection.objects.link(o)
        for im in list(bpy.data.images):
            if im.users==0:bpy.data.images.remove(im)
            elif im.filepath:im.filepath='//textures/'+Path(im.filepath).name
        bpy.ops.wm.save_as_mainfile(filepath=str(book),compress=True,relative_remap=False)
        marker.write_text(stamp)
    data=dict(version=stamp,source=book.relative_to(root).as_posix(),package=prefab.relative_to(root).as_posix(),
        textures=sorted(p.relative_to(root).as_posix() for p in tex.glob('*.png')),units='stud',assets=specs)
    dump(folder/'manifest.json',json.dumps(data,separators=(',',':')).replace('},"','},\n"'))
    dump(folder/'DistrictCatalog.luau','-- Generated from Blender.\nreturn {version="'+stamp+'", assets={\n'+'\n'.join(k+'='+lua(v)+',' for k,v in specs.items())+'\n}}\n')
    note('OK',stamp,book.stat().st_size,prefab.stat().st_size)
try:main()
except Exception:note(traceback.format_exc());raise
