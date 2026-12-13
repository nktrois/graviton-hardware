"""Rendus studio (Blender Cycles) du kit EQ5 : axes DEC et AD montés, bloc moteur éclaté.

blender -b -P rendre_eq5.py -- <dossier_stl> <dossier_sortie> [scenes...]
"""
import math
import struct
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:]
STL = Path(argv[0])
OUT = Path(argv[1])
SCENES = argv[2:] or ["dec", "ra", "eclate"]
OUT.mkdir(parents=True, exist_ok=True)


def lire_stl(p):
    data = p.read_bytes()
    if data[:5] == b"solid" and b"facet" in data[:400]:
        v = [list(map(float, l.split()[1:4])) for l in data.decode("ascii", "ignore").splitlines() if l.strip().startswith("vertex")]
        return np.array(v, dtype=np.float64).reshape(-1, 3, 3)
    n = struct.unpack("<I", data[80:84])[0]
    arr = np.frombuffer(data[84:84 + n * 50], dtype=np.dtype([("n", "<3f4"), ("v", "<9f4"), ("a", "<u2")]))
    return arr["v"].astype(np.float64).reshape(-1, 3, 3)


def materiau(nom, rgb, rough=0.45, metal=0.0, coat=0.0, alpha=1.0):
    m = bpy.data.materials.new(nom)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if coat:
        b.inputs["Coat Weight"].default_value = coat
    if alpha < 1:
        b.inputs["Alpha"].default_value = alpha
    return m


def srgb(h):
    h = h.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)


def scene_vide():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = 160
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 8
    sc.render.resolution_x = 1800
    sc.render.resolution_y = 1800
    sc.render.film_transparent = True
    sc.view_settings.view_transform = "AgX"
    sc.view_settings.look = "AgX - Medium High Contrast"
    w = bpy.data.worlds.new("Monde")
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (1, 1, 1, 1)
    bg.inputs[1].default_value = 0.9
    return sc


def ajouter(nom, tris, mat, decal=(0, 0, 0), lisse=True):
    v, inv = np.unique(np.round(tris.reshape(-1, 3), 4), axis=0, return_inverse=True)
    v = v + np.array(decal)
    me = bpy.data.meshes.new(nom)
    me.from_pydata(v.tolist(), [], inv.reshape(-1, 3).tolist())
    me.update()
    ob = bpy.data.objects.new(nom, me)
    bpy.context.scene.collection.objects.link(ob)
    me.materials.append(mat)
    if lisse:
        for p in me.polygons:
            p.use_smooth = True
        mod = ob.modifiers.new("aretes", "EDGE_SPLIT")
        mod.split_angle = math.radians(32)
    return ob, v


def studio(sc, centre, taille, sol_z):
    # Sol blanc qui rattrape les ombres, et trois lumières douces.
    bpy.ops.mesh.primitive_plane_add(size=taille * 40, location=(centre[0], centre[1], sol_z))
    sol = bpy.context.object
    sol.data.materials.append(materiau("Sol", (0.97, 0.97, 0.97), rough=0.9))
    sol.is_shadow_catcher = True
    for nom, dirn, e, s in [("Cle", (1.0, -1.2, 1.6), 3.2, 1.0), ("Remplissage", (-1.4, -0.6, 0.8), 1.3, 1.6),
                            ("Contre", (-0.3, 1.5, 1.2), 2.0, 0.8)]:
        d = bpy.data.lights.new(nom, "AREA")
        d.shape = "DISK"
        d.size = taille * 1.6 * s
        d.energy = e * (taille * 6) ** 2
        o = bpy.data.objects.new(nom, d)
        sc.collection.objects.link(o)
        o.location = Vector(centre) + Vector(dirn).normalized() * taille * 6
        o.rotation_euler = (Vector(centre) - o.location).to_track_quat("-Z", "Y").to_euler()


