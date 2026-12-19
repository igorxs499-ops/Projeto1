"""Deriva a cena de jogo da maquete Blender de Salfrio. Execute com Blender 4.3."""
from array import array
from pathlib import Path
from collections import defaultdict
from math import atan2, ceil, cos, floor, hypot, radians, sin, tau
from random import Random
import json
import sys
import bpy
import bmesh
from mathutils import Matrix, Vector

PROJECT=Path(__file__).resolve().parents[2]
WORK=PROJECT.parent/"work"
OUT=PROJECT/"assets/environments/salfrio"
sys.path[:0]=[str(WORK/"salfrio-v2"),str(WORK/"vilarejo")]
from geometria import Mesh, MAT, group, anchor
import arquitetura as arc
import infraestrutura as infra
from integrar import terrain_height, ground, shore, used, vec3

MAPS=("timber","floor","plaster","reed","turf","soil","stone","cloth")
layout=json.loads((OUT/"implantacao.json").read_text())
heights=array("f")
heights.frombytes((OUT/"relevo.bin").read_bytes())

def physical_ground(x,y):
    u=max(0,min(167.999,x+84)); v=max(0,min(119.999,y+42))
    i=int(u); j=int(v)
    u-=i; v-=j
    a=heights[j*169+i]; b=heights[j*169+i+1]
    c=heights[(j+1)*169+i]; d=heights[(j+1)*169+i+1]
    return a*(1-u)*(1-v)+b*u*(1-v)+c*(1-u)*v+d*u*v

# O terreno físico da versão anterior permanece como base.
boxes=[]; portals=[]; flames=[]; examples=[]; roofs=[]; ramp_objects=[]
material_cache={}
cur_matrix=Matrix.Identity(4)
cur_kind=""
extra=group("Acessos e colisores de jogo",bpy.context.scene.collection)

def box(point,size,angle=0,pitch=0,category="",label=""):
    if min(size)<=.005: return
    p=vec3(point)
    xs,ys,zs=size
    boxes.append([*p,round(xs,4),round(zs,4),round(ys,4),round(angle,5),round(pitch,5),category])
    if label:
        examples.append([label,p])

def local(p,sz,angle=0,pitch=0,kind="",label=""):
    heading=atan2(cur_matrix[1][0],cur_matrix[0][0])
    box(cur_matrix@Vector(p),sz,angle+heading,pitch,kind,label)

def bezier_wall(h,side):
    A=h.length/2
    for n in range(5):
        x1=-A+h.length*n/5
        x2=-A+h.length*(n+1)/5
        y1=side*arc.width(h,x1)
        y2=side*arc.width(h,x2)
        local(((x1+x2)/2,(y1+y2)/2,h.wall*.47),(hypot(x2-x1,y2-y1)+.049,.21,h.wall+.23),
              atan2(y2-y1,x2-x1),kind="Paredes")

