"""Blender 4.3.2 · blender -b -t 3 -P blender/oficina.py"""
import bpy as b, random, math, os
from math import sin,cos,pi,tau
from mathutils import Vector as V, noise
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
r=random.Random(83)
b.ops.wm.read_factory_settings(use_empty=True)
M={}
def mat(n,h,metal=0,rough=.82,glow=0):
 m=b.data.materials.new(n);m.use_nodes=True; bs=m.node_tree.nodes['Principled BSDF']
 color=[(i/255)**2.2 for i in bytes.fromhex(h)]+[1]
 bs.inputs['Base Color'].default_value=color
 bs.inputs['Metallic'].default_value=metal;bs.inputs['Roughness'].default_value=rough
 if glow:bs.inputs['Emission Color'].default_value=color;bs.inputs['Emission Strength'].default_value=glow
 m.diffuse_color=color;M[n]=m
for n,h in dict(cedro='684230',breu='372721',tora='997056',borra='211e1c',gelo='dbe4eb',musgo='3f5147',pinho='223c38',agulha='34514a',manto='853434',couro='50352a',forro='2e2425',pelo='877767',cinza='494241',rocha='686464',osso='c7ae82',luva='281e1b',sombra='121517',sal='6e948c').items():mat(n,h)
mat('bronze','d8a158',.64,.36);mat('ferro','82888c',.76,.46);mat('gume','cfd9da',.67,.25)
mat('lume','ff9941',0,.5,4);mat('eco','60f4eb',0,.4,3)
def pivot(name,pos=(0,0,0),parent=None):
 o=b.data.objects.new(name,None);b.context.collection.objects.link(o);o.parent=parent;o.location=pos;return o
class Geo:
 def __init__(s):s.v=[];s.f=[];s.m=[]
 def p(s,p):s.v.append(tuple(p));return len(s.v)-1
 def face(s,m,*ids):s.f.append(ids);s.m.append(m)
 def loft(s,m,rows,n=14,fold=0):
  rings=[]
  for z,x,y,a,d in rows:
   ring=[]
   for i in range(n):
    u=tau*i/n; f=1+fold*(sin(7*u+.4*z)+.34*sin(11*u+z))
    ring.append(s.p((x+a*f*cos(u),y+d*f*sin(u),z)))
   if rings:
    old=rings[-1]
    for i in range(n):s.face(m,old[i-1],old[i],ring[i],ring[i-1])
   rings.append(ring)
  s.face(m,*reversed(rings[0]));s.face(m,*rings[-1])
 def rod(s,m,a,c,w,q=None,n=8):
  a=V(a);c=V(c);d=(c-a).normalized();u=d.orthogonal().normalized();v=d.cross(u);q=q or w
  f=[s.p(o+size*(cos(i*tau/n)*u+sin(i*tau/n)*v)) for o,size in [(a,w),(c,q)] for i in range(n)]
  for i in range(n):
   j=(i+1)%n;s.face(m,f[i],f[j],f[j+n],f[i+n])
  s.face(m,*reversed(f[:n]));s.face(m,*f[n:])
 def skin(s,m,a,c,d,e):
  s.face(m,*[s.p(p) for p in [a,c,d,e]])
 def mesh(s,name,parent=None,smooth=False):
  h=b.data.meshes.new(name);h.from_pydata(s.v,[],s.f);h.update()
  palette=list(dict.fromkeys(s.m))
  for k in palette:h.materials.append(M[k])
  uv=h.uv_layers.new(name="UVMap")
  for f,k in zip(h.polygons,s.m):
   f.material_index=palette.index(k);f.use_smooth=smooth
   axis=max(range(3),key=lambda i:abs(f.normal[i]))
   for i in f.loop_indices:
    p=h.vertices[h.loops[i].vertex_index].co;uv.data[i].uv=(p[(axis+1)%3]*.48,p[(axis+2)%3]*.48)
  o=b.data.objects.new(name,h);b.context.collection.objects.link(o);o.parent=parent;return o
def export(o,path):
 b.ops.object.select_all(action='DESELECT');o.select_set(True)
 for c in o.children_recursive:c.select_set(True)
 b.context.view_layer.objects.active=o
 b.ops.export_scene.gltf(filepath=str(ROOT/'assets'/path)+'.glb',use_selection=True,export_format='GLB',export_animations=False,export_yup=True)
