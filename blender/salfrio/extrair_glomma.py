"""blender -b Glomma.blend -P extrair_glomma.py -- caminho/levantamento.npz"""
import sys

import bpy
import numpy as np


def vertices(scene):
    mesh = next(iter(scene.objects)).data
    points = np.empty((len(mesh.vertices), 3), dtype=np.float32)
    mesh.vertices.foreach_get("co", points.ravel())
    return points


terrain, axis = sorted(bpy.data.scenes, key=lambda scene: scene.name)
assert terrain["Passo da grade (m)"] == 2
ground = vertices(terrain)
indices = np.empty(len(ground), dtype=np.int32)
next(iter(terrain.objects)).data.attributes["fonte_dado"].data.foreach_get("value", indices)
np.savez(sys.argv[-1], ground=ground, sources=indices, axis=vertices(axis)[:, :2])
