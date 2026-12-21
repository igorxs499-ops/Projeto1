"""Produz as malhas por setor e os mapas de ondulação a partir da extração do Blender.

Execute python3 tools/glomma.py levantamento.npz. Requer NumPy, SciPy e Pillow.
"""
import json
from pathlib import Path
import struct
import sys

import numpy as np
from PIL import Image
from scipy.ndimage import (distance_transform_edt, gaussian_filter1d,
                           map_coordinates)
from scipy.spatial import Delaunay, cKDTree

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/environments/glomma"
OUT.mkdir(exist_ok=True)
LEVEL = .25
RANDOM = np.random.default_rng(10921)


def ripple_map():
    """Grava dois campos periódicos de inclinação em RG e BA."""
    size = 512
    generator = np.random.default_rng(96421)
    k = np.fft.fftfreq(size) * size
    ky, kx = np.meshgrid(k, k, indexing="ij")
    radius = np.hypot(kx, ky)

    def slopes(peak, spread, direction, anisotropy):
        directional = (np.cos(direction) * kx + np.sin(direction) * ky) / np.maximum(radius, 1.)
        weights = np.exp(-.5 * (np.log(np.maximum(radius, 1.) / peak) / spread) ** 2)
        weights *= 1. + anisotropy * directional ** 2
        weights *= np.exp(-(radius / 142) ** 4)
        field = np.fft.fft2(generator.normal(size=radius.shape)) * weights
        field[0, 0] = 0
        dx, dy = (np.fft.ifft2(1j * axis * field).real for axis in (kx, ky))
        scale = .125 / np.sqrt((dx.var() + dy.var()) * .5)
        return .5 - dx * scale, .5 - dy * scale

    pixels = np.stack((*slopes(12.5, .40, .83, 1.5), *slopes(19., .5, -.64, 1.15)), axis=2)
    encoded = np.clip(np.rint(pixels * 255), 0, 255).astype(np.uint8)
    Image.fromarray(encoded).save(OUT / "ondulacao.png")


class Glb:
    """Escreve apenas os atributos consumidos pelo renderizador."""
    def __init__(self):
        self.buffer = bytearray()
        self.data = {"asset": {"version": "2.0", "generator": "NORDHEIM / Glomma"},
                     "nodes": [], "meshes": [], "accessors": [], "bufferViews": []}

    def append(self, values, kind, bounds=False):
        values = np.ascontiguousarray(values)
        self.buffer.extend(bytes((-len(self.buffer)) % 4))
        view = {"buffer": 0, "byteOffset": len(self.buffer), "byteLength": values.nbytes}
        self.buffer.extend(values.tobytes())
        accessor = {"bufferView": len(self.data["bufferViews"]), "count": len(values),
                    "componentType": 5123 if values.dtype == np.uint16 else 5126, "type": kind}
        if bounds:
            accessor.update(min=values.min(axis=0).tolist(), max=values.max(axis=0).tolist())
        self.data["bufferViews"].append(view)
        self.data["accessors"].append(accessor)
        return len(self.data["accessors"]) - 1

    def mesh(self, name, points, faces, normals, uv, uv2=None):
        if not len(faces):
            return
        unique, order = np.unique(faces.ravel(), return_inverse=True)
        assert len(unique) < 65536
        subset = points[unique].astype("<f4")
        center = np.floor(subset.mean(axis=0))
        center[1] = 0
        attrs = {"POSITION": self.append(subset - center, "VEC3", True),
                 "NORMAL": self.append(normals[unique].astype("<f4"), "VEC3"),
                 "TEXCOORD_0": self.append(uv[unique].astype("<f4"), "VEC2")}
        if uv2 is not None:
            attrs["TEXCOORD_1"] = self.append(uv2[unique].astype("<f4"), "VEC2")
        primitive = {"attributes": attrs, "indices": self.append(order.astype("<u2"), "SCALAR")}
        self.data["nodes"].append({"name": name, "mesh": len(self.data["meshes"]),
                                   "translation": center.tolist()})
        self.data["meshes"].append({"name": name, "primitives": [primitive]})

    def save(self):
        self.buffer.extend(bytes((-len(self.buffer)) % 4))
        self.data.update(scene=0, scenes=[{"nodes": list(range(len(self.data["nodes"])))}],
                         buffers=[{"byteLength": len(self.buffer)}])
        doc = json.dumps(self.data, separators=(",", ":")).encode()
        doc += b" " * ((-len(doc)) % 4)
        length = 28 + len(doc) + len(self.buffer)
        with (OUT / "Glomma.glb").open("wb") as out:
            out.write(struct.pack("<4sIII4s", b"glTF", 2, length, len(doc), b"JSON"))
            out.write(doc)
            out.write(struct.pack("<I4s", len(self.buffer), b"BIN\0"))
            out.write(self.buffer)


