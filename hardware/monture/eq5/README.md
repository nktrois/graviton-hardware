# Sky-Watcher EQ5 motorization

*English · [Français](README.fr.md)*

Current version: **DEC axis v0.7 validated** on a real EQ5, **RA axis v0.36 fitted and tested**
on the mount, mount hubs with M4 set screws in brass inserts.

<p align="center"><img src="apercu/rendu_eclate.jpg" width="560" alt="Exploded motor block"></p>

A short NEMA 17 turns each EQ5 worm directly (`144`-tooth wheel), with no belt and no gearbox. A jaw coupling with
a TPU 95A spider takes up misalignment. Two TMC2209 at `1/64` (interpolated to `1/256`) give `0.70″` per
microstep. The motor block is the same on both axes; only the bracket that holds it against the housing changes.
The LX200 firmware is in [`firmware/monture/`](../../../firmware/monture/README.md).

## Real hardware on the EQ5

Printed in **ASA** (spiders in TPU 95A) on a **Flashforge Creator 5 Pro**, heat-set brass inserts:

| DEC axis | RA axis (v0.36) | Assembled motor block |
| :---: | :---: | :---: |
| ![DEC axis fitted](axe-dec/apercu/photo_dec_valide_2.jpg) | ![RA axis v0.36 fitted](axe-ad/apercu/photo_ad_1.jpg) | ![Motor block](apercu/photo_bloc_moteur_eq5.jpg) |

| Complete setup (both RA + DEC motors) | Full overview on tripod |
| :---: | :---: |
| ![Complete setup Mak 150 on motorized EQ5](apercu/photo_setup_complet.jpg) | ![Overview Mak 150 and motorized EQ5](apercu/photo_setup_complet_droit.jpg) |

## The two axes

| DEC axis: bracket v0.7 | RA axis: bracket v0.36 |
| :---: | :---: |
| ![DEC axis, labelled render](apercu/rendu_dec.jpg) | ![RA axis, labelled render](apercu/rendu_ra.jpg) |
| ✅ validated · [DEC axis page](axe-dec/README.md) | ✅ fitted and tested · [RA axis page](axe-ad/README.md) |

*Blender Cycles renders of the actual STL files ([scripts](rendu/README.md)). The grey DEC housing is the envelope
measured with a ruler; the RA one is left out to show the shoe.*

Each axis page gives the parts, hardware, assembly order and the dimensions measured on the mount.

## Parts

