import sys,os
sys.path.insert(0,os.path.abspath('blender/scripts'))
from forge import *
def spire(o,x,y,z,r,h,mat='tile'):
    o.profile(mat,(x,y,z),[(0,r,r),(.07*h,r*1.06,r*1.06),(.15*h,r*.83,r*.83),(.77*h,r*.24,r*.24),(h,.02,.02)],8,0,False)
    for q in [.16,.44,.75]:
        a=(1-q)*r
        o.profile('brass' if q>.7 else 'carving',(x,y,z+h*q),[(0,a*1.06,a*1.06),(.04*h,a,a)],8)
def post(o,x,y,z,h,r):
    o.profile('carving',(x,y,z),[(h*a,r*b,r*b) for a,b in [(0,1.35),(.07,1.35),(.105,1),(.13,1.1),(.16,.83),(.78,.8),(.81,1),(.9,.92),(.96,1.3),(1,1.3)]],8,0,False)
    for i in (-1,1):o.tube('limestone',[(x+i*r*.69,y-r*.55,z+h*.11),(x+i*r*.69,y-r*.55,z+h*.87)],r*.19,6)
def lancet(o,x,y,z,w,h,glazing=False):
    # two bowed ribs converge on the keystone
    for i in (-1,1):
        p=[(x+i*w*(1-u*u),y,z+h*(.55+.45*u)) for u in [v/8 for v in range(9)]]
        if glazing:o.prism('glass',[(x,z),(x+i*w,z)]+[(a,c) for a,b,c in p],y+.02,.07)
        o.tube('limestone',[(x+i*w,y,z)]+p,.085*w+.04,7,False)
        if glazing:o.tube('onyx',[(x+i*w*.48,y-.03,z),(x+i*w*.48,y-.03,z+h*.875)],.054*w,5)
    if glazing:
        o.ring('brass',(x,y-.05,z+h*.72),w*.37,w*.055,12)
        o.tube('onyx',[(x,y-.06,z),(x,y-.06,z+h)],.07*w,6)
def rosette(o,x,y,z,r):
    o.tube('glass',[(x,y,z),(x,y+.13,z)],r,32)
    for a in [1,.79,.32]:o.ring('carving',(x,y-.04,z),r*a,r*.068,28)
    for i in range(12):
        a=i*tau/12;u=cos(a);v=sin(a)
        o.tube('brass',[(x+u*r*.25,y-.09,z+v*r*.25),(x+u*r,y-.09,z+v*r)],.027*r,5)
        o.ring('onyx',(x+u*r*.56,y-.07,z+v*r*.56),r*.147,r*.038,10)
def tower(o,x,y,h,r):
    o.block('basalt',(x,y,h/2),(r*2,r*2,h),.18)
    for a in [.09,.57,.92,1]:o.block('carving',(x,y,h*a),(r*2.2,r*2.2,.35),.09)
    for k in [-1,1]:
        for j in [-1,1]:
            post(o,x+r*k*.93,y+r*j*.93,0,h*1.05,r*.18)
            spire(o,x+r*k*.93,y+r*j*.93,h*1.04,r*.29,r*1.67)
    for i in [-1,1]:lancet(o,x+i*r*.4,y-r-.07,h*.63,r*.23,h*.23,True)
    spire(o,x,y,h,r*1.38,r*4.5)
o=Form('Basilica',3.2)
o.block('basalt',(0,3,7),(13,9,14),.18)
o.prism('basalt',[(-6.5,14),(0,21),(6.5,14)],3,9)
for i in [-1,1]:
    o.tube('carving',[(0,-1.64,21),(i*6.6,-1.64,14)],.26,8)
    tower(o,i*7,-1,17+i*.9,2.05)
    tower(o,i*12,2,11.8,1.55)
    for j in [2.85,4.1]:lancet(o,i*j,-1.61,.9,.47,7.3,True)
    post(o,i*2.42,-1.86,0,8,.29)
    spire(o,i*2.42,-1.86,8,.41,3.5)
    for j in range(4):o.tube('carving',[(i*6,-.25+j*2,11),(i*11,-.25+j*2,6),(i*12,-.25+j*2,1)],.37,6)
for j in (1.9,2.12,2.33):lancet(o,0,-1.93,0,j,7+j*.26,j==1.9)
rosette(o,0,-1.75,12,3.45)
lancet(o,0,-1.67,16.1,.61,2.8,True)
spire(o,0,2,18,2.8,10)
o.finish()
o=Form('Watch',3);tower(o,0,0,11,2.45);o.finish()
o=Form('Arch',2.8)
for i in [-1,1]:
    post(o,3*i,0,0,5,.62)
    spire(o,3*i,0,5,.68,4.2)
    for j in range(9):
        t=j/9;s=t+.108
        c=[(i*(3*(1-u*u)+k*.46*(1-.78*u)),4.6+3.9*u+k*.58*u) for u,k in [(t,-1),(s,-1),(s,1),(t,1)]]
        o.prism('basalt',c,0,.97)
    for v in [-1,1]:
        o.tube('carving',[(i*2.74*(1-u*u),v*.49,4.46+3.94*u) for u in [j/9 for j in range(10)]],.15,7)
