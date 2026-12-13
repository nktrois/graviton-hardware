# Graviton hardware

*English · [Français](README.fr.md)*

Part of the [Graviton](https://github.com/nktrois/graviton) project. Desktop software: [graviton-software](https://github.com/nktrois/graviton-software).

<p align="center"><img src="hardware/monture/eq5/apercu/graviton-mount-boomerang.gif" width="460" alt="EQ5 mount in motion, accelerated boomerang"></p>
<p align="center"><em>The real EQ5 mount driven by Graviton, 12× speed, forward and reverse.</em></p>

ESP32 telescope motorization, fully 3D-printed: a direct drive on both axes of a manual **Sky-Watcher EQ5** mount
and a motorized focuser for a **Maksutov 150/1800**, for planetary imaging. Everything on this page is printed,
fitted and working on the real hardware.

> [!IMPORTANT]
> **Tested on the bench and in daylight, not yet under the night sky.** The parts, both firmwares and the
> autofocus work on the real telescope. The project keeps growing; what already works is shared now for those
> who want to build a motorized EQ5. Use it **under supervision**: the firmware has no travel limits, so stay
> next to the mount during every GOTO.

| DEC axis on the EQ5 | RA axis on the EQ5 (v0.36) | Focuser on the Mak 150 |
| :---: | :---: | :---: |
| ![DEC axis fitted](hardware/monture/eq5/axe-dec/apercu/photo_dec_valide_2.jpg) | ![RA axis v0.36 fitted](hardware/monture/eq5/axe-ad/apercu/photo_ad_1.jpg) | ![Focuser fitted](hardware/focuser/mak150/apercu/photo_focuser_profil.jpg) |
| **Motor block** | **Electronics enclosure** | **Shaft-end caps** |
| ![EQ5 motor block](hardware/monture/eq5/apercu/photo_bloc_moteur_eq5.jpg) | ![EQ5 enclosure](hardware/monture/eq5/apercu/photo_boitier_eq5.jpg) | ![Cap on the mount](hardware/monture/eq5/boutons/apercus/00-graviton-monture.jpg) |

| Complete setup (both RA + DEC motors) | Overview with focuser and camera |
| :---: | :---: |
| ![Complete setup Mak 150 on motorized EQ5](hardware/monture/eq5/apercu/photo_setup_complet.jpg) | ![Overview Mak 150, focuser and motorized EQ5](hardware/monture/eq5/apercu/photo_setup_complet_droit.jpg) |

## What works today

| Part | Status | Page |
|---|---|---|
| **EQ5, DEC axis** | ✅ bracket v0.7, validated on the mount | [DEC axis](hardware/monture/eq5/axe-dec/README.md) |
| **EQ5, RA axis** | ✅ bracket v0.36, fitted and tested on the mount | [RA axis](hardware/monture/eq5/axe-ad/README.md) |
| **EQ5 electronics enclosure** | ✅ printed, wiring validated on the bench | [EQ5](hardware/monture/eq5/README.md#electronics-enclosure) |
| **Mount firmware** | ✅ v0.3.5, LX200, both axes | [firmware/monture](firmware/monture/README.md) |
| **Mak 150 focuser** | ✅ v0.7, printed and fitted | [focuser](hardware/focuser/mak150/README.md) |
| **Focuser control box** | ✅ v0.4, printed and in use (encoder, OLED screen) | [control box](hardware/focuser/boitier/README.md) |
| **Focuser firmware** | ✅ Moonlite protocol (NINA, ASCOM, INDI) | [firmware/focuser](firmware/focuser/README.md) |
| **Shaft-end caps** | ✅ 9 two-colour models printed | [caps](hardware/monture/eq5/boutons/README.md) |

## On the printer

[![Printed with Vitrous](https://img.shields.io/badge/printed_with-Vitrous-2E54DD)](https://github.com/nktrois/vitrous)

The mount parts and the caps are printed in ASA on a Flashforge Creator 5 Pro; the prints below were sliced, sent
and filmed with [Vitrous](https://github.com/nktrois/vitrous), the open-source printer control app from the same
author. The focuser and the electronics enclosure were printed in PETG on a Creality Ender 3. Why ASA, and how to print the mount in strong PETG if your printer has no enclosure:
[which material](hardware/monture/eq5/README.md#which-material-and-why).

| DEC bracket v0.7, 1 h 32 | RA bracket in blue ASA, 3 h 12 | 8 caps on one plate, 5 h 18 |
| :---: | :---: | :---: |
| ![DEC bracket timelapse](hardware/monture/eq5/apercu/timelapse_patte_dec_v07.gif) | ![RA bracket timelapse](hardware/monture/eq5/apercu/timelapse_patte_ra_v34.gif) | ![Caps timelapse](hardware/monture/eq5/boutons/apercus/timelapse_boutons.gif) |

## How it works

- **Mount**: a short NEMA 17 turns each EQ5 worm directly, with no belt and no gearbox, through a jaw coupling with
  a TPU spider. Two TMC2209 give `0.70″` per microstep. The ESP32-C6 speaks LX200, with a continuous rate command,
  a meridian limit, a pole stop and a dead-man switch for remote control.
- **Focuser**: a `28BYJ-48` turns the Mak's focus knob directly, screwed on in place of the rear-cell screws, no
  drilling. The firmware speaks Moonlite: any astronomy software recognises it.

**Latest measurements**: focuser reversal error 257 ± 20 steps (now absorbed by the approach of the
autofocus), and the mount's travel limits around the pole (the motor blocks touch the mount in one combined
zone).

## Repository layout

```
hardware/monture/eq5/   the mount: DEC and RA axes, motor block, enclosure, caps, renders
hardware/focuser/       the Mak 150 focuser, its control box and motor choice
firmware/monture/       LX200 firmware for the ESP32-C6 (both axes)
firmware/focuser/       Moonlite firmware for the focuser
```


## License

Open plans and code, **free for non-commercial use**. Firmware and software under the [PolyForm Noncommercial License 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0) (`LICENSE`); CAD, STL files and documentation under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) (`LICENSE-HARDWARE`). Build it, modify it and share it for personal, educational or research use. **Selling it, or using it in a commercial product, needs my written permission: for commercial use, contact me.**