def camera(sc, pts, direction, marge=1.12, lens=70):
    c = bpy.data.cameras.new("Cam")
    c.lens = lens
    o = bpy.data.objects.new("Cam", c)
    sc.collection.objects.link(o)
    sc.camera = o
    centre = (pts.min(0) + pts.max(0)) / 2
    d = Vector(direction).normalized()
    rot = (-d).to_track_quat("-Z", "Y")
    # Distance pour que la boîte projetée tienne dans le champ
    R = rot.to_matrix()
    loc_pts = (np.asarray(pts) - centre) @ np.array(R)  # coordonnées caméra
    demi = max(np.abs(loc_pts[:, 0]).max(), np.abs(loc_pts[:, 1]).max()) * marge
    fov = 2 * math.atan(18 / lens)
    dist = demi / math.tan(fov / 2) + np.abs(loc_pts[:, 2]).max()
    o.location = Vector(centre) + d * dist
    o.rotation_euler = rot.to_euler()
    c.clip_end = dist * 10
    return o


MATS = {}


def mats():
    MATS["asa"] = materiau("ASA bleu", srgb("#1d3263"), rough=0.6)
    MATS["patte"] = materiau("Patte ASA", srgb("#3a5fc8"), rough=0.55)
    MATS["asa_noir"] = materiau("ASA noir", srgb("#1b1b1b"), rough=0.55)
    MATS["tpu"] = materiau("TPU", srgb("#2b2f36"), rough=0.7)
    MATS["moteur"] = materiau("Moteur", srgb("#1b1c1f"), rough=0.35, metal=0.6)
    MATS["carter"] = materiau("Carter EQ5", srgb("#eef0f2"), rough=0.32, coat=0.4)
    MATS["laiton"] = materiau("Laiton", srgb("#b8913a"), rough=0.3, metal=1.0)
    MATS["boitier"] = materiau("Boitier PETG", srgb("#2b2e33"), rough=0.5)
    MATS["couvercle"] = materiau("Couvercle PETG", srgb("#2f6f7e"), rough=0.45)
    MATS["or"] = materiau("Gravure", srgb("#d8a620"), rough=0.3, metal=0.7)
    MATS["carte"] = materiau("Plaque a pastilles", srgb("#2d6a4f"), rough=0.5)


def charger(ax, pieces, decal=None):
    obs, pts = {}, []
    for nom, mat in pieces:
        t = lire_stl(STL / f"{ax}_{nom}.stl")
        o, v = ajouter(f"{ax}_{nom}", t, MATS[mat], (decal or {}).get(nom, (0, 0, 0)))
        obs[nom] = o
        pts.append(v)
    return obs, np.vstack(pts)


