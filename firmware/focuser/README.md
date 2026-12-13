# Focuser firmware

*English · [Français](README.fr.md)*

Arduino sketch for any ESP32 DevKit.

- Works with a **28BYJ-48 + ULN2003** or a **NEMA + STEP/DIR driver** (TMC2209, DRV8825, A4988): one line in `config.h`.
- **Control box:** short press = small step, hold = continuous move, FAST toggles slow / fast (LED), AUTOFOCUS button wired (no action in this firmware).
- **Moonlite protocol** over USB at 9600 baud: use the Moonlite driver in NINA, ASCOM or INDI.
- **Backlash compensation:** inward moves overshoot and come back, so the focuser always settles from the same side.
- Smooth acceleration, position saved in flash, motor released when idle.

| Function | ESP32 pin |
|---|---|
| ULN2003 IN1–IN4 | 19, 18, 5, 17 |
| STEP / DIR / EN | 26 / 27 / 25 |
| Button in / out / fast / autofocus (to GND) | 32 / 33 / 13 / 14 |
| LED fast / autofocus | 4 / 23 |
| On-board LED (motor moving) | 2 |

The printed focuser it drives: [`hardware/focuser/mak150/`](../../hardware/focuser/mak150/README.md).

Software licensed under the [PolyForm Noncommercial License 1.0.0](../../LICENSE), non-commercial use only.
