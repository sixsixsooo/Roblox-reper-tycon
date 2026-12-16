"""Re-import the actual game package and render QA views. Avoid rebuilding unchanged frames."""
import bpy,sys,math,mathutils as mu,hashlib,traceback,json,os
from pathlib import Path
from math import radians
root=Path(__file__).resolve().parents[2]
os.chdir(root)
out=Path('assets/residence/renders').resolve()
out.mkdir(parents=True,exist_ok=True)
(out.parent/'cache').mkdir(exist_ok=True)
log=open('previews.log','w')
def note(*args):print(*args,file=log,flush=True)
def vec(p):return mu.Vector((p[0],-p[2],p[1]))
def new(name,data,pos):
    o=bpy.data.objects.new(name,data)
    scene.collection.objects.link(o)
    o.location=vec(pos)
    extras.append(o)
    return o
def aim(o,p):
    o.rotation_euler=(vec(p)-o.location).to_track_quat('-Z','Y').to_euler()
def light(p,w,r,col=(1,.76,.53),target=None):
    data=bpy.data.lights.new('Softbox','AREA')
    o=new('Softbox',data,p)
    data.energy=w
    data.shape='DISK'
    data.size=r
    data.color=col
    if target:aim(o,target)
def box(p,size,mat,rot=(0,0,0)):
    bpy.ops.mesh.primitive_cube_add(size=1,location=p)
    o=bpy.context.object
    extras.append(o)
    o.dimensions=size
    o.rotation_euler=rot
    o.data.materials.append(mat)
def material(name,color,alpha=1,glow=0):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    bs=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
    bs.inputs['Base Color'].default_value=(*color,1)
    bs.inputs['Roughness'].default_value=.21 if alpha<1 else .66
    bs.inputs['Alpha'].default_value=alpha
    bs.inputs['Emission Color'].default_value=(*color,1)
    bs.inputs['Emission Strength'].default_value=glow
    return m
def reset():
    for o in extras:bpy.data.objects.remove(o,do_unlink=True)
    extras.clear()
    for o in objects.values():o.hide_render=True
def put(name,p,helpers=True,scale=1):
    a=assets[name]
    o=objects[name]
    o.hide_render=False
    R=mu.Euler((0,0,radians(p[3]) if len(p)>3 else 0)).to_matrix()
    o.location=vec(p)+R@vec(a['center'])*scale
    o.scale=(scale/.28,)*3
    o.rotation_mode='XYZ'
    o.rotation_euler=R.to_euler()
    if not helpers:return
    for k,x,y,z,w,h,d,angle in a['helpers']:
        if k not in ('Light','Glass','Rail'):continue
        pos=vec(p)+R@vec((x,y,z))*scale
        box(pos,(w*scale,d*scale,h*scale),glow if k=='Light' else pane,(R@mu.Euler((radians(-angle),0,0)).to_matrix()).to_euler())
def cached(name,key):
    global file,stamp,sig
    file=out/(name+'.png')
    stamp=out.parent/'cache'/(name+'.log')
    sig=hashlib.sha256((repr(key)+('scene3' if name[-1].isdigit() else 'row2')).encode()).hexdigest()
    return file.exists() and stamp.exists() and stamp.read_text()==sig
def shoot(p,target,span,wide,high,samples=6,lens=None):
    camera=bpy.data.cameras.new('Architect')
    o=new('Architect',camera,p)
    scene.camera=o
    aim(o,target)
    if lens:camera.lens=lens
    else:
        camera.type='ORTHO'
        camera.ortho_scale=span
    camera.clip_end=1000
    scene.render.resolution_x=wide
    scene.render.resolution_y=high
    scene.cycles.samples=samples
    scene.render.filepath=str(file)
    bpy.ops.render.render(write_still=True)
    stamp.write_text(sig)
    note('OK',file.stem)