def access(h,side):
    length=h.length/2
    w,ht=arc.opening(h)
    edge=arc.width(h,length)
    for sign in [-1,1]:
        lo=w/2-.016
        local((side*length,sign*(lo+edge)*.5,h.wall*.46),(.24,edge-lo+.068,h.wall+.24),kind="Batentes")
    local((side*length,0,arc.sill(h)+ht+.23),(.26,w,.46),kind="Lintéis")
    ramp_len=2.79 if h.use=="barn" else (1.66 if h.use=="store" else 1.32)
    inner=side*(length+.48 if h.use=="barn" else length-.23)
    floor_z=arc.sill(h)+(0.020 if h.use not in ("stable","barn","smith","boat") else .008)
    original=cur_matrix.translation.z
    while True:
        outer=side*(length+ramp_len)
        ground_point=cur_matrix@Vector((outer,0,0))
        outer_z=physical_ground(ground_point.x,ground_point.y)-original-.027
        if h.use=="barn":
            break
        if h.use=="boat":
            outer_z=.90-original
            break
        if abs(floor_z-outer_z)/(ramp_len+.2)<.34 or ramp_len>=4.1:
            break
        ramp_len+=.39
    # A primeira tábua fica rente ao terreno físico e a última sobrepõe o piso.
    span=abs(outer-inner)
    ramp_width=w-.047
    g=Mesh()
    local(((inner+outer)/2,0,(floor_z+outer_z)/2-.067),
          (hypot(span,floor_z-outer_z)+.055,ramp_width,.136),pitch=0,kind="Acessos")
    boxes[-1].append(round(atan2((floor_z-outer_z)*side,span),5))
    for i in range(12):
        t=(i+.5)/12
        u=inner+(outer-inner)*t
        z=floor_z+(outer_z-floor_z)*t-.041
        g.timber((u,-ramp_width*.5,z),(u,ramp_width*.5,z+.001),span/12*.996,.086,
                 "floor" if i%3 else "oak",twist=i)
    if h.use=="barn":
        # A rampa nivela antes do batente. A cápsula cruza o piso sem tocar a face da soleira.
        u=side*(length-.065)
        local((u,0,floor_z-.068),(1.14,ramp_width,.136),kind="Patamar superior")
        g.box((u,0,floor_z-.060),(1.14,ramp_width,.12),"floor")
        u=outer+side*.27
        top=outer_z+.042
        local((u,0,top-.056),(.63,ramp_width+.24,.114),kind="Patamar do celeiro")
        g.box((u,0,top-.055),(.63,ramp_width+.24,.11),"floor")
        for sign in (-1,1):
            y=sign*(ramp_width/2+.087)
            # Deixa livre a faixa que a cápsula usa para virar a partir do patamar lateral.
            rail_t=.56 if sign==1 else .90
            end_x=inner+(outer-inner)*rail_t
            end_z=floor_z+(outer_z-floor_z)*rail_t
            for t in (.08,rail_t*.54,rail_t):
                x=inner+(outer-inner)*t
                z=floor_z+(outer_z-floor_z)*t
                g.timber((x,y,z-.08),(x,y,z+.93),.09,.10,"oak")
            g.timber((inner,y,floor_z+.89),(end_x,y,end_z+.89),.11,.11,"oak")
            side_height=(floor_z+end_z)*.5+.53
            local(((inner+end_x)/2,y,side_height),(hypot(end_x-inner,floor_z-end_z),.102,.71),kind="Corrimão")
            boxes[-1].append(round(atan2((floor_z-outer_z)*side,span),5))
    mesh=g.make("Soleira · "+h.name,extra)
    mesh.matrix_world=cur_matrix
    mesh["Edificio"]=h.name
    ramp_objects.append(mesh)
    in_pos=cur_matrix@Vector((side*(length-.80),0,floor_z+.014))
    out_pos=cur_matrix@Vector((outer+side*.43,0,outer_z+.045))
    portals.append([h.name,side,vec3(out_pos),vec3(in_pos),vec3(cur_matrix@Vector((side*length,0,floor_z)))])
    if h.use=="barn":
        # O acesso contorna a casa vizinha e vira no patamar antes de subir.
        x=outer+side*.14
        reach=2.60
        arrival=cur_matrix@Vector((x,reach,0))
        top=physical_ground(arrival.x,arrival.y)-original+.018
        base=outer_z+.035
        approach=Mesh()
        for i in range(13):
            f=(i+.5)/13
            y=reach*f
            z=base+(top-base)*f-.036
            approach.timber((x-.74,y,z),(x+.74,y,z),reach/13*.99,.075,"floor",twist=i)
        walk=approach.make("Patamar lateral do celeiro",extra)
        walk.matrix_world=cur_matrix
        walk["Edificio"]=h.name
        ramp_objects.append(walk)
        local((x,reach/2,(base+top)/2-.052),(hypot(reach,top-base)+.20,1.48,.110),tau/4,
              kind="Passagem lateral do celeiro")
        boxes[-1].append(round(atan2(base-top,reach),5))
        portals[-1][2]=vec3(cur_matrix@Vector((x,reach+.16,top+.036)))
        portals[-1].append([vec3(cur_matrix@Vector((x,.12,base+.012)))])
    if h.use=="boat":
        # Passadiço aberto ao lado da casa dos barcos, sobre a faixa molhada.
        point=cur_matrix@Vector((outer+side*.65,0,outer_z))
        out_dir=(cur_matrix.to_3x3()@Vector((side,0,0))).normalized()
        elbow=point+out_dir*.96
        shoreward=Vector((-11.9,-23.0,physical_ground(-11.9,-23.0)+.025))
        landing=Vector((-11.94,elbow.y,.90))
        for u,v in [(ground_point,elbow),(elbow,landing),(landing,shoreward)]:
            u=u.copy(); v=v.copy()
            if (u-ground_point).length<.001: u.z=.90
            dist=hypot(v.x-u.x,v.y-u.y)
            angle=atan2(v.y-u.y,v.x-u.x)
            center=(u+v)*.5
            box(center-Vector((0,0,.070)),(dist+1.15,1.62,.143),angle,category="Passadiço")
            boxes[-1].append(round(atan2(u.z-v.z,dist),5))
            direction=(v-u).normalized()
            cross=Vector((-direction.y,direction.x,0)).normalized()
            step=max(2,ceil(dist/.21))
            dock=Mesh()
            for j in range(step):
                mid=u.lerp(v,(j+.5)/step)-Vector((0,0,.035))
                dock.timber(mid-cross*.865,mid+cross*.865,dist/step*.98,.072,"lichen" if j%4==0 else "oak",twist=j)
            obj=dock.make("Passadiço de Salfrio",extra)
            obj["Edificio"]=h.name
            ramp_objects.append(obj)
        portals[-1][2]=vec3(point+Vector((0,0,.01)))
    if h.use!="boat":
        # Folha na posição aberta, alinhada ao pivô e com espessura própria.
        name=h.name
        coll=bpy.data.collections.get(name)
        for leaf in coll.objects:
            if leaf.type=="EMPTY" and leaf.name.startswith("Folha da porta"):
                hinged_side=1 if leaf.location.x>0 else -1
                if hinged_side!=side: continue
                leaf.rotation_euler.z=radians(-171*side)
                d=Vector((-sin(leaf.rotation_euler.z),cos(leaf.rotation_euler.z),0))
                pos=leaf.location+d*(w-.089)*.5+Vector((0,0,ht*.5))
                local(pos,(.092,w-.085,ht-.091),leaf.rotation_euler.z,kind="Portas")

