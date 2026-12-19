"""Cena Blender editável da fogueira e sequência volumétrica para atlas."""
from math import sin, cos, pi, tau
from pathlib import Path
from random import Random
import sys
import bpy
from mathutils import Vector

PROJECT=Path(__file__).resolve().parents[2]
WORK=PROJECT.parent/"work"/"salfrio-v3"
OUTPUT=PROJECT.parent/"output"/"salfrio-otimizado"
FRAMES=WORK/"fogo"
FRAMES.mkdir(parents=True,exist_ok=True)

def simple(name,color,rough=.9):
    m=bpy.data.materials.new(name)
    m.diffuse_color=(*color,1)
    m.use_nodes=True
    p=m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value=(*color,1)
    p.inputs["Roughness"].default_value=rough
    return m

def volume():
    material=bpy.data.materials.new("Combustão · temperatura, vórtices e dissipação")
    material.use_nodes=True
    n=material.node_tree.nodes
    links=material.node_tree.links
    n.clear()
    def wire(value,socket):
        if isinstance(value,bpy.types.NodeSocket): links.new(value,socket)
        else: socket.default_value=value
    def op(kind,a,b=0,name=None):
        node=n.new("ShaderNodeMath")
        node.operation=kind
        if name: node.label=name
        wire(a,node.inputs[0]); wire(b,node.inputs[1])
        return node.outputs[0]
    def data(kind,name):
        node=n.new(kind); node.label=name; return node
    def val(name,fn):
        node=data("ShaderNodeValue",name)
        out=node.outputs[0]
        for frame in range(1,98,3):
            out.default_value=fn(tau*(frame-1)/96)
            out.keyframe_insert("default_value",frame=frame)
        return out
    p=data("ShaderNodeTexCoord","Volume normalizado")
    sep=data("ShaderNodeSeparateXYZ","Posição das línguas")
    wire(p.outputs["Generated"],sep.inputs[0])
    x,y,z=sep.outputs[:]
    wind=val("Oscilação lateral cíclica",lambda a:.052*sin(a*3)+.023*cos(a*7))
    flow=val("Vórtices · ascensão",lambda a:1.76+.64*sin(a*3)+.24*cos(a*8))
    lift=val("Tiragem a partir das brasas",lambda a:.81+.13*sin(a*5)+.065*cos(a*9))
    phase=val("Ondas térmicas",lambda a:sin(a)*.92)
    def combine(x,y,z):
        n3=data("ShaderNodeCombineXYZ","Domínio advectado")
        for value,socket in zip((x,y,z),n3.inputs): wire(value,socket)
        return n3.outputs[0]
    shifted=combine(op("ADD",x,op("MULTIPLY",z,wind)),y,op("SUBTRACT",op("MULTIPLY",z,1.33),flow))
    noise=data("ShaderNodeTexNoise","Turbulência multicamada")
    noise.noise_dimensions="4D"
    for key,value in [("Vector",shifted),("Scale",6.1),("Detail",3.6),("Roughness",.64),("Distortion",.38),("W",phase)]:
        wire(value,noise.inputs[key])
    n0=noise.outputs["Fac"]
    noise2=data("ShaderNodeTexNoise","Rasgos finos na frente quente")
    for key,value in [("Vector",shifted),("Scale",19.8),("Detail",1.5),("Roughness",.59)]:
        wire(value,noise2.inputs[key])
    fine=noise2.outputs["Fac"]
    def radius(px,py,cx,cy,y_scale):
        dx=op("SUBTRACT",px,cx)
        dy=op("MULTIPLY",op("SUBTRACT",py,cy),y_scale)
        return op("SQRT",op("ADD",op("MULTIPLY",dx,dx),op("MULTIPLY",dy,dy)))
    # Duas frentes periféricas e uma língua central alta, com fases diferentes.
    main=0.
    for i,(cx,cy,width,height) in enumerate(((.50,.48,.236,.55),(.28,.54,.145,.40),(.69,.48,.139,.47),(.52,.66,.145,.35))):
        phase_offset=val(f"Língua {i+1} · impulso",lambda a,i=i:1+.18*sin(a*(4+i)+i*2.3)+.08*cos(a*9-i))
        twist=op("MULTIPLY",op("SUBTRACT",n0,.50),op("MULTIPLY",z,.73+i*.12))
        center=op("ADD",op("ADD",cx,twist),op("MULTIPLY",z,wind))
        dist=radius(x,y,center,cy,1.3)
        zz=op("DIVIDE",z,op("MULTIPLY",height,op("MULTIPLY",lift,phase_offset)))
        width_now=op("MULTIPLY",width,op("MAXIMUM",.02,op("SUBTRACT",1.0,op("POWER",zz,1.31))))
        edge=op("SUBTRACT",width_now,dist)
        teeth=op("ADD",op("MULTIPLY",op("SUBTRACT",n0,.46),.079),
                 op("MULTIPLY",op("SUBTRACT",fine,.52),.071))
        flame=op("MAXIMUM",0.,op("MULTIPLY",op("ADD",edge,teeth),9.))
        fade=op("MINIMUM",1.,op("MULTIPLY",op("MAXIMUM",0.,op("SUBTRACT",1.11,zz)),3.4))
        main=op("MAXIMUM",main,op("MULTIPLY",flame,fade))
    profile=op("MULTIPLY",main,op("MINIMUM",1.,op("MULTIPLY",z,178.)))
    cool=op("MAXIMUM",0.,op("SUBTRACT",1.,op("MULTIPLY",z,1.73)))
    heat=op("ADD",op("MULTIPLY",profile,.68),op("MULTIPLY",cool,.27))
    ramp=data("ShaderNodeValToRGB","Temperatura · brasa, laranja, âmbar, branco")
    wire(heat,ramp.inputs[0])
    dark=ramp.color_ramp.elements[0]
    dark.position=.04; dark.color=(.10,.002,.00008,1)
    bright=ramp.color_ramp.elements[1]
    bright.position=.94; bright.color=(1,.91,.66,1)
    for t,c in [(.19,(.85,.019,.0006)),(.34,(1,.113,.004)),(.59,(1,.41,.037)),(.76,(1,.68,.21))]:
        ramp.color_ramp.elements.new(t).color=(*c,1)
    smoke_r=radius(x,y,op("ADD",.52,op("MULTIPLY",z,op("MULTIPLY",wind,2.1))),.53,1.0)
    smoke=op("MAXIMUM",0.,op("SUBTRACT",op("ADD",.108,op("MULTIPLY",z,.21)),smoke_r))
    smoke=op("MULTIPLY",smoke,op("MAXIMUM",.0,op("SUBTRACT",n0,.32)))
    smoke=op("MULTIPLY",smoke,op("MINIMUM",1.,op("MULTIPLY",op("MAXIMUM",0.,op("SUBTRACT",z,.17)),6)))
    smoke=op("MULTIPLY",smoke,op("POWER",op("SUBTRACT",1,z),1.5))
    v=data("ShaderNodeVolumePrincipled","Gás luminoso e fumaça")
    wire(op("ADD",op("MULTIPLY",profile,2.12),op("MULTIPLY",smoke,4.1)),v.inputs["Density"])
    wire(ramp.outputs[0],v.inputs["Emission Color"])
    wire(op("MULTIPLY",op("POWER",profile,1.62),33.0),v.inputs["Emission Strength"])
    v.inputs["Color"].default_value=(.30,.29,.27,1)
    v.inputs["Anisotropy"].default_value=.23
    out=data("ShaderNodeOutputMaterial","Superfície volumétrica")
    links.new(v.outputs["Volume"],out.inputs["Volume"])
    return material

