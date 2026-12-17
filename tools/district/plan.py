"""Shared siting plan for render and server. All model origins on the finished surface."""
from pathlib import Path
from generate_assets_shared import lua,dump
import json
folder=Path(__file__).resolve().parents[2]/'assets/district'
groups={}
def group(name):
    global rows
    rows=groups[name]=[]
def place(key,x,z,yaw=0,s=1,y=0):
    rows.append([key,x,y,z,yaw,*([s]*3 if type(s)!=tuple else s)])
def slab(m,x,z,w,d,h=.11,y=0):rows.append(['@'+m,x,y-h/2,z,0,w,h,d])
def hedge(x,z,length,yaw=0):
    count=round(length/19)
    for i in range(count):
        v=(i+.5-count/2)*(length/count)
        place('Hedge',x+(v if not yaw else 0),z+(v if yaw else 0),yaw,((length/count-.04)/14,.84,1))
plots=[[s*125,z] for s in (-1,1) for z in (-150,-50,50,150)]
venues={'TalentHub':[0,-86],'Stage':[0,-235],'Records':[-92,-235],'Boutique':[92,-235],'CrownPool':[0,22]}
pods=[[-24,-1],[-12,4],[0,9],[12,4],[24,-1]]
group('Public')
slab('Stone',0,-32,427,507,3,-.56)
slab('Ivory',0,-32,385,465,.51,-.066)
for s in (-1,1):
    for j in range(22):
        z=-242+j*20
        place('Crossing' if j in [1,6,11,16,21] else 'Road',s*202,z)
    for j in range(18):
        x=-170+j*20
        place('Crossing' if j in [1,8,16] else 'Road',x,-32+242*s,90)
    for v in (-1,1):
        angle={(1,1):0,(-1,1):-90,(1,-1):90,(-1,-1):180}[s,v]
        place('Bend',180*s,-32+220*v,angle)
    for j in range(24):
        place('Curb',s*191.6,-184+j*16,90)
    for j in range(4):
        for z in [-100,0,100,198]:
            place('Paving',s*(80+j*32),z,0,(2,1,.30 if z==198 else .6))
    for j in range(15):
        z=-183+j*26
        for x in (16,48):place('Paving',s*x,z,0,(2,1,1.625))
    for x in [24,72,120,168]:
        place('Paving',s*x,-204,0,(3,1,.97))
        place('Paving',s*x,-239,0,(3,1,3.37))
    for z in (-180,-126,-65,-9,59,114,176):
        place('Palm' if z%2 else 'PalmLean',s*53,z,0 if s==1 else 180,.93 if z%2 else 1.16)
        place('Lamp',s*57,z+7,-90*s)
    for z in (-160,-109,-46,17,75,136,188):
        place('Lamp',s*188.9,z,90*s)
    for z in (-166,-141,-81,-28,91,150):
        place('Bloom',s*56,z,90)
    for x in (175,155,48):
        place('PalmLean',s*x,-244 if x!=155 else -222,180 if s<0 else 0)
    for z in [-227,-245]:
        place('Agave',s*139,z,90)
    for x in (44,129):
        for z in (-218,-252):place('Bollard',x*s,z)
    for x in (27,45):
        place('Bollard',s*x,-60)
    for z in (-88,-67):place('Bloom',s*39,z,90)
    for z in (-152,-127,104,161):
        place('Bench',s*43,z,90*s)
        place('Bloom',s*48,z,90)
    for v in (-1,1):
        place('Bench',s*22,22+v*20,45*s if v==1 else 135*s,1.16)
        place('Bloom',s*26,22+v*24,45*s if v==1 else 135*s,1.24)
        place('Bollard',s*32,22+v*11,0,1.24)
    for j in range(9):
        z=-241+j*51
        place('Tower'+str((j+2*s+j%3)%4+1),s*(263+j%2*37),z,-90*s,(1.13,.83+(j%4)*.16,1))
    for j in range(12):
        place('Tower'+str((j+2*(s==1))%4+1),-253+j*46,-32+s*(304+j%3*17),180 if s==1 else 0,(1.12,1+j%3*.15,1))