table_base=arc.table
barrel_base=arc.barrel
fire_base=arc.fire
fence_base=infra.fence
awning_base=infra.awning
box_base=Mesh.box
span_base=Mesh.span
def table(g,x,y,z,l,w,h=.76,style="oak"):
    local((x,y,z+h*.54),(l-.015,w-.015,h+.034),kind="Móveis",label=cur_kind+" · móvel" if len(examples)<15 else "")
    return table_base(g,x,y,z,l,w,h,style)
def barrel(g,p,r=.30,ht=.75):
    x,y,z=p
    local((x,y,z+ht/2),(r*1.86,r*1.86,ht),kind="Barricas")
    return barrel_base(g,p,r,ht)
def fire(g,p,rng,size=1):
    flames.append([*vec3(cur_matrix@Vector(p)),size,cur_kind])
    return fire_base(g,p,rng,size)
def fence(g,a,b,rng,style="wattle",ht=1.02):
    x,y=a;u,v=b
    span=hypot(u-x,v-y)
    count=max(1,ceil(span/1.47))
    angle=atan2(v-y,u-x)
    for i in range(count):
        t=(i+.5)/count
        xx=x+(u-x)*t; yy=y+(v-y)*t
        local((xx,yy,ground(xx,yy)+ht*.47),(span/count+.04,.20,ht*1.04),angle,kind="Cercas")
    return fence_base(g,a,b,rng,style,ht)
def awning(g,p,w,d,k,rng):
    for sign in [-1,1]:
        for row in [0,1]:
            x,y=p[0]+sign*w/2,p[1]+row*d
            z=ground(x,y)
            ht=p[2]+row*.32-z
            local((x,y,z+.5*ht),(.15,.15,ht),kind="Postes")
    return awning_base(g,p,w,d,k,rng)
def mesh_box(g,p,s,k,yaw=0):
    if cur_kind and k in ("oak","iron","soil","ash") and min(s[:2])>=.34 and .12<=s[2]<=1.4:
        local(p,s,yaw,kind="Caixas e estruturas")
    return box_base(g,p,s,k,yaw)