def route(axis, sonar):
    # Recorta o eixo ELVIS pelos limites de cobertura do levantamento multifeixe.
    distance = np.r_[0, np.cumsum(np.linalg.norm(np.diff(axis, axis=0), axis=1))]
    stations = np.arange(0, distance[-1], 2)
    line = np.column_stack([np.interp(stations, distance, col) for col in axis.T])
    covered = np.flatnonzero(cKDTree(sonar).query(line, distance_upper_bound=26)[0] <= 26)
    course = line[covered[0]:covered[-1]+1][::-1]
    # Suaviza o enquadramento nas mudanças de direção sem alterar o terreno.
    smooth = gaussian_filter1d(course, 16, axis=0, mode="nearest")
    track = smooth[::5]
    out = "extends RefCounted\n\n# Percurso de câmera derivado do eixo ELVIS / NVE (metros).\n"
    out += "const POINTS := [\n" + "".join("\tVector2(%.2f, %.2f),\n" % tuple(p) for p in track) + "]\n"
    (ROOT / "scripts/core/glomma_route.gd").write_text(out)
    print("Eixo (m)", (len(course)-1)*2, "pontos", len(track))
    return smooth


def forest(glb, points, normals):
    x, h, z = points.T
    slope = normals[:, 1]
    density = .38 + .12 * np.cos(.078*x + .055*z) + .19 * np.cos(.16*z - .096*x)
    allowed = ((h > 1.5) & (h < 32) & (slope > .79) & ((abs(x) > 94) | (z > 80))
               & (RANDOM.random(len(x)) < density))
    bases = points[allowed]
    heights = RANDOM.uniform(8., 23., len(bases))
    widths = heights * .25
    atlas = RANDOM.integers(0, 4, len(bases))
    vertices = np.repeat(bases, 4, axis=0)
    vertices[:, 1] -= 1.05
    vertices[:, 1] += np.repeat(heights, 4) * np.tile([0, 0, 1, 1], len(bases))
    # Os quatro cantos giram em torno de seu eixo vertical no shader.
    side = np.repeat(widths, 4) * np.tile([-1, 1, 1, -1], len(bases))
    vertices[:, 0] += side
    uv = np.column_stack(((np.repeat(atlas, 4) + np.tile([.004, .996, .996, .004], len(bases))) / 4,
                          np.tile([1, 1, 0, 0], len(bases))))
    params = np.column_stack((side, np.repeat(RANDOM.uniform(.76, 1.08, len(bases)), 4)))
    sectors = np.floor((bases[:, [0, 2]] + 180) / 360).astype(int)
    for i, cell in enumerate(np.unique(sectors, axis=0)):
        ids = np.flatnonzero((sectors == cell).all(axis=1))
        faces = (4 * ids[:, None] + [0, 1, 2, 0, 2, 3]).reshape(-1, 3)
        glb.mesh("Mata_%03d" % i, vertices, faces, np.broadcast_to([0, 0, 1], vertices.shape), uv, params)
    print("Pinheiros distantes", len(bases))


def boat_cutouts(xz, h, outside, village):
    # Interseção da lâmina com cada casco de tábuas de Salfrio.
    # Os dois contornos convexos formam arestas da triangulação no cais.
    rings = []
    for cx, cz, length, degrees in [(7.38, 41.0282, 10.18, 76), (-7.16, 35.0282, 7.15, -77)]:
        angle = np.radians(degrees)
        x = np.linspace(-.953, .953, 60)
        rise = 1.15 * abs(x) ** 4.3
        u = np.clip((.49 - rise * .51) / (.94 + rise * .49), 0., 1.)
        width = .115 * length * (1 - x**2)**.61 * (.19 + .81 * u**.62) * (1 + .014*np.sin(u*23))
        ring = np.column_stack((np.r_[x, x[::-1]] * length * .5, np.r_[width, -width[::-1]]))
        rotation = np.array([[np.cos(angle), np.sin(angle)], [-np.sin(angle), np.cos(angle)]])
        ring = ring @ rotation + [cx, cz]
        rings.append(Delaunay(ring))
        xz = np.vstack((xz, ring))
        h = np.r_[h, map_coordinates(village, [42-ring[:,1], ring[:,0]+84], order=1, mode="nearest")]
        outside = np.r_[outside, np.zeros(len(ring))]
    return xz, h, outside, rings


