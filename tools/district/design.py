"""Shared modeling vocabulary. Y up, +Z storefront, coordinates in studs."""
import math,random,kit
from math import sin,cos,pi,radians,degrees,atan2
from kit import asset, B,C,S,ring,pole,ball,solid,glass,block,strip,slats,rail,pergola,plant,helper
def module(name):return asset(name,'')
def soft(x,y,z,w,h,d,m,r=.14,rot=(0,0,0)):
    B(x,y,z,w,h,d,m,r,rot,'Box',2)
def shape(label,verts,faces,m):
    kit.a['shapes'].append((('geo',tuple(verts),tuple(faces)),[0,0,0],[1,1,1],m,0,(0,0,0),1,label))
def title(text,x,y,z,w,h,m='Glow'):
    B(x,y,z,w,h,.21,m,0,kind=('text',text),label=text)
def sweep(name,path,m,closed=False):
    # Quads between closed profile sections. Open sweeps have capped ends.
    count=len(path); n=len(path[0])
    faces=[]
    for i in range(count if closed else count-1):
        for j in range(n):
            a=i*n; b=(i+1)%count*n
            faces.append((a+j,b+j,b+(j+1)%n,a+(j+1)%n))
    if not closed:faces.extend([tuple(range(n)),tuple(range((count-1)*n,count*n))])
    shape(name,sum(path,[]),faces,m)
def arc(x,y,z,r,depth,h,start,end,m,segments=16):
    sections=[]
    f=min(depth*.18,h*.19,.095)
    for i in range(segments+1):
        a=radians(start+(end-start)*i/segments)
        sections.append([(x+(r+v)*sin(a),y+u,z+(r+v)*cos(a)) for v,u in (
            (-depth/2,-h/2),(depth/2-f,-h/2),(depth/2,-h/2+f),(depth/2,h/2-f),(depth/2-f,h/2),(-depth/2,h/2))])
    sweep('Swept limestone',sections,m)
def turn(x,y,z,path,m,n=40):
    sweep('Lathe', [[(x+r*sin(i*2*pi/n),y+v,z+r*cos(i*2*pi/n)) for r,v in path] for i in range(n)],m,True)
def cove(x,y,z,w,h=.13,d=.14,m='Glow'):
    B(x,y,z,w,h,d,m)
    helper(m,x,y,z,w,h,d)
def steps(x,z,w,count,rise=.5):
    for i in range(count):
        h=(count-i)*rise
        block(x,h/2,z+i*1.12+.56,w,h,1.14,'Ivory',.055)
        cove(x,h-.16,z+(i+1)*1.12+.04,w-.35,.075,.05)
def sconce(x,y,z):
    soft(x,y,z,.89,4.76,.46,'Metal')
    cove(x,y,z+.25,.45,4,.09)
    for s in [-1,1]:B(x,y+s*2.08,z+.34,.56,.28,.18,'Gold')
def rack(x,z,w,n,store=False):
    B(x,6,z,w,10,.34,'Walnut',.08)
    for side in (-1,1):
        B(x+side*w*.49,6,z+.85,.25,10,2,'Oak')
    for row in range(n):
        y=2.7+row*3.48
        B(x,y,z+1.24,w,.21,2.4,'Oak',.035)
        B(x,y+.13,z+1.97,w-.4,.1,.09,'Glow')
        for k in range(5):
            xx=x+(k-2)*w*.18
            color=['Violet','Gold','Pink','Cream','Sky','Leaf'][(row*3+k)%6]
            if store:
                B(xx,y+.86,z+1.3,1.82,1.48,1.22,color,.16)
                ring(xx,y+1.72,z+1.3,.44,.066,'Gold',(90,0,0),9)
                B(xx,y+.9,z+1.94,.39,.39,.07,'Gold',0,(0,0,45))
            else:
                B(xx,y+1.43,z+1.44,2.45,2.62,.24,color,.04,(-9,0,0))
                C(xx,y+1.43,z+1.63,.93,.1,'Black',rot=(81,0,0),seg=12)
                C(xx,y+1.43,z+1.71,.37,.09,'Gold',rot=(81,0,0),seg=10)
    solid(x,5,z+1,w,9,2.2)
