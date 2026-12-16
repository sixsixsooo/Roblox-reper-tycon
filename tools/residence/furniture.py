from kit import *

def lamp(x,y,z,s=1):
    C(x,y+.12*s,z,.55*s,.2*s,'Gold',.06)
    C(x,y+.8*s,z,.081*s,1.42*s,'Gold')
    C(x,y+1.79*s,z,.68*s,1.15*s,'Glow',.11)
    C(x,y+2.35*s,z,.67*s,.065*s,'Gold')
def books(x,y,z,n=5):
    for i in range(n):
        h=.82+.17*(i%3)
        B(x+i*.31,y+h*.5,z,.28,h,.69,['Beige','Walnut','Sage','Rust','Ivory'][i%5],.024)
        B(x+i*.31,y+.25,z+.35,.24,.055,.02,'Gold')
def chair(x,z,n,y=0):
    m='Ivory' if n==1 else 'Oak' if n==2 else 'Gold'
    for k in (-1,1):
        for j in [-1,1]:
            pole((x+k*1.04,y,z+j*1.01),(x+k*.81,y+1.67,z+j*.82),.088,m)
    S(x,y+1.62,z,2.24,.32 if n<3 else .57,2.2,'Ivory' if n==1 else 'Beige',.22)
    if n==1:
        for i in range(-2,3):B(x+.45*i,y+2.61,z-.98,.22,1.94,.18,m,.043,(-8,0,0))
        B(x,y+3.55,z-1.11,2.18,.34,.19,m,.07)
    else:
        S(x,y+2.66,z-1,2.24,2.11,.48,'Cream' if n>=3 else 'Pine',.22,(-7,0,0))
    solid(x,y+.99,z,2,1.98,2)
def sideTable(x,y,z,r,m):
    C(x,y+.61,z,r*.73,1.22,'Walnut' if m!='Marble' else 'Gold',.075)
    C(x,y+1.28,z,r,.32,m,.095,seg=32)
    C(x,y+.12,z,r*.79,.12,'Gold',.039)
    solid(x,y+.69,z,r*1.8,1.38,r*1.8)
def bed(n):
    w=[4.9,5.25,8,9.3,10.6][n-1]
    d=[8,8.2,9.1,9.5,10][n-1]
    h=[.02,.92,1.06,1.24,1.33][n-1]
    z=.76+d/2
    solid(0,(h+.84)/2,z,w,h+.84,d)
    if n>=2:
        for k in (-1,1):
            for j in (-1,1): B(k*(w/2-.28),.48,z+j*(d/2-.23),.37,.96,.38,'Walnut',.04)
        S(0,h-.28,z,w+.45,.62,d+.46,'Pine' if n<3 else 'Taupe',.17)
        if n<4: B(0,2.28,.41,w+.46,4.52,.62,'Pine' if n==2 else 'Walnut',.16)
        else:
            S(0,2.96,.4,w+1.9,5.92,.76,'Taupe',.33)
            for i in range(n+1):
                S((i-n/2)*(w+1.75)/(n+1),3.49,.77,(w+1.62)/(n+1),4.63,.43,'Beige',.21)
        if n>=3:
            B(0,.026,z+.9,w+3,.048,d+1.45,'Rug',.02)
            for k in [-1,1]:
                x=k*(w/2+1.95)
                B(x,1,1.72,2.46,2,2.37,'Walnut',.1)
                for j in range(2):
                    B(x,.61+j*.89,2.94,2.34,.83,.09,'Oak',.032)
                    B(x,.68+j*.89,3.04,.59,.056,.09,'Gold')
                lamp(x,2,1.72,.87)
        if n==5:
            slats(0,4,.09,w+7.3,8,46)
            strip(0,6.34,.4,w+1.47,.16,.12)
            S(0,1.03,d+1.94,w-.46,1.95,1.82,'Cream',.37)
            for x in (-3,-1,1,3): B(x,1.08,d+2.85,.042,1.42,.022,'Taupe')
            solid(0,.86,d+1.9,w-.52,1.72,1.7)
    S(0,h+.5,z,w,1,d,'Check' if n==1 else 'Linen',.23)
    for t in (.23,.79):
        B(0,h+t,z,w+.045,.045,d+.04,'Worn' if n==1 else 'Beige',.02)
    if n==1:
        S(.18,1.07,6.4,4.6,.19,3.65,'Worn',.08,(0,-4,0))
    else:
        S(0,h+1.05,z+1.39,w+.3,.45,d-2.37,'Beige' if n<4 else 'Cream',.22)
        S(0,h+1.32,z+2.44,w+.47,.22,2.25,'Sage' if n<4 else 'Taupe',.11,(0,2,0))
        for j in [-1,1]:
            S(j*(w/2+.088),h+.77,z+1.47,.26,.87,d-2.6,'Beige' if n<4 else 'Cream',.13)
    for x in ([0] if n<3 else [-w*.23,w*.23]):
        S(x,h+1.42,2.12,w*.66 if n<3 else w*.42,.85,1.97,'Linen',.4,(-14,n*2,0))
        if n>=4:S(x,h+2,2.84,w*.31,1.02,1.89,'Velvet' if x>0 else 'Taupe',.48,(-50,6,0))

