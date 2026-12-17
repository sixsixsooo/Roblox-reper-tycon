"""Verify the shipped GLB, render its modules, then combine with the untouched residence kit."""
from pathlib import Path
import bpy,mathutils as mu,sys,os,json,math,traceback,hashlib
from math import sin,cos,pi,radians
base=Path(__file__).resolve().parent
sys.path.insert(0,str(base))
try:
    import plan
    plan.save()
except Exception:
    (base.parents[1]/'district_preview.log').write_text(traceback.format_exc());raise
folder=plan.folder
root=base.parents[1]
os.chdir(root)
log=open('district_preview.log','w')
def note(*a):print(*a,file=log,flush=True)
def vec(x,y,z):return mu.Vector((x,-z,y))
def obj(data,name='Detail'):
    o=bpy.data.objects.new(name,data)
    scene.collection.objects.link(o)
    return o
def mat(col,alpha=1,glow=0):
    key=(col,alpha,glow)
    if key in palette:return palette[key]
    m=bpy.data.materials.new(col);m.use_nodes=True
    bs=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
    rgb=tuple((a/255)**2.2 for a in bytes.fromhex(col))+(1,)
    bs.inputs['Base Color'].default_value=rgb
    bs.inputs['Alpha'].default_value=alpha
    bs.inputs['Roughness'].default_value=.18 if alpha<1 else .66
    bs.inputs['Emission Color'].default_value=rgb
    bs.inputs['Emission Strength'].default_value=glow
    palette[key]=m
    return m
def box(pos,size,m,R=None,disc=False):
    key=(m.name,disc)
    if key not in boxes:
        if disc:bpy.ops.mesh.primitive_cylinder_add(vertices=64,radius=.5,depth=1)
        else:bpy.ops.mesh.primitive_cube_add(size=1)
        o=bpy.context.object
        o.data.materials.append(m)
        boxes[key]=o.data
    else:o=obj(boxes[key])
    o.location=pos;o.scale=(size[0],size[2],size[1])
    if R:o.rotation_euler=R.to_euler()
def light(p,w,r,col=(1,.55,.24),target=None):
    data=bpy.data.lights.new('Window wash','AREA')
    o=obj(data);o.location=vec(*p)
    data.energy=w;data.size=r;data.color=col
    if target:o.rotation_euler=(vec(*target)-o.location).to_track_quat('-Z','Y').to_euler()
def add(name,x,y,z,yaw=0,sx=1,sy=1,sz=1,hue='B15CFC'):
    P=vec(x,y,z);R=mu.Matrix.Rotation(radians(yaw),3,'Z')
    if name.startswith('@'):
        box(P,(sx,sy,sz),mat({'Ivory':'E8DFD1','Stone':'BBB2A8','Grass':'71934E','Dirt':'AC7751'}[name[1:]]));return
    a=assets[name]
    def offset(p):return P+R@vec(p[0]*sx,p[1]*sy,p[2]*sz)
    o=obj(models[name],name)
    o.location=offset(a['center']);o.scale=(sx/.28,sz/.28,sy/.28)
    o.rotation_euler=R.to_euler()
    for k,i,j,l,w,h,d,angle in a['helpers']:
        if k in ['Solid','Door','Lamp']:continue
        pos=offset((i,j,l))
        if k.startswith('Bars'):
            for b in range(23):
                H=h*(.12+.84*abs(sin(b*4.77+1)*cos(b*2.35)))
                box(offset((i+(b-11)*w/23,j+(H-h)*.5,l)),(w*.027,H,d),mat('FFB741' if k=='BarsGold' else 'DE8AFF',1,3.8),R)
        elif k in ('Glass','Rail'):
            box(pos,(w*sx,h*sy,d*sz/math.cos(radians(angle))),mat('95A6BB',.14),R@mu.Matrix.Rotation(radians(-angle),3,'X'))
        elif k in ('Water','Fountain'):
            box(pos,(w,h,d),mat('46C5E5',.86,.34),R,k=='Fountain')
            if k=='Fountain':
                for i in range(70):
                    t=i*pi/35
                    box(pos+vec(9.18*sin(t),1.2,9.18*cos(t)),(.19,2.38,.19),mat('CCFFFF',.48,.88),disc=True)
        else:
            color={'Podium':hue,'Violet':'B65CFF','Sky':'58CCFF'}.get(k,'FFE095')
            box(pos,(w*sx,h*sy,d*sz),mat(color,1,3.8),R,k in ['Bulb','Podium','Jet'])
