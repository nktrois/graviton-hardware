# Caps for the free shaft ends of the EQ5

*English · [Français](README.fr.md)*

Once both motors are fitted, two Ø 6 brass D-shaft ends are left bare on the mount. These 9 two-colour caps (blue
and black ASA), all printed, screw onto them and turn with the axis.

![The 9 caps](apercus/galerie.png)

| No. 00 fitted on the mount | The other 8 on one plate, 5 h 18 ([MP4](apercus/timelapse_boutons.mp4)) |
| :---: | :---: |
| ![Graviton cap on the EQ5](apercus/00-graviton-monture.jpg) | ![Caps plate timelapse](apercus/timelapse_boutons.gif) |

**Status:** no. 00 is printed and fitted on the EQ5. Nos. 01 to 08 are printed (one plate, blue and black ASA); only no. 00 has been fitted. Some are wider than the Ø 28 of no. 00: turn the axis a
full revolution by hand past the housing and the knobs before tightening.

## Attachment, shared by all

It is the bottom of the mount hub, shorter: Ø 12 spigot into the collar notch, 45° cone up to Ø 26.

- D bore Ø 6.14 × 15.5 mm deep (4.69 mm from back to flat), entry chamfer.
- 2 × **M4 × 5** (or × 6) brass inserts and 2 × **M4 × 8** set screws, at 0° (on the flat) and 135°, 11 mm from the end.

## Printing

Ø 12 on the bed, decoration up. Blue ASA #2E54DD (slot 1) and black #1B1B1B (slot 2), strong profile, tree
supports. The 3MF holds both colours already in place: open it as **one object with two parts** and give each a
colour. The blue and black STL files share the same origin if you would rather import them by hand.

## The models

| No. | Shape | CAD | Files | Ø / length (mm) |
|---|---|---|---|---|
| 00 | Graviton (the first one, app logo) | [`00-graviton.scad`](source/00-graviton.scad) | [3MF](impression/00-graviton.3mf) · [blue](stl/00-graviton-bleu.stl) · [black](stl/00-graviton-noir.stl) | Ø 28 / 36.5 |
| 01 | Smiling Graviton | [`serie-01`](source/serie-01/collection.scad) `modele="graviton"` | [3MF](impression/01-graviton.3mf) · [blue](stl/01-graviton-bleu.stl) · [black](stl/01-graviton-noir.stl) | Ø 29 / 37 |
| 02 | Muon (Muon Planétaire app icon) | [`serie-01`](source/serie-01/collection.scad) `modele="muon"` | [3MF](impression/02-muon.3mf) · [blue](stl/02-muon-bleu.stl) · [black](stl/02-muon-noir.stl) | Ø 30.8 / 26.6 |
| 03 | Gluon, the alarm clock (real case at 30 %) | [`serie-01`](source/serie-01/collection.scad) `modele="gluon"` | [3MF](impression/03-gluon.3mf) · [blue](stl/03-gluon-bleu.stl) · [black](stl/03-gluon-noir.stl) | Ø 31.5 / 35.8 |
| 04 | Mini Mak | [`serie-01`](source/serie-01/collection.scad) `modele="mak"` | [3MF](impression/04-mini-mak.3mf) · [blue](stl/04-mini-mak-bleu.stl) · [black](stl/04-mini-mak-noir.stl) | Ø 28.3 / 37 |
| 05 | Micro NEMA | [`serie-01`](source/serie-01/collection.scad) `modele="nema"` | [3MF](impression/05-micro-nema.3mf) · [blue](stl/05-micro-nema-bleu.stl) · [black](stl/05-micro-nema-noir.stl) | Ø 30.6 / 35.5 |
| 06 | Body-centred cubic cell | [`serie-02`](source/serie-02/collection.scad) `modele="maille"` | [3MF](impression/06-maille-cc.3mf) · [blue](stl/06-maille-cc-bleu.stl) · [black](stl/06-maille-cc-noir.stl) | Ø 26 / 34.2 |
| 07 | Tetrahedral molecule | [`serie-02`](source/serie-02/collection.scad) `modele="molecule"` | [3MF](impression/07-molecule.3mf) · [blue](stl/07-molecule-bleu.stl) · [black](stl/07-molecule-noir.stl) | Ø 26.6 / 35.3 |
| 08 | Graviton seal (cover lattice) | [`serie-02`](source/serie-02/collection.scad) `modele="sceau"` | [3MF](impression/08-sceau-graviton.3mf) · [blue](stl/08-sceau-graviton-bleu.stl) · [black](stl/08-sceau-graviton-noir.stl) | Ø 28 / 24 |

## Editing a cap

Open the source in OpenSCAD, set `modele` then `piece` (`assemblage`, `bleu` or `noir`) at the top of the file and
export. Files in the same `source/serie-0x/` folder belong together. No. 08 reuses the lattice pattern of the
focuser covers unchanged (`source/serie-02/maille_graviton.scad`).

Nos. 01 to 08 were designed with GPT; no. 00 with Claude, from the app logo.

Hardware licensed under [CC BY-NC-SA 4.0](../../../../LICENSE-HARDWARE), non-commercial use only.
