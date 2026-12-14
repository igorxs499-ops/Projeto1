import sys,os
sys.path.insert(0,os.path.abspath('blender/scripts'))
from forge import *
bones={'Root':((0,0,.94),''),'Chest':((0,0,1.03),'Root'),'Head':((0,0,1.55),'Chest'),'Cape':((0,.145,1.48),'Chest')}
for i,k in [(-1,'L'),(1,'R')]:
    bones.update({'Thigh'+k:((.108*i,0,.925),'Root'),'Shin'+k:((.112*i,-.024,.508),'Thigh'+k),
    'Foot'+k:((.115*i,0,.125),'Shin'+k),'Arm'+k:((.235*i,0,1.454),'Chest'),
    'Fore'+k:((.306*i,.016,1.152),'Arm'+k),'Hand'+k:((.313*i,-.04,.91),'Fore'+k)})
arm=bpy.data.armatures.new('Vigilia')
rig=bpy.data.objects.new('Vigilia',arm)
bpy.context.collection.objects.link(rig)
bpy.context.view_layer.objects.active=rig
bpy.ops.object.mode_set(mode='EDIT')
for name,(p,parent) in bones.items():
    b=arm.edit_bones.new(name);b.head=p;b.tail=V(p)+V((0,0,.085))
    if parent:b.parent=arm.edit_bones[parent]
bpy.ops.object.mode_set(mode='OBJECT')
arm.display_type='STICK'
def form(name,b='Chest'):
    s=Form(name,.59);s.bone=b;return s
def band(s,m,z,rx,ry,h=.018,x=0,y=0):
    s.profile(m,(x,y,z),[(-h/2,rx*.96,ry*.96),(0,rx,ry),(h/2,rx*.98,ry*.98)],16)
def spikes(s,x,y,z,h,r,m='brass'):
    s.profile(m,(x,y,z),[(0,r,r),(.15*h,r*1.34,r*1.34),(.4*h,r*.63,r*.63),(h,.001,.001)],7)
s=form('Harness')
s.profile('iron',(0,0,0),[(.974,.169,.136),(1.1,.159,.123),(1.229,.195,.139),(1.357,.251,.165,-.01),(1.433,.246,.15),(1.51,.17,.112),(1.55,.102,.099)],20)
for j in range(4):
    band(s,'steel',1.055+.056*j,.182+.01*j,.137+.006*j,.059)
    band(s,'brass',1.03+.056*j,.184+.01*j,.138+.006*j,.012)
s.profile('onyx',(0,0,1.46),[(0,.109,.108),(.172,.093,.091)],14)
band(s,'brass',1.528,.144,.13,.037)
for i in [-1,1]:
    for j in range(4):
        s.tube('brass',[(0,-.175,1.286+j*.029),(i*.11,-.156,1.33+j*.03),(i*.188,-.10,1.4+j*.022)],[.004,.013,.002],6)
    s.tube('leather',[(i*.2,.07,1.507),(i*.193,-.084,1.477),(i*.139,-.142,1.365),(i*.11,-.131,1.195)],.023,8)