def group(key,x=0,z=0):
    for name,i,y,l,*args in plan.groups[key]:add(name,x+i,y,z+l,*args)
def venue(key):
    x,z=plan.venues[key];add(key,x,0,z)
    if key=='TalentHub':
        for (u,v),col in zip(plan.pods,['EFFFD8','BA65FB','FFC13C','52EFFF','FF66AB']):
            add('Podium',u,2,z+v,hue=col)
    if key=='CrownPool':return
    for s in (-1,1):
        light((x+s*14,19,z+4),5300,11,(1,.56,.27) if key!='Stage' else (.54,.21,1))
        light((x+s*19,9,z+22),640,4)
def plot(i,n):
    x,z=plan.plots[i-1]
    add('@Dirt' if n==1 else '@Grass',x,-.21,z,0,122,.42,90)
    for k in ('Border','Ground'+str(n),'Garden'+str(n),'Production'+str(n)):group(k,x,z)
    for k in ('FlowerWalk','AcousticGarden','Sundeck','PalmCourt')[:n-1]:group(k,x,z)
    add('PlotSign',x+(52 if i<=4 else -52),0,z+38)
    for k,p in home['layouts'][str(n)]['spots'].items():
        add(k+str(n),x+p[0],p[1],z+p[2],*p[3:])
    light((x,9,z-14),3750,9)
    light((x+15,8,z+3),960,5)
    if n>=4:light((x-13,24,z-28),3400,8)
    # Active pads and vault use the existing server implementation and are omitted from art proofs.
def city():
    group('Public')
    for key in plan.venues:venue(key)
    for i,n in enumerate([1,2,3,5,1,3,4,5]):plot(i+1,n)
def architecture():
    group('Public')
    for key in plan.venues:venue(key)