# O eixo -Y do Blender aponta para a frente do ator (+Z local no Godot).
root=pivot('Vigia')
for sign,side in [(-1,'R'),(1,'L')]:
 hip=pivot('Hip'+side,(.122*sign,0,.9),root)
 g=Geo()
 g.loft('cinza',[(-.46,0,-.028,.072,.075),(-.36,0,-.025,.082,.087),(-.19,0,0,.106,.114),(0,0,0,.109,.122),(.05,0,0,.08,.09)],16,.035)
 g.mesh('Calca'+side,hip,True)
 knee=pivot('Knee'+side,(0,-.028,-.417),hip);g=Geo()
 g.loft('couro',[(-.472,0,-.044,.09,.156),(-.42,0,-.046,.091,.15),(-.386,0,-.04,.083,.132),(-.34,0,.02,.072,.078),(-.23,0,.022,.068,.074),(-.12,0,.016,.086,.087),(-.07,0,.01,.082,.086),(.019,0,0,.071,.076)],16,.035)
 for j in range(4):
  z=-.12-.062*j;g.loft('pelo' if j==0 else 'luva',[(z,0,.018,.091-j*.005,.094-j*.005),(z+.028,0,.018,.09-j*.005,.093-j*.005)])
 g.loft('luva',[(-.48,0,-.045,.093,.158),(-.454,0,-.045,.094,.158)])
 g.mesh('Bota'+side,knee,True)
torso=pivot('Body',(0,0,.91),root)
g=Geo()
g.loft('forro',[(-.24,0,.012,.278,.195),(-.06,0,0,.236,.176),(.14,0,0,.18,.142),(.34,0,.006,.226,.134),(.49,0,0,.252,.144),(.57,0,.01,.214,.112)],28,.042)
g.loft('couro',[(.06,0,0,.213,.166),(.157,0,0,.196,.161)],24)
for a in [.078,.142]:g.loft('bronze',[(a,0,0,.216,.171),(a+.007,0,0,.217,.171)],24)
g.loft('manto',[(.495,0,0,.32,.201),(.565,0,0,.286,.174),(.609,0,0,.13,.139),(.643,0,0,.102,.105),(.758,0,.012,.148,.15),(.872,0,.02,.128,.139),(.932,0,.026,.078,.106),(.951,0,.025,.036,.052)],28,.038)
g.loft('sombra',[(.603,0,-.129,.06,.041),(.686,0,-.13,.114,.057),(.81,0,-.139,.102,.053),(.867,0,-.13,.05,.038)],18)
for a in [-1,1]:
 g.rod('bronze',(.035*a,-.19,.765),(.067*a,-.183,.77),.008,.005)
 g.rod('couro',(.185*a,-.12,.51),(-.155*a,-.145,.123),.034,.026)
for i in range(85):
 a=i*2.4;x=cos(a);y=sin(a);h=r.uniform(.37,.48)
 g.rod(r.choice(['cinza','cinza','pelo','couro']),(.178*x,.129*y,.592+r.random()*.031),(.343*x,.216*y,h),r.uniform(.031,.051),.004,6)
# Aros, pinos e placa nasal próprios. Não é uma reconstrução.
for a in (-1,1):
 for z,w,y in [(.832,.079,-.17),(.802,.093,-.188),(.742,.086,-.197),(.704,.064,-.181)]:
  g.rod('bronze',(0,y,z-.023),(.94*w*a,y+.016,z+.005),.006,.003,6)
 g.skin('ferro',(a*.024,-.191,.735),(a*.1,-.153,.783),(a*.08,-.171,.689),(a*.015,-.187,.647))
 g.rod('bronze',(a*.096,-.154,.778),(a*.08,-.172,.693),.009,.006)
 for j in range(9):
  t=j/8;g.rod('bronze',(a*(.048+.04*t),-.188+.013*t,.721-.021*t),(a*(.043+.037*t),-.191+.011*t,.706-.032*t),.0023)