def audio(x,y,z,w=4,h=9):
    soft(x,y+h/2,z,w,h,w*.72,'Black',.23)
    for off,r in ((.3,.39),(.72,.32)):
        for t,rr,m in ((0,1,'Metal'),(.12,.85,'Black'),(.22,.38,'Zinc'),(.27,.29,'Metal')):
            C(x,y+h*off,z+w*.362+t,w*r*rr,.17,m,rot=(90,0,0),seg=18)
    B(x,y+.42,z+w*.365,.95,.16,.08,'Gold')
def mixer(x,y,z):
    B(x,y,z,6.6,.38,2.5,'Metal',.09)
    for k in (-1,1):
        C(x+k*2,y+.24,z,.99,.24,'Black',seg=20)
        ring(x+k*2,y+.38,z,.77,.046,'Sky',seg=18)
        C(x+k*2,y+.39,z,.22,.07,'Gold')
    for i in range(4):
        B(x-.62+i*.41,y+.21,z,.07,.07,1.88,'Zinc')
        B(x-.62+i*.41,y+.31,z+.65*cos(i*7.7),.24,.14,.23,'Glow')
def equalizer(x,y,z,w,h,col):
    B(x,y,z,w+.45,h+.55,.45,'Black',.16)
    B(x,y,z+.24,w,h,.11,'Screen')
    helper('Bars'+col,x,y,z+.37,w*.86,h*.76,.12)
def hall():
    with module('TalentHub'):
        # Rounded portico, fluted end bays, three stepped elliptical fascia bands
        block(0,1,-1,76,2,33,'Stone',.19)
        for k in (-1,1):
            # Only the curved apron projects beyond the main slab. Keep the two
            # top faces at separate heights to avoid coplanar shading.
            arc(k*30,.98,11,4.14,7.72,1.96,0,90*k,'Ivory',18)
            arc(k*30,1.65,11,7.98,.14,.12,0,90*k,'Glow',18)
            solid(k*33,.95,16.3,5,1.9,1.6)
            C(k*30,25.05,11,8.35,2.63,'Ivory',.19,seg=40)
            block(k*37,12.6,-6.6,1.65,22,22,'Plaster',.1)
            for i in range(17):
                B(k*36.1,12,-16+i*1.24,.58,20,.62,'Oak',.05)
            for xx in (23,34):
                C(k*xx,13,-12 if xx==23 else 7,2.34,22,'Walnut',.05,seg=24)
                for j in range(22):
                    t=j*2*pi/22
                    B(k*xx+2.36*sin(t),13,(-12 if xx==23 else 7)+2.36*cos(t),.41,22,.48,'Oak',.036,(0,degrees(t),0))
                solid(k*xx,13,-12 if xx==23 else 7,4.8,22,4.8)
            sconce(k*34,13,9.6)
            for u in (0,1):
                pole((k*28.5,2.2+u*2.85,15.7),(k*28.5,.3+u*2.85,21),.12,'Metal')
            for j in range(3):B(k*28.5,3.54-.92*j,15.7+j*2.65,.18,3,.18,'Metal')
        block(0,12.8,-16.9,74,22,1.34,'Walnut')
        slats(0,12,-16.09,45,19.5,52)
        equalizer(0,14,-15.58,31,9,'Gold')
        steps(0,15.5,56,4)
        soft(0,25,-2,77,2.8,33,'Ivory',.47)
        for y,r,t,d,m in ((25,102,2.85,10,'Ivory'),(23.62,104,.48,5.6,'Metal'),(23.33,105,.33,1.1,'Violet'),(26.5,106.7,.26,.42,'Gold')):
            arc(0,y,-83,r,d,t,-19.7,19.7,m,46)
        for j in range(-5,6):
            x=j*5.45
            C(x,23.34,13.7-.003*x*x,.48,.28,'Glow',seg=12)
        soft(0,25.4,24.08,38,7.44,1,'Gold',.45)
        soft(0,25.4,24.49,37.65,7.1,1,'Screen',.45)
        title('TALENT HUB',0,25.43,25.12,32,4.38)
        cove(0,21.8,24.61,35,.18,.3,'Violet')
        for k in (-1,1):
            cove(k*18.92,12,-15.66,.15,18,.25)
        helper('Lamp',0,20,5,1,1,1)