s.ring('brass',(0,-.178,1.384),.055,.009)
s.orb('ember',(0,-.176,1.384),(.028,.016,.039))
s.bone='Root'
s.profile('lining',(0,0,0),[(.665,.262,.179),(.875,.222,.16),(1.037,.168,.131)],24,.075)
band(s,'leather',1.012,.198,.161,.098);band(s,'brass',.969,.197,.16,.015)
s.block('brass',(0,-.161,1.015),(.134,.029,.081),.009)
s.block('iron',(0,-.18,1.015),(.076,.017,.053),.006)
for i,k in [(-1,'L'),(1,'R')]:
    x=i*.112
    s.bone='Thigh'+k
    s.profile('leather',(x,0,.49),[(0,.074,.081),(.229,.098,.111),(.374,.103,.124),(.475,.093,.102)],12)
    for j in range(4):
        s.profile('iron',(x,0,.62+.071*j),[(0,.135,.137),(.029,.13,.134),(.103,.113,.124)],12)
        band(s,'brass',.633+.071*j,.136,.14,.012,x)
    s.bone='Shin'+k
    s.orb('steel',(x,-.071,.518),(.098,.085,.106))
    band(s,'brass',.498,.101,.135,.023,x,-.023)
    s.profile('iron',(x,0,0),[(.092,.067,.065),(.181,.063,.078),(.353,.087,.093),(.45,.084,.087),(.506,.07,.063)],12)
    s.tube('steel',[(x,-.074,.13),(x,-.104,.398),(x,-.134,.491)],[.012,.024,.003],6)
    for z,r in [(.165,.081),(.396,.099)]:band(s,'brass',z,r,r,.027,x)
    s.bone='Foot'+k
    s.profile('leather',(x,0,0),[(.013,.083,.161,-.058),(.052,.086,.174,-.068),(.098,.077,.14,-.038),(.165,.072,.079)],14)
    for j in range(3):s.orb('steel',(x,-.109-.046*j,.078-.012*j),(.08-j*.004,.058,.05),8,4)
    x=i*.308
    s.bone='Arm'+k
    s.tube('onyx',[(i*.22,0,1.462),(i*.285,0,1.319),(x,.02,1.14)],[.085,.092,.067],12)
    for j in range(3):
        y=1.306+j*.071
        s.profile('steel' if j==2 else 'iron',(x-i*.017*j,0,y),[(0,.103+.014*j,.119+.017*j),(.065,.098+.013*j,.114+.014*j),(.128,.049,.073),(.14,.023,.03)],12)
        band(s,'brass',y+.009,.108+.014*j,.123+.017*j,.026,x-i*.017*j)
        for l in (-1,1):s.orb('brass',(x-i*.017*j,l*(.114+.014*j),y+.041),(.015,.015,.014),6,3)
    s.bone='Fore'+k
    s.orb('iron',(x,.035,1.145),(.083,.092,.082))
    s.profile('steel',(x,0,.893),[(0,.055,.057,-.04),(.094,.066,.068,-.03),(.206,.082,.082,.009),(.244,.073,.078,.013)])
    for j in [0,1,2,3]:band(s,'brass' if j in (0,3) else 'iron',.924+j*.055,.062+j*.009,.067+j*.008,.021,x,-.04+j*.017)
    s.bone='Hand'+k
    s.orb('leather',(x,-.057,.857),(.051,.058,.082))
    for j in range(4):
        yy=-.10+.027*j
        s.tube('iron',[(x+i*.029,yy,.868),(x+i*.043,yy,.814),(x,yy-.015,.789),(x-i*.034,yy,.81)],[.018,.017,.016,.012],7)
    s.orb('leather',(x-i*.028,-.101,.855),(.029,.03,.051))
s.finish(rig)
s=form('Mantle','Cape')
# Heavy pleated mantle and a stitched radiant eclipse on the back.
def hem(u,t):
    return ((.205+.169*t)*u,.139+.244*t+.025*cos(u*18)+.033*cos(t*7)+.043*(1-u*u),1.506-t*(1.14+.094*cos(u*3)+.023*sin(u*24)))
rows=[]
for j in range(14):rows.append(s.pts([hem(i/18,j/13) for i in range(-18,19)]))
s.bridge(rows,'velvet',True,False,False)
for i in [-1,1]:s.tube('brass',[hem(i*.94,j/13) for j in range(14)],.009,5)
for j in [.9,.93]:s.tube('brass',[hem(i/18,j) for i in range(-18,19)],.005,5)
for z in [1.119,1.128]:s.ring('brass',(0,.312,z),.122,.007)
s.prism('brass',[(0,1.375),(.034,1.129),(0,.739),(-.034,1.129) ],.345,.015)
for i in [-1,1]:
    for j in range(3):s.tube('brass',[(i*.04,.337,1.138-j*.04),(i*.19,.328,1.268-j*.057)],[.011,.002],5)