def couch(n,x,z,out=False):
    w=[6.4,7.8,10.8,13.4,15.4][n-1] if not out else [0,0,0,10,12][n-1]
    c=[2,2,3,4,5][n-1] if not out else 3
    m=['Worn','Taupe','Beige','Cream','Linen'][n-1]
    S(x,.54,z+1.94,w,.89,3.76,'Oak' if out else m,.28)
    S(x,2.05,z+.56,w,3.13,1.07,m,.45,(-5,0,0))
    for k in [-1,1]:
        S(x+k*(w/2-.48),1.42,z+2,.98,2.46,3.89,m,.41)
        if n>1:
            S(x+k*(w/2-1.81),2.46,z+2.12,1.83,1.86,.79,'Sage' if out or k==1 else 'Taupe',.37,(-15,8*k,13*k))
    for i in range(c):
        width=(w-1.72)/c
        dx=x+(i-(c-1)/2)*width
        S(dx,1.38,z+2.25,width-.05,.92,3.41,m,.37)
        S(dx,2.77,z+1.17,width-.03,2.32,1.07,m,.43,(-12,i*2 if n==1 else 0,0))
    if n>=4:
        S(x-w/2+1.73,.91,z+5.73,3.51,1.78,3.89,m,.39)
        S(x-w/2+.56,1.93,z+5.39,1.1,2.26,3.44,m,.36)
        solid(x-w/2+1.73,.88,z+5.66,3.41,1.76,3.72)
    if n==5 and not out:
        C(x+w/2-1.37,.84,z+5.66,1.67,1.61,'Cream',.32,seg=24)
        C(x+w/2-1.37,.22,z+5.66,1.6,.09,'Gold')
    solid(x,1,z+2,w,2,3.78)
def lounge(n):
    couch(n,0,.16)
    if n>=2:
        B(0,.034,5,4+n*2.35,.065,7+n,'Rug',.03)
        sideTable(.45,0,7.09,1.17+.2*n,'Marble' if n>2 else 'Oak')
        C(.34,1.78,7,.35,.77,'Ivory',.083)
        for i in range(7):
            x=.34+sin(i*2.4)*.43
            z=7+cos(i*2.4)*.42
            pole((.34,1.88,7),(x,2.76,z),.026,'Forest')
            ball(x,2.72+i%2*.18,z,.54,.42,.49,'Linen',seg=8)
    if n>=3:
        # TV sits opposite the sofa
        x=0
        z=13 if n==3 else 16
        B(x,1,z,10.8,2,1.46,'Oak',.12)
        solid(x,1,z,10.7,2,1.4)
        B(x,4.66,z,8.8,4.99,.29,'Metal',.09)
        B(x,4.66,z-.16,8.52,4.71,.05,'Screen')
        B(x,2.09,z-.5,5,.34,.42,'Black',.1)
        for i in range(9): B(-4+i,.99,z-.74,.024,1.83,.043,'Gold')
        if n>=4:
            strip(0,.25,z-.78,10.33,.12,.1)
            plant(6.6,0,z,1.16)
        if n==5:sideTable(2.94,0,8.87,1.33,'Oak')