def mesh_span(g,a,b,rad,k,w=None,taper=1.,n=8,twist=0,grain=1.,dim=False):
    a,b=Vector(a),Vector(b)
    axis=b-a
    sx,sy=rad*2,(w if w is not None else rad)*2
    if (cur_kind.startswith(("Casa","Salão","Oficina","Despensa","Armazém","Estábulo","Celeiro","Galpão"))
        and k in ("dark","turn") and axis.z>1.02 and hypot(axis.x,axis.y)<.26 and sx>=.13 and a.z<.45):
        local((a+b)*.5,(sx,sy,axis.z),kind="Pilares")
    return span_base(g,a,b,rad,k,w,taper,n,twist,grain,dim)

def mats():
    # Reutiliza o material já texturizado das estruturas na maquete.
    for key,title in [("floor","Piso de tábuas largas"),("oak","Carvalho cinzento envelhecido"),
                      ("turf","Cobertura de turfa"),("dark","Madeira alcatroada e escoras"),
                      ("lichen","Tábuas úmidas"),("plaster","Barro e cal desgastados")]:
        MAT[key]=bpy.data.materials[title]
    # Adiciona os códigos usados pelos geradores sem criar cópias na cena de jogo.
    import materiais
    old=materiais.pbr
    def reuse(key,title,*args,**kw):
        if (m:=bpy.data.materials.get(title)) is not None:
            MAT[key]=m
            return m
        return old(key,title,*args,**kw)
    materiais.pbr=reuse
    materiais.init_materials()
    materiais.pbr=old

def architectural_collision():
    global cur_matrix,cur_kind
    arc.table=infra.table=table
    arc.barrel=infra.barrel=barrel
    arc.fire=infra.fire=fire
    infra.awning=awning
    infra.fence=fence
    Mesh.box=mesh_box
    Mesh.span=mesh_span
    temp=group("Auditoria de volumes",extra)
    roots={}
    for h in arc.HOUSES:
        c=bpy.data.collections[h.name]
        parent=next(o for o in c.objects if o.type=="EMPTY" and o.name==h.name)
        roots[h.name]=parent
        cur_matrix=parent.matrix_world.copy()
        cur_kind=h.name
        A=h.length/2
        portal_side=-1 if h.x>0 or h.use=="boat" else 1
        for side in [-1,1]:
            bezier_wall(h,side)
            if side==portal_side or h.use=="hall":
                access(h,side)
            else:
                local((side*A,0,h.wall*.48),(.25,arc.width(h,A)*2,h.wall+.24),kind="Paredes")
        slab_y=arc.sill(h)-.065
        local((0,0,slab_y),(h.length-.059,2*arc.width(h,A)-.08,.14),kind="Pisos")
        for side in [-1,1]:
            for i in range(4):
                x0=-A-.25+(h.length+.5)*i/4
                x1=-A-.25+(h.length+.5)*(i+1)/4
                corners=[arc.roof_point(h,x0,0,side),arc.roof_point(h,x0,1,side),
                         arc.roof_point(h,x1,1,side),arc.roof_point(h,x1,0,side)]
                roofs.append([vec3(cur_matrix@Vector(p)) for p in corners])
        arc.furnish(h,temp,Random(h.seed*31+138),parent)
    cur_matrix=Matrix.Identity(4)
    cur_kind="Mercado"
    infra.market(temp)
    local((3.66,4.06,ground(3.66,4.06)+.26),(1.46,1.46,.62),kind="Poço",label="Poço")
    local((-.42,1.5,ground(-.42,1.5)+.13),(1.32,1.14,.32),kind="Fogueira",label="Fogueira")
    for x,y in [(-5.60,3.68),(2.20,-8.98),(4.98,-21.02),(-3.30,35.72),(11.16,7.00),(-3.45,7.1),(-3.5,11.6),(7.1,8.2)]:
        local((x,y,ground(x,y)+1.10),(.16,.16,2.2),kind="Postes")
    cur_kind="Quintais"
    infra.homesteads(temp)
    cur_kind="Cais"
    infra.dock(temp)
    cur_kind=""
    # Mantém os volumes anteriormente validados do piso do cais e da paliçada.
    for row in layout["collisions"][86:]:
        if len(row)>7:
            boxes.append(row+["Rampa do cais"])
        elif row[1]<1.25 and row[2]>21 or row[2]<-28:
            boxes.append(row+[0.0,"Píeres e paliçada"])
    for o in list(temp.all_objects):
        bpy.data.objects.remove(o,do_unlink=True)
    bpy.data.collections.remove(temp)
    bpy.context.view_layer.update()
    return roots