g.loft('bronze',[(.702,0,-.202,.015,.021),(.737,0,-.201,.027,.018),(.805,0,-.193,.014,.017),(.84,0,-.18,.026,.014),(.872,0,-.153,.007,.008)],7)
for j in range(22):
 t=j*tau/22;u=(j+1)*tau/22
 for d in [1,.76]:
  g.rod('bronze',(.058*cos(t)*d,-.215,.412+.069*sin(t)*d),(.058*cos(u)*d,-.215,.412+.069*sin(u)*d),.005,n=5)
 if j%3==0:g.rod('osso',(.054*cos(t),-.222,.412+.065*sin(t)),(0,-.227,.412),.004,n=5)
g.rod('bronze',(0,-.227,.412),(0,-.241,.412),.021,.009)
g.mesh('Capuz',torso,True)
g=Geo()
def cloth(u,t,d=0):
 return u*(.253+.111*t),.151+.17*t+.024*sin(14*u+2*t)+.017*sin(u*23)-.087*u*u+d,.49-.807*t-.04*sin(u*4)*t+.1*u*u*t
for j in range(19):
 for i in range(28):
  u=i/14-1;v=u+1/14;t=j/19;w=(j+1)/19
  g.skin('bronze' if j==17 or i in (1,26) else 'manto',cloth(u,t),cloth(v,t),cloth(v,w),cloth(u,w))
for a,c in [((0,.27),(.115,.12)),((.115,.12),(0,-.048)),((0,-.048),(-.115,.12)),((-.115,.12),(0,.27)),((0,.32),(0,-.091)),((-.07,.178),(.07,.062))]:
 def emblem(k):return (k[0],.298-k[1]*.187,k[1])
 g.rod('osso',emblem(a),emblem(c),.009,.006)
cape=g.mesh('Cape',torso,True)
for sign,side in [(-1,'R'),(1,'L')]:
 arm=pivot('Arm'+side,(.255*sign,0,.462),torso)
 g=Geo()
 g.loft('cinza',[(-.328,.056*sign,0,.067,.071),(-.258,.046*sign,.013,.081,.089),(-.084,.036*sign,0,.099,.111),(.014,0,0,.102,.107),(.057,0,0,.073,.078)],16,.048)
 g.mesh('Manga'+side,arm,True)
 elbow=pivot('Elbow'+side,(.052*sign,0,-.294),arm)
 g=Geo()
 g.loft('couro',[(-.267,0,0,.054,.06),(-.11,0,0,.07,.082),(-.044,0,0,.078,.086),(.032,0,0,.063,.069)])
 for z,w in [(-.241,.062),(-.072,.083)]:g.loft('bronze',[(z,0,0,w,w+.005),(z+.026,0,0,w,w+.004)])
 g.loft('luva',[(-.387,0,-.003,.033,.045),(-.348,0,-.01,.055,.062),(-.309,0,-.01,.06,.071),(-.249,0,0,.052,.056)])
 g.mesh('Luva'+side,elbow,True)
 pivot('Hand'+side,(0,0,-.32),elbow)
export(root,'characters/vigia')
def axe():
 g=Geo()
 g.loft('cedro',[(-.224,0,.022,.022,.027),(-.192,0,.022,.024,.029),(.065,0,-.008,.019,.024),(.29,0,-.012,.018,.022),(.49,0,0,.02,.028),(.514,0,0,.021,.031)])
 for z in [-.194,.074,.091,.349,.393,.48]:g.rod('bronze',(0,0,z),(0,0,z+.014),.029)
 rows=[(.067,.466,.394,.026),(0,.496,.387,.038),(-.065,.5,.412,.025),(-.113,.514,.38,.018),(-.164,.54,.304,.013),(-.192,.548,.278,.008),(-.205,.555,.275,.002)]
 for j,((y,h,l,w),(y2,h2,l2,w2)) in enumerate(zip(rows,rows[1:])):
  for a in [-1,1]:
   g.skin('gume' if j==5 else 'ferro',(w*a,y,l),(w*a,y,h),(w2*a,y2,h2),(w2*a,y2,l2))
  for z,k in ((l,l2),(h,h2)):g.skin('ferro',(-w,y,z),(w,y,z),(w2,y2,k),(-w2,y2,k))
  g.rod('bronze',(w+.001,y,.72*h+.28*l),(w2+.001,y2,.72*h2+.28*l2),.004)
 return g.mesh('Machado')