def build(path):
    data = np.load(path)
    east, north, height = data["ground"].T
    x, z = east - 279, 665 - north
    axis = (data["axis"].astype(float) - [279, 665]) * [1, -1]
    sonar = np.column_stack((x, z))[data["sources"] == 1]
    line = route(axis, sonar)
    # A grade de 2 m usa passo maior no fundo e em terra firme distante.
    rows = ((z + 1200) / 2).astype(int)
    cols = ((x + 3600) / 2).astype(int)
    shape = (rows.max() + 101, cols.max() + 101)
    grid = np.full(shape, np.nan, dtype=np.float32)
    grid[rows, cols] = height
    distance, nearest = distance_transform_edt(np.isnan(grid), return_indices=True)
    r, c = np.indices(shape)
    mask = ((distance == 0) & (r % 4 == 0) & (c % 4 == 0))
    mask |= (abs(grid - LEVEL) < 2.3) & (r % 2 == 0) & (c % 2 == 0)
    mask |= (distance == 0) & (abs(2*c - 3600) <= 96) & (abs(2*r - 1200 - 32) < 22)
    mask |= (distance == 0) & (grid < -26)
    # Colinas de fundo fictícias de Midgard, além dos limites medidos.
    mask |= (distance > 0) & (distance < 94) & (r % 10 == 0) & (c % 10 == 0)
    r, c = np.nonzero(mask)
    x, z = 2.*c - 3600, 2.*r - 1200
    h = grid[nearest[0,r,c],nearest[1,r,c]].astype(float)
    outside = distance[r,c] * 2.
    form = 1.0 + .33*np.sin(.015*x + .04*z) + .20*np.cos(.055*x - .018*z) + .13*np.sin(.16*z)
    h += np.maximum(0, outside - 6) * form * .31
    # Encaixe local. A superfície física de Salfrio determina o contorno na área caminhável.
    village = np.fromfile(OUT.parent / "salfrio/relevo.bin", dtype="<f4").reshape(121,169)
    sample = map_coordinates(village, [42-z, x+84], order=1, mode="nearest")
    blend = np.clip(np.maximum((abs(x)-82)/30, (z-40)/22), 0., 1.)
    h = sample * (1-blend) + h * blend
    xz = np.column_stack((x, z))
    xz, h, outside, rings = boat_cutouts(xz, h, outside, village)
    x, z = xz.T
    points = np.column_stack((x, h, z))
    faces = Delaunay(xz).simplices[:, ::-1]
    centers = xz[faces].mean(axis=1)
    radius = np.linalg.norm(xz[faces] - centers[:, None], axis=2).max(axis=1)
    faces = faces[radius < 29]
    centers = centers[radius < 29]
    normals = np.zeros_like(points)
    normals_face = np.cross(points[faces[:, 1]] - points[faces[:, 0]],
                            points[faces[:, 2]] - points[faces[:, 0]])
    for corner in faces.T:
        np.add.at(normals, corner, normals_face)
    normals /= np.maximum(1e-9, np.linalg.norm(normals, axis=1)[:, None])
    direction = np.gradient(line, axis=0)
    direction /= np.maximum(.01, np.linalg.norm(direction, axis=1)[:, None])
    flow = direction[cKDTree(line).query(xz)[1]]
    surface = points.copy()
    surface[:, 1] = LEVEL
    # Distância à terra seca e profundidade em metros para cor e espuma.
    land_dist = cKDTree(xz[h >= LEVEL]).query(xz)[0]
    info = np.column_stack((LEVEL - h, np.minimum(land_dist, 96)))
    # O recorte da vila coincide com as bordas de sua malha de solo.
    inland = (abs(centers[:, 0]) <= 80) & (centers[:, 1] < 38) & (centers[:, 1] > -74)
    water = (h[faces].min(axis=1) < LEVEL + .04) & (outside[faces].max(axis=1) < 30)
    for ring in rings:
        water &= ring.find_simplex(centers) < 0
    submerged = (h[faces].max(axis=1) < LEVEL - .08) & water
    sectors = np.floor((centers + 180) / 360).astype(int)
    glb = Glb()
    for i, cell in enumerate(np.unique(sectors, axis=0)):
        here = (sectors == cell).all(axis=1)
        glb.mesh("Leito_%03d" % i, points, faces[here & ~inland & ~submerged], normals, xz*.22)
        glb.mesh("Fundo_%03d" % i, points, faces[here & ~inland & submerged], normals, xz*.22)
        glb.mesh("Agua_%03d" % i, surface, faces[here & water],
                 np.broadcast_to([0, 1, 0], points.shape), info, flow)
    forest(glb, points, normals)
    glb.save()
    print("Setores e superfícies",len(glb.data["meshes"]), "terreno", len(faces), "água", int(water.sum()))


if __name__ == "__main__":
    ripple_map()
    build(sys.argv[1])
