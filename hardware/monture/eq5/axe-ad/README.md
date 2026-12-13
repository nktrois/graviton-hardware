# EQ5 right-ascension axis: bracket v0.36

*English · [Français](README.fr.md)*

![RA axis, labelled render](../apercu/rendu_ra.jpg)

**Status: v0.36 fitted and tested on the mount.** The shoe slides into the pocket by hand, the hub turns clear of
the flange, and the motor drives the RA axis smoothly.

| v0.36 fitted with hub and TPU spider | Close-up on the shoe and GRAVITON AD engraving |
| :---: | :---: |
| ![RA bracket v0.36 fitted on the EQ5](apercu/photo_ad_1.jpg) | ![RA bracket v0.36, GRAVITON AD engraving](apercu/photo_ad_2.jpg) |

The motor block is the same as on the DEC axis: a short NEMA 17 turns the RA worm directly, through a jaw coupling
with a TPU 95A spider. Only the bracket changes. The factory cover of the RA axis is removed and the printed bracket takes its place:
its **shoe** sits in the pocket that cover hid, between the two rails; a **bridge** passes over the lips of the pocket to a **flange** coaxial with the shaft, which the lantern
bolts onto.

## Design notes

- **Shaft position** measured on a test print fitted on the mount.
- **Hub clearance Ø 38** in the flange: 6 mm of radial clearance around the Ø 26 mount hub.
- **Lantern adjustment in two directions**: ±4 mm slots in the bracket, along the pocket, with a sliding M3 nut
  captured from the back, plus the ±3 mm slots of the lantern ears in the other direction.
- **Shoe clearance**: 0.4 mm per side on the narrow part, 0.2 mm on the wide part, 0.5 mm in length at the far
  end. The face against the latch-side wall, pulled in by the M3 screw, stays the reference.
- **Engravings** 1.2 mm deep (edge line, rings around the slots, centring marks, version, Gluon head, `GRAVITON AD`
  and the cubic lattice). They can be filled with a second colour: `vue = "incrustations"` gives exactly the
  engraved volume.

## Printed parts

| Part | Qty | Material | STL |
|---|---|---|---|
| RA bracket v0.36 | × 1 | ASA | [`patte_ra_v36.stl`](../stl/patte_ra_v36.stl) |
| Lantern (holds the motor) | × 1 | ASA | [`lanterne.stl`](../stl/lanterne.stl) |
| RA mount hub (1.5 mm shorter, M4 screws) | × 1 | black ASA | [`moyeu_monture.stl`](../stl/moyeu_monture.stl) |
| Motor hub (NEMA Ø 5 shaft) | × 1 | ASA | [`moyeu_nema.stl`](../stl/moyeu_nema.stl) |
| Coupling spider | × 1 | TPU 95A | [`etoile.stl`](../stl/etoile.stl) |
| Vented cover | × 1 | ASA | [`capot.stl`](../stl/capot.stl) |

Settings: ASA on a Flashforge Creator 5 Pro, strong profile (5 walls, 40 % infill), **tree supports**, closed
enclosure. The bracket prints lying on its side (`vue = "impression"`).

| Printing the bracket in blue ASA, 3 h 12 ([MP4](../apercu/timelapse_patte_ra_v34.mp4)) |
| :---: |
| ![RA bracket timelapse](../apercu/timelapse_patte_ra_v34.gif) |

*Test print v0.34, the same body as v0.36 before the last corrections.*

## Hardware

- **Shoe in the pocket**: 1 × **M6** screw in the slot along the pocket, large washer on the bridge, nut under the
  bottom; 1 × **M3 × 6** horizontal screw into the tapped hole of the latch-side wall, tightened from the cavity
  open at the top.
- **Lantern on the flange**: 2 × **M3 × 16** screws and 2 × **M3 nuts**, slid into their pockets from the back of
  the flange.
- **Mount hub**: 2 × **M4 × 5** (or × 6) brass inserts and 2 × **M4 × 8** set screws on the flat.
- **Motor hub**: 2 × M3 screws at 120° on the motor shaft.

## Assembly, in this order

1. The mount hub on the brass D shaft, M4 screws on the flat.
2. The shoe in the pocket, between the rails, the bridge resting on the lips; push it against the latch-side wall.
3. The horizontal M3 screw into the latch-side wall.
4. The M6 screw and its washer, not fully tightened.
5. The two M3 nuts in their pockets at the back of the flange.
6. The motor block (motor, motor hub, spider, lantern) on the flange, its 2 M3 × 16 screws barely engaged. Turn the
   axis by hand a few revolutions so the lantern finds its place in both slots, then tighten alternately.

**Do not fully tighten the screws on the mount**: the bracket holds without moving and the axis turns freely.

## Main dimensions

Frame of `patte_ra_v36.scad`: pocket bottom = XY plane; X across, centred on the shoe; Y along (0 = latch-side
wall); Z up.

| Dimension | Value |
|---|---|
| Shoe, narrow part (W × L) | 19.2 × 24 mm |
| Shoe, wide part (W × L) | 39.6 × 33.5 mm |
| Shoe height | 11.5 mm |
| Face the shaft comes out of | X 28 |
| Shaft axis | Y 61.8, Z 47.7 (from the v0.34 test fit, ±2 mm, within the slots) |
| Hub clearance in the flange | Ø 38 |
| Lantern ears | ±30.5 mm; bracket slots ±4 mm in Y, lantern slots ±3 mm |

## CAD sources

- Bracket: [`patte_ra_v36.scad`](../patte_ra_v36.scad) (`vue` = `assemblage`, `piece`, `impression`,
  `incrustations`, `impression_incrustations`)
- Mount hub: [`moyeu_monture.scad`](../moyeu_monture.scad) with `noix_rallonge = -1.5`
- Lantern, spider, motor hub, cover: [`monture_eq5.scad`](../monture_eq5.scad) (`piece` variable)
- Render: `ra` scene of [`rendu/rendre_eq5.py`](../rendu/README.md)

Hardware licensed under [CC BY-NC-SA 4.0](../../../../LICENSE-HARDWARE), non-commercial use only.