def run():
    global scene,assets,objects,extras,glow,pane
    book=json.loads(Path('ASSET_MANIFEST.json').read_text(encoding='utf8'))
    assets=book['assets']
    bpy.ops.wm.open_mainfile(filepath=str(root/book['source']))
    note('library',len(bpy.data.collections),'objects',len(bpy.data.objects))
    for k in assets:assert bpy.data.collections[k].objects[:],k
    for im in bpy.data.images:
        if im.filepath and im.users:assert Path(bpy.path.abspath(im.filepath)).exists(),im.filepath
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(root/book['package']))
    objects={o.name:o for o in bpy.data.objects if o.type=='MESH'}
    extras=[]
    for name,a in assets.items():
        o=objects[name]
        assert len(o.data.polygons)==a['triangles'],name
        assert o.data.uv_layers.active and o.data.materials[0]
        assert (o.dimensions/.28-vec((a['size'][0],a['size'][1],-a['size'][2]))).length<.01,(name,o.dimensions)
    note('GLB verified',len(objects))
    scene=bpy.context.scene
    scene.render.engine='CYCLES'
    scene.cycles.use_denoising=True
    scene.cycles.max_bounces=4
    scene.cycles.transparent_max_bounces=8
    scene.cycles.sample_clamp_indirect=4
    scene.render.resolution_percentage=100
    scene.render.threads_mode='FIXED'
    scene.render.threads=6
    scene.view_settings.view_transform='AgX'
    scene.view_settings.look='AgX - Medium High Contrast'
    try:
        pref=bpy.context.preferences.addons['cycles'].preferences
        pref.compute_device_type='CUDA'
        pref.get_devices()
        for d in pref.devices:d.use=d.type=='CUDA'
        if any(d.use for d in pref.devices) and '--cpu' not in sys.argv:scene.cycles.device='GPU'
    except Exception as e:note(str(e))
    note('device',scene.cycles.device)
    scene.world=bpy.data.worlds.new('Dusk')
    scene.world.color=(.57,.54,.56)
    ground=material('Sand',(.46,.371,.325))
    glow=material('Amber',(1,.64,.27),1,4)
    pane=material('Glass',(.24,.38,.43),.16)
    for m in set(o.data.materials[0] for o in objects.values()):
        bs=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
        bs.inputs['Emission Strength'].default_value=4.3
    for n in (5,1,2,3,4):
        layout=book['layouts'][str(n)]
        w=layout['width']
        h=layout['height']
        d=layout['depth']
        for view in ['Facade','Interior']:
            items={k:assets[k+str(n)]['version'] for k in layout['spots']}
            framing=(layout,items)
            if view=='Interior' and n>=3:
                # Frame the lounge from the terrace, clear of the television.
                camera=((-w*.29,8.35 if n==3 else 10.7,5.0),(-w*.1,6.1 if n==3 else 10,-d*.52),17)
                framing+=(camera,)
            if cached(view+str(n),framing):continue
            reset()
            for k,p in layout['spots'].items():
                if view=='Interior' and k in ('Window','Door','Terrace'):continue
                put(k+str(n),p)
            box((0,0,-.21),(600,600,.28),ground)
            light((-w,w,.76*w),w*w*42,w*.52,(1,.82,.67),(0,3,-7))
            light((w*.72,w*.75,-w*.44),w*w*28,w*.6,(.73,.84,1),(0,0,-12))
            for x in (-w*.27,w*.26):
                light((x,min(h-1,10),-d*.46),w*54,7)
                if n>3:light((x,h-1,-d*.79),w*39,7)
            light((w*.3,8,2),1280,5)
            if view=='Facade':shoot((-w*.9,w*.55,w*1.56),(0,h*.53,-d*.26),0,1000,680,9,47)
            elif n>=3:shoot(camera[0],camera[1],0,1000,600,12,camera[2])
            else:shoot((-w*.24,6.65,-.95),(0,5.5+n*.45,-d*.61),0,1000,600,12,16)
    for slot in ('Lounge','Studio','Kitchen','Bed','Bath','Decor','Light','Door','Window','Terrace','Wall','Floor'):
        row=[slot+str(n) for n in range(1,6)]
        if cached(slot,[assets[k]['version'] for k in row]):continue
        reset()
        box((0,0,-.16),(600,600,.3),ground)
        for i,k in enumerate(row):
            a=assets[k]
            w,h,d=a['size']
            s=12/max(w,h,d,9)
            x,y,z=a['center']
            put(k,[(i-2)*16-x*s+(i-2)*1.3,s*(h/2-y)+.05,-z*s],True,s)
        light((-22,42,37),104000,31,(1,.84,.69),(0,2,0))
        light((23,23,-12),41000,26,(.79,.88,1),(0,3,0))
        shoot((0,81,62) if slot=='Lounge' else (5,34,88),(0,4.6,0),87,1600,363,6)
    note('DONE')
try:run()
except BaseException:note(traceback.format_exc());raise
