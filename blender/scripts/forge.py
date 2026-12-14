"""Biblioteca de modelagem em metros. Eixo vertical Z, frente -Y."""
import bpy, bmesh, math, random, os, sys, json
from math import sin,cos,pi,tau,sqrt,radians as rad
from mathutils import Vector as V, Euler
from pathlib import Path
root=Path.cwd()
rnd=random.Random(617)
R=rnd.uniform
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
materials={}
def material(key,color,tex='',metal=0.0,glow=0.0):
    m=bpy.data.materials.new(key)
    materials[key]=m
    m.use_nodes=True
    nodes=m.node_tree.nodes
    link=m.node_tree.links.new
    p=nodes.get('Principled BSDF')
    rgba=tuple((int(color[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1,)
    p.inputs['Base Color'].default_value=rgba
    m.diffuse_color=rgba
    p.inputs['Metallic'].default_value=metal
    p.inputs['Roughness'].default_value=.38 if metal else .81
    if glow:
        p.inputs['Emission Color'].default_value=rgba
        p.inputs['Emission Strength'].default_value=glow
    if tex:
        for i,suffix in enumerate(['','_n','_r']):
            t=nodes.new('ShaderNodeTexImage')
            t.location=(-840,420-i*350)
            t.image=bpy.data.images.load(str(root/('assets/textures/'+tex+suffix+'.png')),check_existing=True)
            if suffix:t.image.colorspace_settings.name='Non-Color'
            if i==0:
                # glTF exporter supports Multiply with a color constant.
                mul=nodes.new('ShaderNodeMix')
                mul.location=(-465,410)
                mul.data_type='RGBA'
                mul.blend_type='MULTIPLY'
                mul.inputs[0].default_value=1
                mul.inputs[7].default_value=rgba
                link(t.outputs[0],mul.inputs[6])
                link(mul.outputs[2],p.inputs['Base Color'])
            elif i==1:
                nm=nodes.new('ShaderNodeNormalMap')
                nm.location=(-440,0)
                link(t.outputs[0],nm.inputs[1])
                link(nm.outputs[0],p.inputs['Normal'])
            else:link(t.outputs[0],p.inputs['Roughness'])
for spec in [
 ('basalt','757780','wall'),('limestone','b0adb0','slate'),('carving','8b8881','slate'),('tile','454453','slate'),
 ('street','928f8c','paving'),('earth','77705e','earth'),('wood','704832','bark'),('branch','4f4141','bark'),
 ('grass','77734e','weave'),('moss','737348','slate'),('leaf','ba6433','weave'),('fir','384f4e','weave'),
 ('brass','e1ac60','iron',.68),('steel','8f9fab','iron',.74),('iron','465062','iron',.69),
 ('onyx','262635','slate'),('lining','461827','weave'),('velvet','af2230','weave'),('leather','6a3d30','bark'),
 ('linen','e8c690','weave'),('azure','2e6c72','weave'),('ash','b2a487','slate'),('skin','c68b70'),
 ('brow','312126'),('lips','934f49'),('eyes','99e7f1','',0,.25),('hair','58342b','bark'),('ember','ff6d26','',0,1.42),
 ('soul','70e2f5','',0,1.8),('glass','d95727','',0,1.5),('rune','ffb854','',0,1.21)]:material(*spec)
class Form:
    def __init__(s,name,unit=1):
        s.name=name;s.v=[];s.f=[];s.uv=[];s.mat=[];s.smooth=[];s.groups={};s.bone='';s.u=unit
        s.p=V((0,0,0));s.t=Euler().to_matrix()
    def pivot(s,pos=(0,0,0),ang=(0,0,0)):
        s.p=V(pos);s.t=Euler(ang).to_matrix()
    def pts(s,vs):
        i=len(s.v)
        s.v.extend([s.p+s.t@V(p) for p in vs])
        idx=list(range(i,len(s.v)))
        if s.bone:s.groups.setdefault(s.bone,[]).extend(idx)
        return idx
    def face(s,idx,mat,smooth=False,uv=None):
        if uv is None:
            a,b,c=[s.v[k] for k in idx[:3]]
            normal=(b-a).cross(c-a)
            axes=sorted(range(3),key=lambda k:abs(normal[k]))[:2];axes.sort()
            uv=[tuple(s.v[j][k]/s.u for k in axes) for j in idx]
        s.f.append(idx);s.mat.append(mat);s.smooth.append(smooth);s.uv.extend(uv)
    def bridge(s,rings,m,smooth=True,cap=True,closed=True):
        n=len(rings[0]);d=0
        for a,b in zip(rings,rings[1:]):
            h=(s.v[b[0]]-s.v[a[0]]).length/s.u
            u=0
            for i in range(n if closed else n-1):
                j=(i+1)%n
                w=(s.v[a[i]]-s.v[a[j]]).length/s.u
                s.face([a[i],a[j],b[j],b[i]],m,smooth,[(u,d),(u+w,d),(u+w,d+h),(u,d+h)])
                u+=w
            d+=h
        if cap:
            s.face(rings[0][::-1],m);s.face(rings[-1],m)
    def profile(s,m,center,levels,n=12,fold=0,smooth=True):
        x,y,z=center
        rings=[]
        for lv in levels:
            h,rx,ry=lv[:3]; dy=lv[3] if len(lv)>3 else 0
            rings.append(s.pts([(x+rx*cos(a)*(1+fold*cos(7*a+h)),y+dy+ry*sin(a)*(1+fold*cos(7*a+h)),z+h) for a in [tau*i/n for i in range(n)]]))
        s.bridge(rings,m,smooth)
    def orb(s,m,p,r,n=10,k=6):
        s.profile(m,p,[(r[2]*sin(a),r[0]*cos(a),r[1]*cos(a)) for a in [-1.48+2.96*i/k for i in range(k+1)]],n)
    def tube(s,m,points,radii,n=8,smooth=True):
        ps=list(map(V,points));rings=[]
        for i,p in enumerate(ps):
            axis=(ps[min(len(ps)-1,i+1)]-ps[max(0,i-1)]).normalized()
            if i==0:
                u=axis.cross(V((0,1,0)) if abs(axis.y)<.95 else V((1,0,0))).normalized()
            v=axis.cross(u).normalized();u=v.cross(axis).normalized()
            r=radii[i] if isinstance(radii,(tuple,list)) else radii
            rings.append(s.pts([p+r*(cos(tau*j/n)*u+sin(tau*j/n)*v) for j in range(n)]))
        s.bridge(rings,m,smooth)
    def block(s,m,p,size,b=.04):
        x,y,z=p;w,d,h=[k/2 for k in size];b=min(w*.32,d*.32,h*.35,b)
        rings=[]
        for a,c in [(-h,b),(-h+b,0),(h-b,0),(h,b)]:
            X=w-c;Y=d-c
            rings.append(s.pts([(x+u,y+v,z+a) for u,v in [(X-b,Y),(-X+b,Y),(-X,Y-b),(-X,-Y+b),(-X+b,-Y),(X-b,-Y),(X,-Y+b),(X,Y-b)]]))
        s.bridge(rings,m,False)
    def prism(s,m,coords,y,d):
        s.bridge([s.pts([(x,y+j*d/2,z) for x,z in coords]) for j in [-1,1]],m,False)
    def ring(s,m,p,r,b,n=20):
        x,y,z=p
        s.tube(m,[(x+cos(a)*r,y,z+sin(a)*r) for a in [i*tau/n for i in range(n+1)]],b,6)
    def finish(s,rig=None):
        me=bpy.data.meshes.new(s.name)
        me.from_pydata(s.v,[],s.f);me.update()
        names=list(dict.fromkeys(s.mat))
        for a in names:me.materials.append(materials[a])
        for i,f in enumerate(me.polygons):f.material_index=names.index(s.mat[i]);f.use_smooth=s.smooth[i]
        uv=me.uv_layers.new()
        for i,coord in enumerate(s.uv):uv.data[i].uv=coord
        bm=bmesh.new();bm.from_mesh(me)
        bad=[f for f in bm.faces if f.calc_area()<1e-11]
        if bad:bmesh.ops.delete(bm,geom=bad,context='FACES')
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
        bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
        bm.to_mesh(me);bm.free()
        assert not me.validate(verbose=True),s.name
        ob=bpy.data.objects.new(s.name,me)
        bpy.context.collection.objects.link(ob)
        if rig:
            ob.parent=rig
            for k,idx in s.groups.items():ob.vertex_groups.new(name=k).add(idx,1.0,'REPLACE')
            mod=ob.modifiers.new('Pele','ARMATURE');mod.object=rig
        return ob
def write(name,folder,anim=False):
    bpy.ops.object.select_all(action='SELECT')
    results={}
    for ob in bpy.context.scene.objects:
        if ob.type!='MESH':continue
        me=ob.data
        assert all(math.isfinite(x) for v in me.vertices for x in v.co)
        assert len(me.uv_layers) and len(me.polygons)>0
        assert not anim or all(len(v.groups) for v in me.vertices)
        results[ob.name]=[len(me.vertices),len(me.loop_triangles),[round(x,3) for x in ob.dimensions]]
    (root/('documentation/'+name+'.json')).write_text(json.dumps(results,indent=1))
    bpy.ops.file.pack_all()
    bpy.ops.wm.save_as_mainfile(filepath=str(root/('blender/source_models/'+name+'.blend')))
    bpy.ops.export_scene.gltf(filepath=str(root/('assets/'+folder+'/'+name+'.glb')),export_format='GLB',export_animations=anim,export_animation_mode='ACTIONS',export_anim_single_armature=True,export_force_sampling=True,export_optimize_animation_size=True,export_yup=True,export_tangents=True)