def aim(o,point):
    o.rotation_euler=(Vector(point)-o.location).to_track_quat("-Z","Y").to_euler()

def create():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version=0
    s=bpy.context.scene
    s.name="Salfrio · Fogo de troncos"
    s.unit_settings.system="METRIC"
    s.frame_start=1; s.frame_end=96; s.render.fps=24
    s.render.engine="CYCLES"
    s.cycles.samples=14
    s.cycles.use_denoising=False
    s.cycles.volume_step_rate=.6
    s.cycles.volume_preview_step_rate=1.2
    s.cycles.volume_max_steps=512
    s.cycles.max_bounces=3
    s.view_settings.view_transform="AgX"
    bpy.ops.mesh.primitive_cube_add(size=1,location=(0,0,.76))
    cloud=bpy.context.object
    cloud.name="Fogo, fumaça e turbulência · 96 quadros"
    cloud.dimensions=(1.62,1.34,1.52)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    cloud.data.materials.append(volume())
    # Brasas independentes. Ambas as velocidades e a cor são animadas em função do tempo de vida.
    rng=Random(1941)
    embers=[]
    for j in range(21):
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=.0048+rng.random()*.004)
        o=bpy.context.object; o.name=f"Brasa em suspensão {j+1:02}"
        m=simple(o.name,(.63,.085,.002))
        o.data.materials.append(m)
        bs=m.node_tree.nodes.get("Principled BSDF")
        bs.inputs["Emission Color"].default_value=(1.0,.16,.012,1)
        origin=(rng.uniform(-.43,.42),rng.uniform(-.22,.22))
        rate=rng.uniform(.37,.60)
        size=rng.uniform(.86,1.28)
        drift=rng.uniform(-.38,.48)
        for f in range(1,98):
            u=((f-1)*(2 if j%4==0 else 1)/96+j/21)%1
            o.location=(origin[0]+drift*u+.064*sin(13*u+j),origin[1]+.14*sin(5*u+j)*u,.05+u*(.65+rate))
            k=sin(pi*u)**.47
            o.scale=(size*k,size*k,(size+.32)*k)
            bs.inputs["Emission Strength"].default_value=k*(5.0+2.5*cos(13*u))
            bs.inputs["Emission Strength"].keyframe_insert("default_value",frame=f)
            o.keyframe_insert("location",frame=f)
            o.keyframe_insert("scale",frame=f)
        embers.append(o)
    stage=bpy.data.collections.new("Estúdio e lenha")
    s.collection.children.link(stage)
    def on_stage(o):
        for c in list(o.users_collection): c.objects.unlink(o)
        stage.objects.link(o)
    char=simple("Lenha de freixo carbonizada",(.045,.025,.015))
    ns=char.node_tree.nodes
    lk=char.node_tree.links
    noise=ns.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value=27
    noise.inputs["Detail"].default_value=4
    bump=ns.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value=.75
    bump.inputs["Distance"].default_value=.11
    lk.new(noise.outputs["Fac"],bump.inputs["Height"])
    lk.new(bump.outputs["Normal"],ns.get("Principled BSDF").inputs["Normal"])
    for j in range(9):
        rng_angle=j*2.399963
        a=Vector((.31*cos(rng_angle),.29*sin(rng_angle),.064+(j%3)*.038))
        axis=Vector((cos(rng_angle+.67),sin(rng_angle+.67),.09))
        bpy.ops.mesh.primitive_cylinder_add(vertices=11,radius=rng.uniform(.032,.071),depth=rng.uniform(.30,.69),location=a)
        o=bpy.context.object; o.name=f"Lenha rachada {j+1}"
        o.rotation_euler=axis.to_track_quat("Z","Y").to_euler()
        o.data.materials.append(char); on_stage(o)
        bevel=o.modifiers.new("Cantos queimados","BEVEL"); bevel.width=.012; bevel.segments=2
    ground=simple("Terra e cinzas",(.055,.046,.037))
    bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.032))
    o=bpy.context.object; o.data.materials.append(ground); on_stage(o)
    ash=simple("Pedra escurecida pelo calor",(.116,.094,.075))
    for j in range(13):
        a=tau*j/13
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=.11,location=(.65*cos(a),.55*sin(a),.053))
        o=bpy.context.object; o.data.materials.append(ash); on_stage(o)
        o.scale=(rng.uniform(.85,1.15),rng.uniform(.75,1.17),rng.uniform(.50,.80))
    p=bpy.data.lights.new("Luz das brasas","POINT")
    p.color=(1,.33,.057);p.shadow_soft_size=.30
    lamp=bpy.data.objects.new(p.name,p); stage.objects.link(lamp);lamp.location=(0,0,.27)
    for f in range(1,98,2):
        t=tau*(f-1)/96
        p.energy=76*(1+.19*sin(t*6)+.09*cos(t*13))
        p.keyframe_insert("energy",frame=f)
    world=bpy.data.worlds.new("Anoitecer"); world.use_nodes=True
    back=world.node_tree.nodes.get("Background")
    back.inputs["Color"].default_value=(.13,.20,.31,1)
    back.inputs["Strength"].default_value=.27
    s.world=world
    camera=bpy.data.objects.new("Câmera · plano próximo",bpy.data.cameras.new("Câmera · plano próximo"))
    s.collection.objects.link(camera)
    camera.location=(2.9,-5.2,2.38)
    camera.data.lens=56
    aim(camera,(0,0,.51))
    s.camera=camera
    s.render.resolution_x=900; s.render.resolution_y=900; s.render.resolution_percentage=100
    s.frame_set(34)
    bpy.ops.wm.save_as_mainfile(filepath=str(OUTPUT/"Fogueira-de-Salfrio.blend"),compress=True)
    s.render.image_settings.file_format="PNG"
    s.render.filepath=str(WORK/"fogueira-bruta.png")
    s.render.resolution_percentage=62
    s.cycles.samples=22
    bpy.ops.render.render(write_still=True)
    for o in stage.objects: o.hide_render=True
    camera.location=(0,-6,.79); aim(camera,(0,0,.79))
    camera.data.type="ORTHO"; camera.data.ortho_scale=1.66
    s.render.film_transparent=True
    s.render.resolution_x=132; s.render.resolution_y=160; s.render.resolution_percentage=100
    s.render.image_settings.color_mode="RGBA"
    s.cycles.samples=9
    for frame in range(1,97,4):
        s.frame_set(frame)
        s.render.filepath=str(FRAMES/f"{(frame-1)//4:02}.png")
        bpy.ops.render.render(write_still=True)

if __name__=="__main__":
    create()
