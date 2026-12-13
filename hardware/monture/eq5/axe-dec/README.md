# EQ5 declination axis: validated on the mount

*English · [Français](README.fr.md)*

<p align="center"><img src="apercu/tournant_dec_valide.gif" width="420" alt="Validated DEC axis, 360° render"></p>

**Status: validated on a real Sky-Watcher EQ5.** The bracket fits without forcing and holds
firmly. The motor drives the declination worm directly, with no tight spot and no preload on the coupling.
This is the version to print to motorize the DEC axis.

| Fitted on the EQ5 | Wider view, with the Graviton cap on the free shaft |
| :---: | :---: |
| ![DEC axis fitted, close-up](apercu/photo_dec_valide_1.jpg) | ![DEC axis fitted, wider view](apercu/photo_dec_valide_2.jpg) |

A short NEMA 17 turns the DEC worm directly (`144`-tooth wheel). A jaw coupling with a TPU 95A spider takes up
small misalignments. The bracket is held on the housing by the two M4 tapped holes of the adjustment-screw face
and by a tongue clamped in the U channel.

## Printed parts

| Part | Qty | Material | STL |
|---|---|---|---|
| DEC bracket v0.7 | × 1 | ASA | [`patte_dec_v07.stl`](../stl/patte_dec_v07.stl) |
| Lantern (holds the motor) | × 1 | ASA | [`lanterne.stl`](../stl/lanterne.stl) |
| DEC mount hub (6 mm longer, M4 set screws) | × 1 | ASA | [`moyeu_monture_dec.stl`](../stl/moyeu_monture_dec.stl) |
| Motor hub (NEMA Ø 5 shaft) | × 1 | ASA | [`moyeu_nema.stl`](../stl/moyeu_nema.stl) |
| Coupling spider | × 1 | TPU 95A | [`etoile.stl`](../stl/etoile.stl) |
| Vented cover | × 1 | ASA | [`capot.stl`](../stl/capot.stl) |

Settings used: ASA, strong profile (5 walls, 40 % infill), **tree supports**, 60 °C chamber. The bracket prints
with its base flat on the bed.

## Hardware

- Bracket on the housing: 2 × **M4 × 12** socket-head screws with 2 × **M4 Ø 9** washers (DIN 125), plus
  1 × **M6 × 20 to 25** socket-head screw and its **M6 nut**, captive in the tongue.
- Mount hub: 2 × **M4 × 5** (or × 6) brass inserts and 2 × **M4 × 8** set screws on the shaft flat.
- Lantern: 2 × **M3 × 5** brass inserts in the bracket base, and the lantern M3 screws.
- Motor hub: 2 × M3 screws at 120° on the motor shaft.

## Assembly, in this order

1. Motor, motor hub, spider, lantern and mount hub on the brass shaft. The mount hub slides onto the D-shaped
   shaft and its M4 screws bear on the flat.
2. Slide the M6 nut into the tongue's channel. Offer up the bracket: the tongue goes to the bottom of the U,
   the plate sits flat against the adjustment-screw face.
3. The two M4 plate screws, with their washers.
4. The M6 screw in the U last, from outside: it clamps the tongue without pulling on the alignment.
5. Centre the lantern: its 2 M3 screws barely engaged, turn the shaft by hand several times, then tighten
   alternately. The spider should just touch, not be crushed.

**The M6 nut, the tricky step:** the screw goes in from outside the U and finds the nut blind. Push the nut to
the end of its channel with a small screwdriver while screwing; if it turns when tightening, hold it with a small
open-end spanner through the end of the tongue.

**Check at first fitting:** the plate sits flat on the face with no gap; the tongue enters the U without forcing;
the adjusting cap screws stay reachable through the window; the motor turns by hand with no tight spot over a full
revolution.

## Validated dimensions

| Dimension | Value |
|---|---|
| Spacing of the two M4 tapped holes | 52.5 mm |
| Hole line → DEC shaft axis | **14.5 mm** |
| M4 slots | Ø 4.8, ±4 mm along the shaft, ±1.5 mm in height, Ø 10.4 counterbore |
| Mount hub | D bore Ø 6.14, 6 mm extension, 2 M4 screws at 0° and 135° |

## CAD sources

- Bracket: [`pattes_v07.scad`](../pattes_v07.scad)
- Mount hub: [`moyeu_monture.scad`](../moyeu_monture.scad) with `noix_rallonge = 6`
- Lantern, spider, motor hub, cover: [`monture_eq5.scad`](../monture_eq5.scad) (`piece` variable)
- 360° render: `tournant` scene of [`rendu/rendre_eq5.py`](../rendu/README.md)

Hardware licensed under [CC BY-NC-SA 4.0](../../../../LICENSE-HARDWARE), non-commercial use only.