def rock_and_boat_collisions():
    for obj in bpy.context.scene.objects:
        if obj.type!="MESH": continue
        if obj.name.startswith("Seixos"):
            graph=defaultdict(list)
            for edge in obj.data.edges:
                a,b=edge.vertices
                graph[a].append(b); graph[b].append(a)
            seen=set()
            for head in graph:
                if head in seen: continue
                todo=[head]; verts=[]
                while todo:
                    i=todo.pop()
                    if i in seen: continue
                    seen.add(i); verts.append(obj.data.vertices[i].co)
                    todo.extend(graph[i])
                mn=[min(v[j] for v in verts) for j in range(3)]
                mx=[max(v[j] for v in verts) for j in range(3)]
                size=[mx[j]-mn[j] for j in range(3)]
                if max(size[:2])>.75 and size[2]>.26:
                    p=obj.matrix_world@Vector([(a+b)*.5 for a,b in zip(mn,mx)])
                    box(p,tuple(q*.81 for q in size),category="Afloramentos")
        elif obj.name.startswith("Barco de tábuas"):
            # Contorna a borda do casco com segmentos que deixam a embarcação oca.
            length=max(v.co.x for v in obj.data.vertices)-min(v.co.x for v in obj.data.vertices)
            for side in (-1,1):
                def rim(t):
                    k=2*t-1
                    return Vector((length*k/2,side*length*.115*max(.001,1-k*k)**.61,.26+.64*abs(k)**4.3))
                for i in range(12):
                    a=rim(i/12); b=rim((i+1)/12)
                    d=b-a
                    world=obj.matrix_world@((a+b)/2-Vector((0,0,.17)))
                    box(world,(hypot(d.x,d.y)+.065,.18,.57),atan2(d.y,d.x)+obj.rotation_euler.z,category="Cascos")
            for i in range(6):
                x=length*((i+.5)/6-.5)*.86
                width=length*.12*(1-.68*(abs(x)/max(length/2,.01))**2)
                box(obj.matrix_world@Vector((x,0,-.274)),(length*.149,width,.12),obj.rotation_euler.z,category="Piso do barco")

def mat_info(material):
    if material in material_cache: return material_cache[material]
    flat=tuple(material.diffuse_color)[:3]
    slot=8
    if material.use_nodes:
        tex=[n.image.name for n in material.node_tree.nodes if n.type=="TEX_IMAGE" and n.image and "-cor." in n.image.name]
        if tex and tex[0].split("-")[0] in MAPS:
            slot=MAPS.index(tex[0].split("-")[0])
            flat=next((tuple(n.inputs[2].default_value)[:3] for n in material.node_tree.nodes if n.type=="MIX_RGB" and n.blend_type=="MULTIPLY"),(1,1,1))
    material_cache[material]=(slot,flat)
    return slot,flat