s.finish(rig)
s=form('Helm','Head')
s.profile('iron',(0,0,0),[(1.547,.097,.124,-.018),(1.625,.13,.149,-.01),(1.747,.132,.149),(1.804,.119,.135),(1.858,.079,.084),(1.88,.011,.018)],18)
for i in [-1,1]:
    s.prism('steel',[(.008*i,1.715),(.126*i,1.722),(.092*i,1.586),(.018*i,1.561)],-.158,.025)
    s.tube('brass',[(0,-.187,1.719),(i*.103,-.168,1.75),(i*.142,-.053,1.763),(i*.123,.091,1.751)],.011,7)
    s.tube('ember',[(.011*i,-.175,1.697),(.104*i,-.173,1.708)],[.008,.004],6)
    for j in range(3):s.tube('onyx',[(i*(.027+j*.026),-.172,1.604+j*.013),(i*(.028+j*.026),-.172,1.666)],.006,5)
    s.tube('brass',[(i*.124,-.009,1.709),(i*.175,.033,1.823),(i*.207,.136,1.974)],[.032,.024,.001],7)
s.tube('brass',[(0,-.18,1.574),(0,-.192,1.73),(0,-.108,1.842),(0,.015,1.896),(0,.13,1.77)],[.008,.022,.016,.016,.008],7)
s.finish(rig)
for visage in range(2):
    s=form('Face' if not visage else 'Oval','Head')
    jaw=.081 if not visage else .067
    chin=.054 if not visage else .039
    s.profile('skin',(0,0,1.529),[(0,chin,.067,-.032),(.035,jaw,.09,-.022),(.094,.097,.107,-.013),(.146,.113,.12),(.164,.112,.114),(.177,.111,.123),(.225,.113,.118,.009),(.273,.096,.091,.014),(.304,.048,.05,.011)],28)
    for i in [-1,1]:
        s.orb('skin',(i*.106,.008,1.655),(.016,.022,.036))
        s.orb('eyes',(i*.046,-.104,1.686),(.022,.009,.0078))
        s.orb('brow',(i*.046,-.113,1.686),(.004,.002,.005))
        s.tube('brow',[(i*.024,-.111,1.685),(i*.043,-.114,1.693),(i*.066,-.102,1.689)],.0018,6)
        s.tube('brow',[(i*.019,-.119,1.702),(i*.053,-.111,1.711+visage*.005),(i*.074,-.093,1.705)],[.003,.006 if not visage else .004,.002],6)
    s.profile('skin',(0,-.116,1.623),[(0,.014,.011),(.012,.017,.021),(.028,.013,.02),(.084,.008,.008)])
    s.orb('lips',(0,-.122,1.592),(.026,.005,.006 if not visage else .008))
    s.tube('brow',[(-.024,-.126,1.592),(0,-.129,1.591),(.024,-.126,1.592)],.0009,5)
    s.finish(rig)
for j in range(2):
    s=form('Hair'+str(j),'Head')
    s.orb('hair',(0,.017,1.768),(.125,.142,.095),14)
    for a in range(24):
        t=tau*a/24;x=.116*cos(t);y=.121*sin(t)
        h=(.13+j*.173)*max(0,sin(t)+.54)+.047
        s.tube('hair',[(x*.31,y*.49,1.842),(x,y+.005,1.766),(x*1.04,y+.021,1.761-h*.46),(x*.97,y+.03,1.766-h)],[.025,.029,.024,.003],7)
    s.finish(rig)