def boutique(shop):
    w=61 if shop else 72
    u=w/2
    with module('Boutique' if shop else 'Records'):
        block(0,.5,-1,w,1,34,'Stone')
        block(0,12.4,-17,w,23,1.12,'Plaster')
        soft(0,24.55,-1,w+2.3,1.42,36,'Ivory',.24)
        steps(0,16,w-9,2)
        for k in (-1,1):
            block(k*(u-.56),12,-1,1.12,22,34,'Plaster')
            block(k*(u-2.37),12.5,14.4,4.74,23,3,'Ivory')
            sconce(k*(u-2.37),9.2,15.86)
            slats(k*(u-9),12,-16.17,13,22,14)
            soft(k*(u-5),8,3,2,14,2,'Oak')
            for j in range(5):B(k*(u+.045),3.7*j+3,-1,.12,.06,33,'Stone')
            glass(k*(u/2+.1),8.6,14.36,u-10,15.2,.19)
            for j in range(5):
                x=k*(5+(u-10)*j/4)
                B(x,8.62,14.36,.32,15.36,.41,'Metal',.025)
            for y in (1.38,15.69):
                B(k*u/2,y,14.36,u-10,.5,.5,'Metal')
            rack(k*(u-12.5),-15.69,15,3,shop)
            soft(k*(u-12),2.88,2.21,12,3.75,4.5,'Oak',.23)
            soft(k*(u-12),4.78,2.21,12.6,.32,5,'Marble')
            solid(k*(u-12),2.84,2,12,3.8,4.5)
            B(k*(u-12),2.88,4.49,9.7,.16,.07,'Glow')
            cove(k*(u-6.7),22,-1,.21,.21,22)
            helper('Lamp',k*14,13,5,1,1,1)
            for a in range(3):
                x=k*(u-15.3+3.32*a)
                if shop:
                    m=['Pink','Violet','Ivory'][a]
                    C(x,7.76,2,.075,5.6,'Gold')
                    soft(x,8.83,2,2.2,3.78,1.21,m,.17)
                    for t in (-1,1):
                        soft(x+t*1.22,9.76,2,.89,1.77,1.29,m,.11,(0,0,t*24))
                    B(x,9.15,2.65,.62,.62,.11,'Gold',0,(0,0,45))
                    C(x,10.72,2,.46,.24,'Metal')
                else:
                    C(x,6.51,2,1.32,.42,'Metal',rot=(90,0,0))
                    ring(x,6.51,2.25,1.23,.1,'Gold',(90,0,0),18)
                    B(x,5.37,2,.4,.92,.4,'Gold')
        B(0,19.88,14.38,w-8,8.1,2,'Metal')
        if shop:
            for i in range(13):
                B((i-6)*4,16.3,17.92,3.99,.53,6.4,'Violet',.075,(19,0,0))
                B((i-6)*4+1.98,16.34,17.92,.1,.6,6.44,'Plum',0,(19,0,0))
            cove(0,15.24,21,52,.21,.22)
            soft(0,23.51,16,36,8.22,1.23,'Gold',.45)
            soft(0,23.51,16.43,35.6,7.89,1.15,'Screen',.41)
            title('SHOP',3,23.56,17.12,18,4.68)
            ring(-10,25,17.18,1.26,.14,'Glow',(90,0,0),22)
            for x in (-12.2,-7.8):B(x,23.13,17.19,.25,3.85,.22,'Glow')
            for y in (21.22,25.03):B(-10,y,17.19,4.6,.25,.22,'Glow')
            slats(0,9,-16.1,14,15,20)
            title('VIP',0,10,-15.64,8,3.7)
        else:
            cove(7,15.74,16.43,50,.31,1.96,'Violet')
            title('RECORDS & CHARTS',7.46,20.23,15.71,45.6,4,'Ice')
            x=-26
            for z,r,m in ((16.93,8.9,'Gold'),(17.49,8.52,'Black'),(17.75,5.47,'Gold'),(18.14,2.13,'Metal'),(18.39,.51,'Gold')):
                C(x,20,z,r,.61,m,.07,(90,0,0),seg=48)
            for r in (6.25,7,7.72):ring(x,20,17.87,r,.057,'Metal',(90,0,0),48)
            B(0,11,-16,20,13,.4,'Screen')
            B(0,11,-15.71,19,12,.2,'Plum')
            cove(0,17.12,-15.58,19,.17,.1,'Sky')
        for j in range(-3,4):
            C(j*7,16,10,.082,14,'Metal')
            C(j*7,9.24,10,.66,.92,'Gold',.05)
            C(j*7,8.79,10,.59,.22,'Glow')