def batch(roots):
    batches={}
    bcoll=group("Malhas de jogo · lotes",extra)
    material=bpy.data.materials.new("Atlas Salfrio")
    material.use_nodes=True
    source=[]
    for i,h in enumerate(arc.HOUSES):
        c=bpy.data.collections[h.name]
        for o in c.objects:
            if o.type != "MESH": continue
            label="Interior" if o.name.startswith("Piso, estrutura") else "Exterior"
            source.append((o,f"{label}_{i:02}"))
    for o in ramp_objects:
        source.append((o,f"Exterior_{next(i for i,h in enumerate(arc.HOUSES) if h.name==o["Edificio"]):02}"))
    for c in bpy.context.scene.collection.children:
        if c.name.startswith(("03","04")):
            source.extend((o,"") for o in c.objects if o.type=="MESH")
    source.extend((o,"") for o in bpy.context.scene.objects if o.type=="MESH" and o.name.startswith("Seixos"))
    before=0
    for obj,label in source:
        m=obj.data; m.calc_loop_triangles()
        before+=len(m.loop_triangles)
        # A decimação mantém o UV das peças, recebendo a classificação depois.
        ratio=.62 if obj.name.startswith("Piso, estrutura") else (.72 if obj.name.startswith(("Cobertura","Mercado","Currais")) else 1.)
        if ratio<1:
            holder=obj.copy(); holder.data=obj.data.copy()
            bcoll.objects.link(holder)
            holder.matrix_world=obj.matrix_world
            dec=holder.modifiers.new("Simplificação para Android","DECIMATE")
            dec.ratio=ratio
            bpy.context.view_layer.update()
            dep=bpy.context.evaluated_depsgraph_get()
            evaluated=holder.evaluated_get(dep)
            m=evaluated.to_mesh(preserve_all_data_layers=True,depsgraph=dep)
            m.calc_loop_triangles()
        transform=obj.matrix_world
        verts=[transform@v.co for v in m.vertices]
        uv_map=m.uv_layers.active.data
        normals=m.corner_normals
        inverse=transform.to_3x3().inverted().transposed()
        for tri in m.loop_triangles:
            mat=m.materials[tri.material_index]
            if mat.name.startswith(("Brasas e","Chamas de")): continue
            slot,tint=mat_info(mat)
            if label:
                key=label
            else:
                p=sum((verts[i] for i in tri.vertices),Vector())/3
                key=f"Setor_{floor(p.x/12)}_{floor(p.y/12)}"
            if key not in batches:
                batches[key]=([],[],[],[],[],{})
            points,faces,uvs,tints,ns,reindex=batches[key]
            face=[]
            for vi,li in zip(tri.vertices,tri.loops):
                uv=tuple(uv_map[li].uv)
                n=(inverse@normals[li].vector).normalized()
                signature=(tuple(verts[vi]),uv,slot,tint,tuple(n))
                if signature not in reindex:
                    reindex[signature]=len(points)
                    points.append(verts[vi]); ns.append(n)
                face.append(reindex[signature])
                uvs.append((uv,( (slot+.5)/16,.5)))
                tints.append((*tint,1))
            faces.append(tuple(face))
        if ratio<1:
            evaluated.to_mesh_clear()
            bpy.data.objects.remove(holder,do_unlink=True)
    all_new=[]
    for name,(verts,faces,uvs,colors,normals,_) in batches.items():
        origin=sum(verts,Vector())/len(verts)
        m=bpy.data.meshes.new(name)
        m.from_pydata([v-origin for v in verts],[],faces)
        m.materials.append(material)
        uv0=m.uv_layers.new(name="Repetição"); uv1=m.uv_layers.new(name="Célula do atlas")
        uv0.data.foreach_set("uv",[v for pair in uvs for v in pair[0]])
        uv1.data.foreach_set("uv",[v for pair in uvs for v in pair[1]])
        m.uv_layers.active_index=0
        vc=m.color_attributes.new(name="Tintura",type="FLOAT_COLOR",domain="CORNER")
        m.color_attributes.active_color=vc
        vc.data.foreach_set("color",[v for col in colors for v in col])
        m.polygons.foreach_set("use_smooth",[True]*len(faces))
        m.normals_split_custom_set_from_vertices(normals)
        m.update()
        o=bpy.data.objects.new(name,m); o.location=origin
        bcoll.objects.link(o); all_new.append(o)
    bpy.ops.object.select_all(action="DESELECT")
    for o in all_new: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT/"lotes/Lotes.glb"),use_selection=True,export_format="GLB",
                             export_vertex_color="ACTIVE",export_animations=False,export_materials="EXPORT")
    return {"triangulos_originais":before,"triangulos_agrupados":sum(len(o.data.polygons) for o in all_new),"lotes":len(all_new)}

mats()
for o in bpy.context.scene.objects:
    if o.name.startswith("Barco de tábuas") and o.location.x<-12:
        x=-23.15; y=shore(x)+.61
        o.location=(x,y,ground(x,y)+.54)
bpy.context.view_layer.update()
roots=architectural_collision()
rock_and_boat_collisions()
stats=batch(roots)
payload={"boxes":boxes,"portals":portals,"flames":flames,"roofs":roofs,"examples":examples,"stats":stats}
(OUT/"lotes/cenario.json").write_text(json.dumps(payload,ensure_ascii=False,separators=(",",":")),encoding="utf8")
print("CENARIO",stats,len(boxes),len(portals),len(flames),flush=True)
