from pathlib import Path
import numpy as np
import struct,zlib,hashlib
# 8 x 4 swatches. Albedo, roughness, metalness and surface relief recipe.
tiles=[
('Ivory','F5EDE3',.55,0,'chalk'),('Cream','E8D9C5',.84,0,'cloth'),
('Beige','D4BBA3',.78,0,'cloth'),('Taupe','A59080',.81,0,'cloth'),
('Oak','A77D56',.44,0,'wood'),('Stone','C5BEB4',.45,0,'stone'),
('Sage','929B80',.73,0,'cloth'),('Gold','C9A66B',.24,.82,'brush'),
('Metal','353330',.36,.62,'brush'),('Walnut','694635',.52,0,'wood'),
('Marble','F1EBE5',.24,0,'vein'),('Pine','B4916F',.64,0,'wood'),
('Parquet','AF855F',.4,0,'parquet'),('Cement','999188',.89,0,'cement'),
('Zinc','979A99',.48,.65,'brush'),('Rust','885943',.78,.26,'cement'),
('Leaf','668252',.6,0,'chalk'),('Forest','324E34',.66,0,'chalk'),
('Linen','F9F4E9',.85,0,'cloth'),('Worn','806E61',.92,0,'worn'),
('Check','AA9681',.87,0,'check'),('Rug','C4AB95',.92,0,'worn'),
('Plaster','DECEBA',.75,0,'stone'),('Glow','FFE3AC',.4,0,'lit'),
('Screen','181825',.22,.19,'screen'),('Black','232022',.46,.17,'chalk'),
('Mirror','A9B6BF',.13,.77,'brush'),('Display','835382',.31,0,'daw'),
('Paper','BF9064',.79,0,'chalk'),('Copper','BD7859',.42,.5,'brush'),
('Velvet','795E58',.7,0,'cloth'),('Pink','CB7D91',.52,0,'chalk')]
index={t[0]:i for i,t in enumerate(tiles)}

def png(file,im):
    h,w,_=im.shape
    def chunk(tag,data):
        return struct.pack('>I',len(data))+tag+data+struct.pack('>I',zlib.crc32(tag+data))
    buf=np.zeros((h,w*3+1),np.uint8)
    buf[:,1:]=im.reshape(h,-1)
    file.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',w,h,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(buf.tobytes(),5))+chunk(b'IEND',b''))

def make(path):
    stamp=hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
    marker=path/'atlas.log'
    maps=('ColorMap','NormalMap','RoughnessMap','MetalnessMap','ORM','Glow')
    if marker.exists() and marker.read_text()==stamp and all((path/(name+'.png')).exists() for name in maps):return
    rng=np.random.default_rng(128)
    N=256
    y,x=np.mgrid[:N,:N]/N
    images={k:np.zeros((4*N,8*N,3),np.uint8) for k in maps}
    def noise(scale):
        field=rng.normal(size=(scale+1,scale+1))
        X=(x*scale).astype(int); Y=(y*scale).astype(int)
        fx=x*scale-X; fy=y*scale-Y
        return (field[Y,X]*(1-fx)+field[Y,X+1]*fx)*(1-fy)+(field[Y+1,X]*(1-fx)+field[Y+1,X+1]*fx)*fy
    for i,(name,col,r,metal,kind) in enumerate(tiles):
        j,k=divmod(i,8)
        f=noise(5)*.54+noise(17)*.24+noise(33)*.13+noise(82)*.09
        grit=rng.normal(size=x.shape)
        v=grit*.012+f*.025
        base=np.array(list(bytes.fromhex(col)))
        if kind in ('cloth','check','worn'):
            v+=.048*np.sin(x*465)*np.cos(y*486)+grit*.026
            if kind=='check': v+=((x*10%1<.25)+(y*10%1<.26))*.31-.24*(x*10%1<.08)-.23*(y*10%1<.08)
            if kind=='worn': v+=f*.13
        elif kind in ('wood','parquet'):
            u=y+.012*f+.03*np.sin(x*5+y*4)
            if kind=='parquet':
                a=np.floor((x+y)*8); b=np.floor((y-x)*8)
                side=(a-b)%8<4
                grain=np.where(side,x+y,y-x)
                u=grain+.01*f
                v+=np.where(side,.06,-.06)-.25*(grain*8%1<.046)+np.sin(np.where(side,a,b)*33)*.059
            v+=np.sin(145*u)*.05+np.sin(510*u+f)*.03+.032*np.sin(94*u+3*x)
        elif kind=='vein':
            a=np.abs(np.sin(8*x-6*y+f*1.6)+.25*f)
            v-=.15*np.exp(-a*21)+.05*np.exp(-a*4)
        elif kind in ('stone','cement'): v+=(.04 if kind=='stone' else .102)*f+grit*.026
        elif kind=='brush': v+=rng.normal(0,.026,(N,1))
        elif kind=='daw':
            v=np.where((y*8%1<.87)&(x*28%1<.86)&(x>.12),np.sin(x*123+y*8)*.21,-.74)
            v+=.64*(np.abs(y-.5)<.2*np.sin(x*6)**2*np.abs(np.sin(x*158)))
        elif kind=='screen': v+=y*.8
        dy,dx=np.gradient(v*(1.9 if kind in ['cloth','cement','worn'] else .61))
        normal=np.stack([-dx,dy,np.ones_like(x)],axis=-1)
        normal/=np.linalg.norm(normal,axis=-1,keepdims=True)
        for key,value in dict(ColorMap=base*(1+v[:,:,None]),NormalMap=(1+normal)*127.5,
            RoughnessMap=255*(r+v*.32)[:,:,None],MetalnessMap=metal*255,
            ORM=np.stack([x*0+1,r+v*.32,x*0+metal],axis=2)*255,
            Glow=base if kind=='lit' else base*.45 if kind=='daw' else 0).items():
            images[key][j*N:(j+1)*N,k*N:(k+1)*N]=np.clip(value,0,255)
    for name,value in images.items(): png(path/(name+'.png'),value)
    marker.write_text(stamp)