a=axe();export(a,'weapons/machado');a.location.x=2
g=Geo()
for i in range(36):
 u=i*tau/36;v=(i+1)*tau/36
 def rim(t,d,x):return (x,sin(t)*d,cos(t)*d)
 for d,e,x,m in [(.01,.318,.09,'manto' if i//9%2 else 'pinho'),(.311,.338,.094,'bronze'),(.336,.352,.089,'ferro'),(.071,.119,.1,'bronze')]:
  g.skin(m,rim(u,d,x),rim(v,d,x),rim(v,e,x),rim(u,e,x))
 if i%2==0:g.rod('osso',rim(u,.306,.1),rim(u,.307,.109),.009)
g.rod('ferro',(.07,0,0),(.156,0,0),.088,.044,24)
o=g.mesh('Escudo');export(o,'armor/escudo');o.location.x=3
# Longhouse: paredes arqueadas, tesouras, cumeeira, tirantes e neve interrompida.
g=Geo()
for sign in (-1,1):
 def wall(y):return sign*(3.04-.016*y*y)
 for j in range(48):
  y=(j-23.5)*.25; x=wall(y)
  g.rod(r.choice(['breu','cedro','cedro']),(x,y,-.4),(x*.96,y,2.68),.177,.157,7)
  g.rod('breu',(x*1.18,y,2.27),(0,y,5.17-.012*y*y),.22,.223,6)
  g.rod('gelo',(x*1.18,y,2.38+r.random()*.08),(0,y,5.32-.012*y*y),.18,.255,7)
 for i in range(-6,7,2):
  x=wall(i);g.rod('tora',(x*1.4,i,-.3),(x*.98,i,2.77),.167,.13)
 for y in [-6.12,6.12]:
  for i in range(12):
   x=(i+.5)*.224*sign
   g.rod('breu' if i<4 else 'cedro',(x,y,-.3),(x,y,4.92-abs(x)*.78),.175,.15,7)
  g.rod('tora',(sign*3.61,y,2.16),(-sign*1.02,y,5.64),.176,.11)
  g.rod('cedro',(-sign*.95,y,5.58),(-sign*1.24,y,6.14),.155,.037)
  g.rod('tora',(sign*1.04,y*1.035,-.41),(sign*1.04,y*1.035,2.79),.187,.15)
  g.rod('tora',(sign*1.6,y*1.035,2.65),(0,y*1.035,2.65),.119)
  for k in range(3):
   x=(1.44+.24*k)*sign;g.rod('lume',(x,y*1.027,1.08),(x,y*1.027,1.9),.094,.085,4)
  g.rod('bronze',(sign*.14,y*1.028,1.14),(sign*.14,y*1.032,1.14),.064)
g.rod('cedro',(0,-6.8,5.27),(0,6.8,5.27),.174)
o=g.mesh('Casa');export(o,'environments/casa');o.location.x=11
# Picea abies: ramos quebrados em três níveis e camada superior descontínua.
for typ in range(2):
 g=Geo();g.loft('breu',[(-.45,0,0,.258,.251),(1,0,0,.157,.15),(5,0,.01,.082,.076),(8,0,0,.018,.02)],8)
 for i in range(104):
  t=i/104;z=.95+6.98*t;u=i*2.39996+r.uniform(-.24,.24);length=(1-t)**.67*r.uniform(1.08,2.21)+.08
  out=V((cos(u),sin(u),0));side=V((-sin(u),cos(u),0));base=V((0,0,z))
  def branch(t):return base+out*t*length+V((0,0,(.24-.71*t+.44*t*t)*length))
  for j in range(6):
   t=j/6;width=length*(1-t)*.22
   p=branch(t);q=branch((j+1)/6)
   for sg in [-1,1]:
    m=r.choice(['agulha','pinho','musgo']) if typ==0 else 'pinho'
    k=p+side*width*sg+out*length*.26-V((0,0,width*r.uniform(.55,1.7)))
    g.face(m,g.p(p),g.p(q),g.p(k))
    if typ==0 and j<5 and r.random()<.72:g.face('gelo',g.p(p+V((0,0,.014))),g.p(q+V((0,0,.016))),g.p(k.lerp(p,.25)+V((0,0,.022))))
 o=g.mesh('Abeto'+str(typ));export(o,'vegetation/abeto'+str(typ));o.location.x=-6-typ*6
for i in range(3):
 g=Geo();rows=[]
 for z,radius in [(-.55,.72),(-.19,1),(.31,.92),(.68,.68),(.93,.32)]:
  row=[]
  for k in range(11):
   v=tau*k/11;rad=radius*r.uniform(.81,1.17)
   row.append(g.p((rad*cos(v)+z*i*.15,rad*sin(v)*.84,z+r.uniform(-.145,.145))))
  if rows:
   for j in range(11):
    a=rows[-1];g.face('rocha',a[j-1],a[j],row[j]);g.face('rocha',row[j],row[j-1],a[j-1])
  rows.append(row)
 g.face('rocha',*row)
 o=g.mesh('Xisto'+str(i));export(o,'environments/xisto'+str(i));o.location=(i*2-3,5,0)
g=Geo()
for sign in [-1,1]:
 for a,bp,w,d in [((.111,-.003,.83),(.22,.028,.965),.064,.047),((.22,.028,.965),(.295,.075,1.16),.047,.028),((.295,.075,1.16),(.26,.095,1.32),.028,.001),((.22,.028,.965),(.39,.04,1.05),.023,.001),((.275,.062,1.117),(.167,.006,1.222),.021,.001),((.114,-.11,.8),(.037,-.207,.767),.01,.005)]:
  g.rod('eco' if d==.005 else 'osso',(sign*a[0],a[1],a[2]),(sign*bp[0],bp[1],bp[2]),w,d)
for j in range(22):
 t=j*tau/22
 g.rod('ferro',(.27*cos(t),.17*sin(t),.49),(.45*cos(t),.268*sin(t),.31+.084*sin(t*5)),.09,.015,5)
g.rod('eco',(0,-.222,.412),(0,-.25,.412),.034,.016)
o=g.mesh('Coroa');export(o,'creatures/coroa');o.location.x=-2
g=Geo()
for i in range(14):
 u=tau*i/14
 x=.198*cos(u);y=.198*sin(u);z=r.uniform(.1,.28)
 g.rod('musgo',(0,0,.018),(x,y,z),.026,.003,5)
 g.rod('sal' if i%3==0 else 'agulha',(.5*x,.5*y,z*.5),(x*1.41,y*1.41,z*.77),.051,.002,5)
for i in range(5):
 x=r.uniform(-.074,.074);y=r.uniform(-.074,.074)
 g.rod('eco',(x,y,.063),(x,y,r.uniform(.19,.32)),.016,.002,5)
o=g.mesh('Raiz');export(o,'vegetation/raiz');o.location.x=3.6
g=Geo()
for j in range(8):
 x=r.uniform(-.13,.13);y=r.uniform(-.12,.12)
 g.rod('ferro' if j%3!=0 else 'sal',(x,y,-.04),(x*1.45,y*1.6,r.uniform(.11,.24)),.096,.05,6)
g.rod('eco',(.04,0,.13),(-.066,0,.235),.034,.002,6)
o=g.mesh('Ferro');export(o,'environments/ferro');o.location.x=4.3
g=Geo()
for i in range(7):
 u=tau*i/7;x=.064*cos(u);y=.064*sin(u)
 g.rod('lume',(x,y,0),(.03+x*.87,y*.72,r.uniform(.165,.48)),.093,.004,6)
g.rod('ferro',(0,0,-.135),(0,0,.027),.074,.164,11)
for i in range(8):
 u=tau*i/8;x=.139*cos(u);y=.139*sin(u)
 g.rod('breu',(x,y,-.06),(x*1.29,y*1.29,.175),.014,.016,5)
o=g.mesh('Braseiro');export(o,'environments/braseiro');o.location.x=5
b.ops.wm.save_as_mainfile(filepath=str(ROOT/'blender/Salfrio.blend'),compress=True)
