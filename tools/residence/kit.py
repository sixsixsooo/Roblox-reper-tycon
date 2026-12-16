"""Modular kit in studs. Angles in degrees, Y up. Only opaque surfaces are baked."""
from math import sin,cos,pi,atan2,degrees,sqrt
from contextlib import contextmanager

assets={}
layouts={}
@contextmanager
def asset(slot,n):
    global a
    a=assets[slot+str(n)]=dict(slot=slot,tier=n,shapes=[],helpers=[])
    yield a

def B(x,y,z,w,h,d,m='Ivory',r=0,rot=(0,0,0),kind='Box',seg=1,label=''):
    assert min(w,h,d)>0,(a['slot'],x,y,z,w,h,d)
    a['shapes'].append((kind,[x,y,z],[w,h,d],m,min(r,min(w,h,d)*.48),rot,seg,label or m))

def C(x,y,z,r,h,m='Gold',b=0,rot=(0,0,0),d=None,seg=16):
    B(x,y,z,r*2,h,(d or r)*2,m,b,rot,'Cylinder',seg)
def ball(x,y,z,w,h,d,m,rot=(0,0,0),seg=12):
    B(x,y,z,w,h,d,m,0,rot,'Orb',seg)
def ring(x,y,z,r,t,m,rot=(0,0,0),seg=36):
    B(x,y,z,r,t,r,m,0,rot,'Ring',seg)
def pole(p,q,r,m='Metal',seg=8):
    delta=[v-u for u,v in zip(p,q)]
    h=sqrt(sum(t*t for t in delta))
    C(*[(u+v)/2 for u,v in zip(p,q)],r,h,m,0,('axis',delta),seg=seg)
def S(x,y,z,w,h,d,m='Cream',r=.35,rot=(0,0,0)):
    B(x,y,z,w,h,d,m,r,rot,'Box',3,'Upholstery')
def helper(k,x,y,z,w,h,d,angle=0):
    a['helpers'].append([k,x,y,z,w,h,d,angle])
def solid(*p): helper('Solid',*p)
def glass(*p): helper('Glass',*p)
def strip(*p): helper('Light',*p)
def block(x,y,z,w,h,d,m='Ivory',r=.03):
    B(x,y,z,w,h,d,m,r)
    solid(x,y,z,w,h,d)
def slats(x,y,z,w,h,n,m='Oak',depth=.24):
    B(x,y,z,w,h,.14,'Walnut')
    for i in range(n):
        B(x-w/2+(i+.5)*w/n,y,z+.08,w/n*.58,h,depth,m,.025)
def plant(x,y,z,s=1,m='Stone',leaves=11):
    C(x,y+.84*s,z,.96*s,1.68*s,m,.12*s,seg=12)
    C(x,y+1.69*s,z,.86*s,.1*s,'Walnut',seg=12)
    for i in range(leaves):
        t=i*2.4
        reach=(1.2-.8*(i%4)/4)*s
        h=(2.65+i%4*.68)*s
        tip=(x+sin(t)*reach,y+h,z+cos(t)*reach)
        pole((x,y+1.6*s,z),tip,.036*s,'Forest',5)
        B(*tip,.82*s,1.95*s,.18*s,('Leaf','Sage','Forest')[i%3],0,(42-i%4*7,degrees(t),0),'Leaf',1)
def planter(x,y,z,w,s):
    B(x,y+.7,z,w,1.4,2.4,'Stone',.1)
    B(x,y+1.39,z,w-.3,.1,2.1,'Walnut')
    for i in range(round(w/2)):
        plant(x-w/2+1+i*2,y+1.12,z,s*(.63+.23*(i%3)),'Forest',6)
def art(x,y,z,w,h):
    B(x,y,z,w,h,.17,'Gold',.06)
    B(x,y,z+.11,w-.2,h-.2,.09,'Cream')
    C(x-.13*w,y+.1*h,z+.18,w*.22,.04,'Rust',rot=(90,0,0),seg=24)
    B(x+.12*w,y-.09*h,z+.22,w*.17,h*.54,.04,'Sage',0,(0,0,-24))
    B(x-.14*w,y-.26*h,z+.24,w*.39,h*.09,.04,'Walnut')

def rail(x,y,z,w,side=False):
    for h,t,m in ((.1,.2,'Metal'),(3.35,.105,'Gold')):
        B(x,y+h,z,.15 if side else w,t,w if side else .15,m,.026)
    glass(x,y+1.7,z,.12 if side else w,3.3,w if side else .12)
    for i in range(1,int(w/5)+1):
        p=-w/2+i*w/(int(w/5)+1)
        B(x+(0 if side else p),y+1.7,z+(p if side else 0),.075,3.3,.075,'Metal')
def pergola(x,y,z,w,d,h):
    for k in [-1,1]:
        for j in [-1,1]:
            B(x+k*(w/2-.28),y+h/2,z+j*(d/2-.28),.48,h,.48,'Walnut',.04)
        B(x,y+h,z+k*(d/2-.24),w+.18,.64,.56,'Stone',.045)
        B(x+k*(w/2-.24),y+h,z,.56,.64,d,'Stone',.045)
    for i in range(int(w)-1):
        B(x-w/2+1+i,y+h-.08,z,.4,.36,d-.92,'Oak',.03)
    strip(x,y+h-.34,z+d/2-.34,w-.55,.09,.13)
def stair(x,z,w,h,n,run,base=0):
    # walk from the street toward -Z, ending at z
    for i in range(n):
        height=base+h*(n-i)/n
        center=z+(i+.5)*run/n
        B(x,height-.27,center,w,.54,run/n+.035,'Ivory',.03)
        B(x,height-.55,center,w-.16,.18,run/n,'Taupe')
        if n>5:
            B(x,height-.38,center+run/n/2,w-.33,.09,.06,'Glow')
        else:
            strip(x,height-.31,center+run/n/2,w-.24,.075,.09)
        solid(x,height-.33,center,w,.66,run/n+.02)
    if n>5:
        for side in (-1,1):
            xx=x+side*w/2
            pole((xx,h+3,z),(xx,3,z+run),.093,'Gold')
            for i in range(6):
                B(xx,h*(1-i/5)+1.5,z+i*run/5,.1,3,.1,'Metal')
            helper('Rail',xx,h/2+1.5,z+run/2,.12,3,run,-degrees(atan2(h,run)))
