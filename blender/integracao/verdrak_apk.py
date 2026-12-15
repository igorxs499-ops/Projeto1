"""Exporta a variante Mobile de Verdrak com uma queda medida em piso plano.

blender -b verdrak_animated.blend -P blender/integracao/verdrak_apk.py -- DESTINO
"""
from pathlib import Path
from math import sin, pi, sqrt
import json
import sys

import bpy
from mathutils import Vector as V, Quaternion

dest=Path(sys.argv[sys.argv.index("--")+1]).resolve()
dest.mkdir(parents=True,exist_ok=True)
rig=bpy.data.objects["Verdrak_Rig"]
body=bpy.data.objects["Verdrak Mobile"]
scene=bpy.context.scene
rig.animation_data.action=bpy.data.actions["17_Morte"]
original=rig.animation_data.action
edit=original.copy()
original.name="Origem · Morte do estúdio"
edit.name="17_Morte"
edit.use_fake_user=True
rig.animation_data.action=edit
for fc in list(edit.fcurves):
    if fc.data_path.startswith('pose.bones["Root"]') or "Wing" in fc.data_path or "FlightDigit" in fc.data_path:
        edit.fcurves.remove(fc)

def rotation(name,axis,angle):
    bone=rig.pose.bones[name]
    basis=bone.bone.matrix_local.to_quaternion()
    bone.rotation_quaternion=basis.inverted() @ Quaternion(axis,angle*pi/180.) @ basis
    return bone

def bounds():
    bpy.context.view_layer.update()
    evaluated=body.evaluated_get(bpy.context.evaluated_depsgraph_get())
    return evaluated.bound_box

lowest=10.0
root_h_max=0.0
for frame in range(1,112):
    scene.frame_set(frame)
    t=(frame-1)/110
    f=t*t*(3-2*t)
    root=rotation("Root",(0,1,0),-31*f)
    world_shift=V((0,0,-.56*f))
    local=root.bone.matrix_local.to_3x3().inverted()
    root.location=local@world_shift
    for sign,suffix in ((1,"L"),(-1,"R")):
        stretch=f if sign>0 else sin(pi*.5*f)
        arm=rotation("WingArm."+suffix,(0,0,1),sign*42*stretch)
        fore=rotation("WingFore."+suffix,(0,1,0),sign*17*stretch)
        hand=rotation("WingHand."+suffix,(0,0,1),sign*15*stretch)
        for b in (arm,fore,hand):
            b.keyframe_insert("rotation_quaternion",frame=frame,group=b.name)
        for j in range(1,6):
            for i in range(1,4):
                bone=rotation(f"FlightDigit{j}.{i}.{suffix}",(0,0,1),sign*(j-3)*3.1*stretch)
                bone.keyframe_insert("rotation_quaternion",frame=frame,group=bone.name)
    desired=.030
    z=min(p[2] for p in bounds())
    if z<desired:root.location+=local@V((0,0,desired-z))
    lowest=min(lowest,min(p[2] for p in bounds()))
    root_h_max=max(root_h_max,(root.bone.matrix_local.to_3x3()@root.location).z)
    root.keyframe_insert("location",frame=frame,group="Root")
    root.keyframe_insert("rotation_quaternion",frame=frame,group="Root")

for fc in edit.fcurves:
    for key in fc.keyframe_points:key.interpolation="LINEAR"

keep={"01_Repouso","03_Caminhada","04_Corrida","05_Rugido","06_Mordida","07_Garras","08_Cauda",
      "09_Sopro","10_Abrir_Asas","16_Dano","17_Morte"}
for action in list(bpy.data.actions):
    if action.name not in keep:bpy.data.actions.remove(action,do_unlink=True)

# Mínimo e raio de toda a malha já deformada, a cada meio quadro.
envelopes={}
max_radius=0.0
max_top=0.0
for a in sorted(bpy.data.actions,key=lambda clip:clip.name):
    rig.animation_data.action=a
    start=int(a.frame_start);finish=int(a.frame_end)
    samples=[]
    for i in range(2*(finish-start)+3):
        fr=min(finish,start+i*.5)
        scene.frame_set(int(fr),subframe=fr%1)
        bpy.context.view_layer.update()
        ev=body.evaluated_get(bpy.context.evaluated_depsgraph_get())
        pts=ev.data.vertices
        bottom=min(p.co.z for p in pts)
        top=max(p.co.z for p in pts)
        radius=sqrt(max(p.co.x*p.co.x+p.co.y*p.co.y for p in pts))
        samples.append(round(bottom,5))
        max_radius=max(max_radius,radius)
        max_top=max(max_top,top)
    envelopes[a.name]=samples
    print("CONTATO",a.name,min(samples),max(samples),flush=True)

assert min(envelopes["17_Morte"])>=.01
print("MORTE",lowest,"raio",max_radius,"altura",max_top,"elevação máxima",root_h_max,flush=True)
(dest/"apoio.json").write_text(json.dumps({"fps":60,"minimo":envelopes,"raio":max_radius,"altura":max_top,"morte":lowest},
    separators=(",",":"))+"\n")
rig.animation_data.action=bpy.data.actions["01_Repouso"]
scene.frame_set(1)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(dest/"verdrak_arena.blend"),compress=True)
bpy.ops.object.select_all(action="DESELECT")
for ob in (body,rig):
    ob.hide_set(False);ob.select_set(True)
bpy.context.view_layer.objects.active=rig
bpy.ops.export_scene.gltf(filepath=str(dest/"verdrak_arena.glb"),use_selection=True,export_format="GLB",
    export_animation_mode="ACTIONS",export_anim_single_armature=True,export_force_sampling=True,
    export_tangents=True,export_animations=True,export_def_bones=True,export_yup=True)
