from kit import *
# width, depth, clear lower height, plinth, front terrace depth
dims=[(32,23,10,1,6),(40,28,11,1,8),(50,34,13,1.2,10),(58,38,12,2,12),(66,40,13,2.4,14)]
names=['Starter Corner','Small Studio','Modern Apartment','Luxury Loft','Sky Penthouse']
def window(n,w,h):
    with asset('Window',n):
        span=w*[.31,.68,.89,1,1][n-1]
        height=h*[.39,.69,.8,1,1][n-1]
        low=(h-height)*.55
        frame='Rust' if n==1 else 'Metal'
        for side in (-1,1):
            margin=(w-span)/2
            if margin: block(side*(span+margin)/2,h/2,0,margin,h,.65,'Cement' if n==1 else 'Cream')
            B(side*(span/2-.11),low+height/2,0,.22,height,.36,frame)
        for y in (low,low+height):
            B(0,y,0,span,.22,.38,frame,.025)
        for y,dh in [(low/2,low),(low+height+(h-low-height)/2,h-low-height)]:
            if dh>.02: block(0,y,0,span,dh,.68,'Cement' if n==1 else 'Cream')
        divisions=[2,3,4,6,8][n-1]
        for i in range(1,divisions):
            B(span*(i/divisions-.5),low+height/2,0,.16,height,.28,frame,.02)
        if n==1 or n>=4: B(0,low+height*.5,0,span,.17,.31,frame)
        glass(0,low+height/2,0,span,height,.1)
        if n>=3:
            B(0,low+.09,0,span,.11,.44,'Gold')
            for side in [-1,1]:
                for i in range(6):
                    C(side*(span/2-.24-i*.29),low+height/2,-.57,.21,height-.18,'Linen',d=.31,seg=8)
def wall(n,w,h):
    with asset('Wall',n):
        m=['Cement','Cream','Plaster','Walnut','Marble'][n-1]
        block(0,h/2,0,w,h,.55,m)
        if n==1:
            for i in range(3): B((i-1)*w/3,h/2,.32,.11,h,.12,'Rust')
            B(0,h-.65,.32,w,.1,.1,'Metal')
        if n>1: B(0,.27,.34,w,.54,.2,'Taupe',.035)
        if n==3:
            for k in (-1,1): slats(k*w*.35,h/2,.36,w*.18,h,14)
        if n>=4:
            for k in (-1,1):
                slats(k*w*.38,h/2,.36,w*.22,h,21)
                strip(k*w*.255,h/2,.4,.12,h-.45,.11)
            for i in range(5): B((i-2)*w*.1,h/2,.29,.04,h,.04,'Gold')
            strip(0,h-.34,.38,w*.49,.14,.12)
def entrance(n):
    with asset('Door',n):
        m=['Rust','Oak','Walnut','Oak','Walnut'][n-1]
        B(0,4.46,0,6.93,8.92,.34,m,.04)
        if n==1:
            for x in (-3.15,3.15): B(x,4.46,.21,.23,8.9,.12,'Metal')
            B(0,7,.2,1.45,.46,.12,'Taupe')
        if n==2:
            for y in [2.4,6.5]: B(0,y,.19,5.9,3.55,.09,'Walnut',.04)
        if n>=3:
            for i in range(1,6):
                B(0,1.48*i,.18,6.86,.04,.06,'Gold' if n>3 else 'Metal')
        if n>=4:
            slats(-2.2,4.46,.27,2.27,8.85,10)
            B(3.21,4.46,.22,.35,8.88,.18,'Metal')
            strip(-.86,4.46,.28,.085,8.75,.05)
        if n==5:
            B(1.95,4.8,.24,.8,1.35,.2,'Metal',.09)
            B(1.95,5.13,.36,.53,.27,.07,'Display')
            B(0,8.25,.25,1.35,.58,.13,'Gold',.06)
        C(2.6,4.4,.4,.105,1 if n<3 else 4.7,'Gold' if n>2 else 'Metal')
        for s in [-1,1]: B(2.6,4.4+s*(.4 if n<3 else 2.2),.29,.17,.15,.29,'Metal')
        helper('Door',0,4.46,0,6.9,8.9,.36)