def ancres(obs, nom):
    import json
    from bpy_extras.object_utils import world_to_camera_view
    sc = bpy.context.scene
    bpy.context.view_layer.update()
    cam = sc.camera
    res = {}
    for k, o in obs.items():
        v = np.array([x.co for x in o.data.vertices])
        if len(v) > 4000:
            v = v[:: len(v) // 4000]
        proj = np.array([tuple(world_to_camera_view(sc, cam, Vector(x.tolist()))) for x in v])
        # Point visible : médiane écran des sommets les plus proches de la caméra
        proches = proj[proj[:, 2] <= np.percentile(proj[:, 2], 12)]
        px, py = np.median(proches[:, 0]), np.median(proches[:, 1])
        res[k] = [float(px * sc.render.resolution_x), float((1 - py) * sc.render.resolution_y)]
    (OUT / f"{nom}.json").write_text(json.dumps(res, indent=1))


def rendre(nom):
    import os
    if os.environ.get("SANS_RENDU"):
        return
    sc = bpy.context.scene
    sc.render.filepath = str(OUT / f"{nom}.png")
    bpy.ops.render.render(write_still=True)


PIECES = [("carter", "carter"), ("patte", "patte"), ("lanterne", "asa"), ("noix", "asa_noir"), ("etoile", "tpu"),
          ("moyeu", "asa_noir"), ("moteur", "moteur"), ("capot", "asa")]

for s in SCENES:
    sc = scene_vide()
    mats()
    if s in ("dec", "ra"):
        # AD : l'enveloppe de la poche est un simple pavé qui cacherait le sabot de la patte ; on la laisse de côté
        obs, pts = charger(s, PIECES if s == "dec" else [p for p in PIECES if p[0] != "carter"])
        # arbre laiton
        bpy.ops.mesh.primitive_cylinder_add(radius=3, depth=15, location=(0, 0, 7.5))
        bpy.context.object.data.materials.append(MATS["laiton"])
        import os
        direction = (1.3, -0.8, 0.7) if s == "dec" else tuple(float(x) for x in os.environ.get("DIR_RA", "-1.2,-1.0,0.35").split(","))
        # Le carter est une enveloppe simplifiée : on le garde, mais la vue est cadrée sur la patte et le moteur.
        cadre = np.vstack([np.array(o.data.vertices[0].co) for o in obs.values()])
        pts_cadre = np.vstack([np.array([v.co for v in obs[k].data.vertices]) for k in obs if k != "carter"])
        centre = (pts_cadre.min(0) + pts_cadre.max(0)) / 2
        taille = float(np.ptp(pts_cadre, axis=0).max())
        studio(sc, centre, taille, pts[:, 2].min() - 0.5)
        camera(sc, pts_cadre, direction, marge=1.25)
        ancres(obs, f"eq5_{s}_studio")
        rendre(f"eq5_{s}_studio")
    elif s in ("boitier", "boitier_eclate"):
        pref = "boitier" if s == "boitier" else "boitierx"
        obs, pts = {}, []
        for nom, mat in [("base", "boitier"), ("carte", "carte"), ("couvercle", "couvercle"), ("gravure", "or")]:
            if s == "boitier" and nom == "carte":
                continue
            t = lire_stl(STL / f"{pref}_{nom}.stl")
            o, v = ajouter(f"{pref}_{nom}", t, MATS[mat])
            obs[nom] = o
            pts.append(v)
        pts = np.vstack(pts)
        centre = (pts.min(0) + pts.max(0)) / 2
        taille = float(np.ptp(pts, axis=0).max())
        studio(sc, centre, taille, pts[:, 2].min() - 0.3)
        sc.render.resolution_x, sc.render.resolution_y = 2000, 1500
        camera(sc, pts, (0.9, -1.25, 0.95), marge=1.08, lens=85)
        ancres(obs, f"eq5_{s}_studio")
        rendre(f"eq5_{s}_studio")
    elif s == "tournant":
        # Bloc moteur DEC + patte, sans carter, qui tourne sur lui-même (frames pour un GIF)
        obs, pts = charger("dec", [p for p in PIECES if p[0] != "carter"])
        pivot = bpy.data.objects.new("Pivot", None)
        sc.collection.objects.link(pivot)
        for o in obs.values():
            o.parent = pivot
        centre = np.array([0.0, 0.0, (pts[:, 2].min() + pts[:, 2].max()) / 2])   # rotation autour de l'arbre
        r = float(np.max(np.linalg.norm(pts[:, :2], axis=1)))
        taille = float(np.ptp(pts, axis=0).max())
        studio(sc, centre, taille, pts[:, 2].min() - 0.5)
        sc.render.resolution_x, sc.render.resolution_y = 900, 900
        sc.cycles.samples = 48
        # cadre : cylindre englobant pour que rien ne sorte pendant la rotation
        ang = np.linspace(0, 2 * np.pi, 24)
        boite = np.array([[centre[0] + r * math.cos(t), centre[1] + r * math.sin(t), z]
                          for t in ang for z in (pts[:, 2].min(), pts[:, 2].max())])
        camera(sc, boite, (1.0, -1.0, 0.55), marge=1.04)
        pivot.location = (0, 0, 0)
        import os
        n = int(os.environ.get("NB_IMAGES", "48"))
        for k in range(n):
            pivot.rotation_euler = (0, 0, 2 * math.pi * k / n)
            sc.render.filepath = str(OUT / "tournant" / f"{k:03d}.png")
            if not os.environ.get("SANS_RENDU"):
                bpy.ops.render.render(write_still=True)
    elif s == "eclate":
        pas = {"patte": (0, 0, -45), "noix": (0, 0, -20), "lanterne": (0, 0, 0), "etoile": (0, 0, 38),
               "moyeu": (0, 0, 66), "moteur": (0, 0, 84), "capot": (0, 0, 140)}
        obs, pts = charger("dec", [p for p in PIECES if p[0] != "carter"], pas)
        centre = (pts.min(0) + pts.max(0)) / 2
        taille = float(np.ptp(pts, axis=0).max())
        studio(sc, centre, taille, pts[:, 2].min() - 0.5)
        sc.render.resolution_x = 1400
        sc.render.resolution_y = 2000
        camera(sc, pts, (1.0, 1.3, 0.45), marge=1.08)
        ancres(obs, "eq5_eclate_studio")
        rendre("eq5_eclate_studio")