def terrace(n):
    if n==1:chair(.4,1.52,n)
    elif n<=3:
        for k in [-1,1]:
            chair(k*3.15,1.53,n)
            if n==3:
                for j in (-1,1): S(k*3.15+j*1.13,1.8,1.53,.39,1.39,2.53,'Taupe',.19)
        sideTable(0,0,2.68,1.31,'Oak' if n==2 else 'Stone')
        if n==3:plant(-5.71,0,1.35,.85)
    else:
        couch(n,0,.19,True)
        sideTable(1,0,6.73,2,'Marble')
        for k in (-1,1):plant(7.7*k,0,1.76,1.13)
        if n==5:
            pergola(0,0,5.47,20,10.74,9)
            C(1,1.54,6.73,1.31,.1,'Metal')
            C(1,1.68,6.73,1.02,.24,'Glow')
            for k in [-1,1]:
                S(7.3*k,1.03,6.55,3,1.94,4.25,'Cream',.51)
                S(8.42*k,2.43,6.55,.8,2.31,4.18,'Taupe',.38)
                for y in (.16,2.28): B(8.21*k,y,9.11,1.39,.19,1.37,'Metal',.07)
                B(8.21*k,1.18,9.11,1.04,2,1.01,'Glow',.1)

def kitchen(n):
    w=[6.6,10,13,16,19][n-1]
    fridge=[2.5,2.7,3,3.4,3.8][n-1]
    fh=3.74 if n==1 else 7.24
    f=w/2-fridge/2
    m=['Ivory','Cream','Zinc','Taupe','Walnut'][n-1]
    S(f,fh/2,1.71,fridge,fh,3.36,m,.17)
    for j in range(1 if n<3 else 2):
        B(f-fridge*.35+j*fridge*.7,fh*.6,3.48,.13,fh*.46,.16,'Metal',.045)
    B(f,fh*.72,3.4,fridge-.14,.073,.06,'Metal')
    length=w-fridge
    center=-fridge/2
    solid(0,1.65,1.49,w,3.3,3)
    B(center,3.26,1.57,length,.35,3.08,'Pine' if n==1 else 'Stone' if n<4 else 'Marble',.084)
    if n==1:
        for k in [-1,1]:
            for j in [-1,1]: B(center+k*1.66,1.55,1.54+j*1.23,.23,3.1,.23,'Oak')
    else:
        B(center,1.58,1.37,length,3.04,2.62,'Walnut',.03)
        for j in range(n+1):
            dw=length/(n+1)
            x=-w/2+dw*(j+.5)
            B(x,1.67,2.71,dw-.06,2.77,.16,'Oak' if n<5 else 'Taupe',.037)
            B(x,2.74,2.84,.87,.09,.13,'Gold' if n>=4 else 'Metal')
            if n>=3:
                B(x,6.87,1,dw-.08,2.32,1.92,'Beige' if n==3 else 'Walnut',.062)
        if n>=3:
            B(center,4.59,.18,length,2.36,.26,'Marble')
            strip(center,5.65,1.58,length-.17,.078,.11)
            x=center+length*.26
            B(x,3.47,1.73,3.25,.1,2.13,'Metal',.047)
            for k in [-1,1]:ring(x+.77*k,3.55,1.72,.64,.04,'Zinc',seg=16)
            B(x,1.67,2.94,3.24,2.58,.22,'Black',.09)
            B(x,1.59,3.06,2.9,1.73,.06,'Mirror')
            B(x,2.64,3.13,2.8,.12,.19,'Zinc')
    x=center if n==1 else center-length*.24
    B(x,3.46,1.67,2.31,.08,1.46,'Zinc',.04)
    B(x,3.502,1.67,1.98,.034,1.19,'Metal')
    for p,q in [((x,3.42,.67),(x,4.67,.67)),((x,4.67,.67),(x,4.67,1.52)),((x,4.67,1.52),(x,4.36,1.52))]:
        pole(p,q,.084,'Zinc' if n<4 else 'Gold')
    if n>=4:
        plant(-.47,3.46,1.33,.33)
        for i in range(3): C(-w/2+.47+i*.47,3.85,1.32,.19,.78,'Cream')
    if n==5:
        B(0,1.61,9.21,12.4,3.22,3.14,'Oak',.08)
        for i in range(34):B(i*.35-5.77,1.65,10.81,.16,2.99,.19,'Walnut')
        B(0,3.39,9.51,13.44,.44,4.42,'Marble',.11)
        for k in [-1,1]: B(k*6.49,1.64,9.51,.44,3.28,4.42,'Marble',.08)
        solid(0,1.76,9.47,13.28,3.52,4.12)
        strip(0,.24,10.97,12.13,.14,.15)
        for x in [-4.47,-1.49,1.49,4.47]:
            for k in [-1,1]:
                for j in [-1,1]: pole((x+k,0,12.7+j*.93),(x+k*.71,2.21,12.7+j*.68),.065,'Gold')
            ring(x,.86,12.7,1.13,.06,'Gold',seg=16)
            S(x,2.31,12.7,2.22,.6,2.04,'Linen',.25)
            S(x,3.03,13.55,2.28,1.58,.57,'Cream',.28,(7,0,0))
        plant(2.36,3.61,9.41,.59)