def build(n):
    w,d,h,pl,t=dims[n-1]
    u=w/2
    loft=n>=4
    top=h*2 if loft else h
    door=u-[6,7,8,9,10][n-1]
    border=door-7
    span=border+u-.5
    rear=-d+ (13 if n==4 else 15)
    window(n,span,top)
    wall(n,w-1,top)
    entrance(n)
    skin=['Cement','Cream','Plaster','Stone','Ivory'][n-1]
    finish=['Cement','Pine','Oak','Parquet','Marble'][n-1]
    with asset('Floor',n):
        block(0,-pl/2-.06,-d/2,w+1,pl-.12,d+1,skin,.08)
        block(0,-.09,-d/2,w-.45,.18,d-.15,finish)
        block(0,-pl/2-.05,t/2+.24,w+2,pl-.1,t-.36,skin,.09)
        block(0,-.05,t/2+.12,w+1.9,.1,t-.2,'Cement' if n==1 else 'Stone')
        # Steps descend from terrace. Helpers and mesh floor origin are at finished floor height.
        stair(door,t,11,pl,round(pl/.5),pl*1.9,-pl)
        for row in range(1,n+1):
            B(0,.006,-row*d/(n+1),w-.7,.012,.034,'Taupe')
        if n>1:
            for col in range(-4,5):
                B(col*w/10,.006,-d/2,.026,.012,d-.52,'Taupe')
        block(u-.24,top/2,-d/2,.48,top,d,skin)
        corner=[0,0,8,15,20][n-1]
        block(-u+.24,top/2,-(d+corner)/2,.48,top,d-corner,skin)
        if corner:
            glass(-u+.24,top/2,-corner/2,.12,top,corner)
            for i in range(1,5): B(-u+.24,top/2,-corner*i/4,.34,top,.16,'Metal')
            if loft: B(-u+.24,h,-corner/2,.35,.18,corner,'Metal')
        for x in (-u+.26,border):
            block(x,top/2,0,.55,top,.8,'Metal' if n>=3 else skin)
        for left,right in [(border,door-3.5),(door+3.5,u)]:
            block((left+right)/2,h/2,0,right-left,h,.77,skin)
            if n>2:
                B((left+right)/2,4.9,.48,.48,4,.3,'Walnut',.045)
                strip((left+right)/2,4.9,.65,.26,3.85,.1)
        block(door,(9+ h)/2,0,7,h-9,.81,skin)
        if loft:
            glass((border+u)/2,h*1.5,0,u-border,h,.1)
            for i in range(4): B(border+i*(u-border)/3,h*1.5,0,.16,h,.27,'Metal')
        if n==1:
            for i in range(3):
                B(-u+2+i*.18,1.08+2.13*i,1.69,2.36,2.12,2.42,'Paper',.067,(0,i*5,0))
                B(-u+2+i*.18,1.08+2.13*i,1.69,.55,2.14,2.47,'Pine',0,(0,i*5,0))
            for i in range(5): B(-u-0.1,5.1,-3-i*2.9,.26,10.2,.09,'Zinc')
            for i in range(14):
                B(-u-.23,7.15,-2.14-i*.82,.23,5.23+.6*sin(i*.36),.86,'Velvet' if i%2 else 'Worn',.09)
            C(15.35,1.81,2.3,1.04,3.62,'Zinc',.06,seg=12)
            C(15.35,3.61,2.3,1.17,.23,'Metal')
            for i in range(6):
                B(2.93+i*.55,2.3,.77,.48,4.52,.23,'Pine' if i%2 else 'Oak',.035,(0,0,-6))
            for i in range(35):
                B(i-17,top+.23,-d/2,.56,.27,d+2.6,'Zinc',.085)
            for x in (-u+1,u-1):
                B(x,h/2,.67,.43,h,.46,'Walnut')
            for i in range(4):
                B(-u+2+i*.9,.12,t-2,.66,.23,3.3,'Oak',.03)
            C(-u+1,3,-d-.31,.19,6,'Rust')
        else:
            for k in (-1,1):
                B(u*k,top+.85,-d/2,.47,1.25,d+.8,skin,.04)
            B(0,top+.85,-d,w,1.25,.6,skin)
            B(0,top+.64,1,w+1.2,.92,.6,skin)
            if n<4:
                B(0,h-.17,1.4,w+1.9,.46,3.9,'Stone',.04)
                strip(0,h-.44,2.8,w-.72,.09,.13)
                B(u-3,h+1.46,-d+3,4,2.2,3,'Taupe',.12)
                for i in range(6): B(u-3,h+.8+i*.23,-d+4.54,3.7,.1,.09,'Metal')
            planter(-u+4.9,0,t-1.42,8,.64)
        if n>=3:
            for i in range(14):
                B(u+.14,top/2,-.35-i*.65,.47,top,.33,'Oak',.036)
            rail(-u+(w-20)/2,0,t-.16,w-20)
            rail(-u-.44,0,t*.5,t,True)
            rail(u+.44,0,t*.5,t,True)
            planter(u-2.25,0,t-1.39,5,.79)
            plant(door-5,0,1.9,1.36)
            if n==3:
                slats(u-2.18,h/2,.52,3.55,h,10)
                B(0,top+1.4,-d+2,w,1.66,4,skin)
                B(0,top+3.36,-d*.6,w-9,6.32,d*.57,'Stone',.09)
                B(0,top+6.6,-d*.6,w-6,.54,d*.62,'Ivory',.09)
                B(0,top+3.38,-d*.31,w-12,5.1,.35,'Mirror')
                for i in range(9): B(-19+i*4.75,top+3.38,-d*.30,.21,5.11,.26,'Metal')
                rail(0,top+.51,-d*.17,w-10)
                for i in range(12):B(-u-0.1,h*.61,-d+2+i*.62,.52,h*1.37,.32,'Oak')
                planter(-u+7,top+.48,-7,8,.69)
        if loft:
            # L-shaped gallery. Clear stair opening and top landing between X=3 and X=11.
            block(0,h-.42,(-d+rear)/2,w-.7,.84,d+rear,finish,.06)
            block((u+11)/2,h-.42,rear/2,u-11,.84,-rear,finish,.06)
            rail((-u+3)/2,h,rear,u+3)
            rail(11,h,rear/2,-rear,True)
            stair(7,rear,8,h,20,19)
            strip((-u+3)/2,h-.66,rear+.1,u+3,.13,.09)
            strip(11,h-.66,rear/2,.1,.13,-rear)
            block((u+border)/2,h-.52,2.95,u-border+3,1.04,6.72,skin,.08)
            strip((u+border)/2,h-1.08,5.91,u-border+2.1,.1,.13)
            rail((u+border)/2,h,6.02,u-border+2.4)
            for x in [border-1.15,u+1.15]: rail(x,h,3,6,True)
            # suite screen / wardrobe behind bedroom
            block(-2,h+4.83,-d+5,.44,9.66,10,'Cream')
            B(-u+1.21,h+4.61,-d+6,1.33,9.22,10,'Walnut',.05)
            for i in range(8):
                B(-u+2,h+4.6,-d+1.76-i*-1.2,.32,9,1.13,'Oak' if i%2 else 'Taupe',.03)
                B(-u+2.24,h+4.6,-d+1.76+i*1.2,.13,2,.08,'Gold')
            plant(u-3,h,-3,1.37)
            plant(-u+2,h,rear-2,1.09)
            # line wash, recessed light wells
            for i in range(8):
                C(-u+4+i*(w-8)/7,top-.07,-3.6,.25,.12,'Glow')
            for side in (-1,1):
                strip(side*(u-1.5),top-.15,-d/2,.18,.12,d-2)
            if n==5:
                pergola(11,top+.55,-d*.61,36,19,7.8)
                B(11,top+4.38,-d*.61-9.4,35,7.7,.32,'Oak')
                glass(11,top+4.38,-d*.61+9.4,35,7.7,.12)
                for i in range(6): B(-6.5+7*i,top+4.38,-d*.61+9.4,.16,7.7,.26,'Metal')
                rail(-5,top+.69,1.22,47)
                planter(-u+8,top+.7,-1,14,.8)
                planter(u-5,top+.68,-1,10,.79)
                B(0,top+.27,2.4,w+4,1.06,5.3,'Ivory',.07)
                strip(0,top-.31,4.6,w+3,.09,.15)
                planter(u-3,h,4.3,7,.69)
                for i in range(9): B(u-4+i*.52,h*1.5,.37,.29,h,.33,'Oak')
            else:
                planter(u-5,top+.4,-1,10,.75)
    with asset('Roof',n):
        block(0,.26,-d/2,w+1.9,.54,d+2.15,'Zinc' if n==1 else skin,.04)
        if n==5:
            # Rooftop sundeck and private dining pavilion
            for k in (-1,1):
                rail(k*(u-.48),.54,-d/2,d-.75,True)
                plant(-19+k*9,.54,-16,1.53)
                S(-19+k*6,1.52,-15,3.4,1.72,10.1,'Cream',.53)
                S(-19+k*7.26,2.8,-15,1.12,2.97,10.11,'Beige',.48)
            rail(0,.54,-d+.3,w-.5)
            C(-19,1.32,-15,3.08,1.53,'Stone',.12,seg=28)
            C(-19,2.13,-15,2.35,.13,'Walnut')
            C(-19,2.26,-15,1.46,.25,'Glow')
            B(11,3.88,-24,14,.34,4.5,'Oak',.12)
            for side in (-1,1):
                B(11+side*5,2.1,-24,.64,3.43,3.55,'Walnut')
                for i in range(4):
                    x=6.14+i*3.23
                    z=-24+side*3.87
                    S(x,2.31,z,2.48,.57,2.4,'Beige',.23)
                    S(x,3.12,z+side,2.49,2.14,.6,'Linen',.26)
                    for j in [-1,1]: B(x+j*.88,1.36,z,.16,1.66,1.92,'Gold')
            for i in range(6): plant(-u+2+i*2.6,.56,-4,.71,'Stone',8)
            strip(-19,2.36,-15,1.48,.13,.11)
        if n>=3:
            B(0,-.06,-d/2,w-1,.12,d-1,'Cream')
            strip(0,-.15,-d+1,w-2,.09,.14)
    # back wall anchors allow free space in front of counters and workstations
    spots=dict(Floor=[0,pl,0],Roof=[0,pl+top,0],Window=[-u+.5+span/2,pl,0],
        Wall=[0,pl,-d+.34],Door=[door,pl,0],Bed=[-u+([5,6,8,13,15][n-1]),pl+(h if loft else 0),-d+1],
        Studio=[-u+13 if loft else -1,pl,-d+1],
        Kitchen=[u-1,pl,-d*.48,-90],Bath=[u-([4,5,7,10,11][n-1]),pl+(h if loft else 0),-d+1],
        Lounge=[-u+1,pl,-([6,8,10,12,13][n-1]),90],
        Light=[-u*.42,pl+top-.22,-d*.38],
        Decor=[-u+1 if not loft else 0,pl,([-11,-14.5,-19.5][n-1]) if not loft else -d+1,90 if not loft else 0],
        Terrace=[-u+[10,13,15,18,19][n-1],pl,1.4])
    layouts[n]=dict(name=names[n-1],spots=spots,span=span,width=w,height=top,depth=d,entry=door)
for tier in range(1,6): build(tier)
