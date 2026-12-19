"""Adapta os LODs autorais de Salfrio para jogo, mantendo os pivôs de origem."""
from pathlib import Path
import bpy

ROOT=Path(__file__).resolve().parents[2]
SOURCE=ROOT.parent/"work"/"salfrio-arte"/"export"
for original, target, ratio in (
    ("Machado-do-Vau-LOD1.glb",ROOT/"assets/weapons/machado-vau.glb",.37),
    ("Escudo-de-Salfrio-LOD1.glb",ROOT/"assets/armor/escudo-salfrio.glb",.33),
):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(SOURCE/original))
    meshes=[o for o in bpy.context.scene.objects if o.type=="MESH"]
    bpy.ops.object.select_all(action="DESELECT")
    for obj in meshes:
        bpy.context.view_layer.objects.active=obj
        reduction=obj.modifiers.new("Malha de jogo","DECIMATE")
        reduction.ratio=ratio
        bpy.ops.object.modifier_apply(modifier=reduction.name)
        obj.select_set(True)
    bpy.context.view_layer.objects.active=meshes[0]
    bpy.ops.object.join()
    equipment=bpy.context.object
    world=equipment.matrix_world.copy()
    equipment.parent=None
    equipment.matrix_world=world
    equipment.name=target.stem
    for image in bpy.data.images:
        if image.users and max(image.size)>512:
            w,h=image.size
            scale=512/max(w,h)
            image.scale(round(w*scale),round(h*scale))
            image.pack()
    bpy.ops.export_scene.gltf(filepath=str(target),use_selection=True,export_format="GLB",export_animations=False,
                              export_image_format="AUTO",export_image_quality=90)
    equipment.data.calc_loop_triangles()
    print(equipment.name,len(equipment.data.loop_triangles),len(equipment.data.materials),target.stat().st_size,flush=True)