def bath(n):
    w=[4.3,6.6,10.7,14.8,17.1][n-1]
    wall='Marble' if n>=4 else 'Stone' if n>1 else 'Cement'
    if n>=2:
        block(0,4,.27,w,8,.49,wall)
        block(-w/2,4,3.54,.35,8,7.11,wall)
        B(0,.05,3.54,w,.1,7.11,wall)
    # ceramic cistern, oval bowl and seat
    x=-w/2+1.57 if n>1 else .27
    S(x,2.38,1.12,2.23,2.61,1.01,'Ivory',.19)
    C(x,3.74,1.13,.14,.08,'Zinc')
    C(x,.69,2.41,.84,1.28,'Ivory',.14,d=1.09)
    C(x,1.41,2.51,1.1,.64,'Linen',.17,d=1.32)
    C(x,1.76,2.51,.79,.06,'Stone',d=.97)
    solid(x,.86,2.09,2.19,1.72,3.37)
    if n>=2:
        k=0 if n>=3 else 1.57
        width=[0,2.92,3.73,6.22,8][n-1]
        B(k,1.77,1.92,width,2.17,2.66,'Oak',.12)
        B(k,2.98,1.92,width+.15,.27,2.71,wall,.09)
        solid(k,1.55,1.85,width,3.1,2.65)
        for t in ([-1,1] if n>=4 else [0]):
            x=k+t*width*.247
            C(x,3.26,2.24,1.17,.47,'Ivory',.15,d=.88)
            C(x,3.52,2.24,.91,.05,'Stone',d=.69)
            C(x,3.64,1.11,.073,1.1,'Gold')
            B(x,4.16,1.46,.16,.13,.8,'Gold')
            S(x,5.92,.62,2.58,3.86,.26,'Glow' if n>=4 else 'Metal',.13)
            S(x,5.92,.78,2.28,3.59,.18,'Mirror',.086)
        if n>=3:
            x=w/2-1.6
            glass(x-1.69,3.74,2.68,.11,7.46,4.3)
            B(x-1.69,7.48,2.68,.19,.15,4.35,'Gold')
            C(x,4.18,.87,.073,6.02,'Gold')
            B(x,7.17,1.69,.13,.13,1.77,'Gold')
            C(x,7.09,2.56,.81,.16,'Gold')
            C(x,.16,2.44,.34,.06,'Zinc')
        if n>=4:
            # freestanding tub, sculpted rim
            C(-2,.41,7.45,3.66,.72,'Stone',.19,d=1.65,seg=28)
            C(-2,1.21,7.45,4.08,1.69,'Ivory',.21,d=2.03,seg=32)
            C(-2,2.065,7.45,3.8,.14,'Mirror',.05,d=1.77,seg=32)
            solid(-2,1,7.45,7.94,2,3.8)
            strip(0,.64,3.04,width,.09,.13)
            if n==5:
                plant(4.41,0,7.67,1.22)
                B(-.89,2.22,7.45,.99,.14,4.23,'Oak',.064)
                C(-.93,2.53,7.47,.24,.53,'Glow')
