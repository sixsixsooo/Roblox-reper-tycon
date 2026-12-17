from design import *
rng=random.Random(277)
def leaves(x,y,z,r=1,n=9):
    for i in range(n):
        t=i*2.4
        reach=(.75 if i%2 else .5)*r
        B(x+sin(t)*reach,y+r*(.65+.19*(i%3)),z+cos(t)*reach,r*.88,r*(2+.28*(i%3)),r*.36,
          ['Leaf','Forest','Sage'][i%3],0,(41-i%3*13,degrees(t),0),'Leaf')
def frond(x,y,z,a,length,rise,m):
    def pt(t,b,h=0):
        p=length*t
        return (x+p*sin(a)+b*cos(a),y+length*(rise*t-1.11*t*t)+h,z+p*cos(a)-b*sin(a))
    # Ribbed, swept palm blades with notched edges
    sections=[]
    for i in range(13):
        t=i/12
        w=length*(.006+(.087 if i%2==0 else .164)*sin(t*pi)**.66)
        sections.append([pt(t,-w,-w*.31),pt(t,0,.1),pt(t,w,-w*.31),pt(t,0,-.055)])
    sweep('Palm frond',sections,m)
def palm(curve):
    soft(0,.82,0,6.32,1.64,6.32,'Ivory',.23)
    B(0,1.65,0,5.91,.12,5.91,'Dirt')
    solid(0,.85,0,6.32,1.7,6.32)
    for i in range(9):leaves(2.1*sin(i*.7),1.61,2.1*cos(i*.7),.67,4)
    for i in range(17):
        t=i/16
        x=curve*t*t
        C(x,2.16+1.24*i,0,1.36-.61*t,1.53,'Oak' if i%2 else 'Walnut',rot=(0,0,-curve*t*5.2),seg=9)
        C(x,2.69+1.24*i,0,1.39-.61*t,.17,'Pine',rot=(0,0,-curve*t*5.2),seg=9)
    for i in range(5):ball(curve+1.01*sin(i*1.257),21.33,cos(i*1.257),1.51,2,1.58,'Walnut',seg=7)
    for i in range(15):
        frond(curve,22.26,0,i*2.4,11.44-i*.28,.69+.061*i,['Forest','Leaf','Leaf','Sage'][i%4])
for name,k in [('Palm',2.52),('PalmLean',-3.72)]:
    with module(name):palm(k)
for name,c in [('Bloom','Pink'),('Agave','Violet')]:
    with module(name):
        soft(0,.86,0,11,1.72,3.8,'Ivory',.21)
        solid(0,.9,0,11,1.8,3.8)
        B(0,1.7,0,10.48,.21,3.29,'Forest')
        for x in (-4,-1.62,0,1.62,4):leaves(x,1.75,0,1.51 if abs(x)==4 else 1.15)
        for i in range(13):
            x=2.63*sin(i*2.37)
            y=2.49+.26*(i%4)+1.08*(1-abs(x/3))
            z=1.15*cos(i*.71)+.24
            pole((x*.92,1.68,z), (x,y,z),.07,'Forest',5)
            for j in range(5):
                t=j*2*pi/5
                B(x+.35*sin(t),y+.35*cos(t),z,.54,.79,.34,c if i%3 else 'Pink',0,(88,0,-degrees(t)),'Leaf')
            C(x,y,z+.23,.16,.12,'Gold',rot=(90,0,0),seg=6)
with module('Hedge'):
    B(0,.29,0,14,.58,2.5,'Stone',.1)
    soft(0,1.38,0,13.92,2.35,2.24,'Forest',.73)
    for i in range(19):
        for j in range(3):
            B((i-9)*.72,rng.uniform(2.35,2.82) if j==1 else rng.uniform(1.48,2.15),1.08*(j-1),1.27,1.71,.86,
              rng.choice(['Leaf','Leaf','Sage','Forest']),0,(rng.uniform(-30,30),0,rng.uniform(-50,50)),'Leaf')
    solid(0,1.19,0,13.95,2.38,2.23)
with module('Bench'):
    for y,r,t,h,m in [(1.48,12.6,3,.74,'Walnut'),(1.93,12.58,2.9,.25,'Oak'),(1.93,14.31,.74,3.68,'Ivory')]:
        arc(0,y,-12.5,r,t,h,-32,32,m,22)
    for i in range(4):arc(0,2.06,-12.5,11.65+i*.62,.57,.11,-32,32,'Oak',21)
    for s in (-1,1):
        arc(0,1.9,-12.5,12.8,3.86,3.76,s*32,s*42,'Ivory',5)
        solid(7.52*s,1.8,-2.27,2.56,3.61,3.3)
    solid(0,.96,-.57,13.46,1.91,2.13)