o.ring('brass',(0,-.55,8.64),.58,.1)
o.prism('brass',[(0,9.94),(.22,8.7),(0,7.48),(-.22,8.7)],-.55,.22)
o.finish()
o=Form('Gate',2.7)
for i in range(-7,8):o.tube('iron',[(.36*i,0,.06),(.36*i,0,.65),(.36*i,0,7.8-abs(i)*.36)],[.015,.132,.105],6)
for z in [1,4.2]:o.block('brass',(0,0,z),(5.7,.28,.16))
o.ring('ember',(0,-.17,2.6),.83,.055);o.finish()
o=Form('Manor',2.5)
o.block('basalt',(0,0,2.7),(6,5,5.4),.12)
o.prism('carving',[(-3,5.4),(0,9),(3,5.4)],0,5)
for i in [-1,1]:
    o.prism('tile',[(i*3.5,5.1),(i*3.5,5.52),(0,9.5),(0,9.05)],0,6)
    for j in range(6):o.tube('wood',[(i*3.5,j-2.5,5.48),(0,j-2.5,9.52)],.08,5)
    for j in [1.15,2.87]:o.block('wood',(i*j,-2.51,2.7),(.22,.24,5.5))
    for z in [1,3.65]:lancet(o,i*2,-2.56,z,.44,1.32,True)
    o.tube('wood',[(i*2.84,-2.55,.44),(i*1.1,-2.55,3)],.14,5)