def light(n):
    # ceiling pivot
    if n==1:
        C(0,-1.23,0,.044,2.32,'Metal',seg=8)
        C(0,-2.61,0,.23,.49,'Rust')
        ball(0,-3.18,0,.91,.99,.91,'Glow')
    elif n==2:
        C(0,-.17,0,2.03,.32,'Walnut',.09,seg=32)
        C(0,-.47,0,1.86,.46,'Glow',.15,seg=32)
    elif n==3:
        C(0,-1.24,0,.073,2.41,'Gold')
        C(0,-2.56,0,2.45,.48,'Metal',.14,seg=32)
        C(0,-2.81,0,2.25,.25,'Glow',.08,seg=32)
    else:
        for i in range(n-2):
            x=-1.85+2.35*i
            z=sin(i*2.7)*3
            depth=4+2.13*i
            r=3.76-.62*i
            for j in range(3):
                t=2.094*j
                pole((x+cos(t)*r,0,z+sin(t)*r),(x+cos(t)*r,-depth,z+sin(t)*r),.032,'Gold',6)
            ring(x,-depth,z,r,.165,'Gold',seg=44)
            ring(x,-depth-.17,z,r,.127,'Glow',seg=44)
    helper('Lamp',0,-[3.15,.59,2.83,6.32,8.52][n-1],0,.36,.19,.36)
def disc(x,y,z,m):
    B(x,y,z,2.37,2.96,.21,'Walnut',.073)
    B(x,y,z+.124,2.14,2.74,.06,'Black')
    C(x,y+.22,z+.19,.92,.13,m,rot=(90,0,0),seg=24)
    ring(x,y+.22,z+.26,.74,.032,'Metal',(90,0,0),20)
    C(x,y+.22,z+.28,.24,.09,'Metal',rot=(90,0,0))
    B(x,y-1.02,z+.23,1.26,.32,.1,m,.036)
def trophy(x,y,z):
    B(x,y+.14,z,1.13,.28,1,'Metal',.065)
    C(x,y+.67,z,.12,.87,'Gold')
    ball(x,y+1.43,z,1.09,1.22,1.09,'Gold')
    C(x,y+1.97,z,.58,.17,'Gold')
    for s in [-1,1]:ring(x+s*.53,y+1.66,z,.32,.08,'Gold',(90,0,0),12)