with module('Bollard'):
    for y,r,h,m in [(.21,.89,.42,'Metal'),(1.88,.68,3.42,'Metal'),(3.43,.74,.31,'Gold'),(4.05,.63,1.18,'Glow'),(4.71,.72,.19,'Gold')]:
        C(0,y,0,r,h,m,.04,seg=12)
    helper('Bulb',0,4.05,0,1.3,1.11,1.3)
with module('Lamp'):
    for y,t,h,m in ((.22,2.24,.44,'Metal'),(1.51,1.41,2.72,'Metal'),(2.89,1.24,.36,'Gold'),(11,.79,16,'Metal')):
        B(0,y,0,t,h,t,m,.054)
    soft(0,19,2.86,1.3,1.12,6.58,'Metal')
    B(0,18.55,4.5,2,.61,4,'Metal',.09)
    cove(0,18.2,4.5,1.65,.17,3.61)
with module('Paving'):
    B(0,-.24,0,16,.36,16,'Stone')
    for j in range(4):
        for i in range(4):
            B((i-1.5)*4,-.085,(j-1.5)*4,3.988,.17,3.988,['Ivory','Ivory','Plaster','Ivory','Cream'][(j*6+i*3)%5],.014)
with module('Curb'):
    B(0,-.15,0,16,.61,1.05,'Stone',.09)
    cove(0,.164,0,15.77,.04,.16)
for name in ['Road','Crossing']:
    with module(name):
        B(0,-.45,0,19,.4,20,'Asphalt')
        for s in (-1,1):
            B(s*9.36,-.24,0,.63,.94,20,'Ivory',.06)
            B(s*8.46,-.236,0,.13,.04,20,'Sand')
        if name=='Road':B(0,-.225,0,.27,.055,7.36,'Ivory')
        else:
            for i in range(-3,4):B(i*2.23,-.216,0,1.29,.061,9.52,'Ivory')
with module('Bend'):
    arc(0,-.45,0,22,19,.4,0,90,'Asphalt',23)
    for r in (12.64,31.36):arc(0,-.245,0,r,.63,.94,0,90,'Ivory',24)
    for i in range(2):arc(0,-.216,0,22,.27,.06,i*45+12,i*45+33,'Ivory',7)
with module('CrownPool'):
    for y,r,h,m in ((.55,16,1.1,'Stone'),(1.19,15.23,.51,'Gold'),(1.44,14.62,.38,'Pool'),(2.41,8.91,2.28,'Metal'),(3.74,9.12,.58,'Gold'),(4.18,7.42,.51,'Walnut')):
        C(0,y,0,r,h,m,.12,seg=64)
    ring(0,1.49,0,15,.19,'Glow',seg=80)
    for r in (7.02,6.97):ring(0,4.49+(r-6.97)*16,0,r,.23,'Gold',seg=64)
    crown=[]
    for i in range(80):
        a=i*pi/40
        h=6.9+5.33*(abs((i%10)-5)/5)
        r=7.15+(h-6.9)*.33
        crown.append([(sin(a)*d,y,cos(a)*d) for d,y in ((6.63,4.55),(6.96,4.55),(r,h),(r-.36,h))])
        if i%10==0:ball(sin(a)*r,h,cos(a)*r,1.68,1.68,1.68,'Gold')
        if i%10==5:ball(sin(a)*7,5.91,cos(a)*7,.87,.87,.87,'Glow',seg=8)
    sweep('Eight point crown',crown,'Gold',True)
    helper('Fountain',0,1.7,0,28.92,.17,28.92)
    for i in range(12):
        t=2*pi*i/12
        solid(7.3*sin(t),1.84,7.3*cos(t),4.6,3.62,4.6)
with module('PlotSign'):
    soft(0,1,0,13,2.02,3.81,'Ivory',.31)
    soft(0,5.25,0,8.31,8.63,1.9,'Gold',.83)
    soft(0,5.25,.84,7.64,7.85,1.04,'Walnut',.48)
    soft(0,5.45,1.21,6.79,6.9,.42,'Black',.2)
    for k in (-1,1):leaves(k*5.05,2,0,1.1)
    solid(0,3.71,0,10,7.4,2.33)
with module('Podium'):
    for y,r,h,m in ((.3,4.86,.6,'Gold'),(1.36,4.65,1.81,'Metal'),(2.32,4.78,.23,'Gold'),(2.51,4.53,.22,'Black')):
        C(0,y,0,r,h,m,.06,seg=36)
    helper('Podium',0,2.27,0,9.66,.25,9.66)