s=form('Guard','ForeL')
s.pivot((-.41,-.009,1.04),(0,0,-1.17))
p=[(-.241,.285),(0,.335),(.241,.285),(.223,-.089),(0,-.414),(-.223,-.089)]
s.prism('iron',p,0,.068)
s.tube('brass',[(x,-.038,h) for x,h in p+[p[0]]],.019,6)
s.ring('brass',(0,-.053,.052),.138,.014)
s.prism('brass',[(0,.276),(.049,.047),(0,-.258),(-.049,.047)],-.056,.02)
s.finish(rig)
for j in range(3):
    s=form(['Dawn','Vesper','Crook'][j],'HandR')
    s.pivot((.31,-.061,.831),(1.27,0,0))
    s.profile('leather',(0,0,0),[(-.54 if j else -.16,.018,.018),(.14,.021,.021),(.63 if j else .17,.017,.017)],9)
    s.orb('brass',(0,0,-.54 if j else -.16),(.032,.034,.05))
    if j==0:
        s.tube('brass',[(-.186,0,.209),(-.082,0,.134),(0,0,.149),(.082,0,.134),(.186,0,.209)],[.005,.019,.035,.019,.005],7)
        s.profile('steel',(0,0,0),[(.15,.044,.021),(.244,.064,.016),(.345,.04,.012),(.925,.031,.012),(1.078,.001,.001)],4,0,False)
        s.tube('rune',[(0,-.019,.21),(0,-.012,.88)],[.005,.001],5)
    elif j==1:
        for i in [-1,1]:s.prism('steel',[(0,.439),(.175*i,.333),(.243*i,.531),(.227*i,.76),(.15*i,.65),(0,.61)],0,.072)
        s.ring('brass',(0,-.047,.515),.096,.012)
    else:
        s.ring('brass',(0,0,.756),.159,.017)
        s.orb('soul',(0,0,.75),(.072,.062,.117),7)
    s.finish(rig)
s=form('Robe','Root')
s.profile('azure',(0,0,0),[(.051,.339,.283),(.148,.33,.267),(.727,.275,.216),(1.04,.21,.167)],32,.072)
for z in [.079,.126,.188]:band(s,'brass',z,.347,.281,.018)
s.bone='Chest'
s.profile('azure',(0,0,0),[(.996,.216,.161),(1.331,.259,.196),(1.47,.284,.203),(1.548,.149,.132)],24,.05)
s.ring('brass',(0,-.203,1.364),.093,.011)
s.finish(rig)
# Six silhouettes, each on the shared combat rig.
for j in range(6):
    s=form('Crown'+str(j),'Head')
    if j==0:
        s.ring('brass',(0,.16,1.789),.327,.019)
        for i in [-1,1]:
            for a in range(5):
                s.tube('iron',[(i*.115,.06,1.642+a*.04),(i*.249,.156,1.66+a*.057),(i*(.54-.038*a),.31,1.69+.084*a)],[.049,.037,.003],6)
    if j==1:
        for i in [-1,1]:
            for a in range(4):
                x=i*(.29+a*.14)
                s.tube('wood',[(0,.067,1.484),(x*.49,.057,1.72),(x,-.015,1.957+a*.11),(x*.8,.139,2.166+a*.096)],[.104,.062,.032,.004],7)
                s.tube('branch',[(x,.012,1.955+a*.11),(x*1.34,.009,2.161+a*.11)],[.043,.001],6)
                s.orb('soul',(x*.82,.139,2.167+a*.096),(.025,.033,.047))
    if j==2:
        band(s,'brass',1.818,.169,.176,.086)
        for a in range(12):spikes(s,.157*cos(tau*a/12),.157*sin(tau*a/12),1.835,.267 if a%2 else .164,.034)
        s.orb('ember',(0,-.167,1.863),(.046,.036,.071))
    if j==3:
        s.profile('brass',(0,0,1.433),[(0,.363,.363),(.061,.373,.373),(.126,.284,.284),(.45,.229,.23),(.559,.139,.139),(.58,.064,.064)],16)
        s.ring('iron',(0,0,2.06),.104,.037)
        band(s,'iron',1.589,.301,.299,.026)
        for i in [-1,1]:
            for a in range(4):s.tube('ash',[(i*(.044+a*.07),-.261,1.48),(i*(.04+a*.052),-.339,1.249+.026*a)],[.038,.001],6)
    if j==4:
        s.bone='Root'
        for j2 in range(8):
            t=j2*.105
            s.profile('iron' if j2%2 else 'brass',(0,0,.27+t),[(0,.29,.315),(.046,.32,.324),(.118,.25,.26)],12)
        for i in range(3):
            s.tube('azure',[(0,0,.93),(.26*i-.26,.18,.39),(.49-i*.5,.32,.175),(.63-i*.51,.85,.154),(.41-i*.38,1.39,.169),(-.14-i*.22,1.84,.34)],[.215,.232,.145,.129,.063,.005],11)
        s.bone='Chest'
        s.tube('azure',[(0,0,.609),(0,0,1.36),(0,-.31,1.795)],[.294,.362,.19],14)
        s.orb('azure',(0,-.45,1.76),(.238,.392,.178))
        for i in [-1,1]:
            s.orb('soul',(i*.16,-.645,1.817),(.052,.06,.05))
            for a in range(4):
                s.tube('ash',[(i*.132,-.735+a*.09,1.713),(i*.106,-.753+a*.09,1.516)],[.034,.002],6)
                s.tube('brass',[(i*.138,-.48+a*.105,1.803),(i*.301,-.146+a*.137,2.161)],[.075,.002],6)
    if j==5:
        for a in range(2):s.ring('rune',(0,.24,1.88),.34+.107*a,.015)
        s.bone='Chest'
        for i in [-1,1]:
            for a in range(11):
                s.tube('brass' if a%2 else 'linen',[(i*.15,.08,1.388),(i*.659,.32,1.453+a*.04),(i*(.62+.076*a),.684,.479+.203*a)],[.071,.088,.004],7)
    s.finish(rig)
