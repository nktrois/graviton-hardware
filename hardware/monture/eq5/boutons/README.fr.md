# Boutons pour les bouts d'arbre libres de l'EQ5

*[English](README.md) · Français*

Une fois les deux moteurs posés, deux bouts d'arbre laiton Ø 6 à méplat restent nus sur la monture. Ces 9 boutons
bicolores (ASA bleu et noir), tous imprimés, viennent s'y visser et tournent avec l'axe.

![Les 9 boutons](apercus/galerie.png)

| Le n° 00 vissé sur la monture | Les 8 autres sur un seul plateau, 5 h 18 ([MP4](apercus/timelapse_boutons.mp4)) |
| :---: | :---: |
| ![Bouton Graviton sur l'EQ5](apercus/00-graviton-monture.jpg) | ![Timelapse du plateau de boutons](apercus/timelapse_boutons.gif) |

**État :** le n° 00 est imprimé et vissé sur l'EQ5. Les n° 01 à 08 sont imprimés (un seul plateau, ASA bleu et noir) ; seul le n° 00 a été monté. Certains dépassent le
Ø 28 du n° 00 : faire un tour complet à la main devant le carter et les molettes avant de serrer.

## Fixation, commune à tous

C'est le bas du moyeu monture, en plus court : Ø 12 qui entre dans l'entaille du collet, cône à 45° jusqu'au Ø 26.

- Alésage en D Ø 6,14 sur 15,5 mm (4,69 mm du dos au méplat), chanfrein d'entrée.
- 2 inserts laiton **M4 × 5** (ou × 6) et 2 vis sans tête **M4 × 8**, à 0° (sur le méplat) et 135°, à 11 mm du bout.

## Impression

Ø 12 sur le plateau, décor vers le haut. ASA bleu #2E54DD (slot 1) et noir #1B1B1B (slot 2), profil solide,
supports arborescents. Le 3MF contient les deux couleurs déjà placées : l'ouvrir comme **une seule pièce à deux
parties** et donner une couleur à chacune. Les deux STL bleu et noir partagent la même origine si l'on préfère les
importer à la main.

## Les modèles

| N° | Forme | CAO | Fichiers | Ø / longueur (mm) |
|---|---|---|---|---|
| 00 | Graviton (le premier, logo de l'application) | [`00-graviton.scad`](source/00-graviton.scad) | [3MF](impression/00-graviton.3mf) · [bleu](stl/00-graviton-bleu.stl) · [noir](stl/00-graviton-noir.stl) | Ø 28 / 36,5 |
| 01 | Graviton sourire | [`serie-01`](source/serie-01/collection.scad) `modele="graviton"` | [3MF](impression/01-graviton.3mf) · [bleu](stl/01-graviton-bleu.stl) · [noir](stl/01-graviton-noir.stl) | Ø 29 / 37 |
| 02 | Muon (icône de Muon Planétaire) | [`serie-01`](source/serie-01/collection.scad) `modele="muon"` | [3MF](impression/02-muon.3mf) · [bleu](stl/02-muon-bleu.stl) · [noir](stl/02-muon-noir.stl) | Ø 30,8 / 26,6 |
| 03 | Gluon, le réveil (boîtier réel à 30 %) | [`serie-01`](source/serie-01/collection.scad) `modele="gluon"` | [3MF](impression/03-gluon.3mf) · [bleu](stl/03-gluon-bleu.stl) · [noir](stl/03-gluon-noir.stl) | Ø 31,5 / 35,8 |
| 04 | Mini Mak | [`serie-01`](source/serie-01/collection.scad) `modele="mak"` | [3MF](impression/04-mini-mak.3mf) · [bleu](stl/04-mini-mak-bleu.stl) · [noir](stl/04-mini-mak-noir.stl) | Ø 28,3 / 37 |
| 05 | Micro NEMA | [`serie-01`](source/serie-01/collection.scad) `modele="nema"` | [3MF](impression/05-micro-nema.3mf) · [bleu](stl/05-micro-nema-bleu.stl) · [noir](stl/05-micro-nema-noir.stl) | Ø 30,6 / 35,5 |
| 06 | Maille cubique centrée | [`serie-02`](source/serie-02/collection.scad) `modele="maille"` | [3MF](impression/06-maille-cc.3mf) · [bleu](stl/06-maille-cc-bleu.stl) · [noir](stl/06-maille-cc-noir.stl) | Ø 26 / 34,2 |
| 07 | Molécule tétraédrique | [`serie-02`](source/serie-02/collection.scad) `modele="molecule"` | [3MF](impression/07-molecule.3mf) · [bleu](stl/07-molecule-bleu.stl) · [noir](stl/07-molecule-noir.stl) | Ø 26,6 / 35,3 |
| 08 | Sceau Graviton (maille des capots) | [`serie-02`](source/serie-02/collection.scad) `modele="sceau"` | [3MF](impression/08-sceau-graviton.3mf) · [bleu](stl/08-sceau-graviton-bleu.stl) · [noir](stl/08-sceau-graviton-noir.stl) | Ø 28 / 24 |

## Modifier un bouton

Ouvrir la source dans OpenSCAD, choisir `modele` puis `piece` (`assemblage`, `bleu` ou `noir`) en tête du fichier
et exporter. Les fichiers d'un même dossier `source/serie-0x/` vont ensemble. Le n° 08 reprend tel quel le motif
de maille des capots du focuser (`source/serie-02/maille_graviton.scad`).

Les n° 01 à 08 ont été dessinés avec GPT ; le n° 00 avec Claude, d'après le logo de l'application.

Matériel sous licence [CC BY-NC-SA 4.0](../../../../LICENSE-HARDWARE), usage non commercial uniquement.
