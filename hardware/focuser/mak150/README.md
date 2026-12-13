# Motorized focuser for the Maksutov 150/1800

*English · [Français](README.fr.md)*

**Status: v0.7 printed and fitted on a real Sky-Watcher Maksutov 150/1800.**

| Assembly render | Fitted on the Mak 150, side | Front |
| :---: | :---: | :---: |
| ![Focuser render](apercu/assemblage.png) | ![Focuser fitted, side](apercu/photo_focuser_profil.jpg) | ![Focuser fitted, front](apercu/photo_focuser_face.jpg) |

A `28BYJ-48` turns the focus knob at the back of the Mak directly, through a jaw coupling with a TPU 95A spider.
The body screws on in place of the 3 original screws of the black disc on the rear cell, no drilling. In full-step
mode (about 2,048 steps per turn), 60,000 steps cover the whole focus travel of the Mak 150. The firmware speaks
the Moonlite protocol: NINA, ASCOM and INDI see a standard focuser.

![Cross-section](apercu/coupe.png)

## Printed parts

| Part | Material | Role | STL |
|---|---|---|---|
| Body | PETG | base screwed to the rear cell, holds the motor | [`corps.stl`](stl/corps.stl) |
| Cup | PETG | caps the top of the focus knob | [`godet.stl`](stl/godet.stl) |
| Hub | PETG | coupling half on the motor shaft | [`moyeu.stl`](stl/moyeu.stl) |
| Spider | TPU 95A | flexible spider between the jaws | [`etoile.stl`](stl/etoile.stl) |
| Front cap | PETG | closes the front of the body | [`cache.stl`](stl/cache.stl) |
| Cover | PETG | covers the motor, engraved `GRAVITON` | [`capot.stl`](stl/capot.stl) |

Printing: on a Creality Ender 3, PETG, 0.2 mm layers, 4 walls, 40 % infill, no supports (body upright, cover engraving down on the bed).
Spider in TPU 95A at 100 %.

## Hardware

4 heat-set brass **M3** inserts:
- 2 for the motor;
- 1 for the front cap;
- 1 at the bottom of the hub, clamping the shaft flat.

With them, **M3 × 6 or × 8** screws, and the 3 rear-cell screws (the original ones, or about 10 mm if they no
longer bite).

## Assembly

1. Heat-set the 4 inserts.
2. Remove the 3 screws of the black disc, fit the body and screw it back through the central opening.
3. Push the cup fully onto the focus knob. If it is loose, one turn of thin tape around the knob.
4. The hub on the motor shaft, screw tight on the flat; the spider on the cup; the motor from above, 2 M3 screws.
5. The front cap, then the cover clipped on. The backlash (motor gearbox and primary mirror) measured on our Mak 150 is
   257 ± 20 steps. The Graviton autofocus absorbs it by always approaching from the same side, so `JEU` in
   [`config.h`](../../../firmware/focuser/config.h) stays at 0; with other software, set `JEU` to about that value.

## Dimensions measured on the Mak 150

| Dimension | Value |
|---|---|
| Black disc of the rear cell / centring shoulder | Ø 43.0 / Ø 41.5 mm |
| Circle of the 3 original screws | Ø 32.2 mm (slots from 29.4 to 35.0) |
| Focus knob (lobe tips / grooves, 8 lobes) | Ø 22.2 / Ø 20.2 mm |
| Knob length | 33 mm (the coupling accepts 30.5 to 36) |

## Sources

All dimensions are at the top of [`focuser_mak150.scad`](focuser_mak150.scad). To generate a part:

```bash
openscad -D 'piece="corps"' -o stl/corps.stl focuser_mak150.scad
```

Parts: `corps`, `cache`, `capot`, `godet`, `moyeu`, `etoile`; views `assemblage` and `coupe`. Cover engraving is
adjustable (`maille`, `logo_texte`, `gravure`).

Hardware licensed under [CC BY-NC-SA 4.0](../../../LICENSE-HARDWARE), non-commercial use only.