for z in [.36,3.06,5.36]:o.block('wood',(0,-2.51,z),(6.2,.24,.25))
o.block('wood',(0,-2.58,1.38),(1.8,.27,2.76))
o.block('basalt',(2,1,7.4),(.88,1,3.3))
lancet(o,0,-2.58,5.7,.59,2.08,True)
o.finish()
o=Form('Rampart',3)
o.block('basalt',(0,0,2),(8,1.6,4),.16)
for i in range(5):o.block('carving',(-3.5+1.75*i,0,4.35),(1.03,1.72,.93),.08)
for z in [.35,3.8]:o.block('carving',(0,0,z),(8.1,1.84,.33))
o.finish()
o=Form('Ruin',2.4)
for j in range(6):
    for i in range(5-j//2):
        o.block('carving' if rnd.random()<.45 else 'basalt',((i-2)*.76+j%2*.28,0,.21+j*.44),(.75,R(.75,.89),.44),R(.04,.11))
post(o,-1.9,0,0,3.68,.56);o.finish()
o=Form('Pillar',2.1);post(o,0,0,0,6,.61);spire(o,0,0,6,.64,2.6);o.finish()
o=Form('Cairn',1.45)
for j in range(3):o.block('carving',(0,0,.09+j*.15),(.92-j*.17,.66-j*.15,.18))
o.prism('limestone',[(-.29,.4),(-.29,1.27),(0,1.61),(.29,1.27),(.29,.4)],0,.21)
o.ring('brass',(0,-.13,1.1),.2,.027,12)
o.block('onyx',(0,-.14,.95),(.055,.08,.74))
for i in range(3):o.block('onyx',(0,-.11,.55+.075*i),(.32+i*.044,.055,.022))
o.finish()
o=Form('Shrine',1.6)
for j in range(3):o.profile('carving',(0,0,j*.15),[(0,1.2-j*.26,1.2-j*.26),(.16,1.16-j*.26,1.16-j*.26)],8,0,False)
post(o,0,0,.45,.85,.35)
o.profile('brass',(0,0,1.25),[(0,.28,.28),(.22,.55,.55),(.29,.55,.55)],12)
o.ring('brass',(0,.15,2.27),.96,.065)
for i in range(12):
    a=tau*i/12
    o.tube('brass',[(cos(a)*.91,.15,2.27+sin(a)*.91),(cos(a)*1.32,.15,2.27+sin(a)*1.32)],[.12,.004],6)
o.finish()
o=Form('Sconce')
post(o,0,0,0,1.39,.156)
o.profile('brass',(0,0,1.39),[(0,.14,.14),(.26,.31,.31),(.34,.32,.32)])
for i in range(6):
    a=i*tau/6
    o.tube('iron',[(cos(a)*.18,sin(a)*.18,1.49),(cos(a)*.36,sin(a)*.36,1.98)],[.07,.02],6)
o.finish()
o=Form('Fire')
for j in range(12):
    x=R(-.17,.17);y=R(-.13,.14);h=R(.37,.89)
    o.tube('ember' if j%3 else 'rune',[(x,y,0),(x+.04,y,.23),(x-.04,y,h*.75),(x+.09,y,h)],[.07,.127,.058,.003],7)
o.finish()
o=Form('Coffer')
o.block('wood',(0,0,.34),(1.21,.76,.66),.085)
for i in [-1,1]:
    o.block('brass',(i*.46,0,.35),(.12,.83,.71))
    o.block('iron',(0,0,.35+i*.26),(1.26,.81,.1))
o.block('brass',(0,-.43,.46),(.24,.087,.27))
o.ring('rune',(0,-.49,.51),.076,.022);o.finish()
o=Form('Pennant',1.6)
o.tube('brass',[(0,0,0),(0,0,5.28),(0,0,5.66)],[.071,.054,.001])
o.tube('brass',[(-.86,0,4.91),(.86,0,4.91)],.05)
for j in range(15):
    x=(j-7)*.085
    levels=[(x+offset,.074*sin(j*1.4)+.11*sin(h),h) for offset,h in [(0,2.3+abs(x)*.91),(.085,2.3+abs(x+.085)*.91),(.085,4.89),(0,4.89)]]
    o.face(o.pts(levels),'brass' if j in [0,14] else 'velvet')
o.ring('brass',(0,-.22,3.86),.37,.04)
o.prism('brass',[(0,4.53),(.13,3.86),(0,2.95),(-.13,3.86)],-.22,.04)
o.finish()
for name,mat,sz in [('Road','street',4),('Moor','earth',8)]:
    o=Form(name,3.4 if name=='Road' else 4)
    # One planar cap keeps stone courses continuous.
    o.block(mat,(0,0,-.13),(sz,sz,.26),.025);o.finish()
for n in range(3):
    o=Form('Rock'+str(n),2.5)
    rings=[]
    for h,r in [(-.44,.87),(.2,1),(.77,.82),(1.28,.57),(1.62,.28)]:
        rings.append(o.pts([(r*cos(i*tau/9)*R(.72,1.31)+h*.18,r*sin(i*tau/9)*R(.64,1.2),h+R(-.19,.19)) for i in range(9)]))
    o.bridge(rings,'carving' if n==1 else 'tile',False);o.finish()
o=Form('Shard')
for j in range(8):
    x=R(-.45,.45);y=R(-.45,.45);h=R(.47,1.7)
    o.tube('soul' if j%4==0 else 'azure',[(x,y,-.13),(x*1.6,y,h*.67),(x*1.8,y,h)],[.155,.139,.003],5,False)
o.finish()
for k in range(3):
    o=Form(['Elder','AshTree','Spruce'][k],2.6)
    def limb(p,dir,r,l,t):
        u=V(dir).normalized()*l
        mid=p+u*.44+V((R(-1,1),R(-1,1),.17))*l*.19
        end=p+u
        o.tube('branch',[p,mid,end],[r,r*.75,r*.29],7 if t>=2 else 5)
        if t>0:
            for i in range(3):
                a=i*2.09+R(-1,1)
                limb(mid.lerp(end,R(.1,1)),u.normalized()+V((cos(a),sin(a),R(-.27,.54))),r*.5,l*R(.52,.89),t-1)
        elif k==1:
            for _ in range(16):
                leaf=end+V((R(-.64,.64),R(-.51,.51),R(-.27,.27)))
                u=V((R(-.16,.16),R(-.13,.13),R(-.13,.13)))
                v=V((.06,.042,-.06))
                o.face(o.pts([leaf+u,leaf+v,leaf-u,leaf-v]),'leaf' if R(0,1)>.28 else 'moss')
    for i in range(9):
        a=i*tau/9
        o.tube('branch',[(0,0,1.46),(cos(a)*.55,sin(a)*.55,.26),(cos(a)*1.84,sin(a)*1.84,-.09)],[.26,.31,.057],6)
    if k!=2:
        o.tube('branch',[(0,0,-.4),(-.15,.1,1.8),(.39,0,4),(.23,.1,6.8)],[.83,.51,.43,.18],11)
        for i in range(7):
            a=i*tau/7
            limb(V((.17,0,2.32+i*.63)),(cos(a),sin(a),.38+i*.16),.28,R(2.5,4.44),2)
    else:
        o.tube('branch',[(0,0,-.51),(0,0,11)],[.39,.065],9)
        for j in range(12):
            rings=[]
            for h,r in [(0,1.74-j*.119),(.57,1.37-j*.096),(2.92,.036)]:
                rings.append(o.pts([(cos(a)*r*R(.88,1.14),sin(a)*r*R(.88,1.14),1.3+j*.69+h+R(-.42,.12)) for a in [i*tau/17 for i in range(17)]]))
            o.bridge(rings,'fir',False)
    o.finish()
o=Form('Sedge')
for j in range(30):
    x=R(-.5,.5);y=R(-.42,.42);h=R(.14,.58);a=R(0,tau)
    o.face(o.pts([(x,y,0),(x+.042*cos(a),y+.042*sin(a),0),(x+R(-.18,.18),y+R(-.2,.2),h)]),'grass')
o.finish()
o=Form('Bloom')
for j in range(6):
    x=R(-.22,.23);y=R(-.21,.23);h=R(.22,.57)
    o.tube('grass',[(x,y,0),(x+.058,y,h)],[.016,.01],5)
    o.profile('soul',(x+.058,y,h),[(-.04,.012,.012),(.013,.067,.067),(.088,.045,.045)],6)
o.finish()
from relics import details
details(post,spire,lancet)
write('Claustro','architecture')