| Part | Qty | Material | Role | CAD | STL |
|---|---|---|---|---|---|
| DEC bracket v0.7 | × 1 | ASA | plate on the 2 M4 tapped holes + tongue clamped in the U channel | [`pattes_v07.scad`](pattes_v07.scad) | [`patte_dec_v07.stl`](stl/patte_dec_v07.stl) |
| RA bracket v0.36 | × 1 | ASA | shoe in the pocket, bridge and flange coaxial with the shaft; Ø 38 hub clearance, 2D lantern adjustment (±4 mm slots with sliding M3 nuts + the lantern's ±3 mm slots) | [`patte_ra_v36.scad`](patte_ra_v36.scad) | [`patte_ra_v36.stl`](stl/patte_ra_v36.stl) |
| Lantern | × 2 | ASA | Ø 35 tower holding the motor, M3 ears at ±30.5 with ±3 slots | [`monture_eq5.scad`](monture_eq5.scad) | [`lanterne.stl`](stl/lanterne.stl) |
| RA mount hub | × 1 | black ASA | on the Ø 6 brass D shaft, 1.5 mm shorter | [`moyeu_monture.scad`](moyeu_monture.scad) `noix_rallonge = -1.5` | [`moyeu_monture.stl`](stl/moyeu_monture.stl) |
| DEC mount hub | × 1 | black ASA | the same, 6 mm longer | [`moyeu_monture.scad`](moyeu_monture.scad) `noix_rallonge = 6` | [`moyeu_monture_dec.stl`](stl/moyeu_monture_dec.stl) |
| Motor hub | × 2 | ASA | coupling half on the NEMA Ø 5 shaft | [`moyeu_nema.scad`](moyeu_nema.scad) | [`moyeu_nema.stl`](stl/moyeu_nema.stl) |
| Spider | × 2 | TPU 95A | flexible spider between the jaws | [`monture_eq5.scad`](monture_eq5.scad) | [`etoile.stl`](stl/etoile.stl) |
| Cover | × 2 | ASA | vented cover engraved `GRAVITON`, slot for the JST-PH plug | [`monture_eq5.scad`](monture_eq5.scad) | [`capot.stl`](stl/capot.stl) |

## Common hardware

- **Mount hubs**: D bore Ø 6.14; 2 × **M4 × 5** (or × 6) brass inserts and 2 × **M4 × 8** set screws, at 0° (on
  the flat) and 135°.
- **Motor hubs**: 2 × M3 screws at 120° on the motor shaft.
- **Lanterns**: 2 × M3 screws each; on DEC into M3 × 5 brass inserts in the bracket, on RA (v0.36) M3 × 16 screws
  and M3 nuts sliding in the bracket slots.
- How each bracket is held on the housing: see its axis page.

## Printing

- ASA on a Flashforge Creator 5 Pro, strong profile (5 walls, 40 % infill), **tree supports**, closed enclosure.
- The electronics enclosure is in PETG, printed on a Creality Ender 3.
- Colours: mount hubs in black ASA, brackets and functional parts in blue ASA.
- Spiders in TPU 95A.

### Which material, and why

- **ASA for the mount parts.** The mount lives outside, so ASA is used for its UV resistance, and above all
  because it creeps less than PETG under the constant load the brackets carry: the motor stays aligned with the
  worm night after night.
- **TPU 95A for the spiders.** The coupling has to stay flexible to take up the small misalignment between motor and
  worm. Do not print it in a rigid material.
- **PETG for the focuser and the enclosure.** They carry little load; PETG is enough and prints on any open
  printer.

**ASA is hard to print for you?** It warps and needs a closed, warm enclosure, which many printers do not have. Try
a strong PETG instead:

- 6 walls, 5 top and bottom layers, 50 to 60 % gyroid infill;
- nozzle at the hot end of your filament's range for good layer bonding, little part cooling;
- the same orientation as in ASA (RA bracket lying on its side, tree supports);
- check the screws and the alignment after the first nights: PETG creeps more under load.

The mount has not been tested in PETG: if you build it that way, tell us how it holds up.

| DEC bracket v0.7: 1 h 32 ([MP4](apercu/timelapse_patte_dec_v07.mp4)) | RA bracket in blue ASA (v0.34, same body as v0.36): 3 h 12 ([MP4](apercu/timelapse_patte_ra_v34.mp4)) | `GRAVITON` cover |
| :---: | :---: | :---: |
| ![DEC bracket timelapse](apercu/timelapse_patte_dec_v07.gif) | ![RA bracket timelapse](apercu/timelapse_patte_ra_v34.gif) | ![Cover](apercu/photo_capot_nema_eq5.jpg) |

## Electronics enclosure

| Closed | Open | Printed (Ender 3, PETG) |
| :---: | :---: | :---: |
| ![Enclosure render](apercu/rendu_boitier_v04.jpg) | ![Enclosure exploded](apercu/rendu_boitier_eclate_v04.jpg) | ![Real enclosure](apercu/photo_boitier_eq5.jpg) |

[`boitier_monture.scad`](boitier_monture.scad) (v0.4), STL [`base`](stl/boitier_monture_base.stl) and
[`lid`](stl/boitier_monture_couvercle.stl). A `184 × 112 × 52 mm` box strapped to a tripod leg with Velcro. It takes
a full `150 × 100 mm` perfboard on 4 M3 standoffs, with `39.5 mm` free above the board (ESP32-C6 on headers,
TMC2209 heatsinks, capacitors).

- **Left side**: window for the ESP32-C6's two USB-C ports.
- **Right side**: `12 V` DC5521 jack.
- **Back**: two `7 × 5.5 mm` notches `RA` and `DEC` for the motor cables (or GX12 connectors with
  `connecteurs_moteur = "gx12"`).
- **Lid**: latching emergency `STOP` button (cuts `ENABLE`), `12 V` indicator LED, vents above the drivers. No
  screen: all control goes through the PC over LX200.

### Wiring (`firmware/monture/config.h`, validated on the bench)

| Module | Pin | ESP32-C6 / power |
|---|---|---|
| RA driver (TMC2209) | `STEP` / `DIR` | GPIO 10 / 11 |
| DEC driver (TMC2209) | `STEP` / `DIR` | GPIO 2 / 3 |
| Motor coils | `B2 B1 A1 A2` | red, green, blue, black |
| Both drivers + `STOP` button | `EN` (active low) | GPIO 5 → `STOP` (normally closed) → `EN`, 10 kΩ pull-up to 3.3 V (never 12 V); GPIO 4 held at 0 V |
| Microstepping `1/64` → `1/256` | `MS2` | GPIO 6 / 7 at 3.3 V; `MS1`, `RX`, `TX`, `CLK` unconnected; `VREF ≈ 1.15–1.30 V` (820–910 mA) |
| UART (option `AVEC_TMC_UART`) | `PDN_UART` | GPIO 6 / 7 (or 20 / 21) through 1 kΩ |
| Power | `VMOT` | 12 V, 47–100 µF / ≥ 25 V capacitor right at each TMC2209 |
| Logic | `VIO` / `GND` | 3.3 V from the ESP32-C6 (required); common ground 12 V / ESP32 |
| 12 V indicator | 3 mm LED | 2.2 kΩ resistor between +12 V and GND |

## Shaft-end caps

Once the motors are fitted, two brass shaft ends are left bare: 9 two-colour caps, all printed, to screw onto them, in
[`boutons/`](boutons/README.md). No. 00 is the one fitted on the mount.

## Generating the STL files

```bash
openscad -D 'vue="impression"' -o stl/patte_dec_v07.stl pattes_v07.scad
openscad -D 'vue="impression"' -o stl/patte_ra_v36.stl patte_ra_v36.scad
openscad -D noix_rallonge=-1.5 -o stl/moyeu_monture.stl moyeu_monture.scad
openscad -D noix_rallonge=6 -o stl/moyeu_monture_dec.stl moyeu_monture.scad
openscad -D 'piece="lanterne"' -o stl/lanterne.stl monture_eq5.scad
```

Parts in `monture_eq5.scad`: `lanterne`, `capot`, `moyeu_nema`, `noix_eq5`, `etoile`, plus `assemblage`, `coupe` and
`vue_eclatee` for the views. Renders are rebuilt with the scripts in [`rendu/`](rendu/README.md).

Hardware licensed under [CC BY-NC-SA 4.0](../../../LICENSE-HARDWARE), non-commercial use only.
