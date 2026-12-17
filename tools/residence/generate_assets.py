"""Run from the Rojo project root with blender --background --factory-startup --python tools/residence/generate_assets.py"""
import sys,os,traceback,hashlib,json,time
from pathlib import Path
import bpy,numpy as np
root=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(Path(__file__).parent))
os.chdir(root)
folder=root/'assets/residence'
cache=folder/'cache'
tex=folder/'textures'
qa=folder/'qa'
for d in [folder,cache,tex,qa,folder/'renders']:d.mkdir(parents=True,exist_ok=True)
log=(root/'residence.log').open('w',encoding='utf-8')
def note(*args):
    print(*args,file=log,flush=True)
def digest(b):return hashlib.sha256(b).hexdigest()[:14]
def dump(path,data):
    if not path.exists() or path.read_text(encoding='utf8')!=data:path.write_text(data,encoding='utf8')
def lua(x):
    if isinstance(x,dict):return '{'+','.join(str(k)+'='+lua(v) for k,v in x.items())+'}'
    if isinstance(x,(tuple,list)):return '{'+','.join(lua(v) for v in x)+'}'
    if isinstance(x,float):return str(round(x,5))
    return json.dumps(x)
def main():
    import kit,architecture,atlas,mesh
    if '--shells' not in sys.argv: import furniture
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version=0
    note('Blender',bpy.app.version,'catalog',len(kit.assets))
    atlas.make(tex)
    material=mesh.surface(tex)
    code=digest(Path(mesh.__file__).read_bytes()+Path(atlas.__file__).read_bytes())
    allmesh={}
    specs={}
    sources={}
    for name,a in kit.assets.items():
        key=digest((code+repr(a['shapes'])).encode())
        stem=cache/(name+'-'+key)
        compiled=stem.with_suffix('.npz')
        source=stem.with_suffix('.blend')
        if not (compiled.exists() and source.exists()):
            c=bpy.data.collections.new(name)
            bpy.context.scene.collection.children.link(c)
            for s in a['shapes']:mesh.obj(name,s,c,material)
            result=mesh.bake(c)
            bpy.data.libraries.write(str(source),{c},compress=True,fake_user=True)
            np.savez_compressed(compiled,*result)
            bpy.context.scene.collection.children.unlink(c)
            note('built',name,len(result[1])//3)
        else:
            with np.load(compiled) as f:result=tuple(f[k] for k in f.files)
        allmesh[name]=result
        sources[name]=source
        verts,indices,center,size=result
        specs[name]=dict(version=key,center=center.round(4).tolist(),size=size.round(4).tolist(),triangles=len(indices)//3,helpers=a['helpers'])
    note('total',len(specs),sum(v['triangles'] for v in specs.values()))
    if '--shells' in sys.argv:return
    book=folder/'Residences.blend'
    prefab=folder/'ResidenceKit.glb'
    stamp=digest(repr(specs).encode()+repr(kit.layouts).encode())
    marker=cache/'kit.log'
    if not (book.exists() and prefab.exists() and marker.exists() and marker.read_text()==stamp):
        mesh.package(folder,allmesh)
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.context.preferences.filepaths.save_version=0
        material=mesh.surface(tex)
        for name,path in sources.items():
            with bpy.data.libraries.load(str(path)) as (src,dst):
                dst.collections=[name]
            c=dst.collections[0]
            c.name=name
            for obj in c.objects:obj.data.materials[0]=material
            c.use_fake_user=True
        for n,layout in kit.layouts.items():
            group=bpy.data.collections.new(layout['name'])
            bpy.context.scene.collection.children.link(group)
            for slot,pos in layout['spots'].items():
                label=slot+str(n)
                o=bpy.data.objects.new(label+' anchor',None)
                o.instance_type='COLLECTION'
                o.instance_collection=bpy.data.collections[label]
                o.location=(pos[0]+(n-3)*85,-pos[2],pos[1])
                o.rotation_euler.z=np.radians(pos[3] if len(pos)>3 else 0)
                group.objects.link(o)
        for image in list(bpy.data.images):
            if image.users==0:bpy.data.images.remove(image)
            elif image.filepath:image.filepath='//textures/'+Path(image.filepath).name
        bpy.ops.wm.save_as_mainfile(filepath=str(book),compress=True,relative_remap=False)
        marker.write_text(stamp)
    data=dict(version=stamp,source=book.relative_to(root).as_posix(),package=prefab.relative_to(root).as_posix(),
        textures=sorted(p.relative_to(root).as_posix() for p in tex.glob('*.png')),units='stud',assets=specs,layouts=kit.layouts)
    # A residence rebuild must retain the independently imported city revision.
    manifest=root/'ASSET_MANIFEST.json'
    if manifest.exists():
        district=json.loads(manifest.read_text(encoding='utf8')).get('district')
        if district:data={'district':district,**data}
    dump(manifest,json.dumps(data,ensure_ascii=False,separators=(',',':')).replace('},"','},\n"'))
    dump(root/'src/server/ResidenceCatalog.luau','-- Generated from Blender. Local position, size and proxy volumes in studs.\nreturn {\nlayouts='+lua(list(kit.layouts.values()))+',\nassets={\n'+'\n'.join(k+'='+lua(v)+',' for k,v in specs.items())+'\n}}\n')
    note('GLB',prefab.stat().st_size,'blend',book.stat().st_size,'revision',stamp)
if __name__=='__main__':
    try:main();note('OK')
    except BaseException:note(traceback.format_exc());raise
