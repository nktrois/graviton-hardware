# Rendus studio de la monture EQ5

*[English](README.md) · Français*

Ces scripts refont les images de `apercu/rendu_dec.jpg`, `rendu_ra.jpg`, `rendu_eclate.jpg` et des articles à partir des vrais fichiers CAO.

1. Exporter chaque pièce à sa place dans l'assemblage (OpenSCAD) :

```bash
for ax in dec ra; do for q in patte lanterne noix etoile moyeu moteur capot carter; do
  R=""; [ $ax = dec ] && [ $q = noix ] && R="-D noix_rallonge=6"
  openscad -o stl_rendu/${ax}_$q.stl -D "quoi=\"$q\"" $R export_$ax.scad
done; done
```

2. Rendu Blender Cycles (testé avec Blender 4.5). Scènes : `dec`, `ra`, `eclate`, `tournant` (48 images pour le
   GIF à 360°) et, après export de `export_boitier.scad` (pièces `base carte couvercle gravure`, préfixe
   `boitier_` monté et `boitierx_` éclaté avec `-D ecl=1`), `boitier` et `boitier_eclate` :

```bash
blender -b -P rendre_eq5.py -- stl_rendu sorties
```

3. Fond blanc et légendes (Pillow, police Segoe UI) :

```bash
python legendes.py sorties sorties_legendes
```

Le carter est l'enveloppe mesurée au réglet qui sert aux contrôles de collision : une forme simplifiée, pas
le vrai moulage de l'EQ5.
