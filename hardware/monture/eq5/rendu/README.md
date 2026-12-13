# Studio renders of the EQ5 mount

*English · [Français](README.fr.md)*

These scripts rebuild `apercu/rendu_dec.jpg`, `rendu_ra.jpg`, `rendu_eclate.jpg` and the article figures from the actual CAD files.

1. Export each part in its place in the assembly (OpenSCAD):

```bash
for ax in dec ra; do for q in patte lanterne noix etoile moyeu moteur capot carter; do
  R=""; [ $ax = dec ] && [ $q = noix ] && R="-D noix_rallonge=6"
  openscad -o stl_rendu/${ax}_$q.stl -D "quoi=\"$q\"" $R export_$ax.scad
done; done
```

2. Blender Cycles render (tested with Blender 4.5). Scenes: `dec`, `ra`, `eclate`, `tournant` (48 frames for the
   360° GIF) and, after exporting `export_boitier.scad` (parts `base carte couvercle gravure`, prefix `boitier_`
   assembled and `boitierx_` exploded with `-D ecl=1`), `boitier` and `boitier_eclate`:

```bash
blender -b -P rendre_eq5.py -- stl_rendu sorties
```

3. White background and labels (Pillow, Segoe UI font):

```bash
python legendes.py sorties sorties_legendes
```

The housing is the envelope measured with a ruler and used for the collision checks: a simplified shape, not the
real EQ5 casting.
