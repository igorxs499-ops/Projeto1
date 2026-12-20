"""Renderiza quatro pinheiros originais para a mata distante da margem."""
from pathlib import Path
import bpy
from mathutils import Vector

output = Path(__file__).resolve().parents[2] / "assets/environments/glomma"
output.mkdir(exist_ok=True)
scene = bpy.data.scenes.new("Mata ciliar")
scene.render.engine = "CYCLES"
scene.cycles.samples = 8
scene.cycles.use_denoising = False
scene.cycles.transparent_max_bounces = 18
scene.cycles.max_bounces = 2
scene.render.film_transparent = True
scene.render.resolution_percentage = 100
scene.render.resolution_x = 1024
scene.render.resolution_y = 512
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGBA"
scene.render.filepath = str(output / "copa.png")
scene.world = bpy.data.worlds.new("Nublado")
scene.world.use_nodes = True
scene.world.node_tree.nodes.get("Background").inputs[0].default_value = (.48, .54, .65, 1)
for slot, code in enumerate(["PS01", "PS08", "PS12", "PS17"]):
    root = next(o for o in bpy.data.objects if o.name.startswith(code + " · ") and o.children)
    points = [v.co for part in root.children for v in part.data.vertices]
    left, right = min(p.x for p in points), max(p.x for p in points)
    low, high = min(p.z for p in points), max(p.z for p in points)
    factor = min(9.5 / (right - left), 19.6 / (high - low))
    for child in root.children:
        obj = bpy.data.objects.new(child.name, child.data)
        scene.collection.objects.link(obj)
        obj.scale = (factor,) * 3
        obj.location = (slot * 10 - 15 - (left + right) * .5 * factor, 0, .12 - low * factor)
light = bpy.data.objects.new("Sol", bpy.data.lights.new("Sol", "SUN"))
light.data.energy = 2.8
light.rotation_euler = Vector((.6, .7, -.55)).to_track_quat("-Z", "Y").to_euler()
scene.collection.objects.link(light)
camera = bpy.data.objects.new("Perfil", bpy.data.cameras.new("Perfil"))
scene.collection.objects.link(camera)
camera.location = (0, -60, 10)
camera.rotation_euler = Vector((0, 1, 0)).to_track_quat("-Z", "Y").to_euler()
camera.data.type = "ORTHO"
camera.data.ortho_scale = 40
scene.camera = camera
bpy.ops.render.render(scene=scene.name, write_still=True)