rig.animation_data_create()
bpy.context.scene.render.fps=30
def pose(frame,data):
    for b in rig.pose.bones:
        b.rotation_mode='XYZ'
        b.rotation_euler=[rad(i) for i in data.get(b.name,(0,0,0))]
        b.keyframe_insert('rotation_euler',frame=frame)
    b=rig.pose.bones['Root']
    b.location=(0,data.get('h',0),0)
    b.keyframe_insert('location',frame=frame)
def action(name,dur,frames):
    a=bpy.data.actions.new(name)
    rig.animation_data.action=a;a.use_fake_user=True
    for t,data in frames:pose(1+round(t*dur*30),data)
    rig.animation_data.action=None
idle={'ArmR':(9,0,6),'ForeR':(-24,0,0),'ForeL':(-32,0,0),'ArmL':(10,0,-8),'HandR':(53,0,0),'Cape':(-7,0,0)}
def move(**args):return {**idle,**args}
action('Vigil',2.6,[(0,idle),(.5,move(Chest=(2,0,0),Head=(-3,6,0),ArmR=(10,1,8),ForeL=(-36,0,0),Cape=(-12,4,0),h=.012)),(1,idle)])
for name,a,speed in [('Walk',27,1.06),('Run',44,.73),('Sprint',59,.61),('Back',-25,.94),('Side',33,.87),('Creep',21,1.22)]:
    frames=[]
    for j in range(13):
        t=tau*j/12
        d=move(h=-(.17 if name=='Creep' else .035)*abs(cos(t))-.01,Chest=(abs(a)*.19,9*sin(t),3*cos(t)),Cape=(-abs(a)*.47+4*cos(t*2),4*sin(t),0))
        for i,k in [(-1,'L'),(1,'R')]:
            v=i*cos(t);lift=max(0,-i*sin(t))
            d['Thigh'+k]=(a*v-abs(a)*.41*lift,0,0) if name!='Side' else (-12*lift,0,v*a)
            d['Shin'+k]=(abs(a)*1.37*lift+4,0,0)
            d['Foot'+k]=(-.47*a*v-abs(a)*.69*lift,0,0)
            d['Arm'+k]=(9-v*a*.69,0,i*10)
            d['Fore'+k]=(-26-abs(a)*.22,0,0)
        if name=='Creep':
            d.update(h=-.15,Chest=(25,0,0))
            for k in 'LR':d['Thigh'+k]=(-48+d['Thigh'+k][0],0,0);d['Shin'+k]=(74+d['Shin'+k][0],0,0)
        frames.append((j/12,d))
    action(name,speed,frames)
