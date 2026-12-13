# Focuser control box

*English · [Français](README.fr.md)*

**Status: v0.4 printed in PETG and in use with the focuser on the Mak 150.**

| Exploded view | Closed | Board bay |
| :---: | :---: | :---: |
| ![Exploded view](apercu/console_exploded.png) | ![Closed box](apercu/console_closed.png) | ![Board bay](apercu/console_bay.png) |

An inclined desk box that holds all the focuser electronics: the ESP32-C6, the ULN2003 board of the `28BYJ-48`,
a 0.96" SSD1306 OLED screen, an EC11 rotary encoder, a 2 cm lever microswitch and two 5 mm LEDs. One USB-C cable
goes to the PC (it also powers the motor), one cable goes to the focuser.

- **Encoder**: turn to move the focuser; click to switch between slow and fast (`FAST` LED lit in fast).
- **Screen**: position, speed and connection state; Graviton animation at startup.
- **`AUTOFOCUS` lever**: wired, with its LED; no action in the current firmware.
- **From the PC**: NINA, ASCOM, INDI or graviton-software drive it over USB with the Moonlite protocol.

Footprint `164 × 138 mm`, `48 mm` high at the front and `72 mm` at the back.

## Parts

| File | Print |
|---|---|
| [`stl/base_molette.stl`](stl/base_molette.stl) | PETG, flat on its bottom, no supports |
| [`stl/panneau_molette.stl`](stl/panneau_molette.stl) | PETG, engraved face up, no supports |

Source: [`boitier_molette.scad`](boitier_molette.scad) (OpenSCAD). The `piece` variable selects `base`, `panneau`,
`assemblage` or the views.

- The board bay is a free `156 × 106 mm` rectangle with no pillar inside: it takes a whole `150 × 100 mm`
  perfboard on four M3 bosses (`142 × 92 mm` spacing, `4 mm` high), or a breadboard laid flat with
  `plots_plaque = false`.
- The lid is held by four corner pillars with vertical brass M3 inserts (`Ø 4.2 mm` holes), set from the top with a
  soldering iron at about 215 °C in PETG.
- Under the lid: four M2 standoffs for the screen and a slotted M2 bracket for the microswitch.
- A wide `30 × 20 mm` USB-C window on the right side, a `14 × 12 mm` notch at the back for the motor cable.

| Lid, top | Lid, underside |
| :---: | :---: |
| ![Lid](apercu/panneau_molette.png) | ![Lid underside](apercu/panneau_dessous_molette.png) |

Hardware: 8 brass M3 inserts (4 pillars + 4 board bosses), M3 and M2 screws, one `150 × 100 mm` perfboard.

## Wiring

![Wiring diagram](apercu/circuit_molette.svg)

| Component | Pin | ESP32-C6 |
|---|---|---|
| ULN2003 | IN1, IN2, IN3, IN4 | GPIO 19, 18, 5, 20 |
| ULN2003 | + / − | 5V (USB) / GND, jumper J1 closed |
| OLED 0.96" SSD1306 | VCC / GND / SDA / SCL | 3V3 / GND / GPIO 21 / GPIO 22 |
| EC11 encoder, rotation | A · C · B | GPIO 4 · GND · GPIO 6 |
| EC11 encoder, click (FAST) | SW1 / SW2 | GPIO 7 / GND |
| AF microswitch | NO / COM | GPIO 12 / GND |
| FAST LED | + / − | GPIO 23 through 330 Ω / GND |
| AF LED | + / − | GPIO 8 through 330 Ω / GND |

The buttons need no resistor: the firmware enables the ESP32's internal pull-ups. The pins are those of
[`firmware/focuser/config.h`](../../../firmware/focuser/config.h).

Hardware licensed under [CC BY-NC-SA 4.0](../../../LICENSE-HARDWARE), non-commercial use only.