def decor(n):
    if n==1:
        for j in range(2):
            x=j*.16
            B(x,1+j*2,1.36,2.34,1.97,2.14,'Paper',.067,(0,j*6,0))
            B(x,1+j*2,1.36,.41,2.01,2.18,'Pine',0,(0,j*6,0))
            B(x+.57,1.33+j*2,2.45,.65,.38,.07,'Cream')
        art(-.23,6.12,.15,2.41,3.03)
    elif n<4:
        B(0,3.48,.78,4.63,.24,1.41,'Oak',.05)
        books(-1.89,3.63,.74,5)
        plant(1.11,3.61,.78,.42)
        if n==3:
            art(0,6.73,.2,3.85,3.16)
            B(0,1,.75,4.51,1.91,1.43,'Walnut',.09)
            books(-1.27,1.98,.8,4)
    else:
        width=9.6 if n==4 else 12.21
        slats(0,4.75,.13,width,9.5,26)
        for i in range(3):
            y=(.53,3.24,6.81)[i]
            B(0,y,1,width,.22,1.84,'Walnut',.054)
            if n==5:strip(0,y-.12,1.83,width-.08,.085,.1)
        for k in (-1,1):
            B(k*width/2,4.75,.99,.25,9.51,1.89,'Oak')
            books(k*2.93-.92,.66,1.21,6)
            trophy(k*2.88,6.94,1)
        if n==5:
            for i in range(-1,2):disc(3*i,4.99,.53,'Gold' if i==0 else 'Zinc')
            trophy(0,6.94,1)
            plant(width/2+1.63,0,1.68,1.43)
        else:
            art(0,5.02,.52,3.81,3.19)
            plant(3.21,3.35,1.09,.61)
            plant(-2.87,3.35,1.15,.46)
        solid(0,4.64,.95,width,9.28,1.9)


def monitors(x,y,z,w):
    B(x,y+.69,z,.26,1.34,.27,'Metal')
    B(x,y+.06,z,1.72,.12,.92,'Zinc',.04)
    B(x,y+1.86,z,w,2.52,.23,'Black',.11)
    B(x,y+1.87,z+.13,w-.21,2.31,.06,'Display')
def speaker(x,y,z,s):
    S(x,y+s*1.35,z,1.77*s,2.7*s,1.62*s,'Black',.14)
    for i,r in enumerate([.63,.32]):
        for j,m in enumerate(['Metal','Gold' if i==0 else 'Zinc','Black']):
            C(x,y+(.94+1.12*i)*s,z+(.83+.065*j)*s,r*(1-.29*j)*s,.11*s,m,rot=(90,0,0))
def keys(x,y,z,count):
    B(x,y+.11,z,count*.22+.46,.22,1.82,'Black',.074)
    for i in range(count):
        u=x+(i-count/2+.5)*.22
        B(u,y+.27,z+.21,.205,.135,1.21,'Ivory')
        if i%7 not in (2,6) and i:
            B(u-.113,y+.39,z-.035,.129,.15,.69,'Black')
        if i%3==0: C(u,y+.28,z-.61,.063,.17,'Gold',seg=8)
def console(x,y,z):
    B(x,y+.12,z,3.54,.22,1.92,'Metal',.08)
    for i in range(8):
        q=x+(i-3.5)*.38
        B(q,y+.24,z+.34,.076,.036,.86,'Black')
        B(q,y+.31,z+.33+sin(i)*.27,.24,.14,.21,'Ivory',.03)
        for j in range(2): C(q,y+.31,z-.31-.31*j,.096,.15,'Gold' if j==0 else 'Pink',seg=8)
def mic(x,y,z):
    C(x,y+.09,z,.51,.19,'Black')
    C(x,y+.8,z,.055,1.42,'Metal')
    C(x,y+1.81,z,.31,1.08,'Gold',.113)
    for j in range(5): C(x,y+1.5+j*.155,z,.321,.054,'Metal',seg=12)
    C(x,y+1.78,z+.49,.43,.09,'Black',rot=(90,0,0))
    pole((x,y+.77,z),(x,y+1.36,z+.5),.04)