for x in (-170,-50,50,170):
    place('Lamp',x,-213)
for x in (-92,92):
    for k in (-1,1):
        place('Bloom',x+k*34,-212)
        place('Bollard',x+k*19,-214)
for k in (-1,1):
    for z in (-214,-197):place('Agave',k*31,z)
    place('Bollard',k*22,-212)
    for z in (-39,69,117,166,190):
        place('Bollard',k*22,z)
    for z in (91,137,182):
        place('Agave',k*30,z,90)
        place('Palm',k*35,z,0,.81)
    place('Palm',k*31,-145)
    place('PalmLean',k*29,-176,180)
    for z in (-163,-132,-113):
        place('Bollard',k*24,z)
group('Border')
for s in (-1,1):
    hedge(59*s,-7,68,90)
    hedge(59*s,39,9,90)
    hedge(34*s,43.32,49)
    for z in (19,33):place('Bollard',59*s,z,0,.86)
    place('Bollard',s*8.6,43.66)
hedge(0,-43.1,120)
for n in range(1,6):
    group('Ground'+str(n))
    if n==1:
        for x,z in [(-38,-24),(-31,5),(-36,32),(36,-17),(30,9),(45,33),(28,29),(-6,-34)]:
            place('Scrub',x,z)
        for z in (12,22,32,41):place('Path',10,z)
    else:
        for z in (12,26,40):
            if z!=12 or n<4:place('Paving',[0,13,17,20,23][n-1],z,0,(.72,1,.83 if z<40 else .55),.135)
        if n>=3:
            slab('Stone',0,29,115,23,.06,.025)
            for i in range(5):place('Paving',(i-2)*22,29,0,(1.37,1,1.38),.09)
        if n>=4:
            for s in (-1,1):
                for i in range(3):place('Paving',s*45,-29+i*18,0,(1.37,1,1.12),.08)
    group('Garden'+str(n))
    if n>=2:
        place('Palm',-49,-34,0,.96)
        place('Bench',-38,29,175,.94,.13)
        place('Bloom',-38,24)
        for x in (-29,31):place('Bollard',x,36)
    if n>=3:
        place('PalmLean',46,-35,0,1.12)
        for s in (-1,1):
            place('Agave',s*36,38)
            place('Bloom',s*54,-31,90)
            place('Bollard',s*54,-22)
    if n>=4:
        place('Palm',-54,11,180,.78)
        place('Spillway' if n==4 else 'Pool',-44,-10,0,1,.09)
        for s in (-1,1):place('Bollard',s*36,12)
        place('Pergola',44,5,0,.91,.11)
    if n==5:
        place('Bloom',-44,-28)
        place('Agave',-43,9)
        for x in (14,32):place('Bollard',x,18)
    group('Production'+str(n))
    if n>=3:
        place('StudioDeck',45,-16,0,1,.1)
        for i in range(n-2):place('Podium',[45,38.5,51.5][i],-5,0,.55,.09)
for name,items in {'FlowerWalk':[('Bloom',-23,38,0,1,.11),('Bloom',23,38,0,1,.11)],
    'AcousticGarden':[('Bench',44,22,180,.82,.11),('Agave',44,17,0,.9,.11)],
    'Sundeck':[('Bench',-48,20,180,.8),('Bollard',-54,18),('Agave',-51,27,90)],
    'PalmCourt':[('PalmLean',41,31,180,.89),('Agave',49,29,90,.8),('Bollard',47,32)]}.items():
    group(name)
    for obj in items:place(*obj)
data={'plots':plots,'venues':venues,'pods':pods,'groups':groups}
def save():
    dump(folder/'plan.json',json.dumps(data,separators=(',',':')))
    dump(folder/'MapConfig.luau','-- Generated by tools/district/plan.py\nreturn {\nplots='+lua(plots)+',\nvenues='+lua(venues)+',\npods='+lua(pods)+',\ngroups={\n'+'\n'.join(k+'={\n'+',\n'.join(lua(x) for x in v)+'},' for k,v in groups.items())+'}}\n')