for i,(w,h,d,col) in enumerate([(31,69,32,'Sky'),(38,106,32,'Violet'),(28,48,30,'Gold'),(37,131,39,'Ice')]):
    with module('Tower'+str(i+1)):
        B(0,h/2,0,w,h,d,'Zinc',.42)
        B(0,h+2,0,w*.67,4,d*.69,'Metal')
        if i%2:
            C(-4,h+7,2,.35,14,'Metal',seg=6)
            C(-4,h+14,2,.47,.86,'Glow')
        for k in (-1,1):
            for j in (-1,1):
                B((w/2-1.04)*k,h/2,(d/2-1)*j,3,h+.25,2.9,'Plaster',.1)
            B(0,h/2,d*.501*k,w-4,h-4,.22,'Screen')
            B(w*.501*k,h/2,0,.22,h-4,d-4,'Screen')
            for j in range(int(h/7)):
                y=4+j*7.01
                m=col if j%5==1 else 'Zinc'
                B(0,y,(d/2+.24)*k,w-4,2 if j%5==1 else .78,.44,m)
                B((w/2+.24)*k,y,0,.44,.74,d-4,'Zinc')
                if j%3!=1:
                    B((j%3-1)*7,y+3,(d/2+.29)*k,8,2.19,.18,'Glow')
                    B((w/2+.26)*k,y+3,(j%4-2)*4,.16,2.19,5,'Glow')
with module('StudioDeck'):
    block(0,.33,0,16,.66,14,'Oak')
    pergola(0,.66,0,16,14,10.6)
    slats(0,5.72,-6.27,15,10,18)
    block(0,3.57,-3.69,13,.44,4.37,'Walnut')
    for k in (-1,1):
        B(5*k,2.07,-3.6,2.78,2.91,4,'Metal',.09)
        audio(5*k,3.78,-4,2.3,4.27)
    equalizer(0,6.5,-4.7,6.7,3.86,'Violet')
    mixer(0,4,-2.67)
    C(0,1.48,1,.28,1.89,'Metal')
    C(0,.78,1,1.33,.16,'Metal')
    soft(0,2.48,1,3.22,.7,3.15,'Black',.3)
    soft(0,4.29,2.41,3.19,3.68,.74,'Walnut',.31)
    solid(0,2,-4,13,3.55,4)
    solid(0,5,-6.26,15,10,.4)
with module('Pergola'):
    block(0,.29,0,16,.58,16,'Oak')
    pergola(0,.58,0,15.9,15.9,11)
    for i in range(3):
        soft((i-1)*3.94,1.41,-4.06,3.92,1.71,4.21,'Cream',.42)
        soft((i-1)*3.94,3.41,-5.51,3.9,3.13,1.07,'Ivory',.44,(-9,0,0))
        soft((i-1)*3.94,3.28,-4.76,1.84,2.37,.81,'Sage' if i!=1 else 'Sand',.36,(-17,0,8))
    solid(0,1.4,-4.06,12,1.79,4.1)
    C(0,1.3,1,1.66,1.63,'Oak',.11)
    C(0,2.11,1,2.43,.42,'Marble',.11,seg=28)
    plant(0,2.31,1,.52)
    rail(0,.58,-7.41,15.3)
with module('Pool'):
    soft(0,.34,0,18,.68,31,'Stone',.24)
    B(0,.74,0,16,.23,29,'Pool')
    for k in (-1,1):
        B(8.49*k,.78,0,1,.44,31,'Ivory',.1)
        B(0,.78,15.01*k,16.08,.44,1,'Ivory',.1)
        cove(k*7.86,.97,0,.11,.08,28.61)
        for side in (-1,1):
            B(4*k,.93,6*side,.045,.045,12,'Ice')
    helper('Water',0,.97,0,15.77,.17,28.86)
    solid(0,.43,0,18,.87,31)
with module('Spillway'):
    soft(0,.56,0,14,1.12,9,'Stone',.21)
    B(0,1.1,0,12.8,.22,7.85,'Pool')
    for i in (-4,0,4):
        C(i,1.69,0,1,1,'Gold',.05)
        helper('Jet',i,2.1,0,.33,3,.33)
    helper('Water',0,1.24,0,12.7,.11,7.8)
    solid(0,.56,0,14,1.12,9)
with module('Path'):
    for i in range(5):
        B(0,.06,1.83*(i-2),7,.27,1.37,'Stone' if i%2 else 'Plaster',.065)
with module('Scrub'):
    for j in range(6):
        x,z=rng.uniform(-3,3),rng.uniform(-3,3)
        B(x,.08,z,rng.uniform(.36,1.42),rng.uniform(.24,.56),.78,'Stone' if j%3 else 'Dirt',.11,(0,32*j,0))
        leaves(x+.4,.12,z,.36,4)