def stage():
    with module('Stage'):
        block(0,1.55,-1,73,3.1,32,'Plaster',.23)
        B(0,3,-1,73.46,.32,32.42,'Stone',.09)
        steps(0,15,39,6,3.1/6)
        block(0,13.5,-15,64,21,1,'Walnut')
        equalizer(0,15.27,-13.68,41,14.32,'Violet')
        for k in (-1,1):
            slats(25*k,14,-14.22,6,19,10)
            B(k*17.76,26.86,-1,37.1,1.43,36,'Ivory',.14,(0,0,-k*11))
            B(k*17.76,26.16,17.08,37,.71,.67,'Oak',0,(0,0,-k*11))
            for z in (-12,12.5):
                for a in (-1,1):
                    for b in (-1,1):
                        C(k*27+a,14,z+b,.18,22,'Metal',seg=8)
                for i in range(8):
                    p=k*27+(-1)**i
                    pole((p,3.2+i*2.7,z+1),(2*k*27-p,5.9+i*2.7,z+1),.14)
                    pole((k*27-1,3.2+i*2.7,z-1),(k*27-1,5.9+i*2.7,z+1),.13)
                solid(k*27,14,z,2.4,22,2.4)
            for z in (-12,13):
                pole((k*28,22.3,z),(0,22.3,z),.25)
                pole((k*28,23.9,z),(0,29.3,z),.24)
                for i in range(6):
                    a=i*4.55
                    pole((k*a,22.3 if i%2 else 29.3-a*.19,z),(k*(a+4.55),29.3-(a+4.55)*.19 if i%2 else 22.3,z),.16)
            audio(32*k,3.12,9,6.73,15.21)
            solid(32*k,10.6,9,6.7,15,4.9)
            for i in range(3):
                x=k*(7+i*7)
                C(x,21,13,.93,2.41,'Metal',rot=(39,0,0))
                C(x,20.08,12.25,.84,.13,'Violet',rot=(39,0,0))
            B(k*17,4,0,2,1.63,2,'Black',.1)
            C(k*17,5,0,.92,1.44,'Metal',rot=(25,0,0))
            C(k*17,5.61,.3,.76,.14,'Violet',rot=(25,0,0))
            helper('Lamp',k*16,17,1,1,1,1)
        soft(0,25.24,14.38,28,5.02,.92,'Screen',.33)
        title('EVENT STAGE',0,25.2,14.98,25.91,3.06)
        block(0,5,-6,16,3.82,3.9,'Metal',.1)
        cove(0,6.49,-4,15,.14,.12,'Violet')
        mixer(0,7.07,-6)
        for i in range(-7,8):B(i,4.9,-4,.56,2.36,.16,'Black')
hall()
boutique(False)
boutique(True)
stage()