def studio(n):
    w=[6.34,8.35,11.74,14.4,16][n-1]
    wood='Pine' if n<3 else 'Walnut'
    B(0,3.02,2.22,w,.36,3.98,wood,.095)
    solid(0,1.58,2.18,w,3.16,3.87)
    for k in (-1,1):
        x=k*(w/2-1.17)
        if n==1:
            for j in [-1,1]:pole((x,0,2.21+j*1.52),(x,2.94,2.21-j*1.51),.112)
        else:
            B(x,1.43,2.07,2.14,2.86,3.46,'Metal' if n>2 else 'Oak',.095)
            for i in range(3):
                B(x,.6+i*.85,3.84,1.94,.76,.14,'Taupe' if n<4 else 'Walnut',.04)
                B(x,.77+i*.85,3.93,.89,.059,.093,'Gold')
    if n==1:
        B(0,3.29,2.41,3.2,.18,2.11,'Zinc',.066)
        B(0,3.41,2.22,2.91,.083,1.04,'Metal')
        B(0,4.27,1.33,3.23,1.96,.14,'Metal',.055,(-10,0,0))
        B(0,4.27,1.42,3.02,1.76,.04,'Display',0,(-10,0,0))
    else:
        for i in ([-2.39,2.39] if n>=4 else [0]):monitors(i,3.21,1.21,4.55 if n!=3 else 5.69)
        mic(-w/2+1.02,3.2,3.32)
        if n>=3:
            keys(0,3.23,3.18,20 if n==3 else 24)
            for k in [-1,1]:speaker(k*(w/2-1.31),3.22,1.24,1.04 if n<5 else 1.31)
        else:
            B(0,3.32,3.06,3.46,.21,1.23,'Black',.09)
            lamp(3.21,3.2,1.41,.84)
    if n>=4:
        console(4.46,3.23,3.27)
        slats(0,4.8,.07,w,9.6,39)
        for k in [-1,1]:
            for j in range(3):
                B(k*(w/2-1.02-j*1.2),6.81,.44,1.04,4.48,.5,'Velvet' if j==1 else 'Black',.14)
        ring(-4.64,4,3.22,.81,.083,'Metal',(90,0,0),20)
        for k in (-1,1):
            S(-4.64+k*.73,3.67,3.26,.39,1,.75,'Black',.17)
        strip(0,9.23,.39,w-.42,.11,.14)
    if n==5:
        for j in [-1,1]:disc(j*1.43,7.57,.57,'Gold' if j<0 else 'Zinc')
        # acoustic guitar, neck, frets and stand
        x=-9.62
        for y,r in [(1.46,1.31),(2.81,.94)]:C(x,y,1.27,r,.69,'Oak',.16,(90,0,0))
        C(x,2.28,1.66,.48,.12,'Black',rot=(90,0,0))
        B(x,4.64,1.57,.49,4.16,.19,'Walnut',.04)
        S(x,6.93,1.57,.71,1.14,.28,'Oak',.11)
        for j in range(4): B(x-.14+.096*j,3.94,1.77,.018,5.75,.019,'Gold')
        for j in range(10):B(x,3.12+j*.34,1.73,.54,.035,.064,'Zinc')
        B(x,1.24,1.74,1.23,.25,.19,'Black')
        for j in [-1,1]:pole((x+j*.84,0,2),(x,2,.77),.082)
    if n<3:
        # desk chair faces the workstation
        for i in [-1,1]:
            for j in [-1,1]:B(i*.85,.83,6+j*.81,.18,1.66,.18,'Metal')
        B(0,1.67,6,2.18,.39,2.17,'Oak',.1)
        B(0,2.93,7,2.26,2.18,.24,'Pine',.09)
    else:
        for i in range(5):
            x=sin(i*1.257)*1.53
            z=6+cos(i*1.257)*1.53
            pole((0,.63,6),(x,.32,z),.12)
            ball(x,.22,z,.44,.44,.44,'Black',seg=8)
        C(0,1.09,6,.24,1.17,'Zinc')
        S(0,1.83,6,2.9,.68,2.81,'Black',.33)
        S(0,3.38,7.18,2.78,3.56,.74,'Taupe' if n==5 else 'Black',.33,(8,0,0))
        for k in [-1,1]:
            B(k*1.41,2.33,6,.17,1.12,.17,'Metal')
            S(k*1.41,2.89,6,.43,.23,1.71,'Walnut',.09)

for n in range(1,6):
    for recipe in (bed,lounge,kitchen,studio,light,bath,decor,terrace):
        with asset(recipe.__name__.title(),n):recipe(n)