def gallery():
    for i,key in enumerate(['Palm','Bloom','Hedge','Bench','Bollard','Lamp','Paving','Crossing','CrownPool','PlotSign','Podium','Tower2']):
        s=14/max(assets[key]['size'])
        add(key,(i%4-1.5)*22,.36,(i//4-1)*23,12,s,s,s)
def run():
    global scene,assets,models,home,palette,boxes
    palette={};boxes={};models={};assets={}
    info=json.loads((folder/'manifest.json').read_text())
    home=json.loads((root/'ASSET_MANIFEST.json').read_text(encoding='utf-8'))
    bpy.ops.wm.open_mainfile(filepath=str(root/info['source']))
    for k in info['assets']:assert bpy.data.collections[k].objects[:],k
    for im in bpy.data.images:
        if im.users and im.filepath:assert Path(bpy.path.abspath(im.filepath)).is_file(),im.filepath
    note('Blend verified',len(bpy.data.objects))
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for kit in (info,home):
        bpy.ops.import_scene.gltf(filepath=str(root/kit['package']))
        for key,a in kit['assets'].items():
            o=bpy.data.objects[key]
            assert len(o.data.polygons)==a['triangles'] and o.data.uv_layers.active and o.data.materials[0],key
            x,y,z=a['size']
            assert (o.dimensions/.28-mu.Vector((x,z,y))).length<.02,key
            models[key]=o.data
            assets[key]=a
            o.data.use_fake_user=True
            bpy.data.objects.remove(o,do_unlink=True)
    note('GLBs verified',len(models))
    scene=bpy.context.scene
    scene.render.engine='CYCLES'
    scene.render.resolution_percentage=100
    scene.cycles.use_denoising=True
    scene.cycles.max_bounces=4
    scene.cycles.transparent_max_bounces=8
    scene.cycles.sample_clamp_indirect=4
    scene.render.threads_mode='FIXED';scene.render.threads=6
    scene.view_settings.view_transform='AgX'
    scene.view_settings.look='AgX - Medium High Contrast'
    try:
        pref=bpy.context.preferences.addons['cycles'].preferences
        pref.compute_device_type='CUDA';pref.get_devices()
        for d in pref.devices:d.use=d.type=='CUDA'
        if any(d.use for d in pref.devices):scene.cycles.device='GPU'
    except Exception as e:note(str(e))
    scene.world=bpy.data.worlds.new('Golden hour')
    world=scene.world;world.use_nodes=True
    g=world.node_tree
    def node(t):return g.nodes.new('ShaderNode'+t)
    bg=next(n for n in g.nodes if n.type=='BACKGROUND')
    coord=node('TexCoord');sep=node('SeparateXYZ');ramp=node('ValToRGB')
    val=node('Math');val.operation='MULTIPLY_ADD';val.inputs[1].default_value=-1;val.inputs[2].default_value=.17
    g.links.new(coord.outputs['Normal'],sep.inputs[0]);g.links.new(sep.outputs[2],val.inputs[0])
    g.links.new(val.outputs[0],ramp.inputs[0]);g.links.new(ramp.outputs[0],bg.inputs[0])
    ramp.color_ramp.elements[0].color=(.76,.66,.72,1)
    ramp.color_ramp.elements[1].color=(.48,.6,.97,1)
    for v,col in [(.16,(2.6,1.22,.56,1)),(.3,(1.13,.53,.77,1)),(.48,(.69,.67,1,1))]:ramp.color_ramp.elements.new(v).color=col
    source=bpy.data.lights.new('Sunset','SUN');source.energy=4;source.color=(1,.715,.46);source.angle=.18
    obj(source).rotation_euler=(radians(61),radians(-31),radians(36))
    views=[
        ('TalentHub',(32,19,-9),(0,12,-82),30,None,architecture),
        ('Records',(-101,15,-157),(-92,12,-230),28,None,architecture),
        ('Shop',(112,14,-169),(92,12,-230),27,None,architecture),
        ('Stage',(13,14,-157),(0,12,-230),30,None,architecture),
        ('Kit',(0,75,124),(0,4,0),0,100,gallery),
        ('Plaza',(11,6.1,62),(0,10,-16),26,None,city),
        ('Overview',(148,313,452),(0,0,-41),37,None,city),
        ('Masterplan',(0,700,-31),(0,0,-32),0,730,city),
        ('Starter',(-152,39,-54),(-125,6,-151),26,None,lambda:plot(1,1)),
        ('Penthouse',(-150,52,256),(-125,10,150),27,None,lambda:plot(4,5))]
    last=None
    for name,p,target,lens,span,fn in views:
        if '--' in sys.argv and name not in sys.argv[sys.argv.index('--')+1:]:continue
        out=folder/'renders'/(name+'.png');stamp=folder/'cache'/(name+'.log')
        deps=(name,p,target,lens,span,info['version'],home['version'],repr(plan.data),'sun1')
        sig=hashlib.sha256(repr(deps).encode()).hexdigest()
        if out.exists() and stamp.exists() and stamp.read_text()==sig:continue
        if fn!=last:
            for o in list(scene.objects):
                if o.type!='LIGHT' or o.data!=source:bpy.data.objects.remove(o,do_unlink=True)
            boxes.clear()
            if fn in (city,architecture):box(vec(0,-3.36,-32),(1400,.4,1400),mat('588EAB',.97))
            else:box(vec(0,-.52,0),(1300,.3,1300),mat('DBC7BA'))
            fn()
            last=fn
        cam=bpy.data.cameras.new(name);cam.clip_end=2200
        if span:cam.type='ORTHO';cam.ortho_scale=span
        else:cam.lens=lens
        o=obj(cam);o.location=vec(*p);o.rotation_euler=(vec(*target)-o.location).to_track_quat('-Z','Y').to_euler()
        scene.camera=o
        scene.render.resolution_x=1200
        scene.render.resolution_y=1140 if name=='Masterplan' else 750
        scene.cycles.samples=9
        scene.render.filepath=str(out)
        note('Rendering',name,scene.cycles.device,len(scene.objects))
        bpy.ops.render.render(write_still=True)
        stamp.write_text(sig)
        note('OK',name)
    note('DONE')
try:run()
except Exception:note(traceback.format_exc());raise