guard=move(ArmL=(-65,35,12),ForeL=(-37,24,7),ArmR=(-19,-8,14),ForeR=(-76,14,0),Chest=(8,-19,0),h=-.055)
action('Guard',1,[(0,guard),(1,guard)])
for name,sign,heavy,dur in [('Cut',1,False,.63),('Return',-1,False,.63),('Cleave',1,True,1.12),('Rend',-1,True,1.17),('Lunge',1,False,.76),('Claw',-1,False,.92)]:
    start=move(Chest=(-13,sign*49,4),ArmR=(-116 if heavy else -57,sign*25,sign*55),ForeR=(-47,0,0),HandR=(26,0,0),ArmL=(-31,0,-31),ThighL=(-19,0,-6),ShinL=(24,0,0),h=-.028)
    impact=move(Chest=(14,-sign*11,0),ArmR=(-67,1,0),ForeR=(-22,0,0),HandR=(84,0,0),ArmL=(32,0,-26),ThighL=(-37,0,0),ShinL=(44,0,0),Cape=(-36,20,0),h=-.073)
    end=move(Chest=(23,-sign*48,7),ArmR=(-41,-sign*24,-sign*27),ForeR=(-12,0,0),HandR=(61,0,0),Cape=(-22,-15,0),ThighL=(-22,0,0),ShinL=(26,0,0),h=-.051)
    action(name,dur,[(0,idle),(.32,start),(.45,start),(.57,impact),(.7,end),(1,idle)])
cast=move(Chest=(-16,18,0),ArmL=(-119,-22,-36),ArmR=(-142,0,19),ForeR=(-19,0,0),HandR=(36,0,0),Head=(-24,0,0))
action('Invoke',.92,[(0,idle),(.39,cast),(.61,move(ArmL=(-88,0,0),ArmR=(-75,0,0),HandR=(45,0,0),Chest=(11,0,0))),(1,idle)])
action('Stagger',.46,[(0,idle),(.32,move(Chest=(-24,22,-12),Head=(-33,0,0),ArmR=(26,0,34),h=-.039)),(1,idle)])
action('Drink',1,[(0,idle),(.38,move(ArmR=(-23,0,-13),ForeR=(-117,0,-16),Head=(-22,0,0))),(.74,move(Head=(-31,0,0),ArmR=(-32,0,-16),ForeR=(-111,0,-13))),(1,idle)])
fall=move(Root=(-89,0,0),h=-.737,ArmL=(0,0,-56),ArmR=(0,0,42),ForeL=(0,0,0),ForeR=(0,0,0),HandR=(0,0,0))
action('Fall',1.18,[(0,idle),(.48,move(Chest=(-34,12,0),ShinL=(82,0,0),ShinR=(82,0,0),h=-.32)),(.86,fall),(1,fall)])
action('Leap',.76,[(0,idle),(.43,move(ThighL=(-66,0,0),ThighR=(25,0,0),ShinL=(75,0,0),ShinR=(51,0,0),ArmR=(-42,0,37),ArmL=(-65,0,-45),Cape=(-38,0,0))),(1,idle)])
frames=[(0,idle)]
for j in range(1,8):
    frames.append((j/8,move(Root=(j*45,0,0),Chest=(40,0,0),Head=(31,0,0),ThighR=(-94,0,0),ThighL=(-84,0,0),ShinR=(121,0,0),ShinL=(117,0,0),ArmL=(-38,0,-12),ArmR=(-44,0,11),HandR=(156,0,0),Cape=(0,0,0),h=-.315)))
action('Roll',.68,frames+[(1,move(Root=(360,0,0)))])
for name in ('Pray','Reach','Speak','Kneel'):
    d={'Pray':cast,'Reach':move(Chest=(41,0,0),ArmR=(-61,0,-12),h=-.09),'Speak':move(Head=(7,15,0),ArmL=(-13,0,-26),ForeL=(-67,10,0)),'Kneel':move(ThighR=(-79,0,0),ShinR=(79,0,0),ShinL=(109,0,0),Chest=(19,0,0),h=-.38)}[name]
    action(name,1.4,[(0,idle),(.4,d),(.75,d),(1,idle)])
bpy.context.scene.frame_set(1)
for b in rig.pose.bones:b.matrix_basis.identity()
write('Vigilia','characters',True)
