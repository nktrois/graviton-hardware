# EQ5 mount controller — ESP32 / ESP32-C6 + 2 × TMC2209 (or DRV8825 / A4988)

*English · [Français](README.fr.md)*

Minimal firmware with no external dependency to motorize a **Sky-Watcher EQ5** equatorial mount (`144`-tooth worm wheel, direct drive `1:1`) with two **NEMA 17** motors (`1.8°` / `200` steps/rev, `1.5 A`) driven by two **BIGTREETECH TMC2209** drivers (`1/64 → 1/256` StealthChop, the default, validated on the bench), **DRV8825** (`1/32`) or **A4988** (`1/16`).

## Recommended hardware

A dedicated microcontroller (an **ESP32** or **ESP32-C6**, separate from the focuser's) keeps the `STEP/DIR` pulses regular and smooth on both axes, whatever serial traffic the focuser has.

### Wiring (`config.h`)

| Signal | ESP32-C6 pin | Goes to |
| --- | --- | --- |
| `RA_STEP` / `RA_DIR` | GPIO `10` / GPIO `11` | **RA** driver (`TMC2209`, `DRV8825` or `A4988`) |
| `DEC_STEP` / `DEC_DIR` | GPIO `2` / GPIO `3` | **DEC** driver (`TMC2209`, `DRV8825` or `A4988`) |
| `EN` (shared, active low) | GPIO `5` *(GPIO `4` also held at `0 V`)* | `STOP` button *(normally closed)* → `EN` of both drivers *(+ `10 kΩ` pull-up to `3.3 V`)* |
| `MS2_A` / `MS2_B` *(standalone TMC2209)* | GPIO `6` / GPIO `7` *(steady +3.3 V)* | `MS2` pin of both TMC2209 (`1/64` interpolated to `1/256`, `MS1/RX/TX/CLK` left open) |
| `TMC_RX` / `TMC_TX` *(UART option)* | GPIO `6` / GPIO `7` (`1 kΩ`) | Optional (`#define AVEC_TMC_UART`; `tmc2209.h` bit-bangs `9600` baud on `RX`) |

### Option 1 — Standalone TMC2209 drivers `1/64 → 1/256` (`MICROPAS = 64`, the default)
- **`VIO = +3.3 V` is required** on each TMC2209; **`GPIO 6 / 7` → `MS2`** (`+3.3 V` from the ESP32) with **`MS1`, `RX`, `TX`, `CLK` left open** (native `1/64` microstepping interpolated to `1/256` in silent **StealthChop**, with automatic current reduction at standstill).
- **`VREF`** measured on the potentiometer: **`1.15–1.30 V`** as shipped ($\approx 820\text{–}910\text{ mA}$ RMS, suited to `1.5 A` peak NEMA 17).

### Option 2 — TMC2209 drivers in UART mode (`#define AVEC_TMC_UART`, `MICROPAS = 64`)
The `tmc2209.h` module (no external library) sets `1/64 → 1/256` microstepping, **StealthChop** and the RMS currents (`900 mA` tracking, `500 mA` hold) on the **`RX` (`PDN_UART`)** pin, with a `1 kΩ` series resistor between TX and RX:
- **RA driver (`TMC_ADDR_RA = 0`)**: `MS1 = GND` (or open), `MS2 = GND` (or open)
- **DEC driver (`TMC_ADDR_DEC = 1`)**: `MS1 = VIO (3.3 V)`, `MS2 = GND` (or open)

### Option 3 — DRV8825 drivers (`MICROPAS = 32`)
- Tie **`SLP = RST = M0 = M1 = M2 = 3.3 V`** (`1/32` step) on each DRV8825; leave **`FLT` unconnected**.
- **`VREF`**: **`0.50 V`** (`I_max = 2 × VREF = 1.0 A` with an `R100` shunt).

### Option 4 — A4988 drivers (`MICROPAS = 16`)
- Bridge **`RESET ↔ SLEEP`** on each A4988 + **`MS1 = MS2 = MS3 = 3.3 V`** (`1/16` step) + **`VDD = 3.3 V`**.
- **`VREF`** (`~1.0 A` max): `0.75–0.80 V` (`R100`), `1.50–1.60 V` (`R200`), `0.38–0.40 V` (`R050`).

> [!IMPORTANT]
> **Power**: feed `VMOT`/`VS` with **12 V DC** (with a **`47 to 100 µF / ≥ 25 V`** electrolytic capacitor as close as possible to each module, **white `−` stripe on `GND`**) and `VIO`/`VDD` with **`3.3 V`**. Always connect the motors **before** the `12 V`, and never unplug them while powered.

## Mechanical resolution in direct drive (1:1)

With `200` steps/rev (`1.8°`) NEMA 17 motors on the EQ5's `144`-tooth wheel:

- **TMC2209 mode (`1/64 → 1/256`, default):** **`1,843,200` microsteps per full revolution** (`0.703″` per microstep, `0.176″` interpolated), sidereal rate `21.39 microsteps/s` (`15.04″/s`).
- **DRV8825 mode (`1/32`):** **`921,600` microsteps per full revolution** (`1.41″` per microstep), sidereal rate `10.70 microsteps/s`.
- **A4988 mode (`1/16`):** **`460,800` microsteps per full revolution** (`2.81″` per microstep), sidereal rate `5.35 microsteps/s`.
- If an external pulley/belt reduction is added later, set `REDUCTION_EXTERNE` in `config.h`.

## Serial protocol (`9600` baud)

**LX200** compatible, plus Graviton extensions, driven natively by [graviton-software](https://github.com/nktrois/graviton-software), the Graviton desktop software:

| Command | Action | Reply |
| --- | --- | --- |
| `:GVP#` / `:GVN#` | Controller name and version | `Graviton-EQ5#` / `0.3.5#` |
| `:GR#` / `:GD#` | Read RA (`HH:MM:SS`) and DEC (`±DD*MM:SS`) | String ending in `#` |
| `:GS#` | Compact Graviton status (`tracking,goto,ra_h,dec_deg,steps_ra,steps_dec,side,limit,parked`) | String ending in `#` |
| `:Gm#` | Pier side (`W` before the meridian, `E` after a flip) | `W#` / `E#` |
| `:hF#` / `:hP#` / `:hR#` | Mount at its home position (counterweight down, tube to the pole) / park then stop tracking / unpark | None / `1` or `0` / None |
| `:SG±HH#` / `:SCMM/DD/YY#` / `:SLHH:MM:SS#` | UTC offset, date, local time (UTC = local + offset) | `1` / `0` |
| `:SgDDD*MM#` / `:St±DD*MM#` | Longitude (positive **west**, LX200 convention), latitude | `1` / `0` |
| `:SrHH:MM:SS#` / `:Sd±DD*MM:SS#` | Set target coordinates | `1` / `0` |
| `:MS#` / `:CM#` / `:Q#` | Start GoTo / Sync / Stop | `0` / `Synced#` |
| `:D#` | Slew state | `\|#` while a GoTo is running, else `#` |
| `:Mg[n\|s\|e\|w]XXXX#` | **PulseGuide** pulse (`XXXX` in ms, up to `10000 ms`) | None |
| `:Mn#` / `:Ms#` / `:Me#` / `:Mw#` / `:Qn#`... | Manual moves and per-axis stop | None |
| `:RG#` / `:RC#` / `:RM#` / `:RS#` | Manual rates (`1×`, `16×`, `64×`, maximum rate) | None |
| `:XV#` / `:XV<n>#` | Read / set the maximum rate for GoTo, park and fast moves (`1` to `360×`, `64×` at power-up, not saved) | `064#` / `1` |
| `:TQ#` / `:TL#` / `:Td#` | Sidereal / lunar tracking / off | `1` |
| `:Tc±R,±D#` | Continuous predictive RA / DEC offset (`″/s`, max `±20`) | `1` / `0` |

## Fixes 0.3.1 to 0.3.5

- **0.3.5**: `:XV<n>#` sets the maximum rate live (`1` to `360×`), `:XV#` reads it; `:RS#` follows it. It goes back to
  `VITESSE_MAX_SIDERAL` (`64×`) at every power-up. Test script: `firmware/tests/essai_vitesse.py`.
- **0.3.4**: GoTo, park and fast moves capped at `64×` with a `0.3 °/s²` ramp. In an unloaded test, the DEC axis lost
  steps at `360×`. On the laser bench with the Mak 150 mounted, no lost step was measured up to `360×` in
  RA and up to `192×` in DEC (the highest rate tested on that axis).

- **0.3.3**: optional dead-man timeout. After `:hW<ms>#` (reply `1`), a manual move (`:Mn/Ms/Me/Mw#`) stops by itself
  if it is not repeated within that time: if the software crashes or the USB cable comes out, the mount does not keep
  moving. `:hW0#` turns it off; it is off at power-up, for software that sends `:Me#` only once.
- **0.3.2**: direction of RA GoTo, hand controller and guiding. Tracking turns the motor in the + direction while
  keeping RA constant, so a move to the west turns the motor the same way and lowers RA. Before this fix, RA GoTos
  went the mirror way. The PC tests now count the real motor steps (`GRAVITON_COMPTER_PAS=1`) and check that
  direction (`essai_sens_physique`).
- **0.3.1**: a manual move in Dec stops at the pole instead of crossing it (the N button used to change direction
  from one press to the next).

## Pier side and meridian (v0.3)

The axes are tracked in mechanical coordinates (`modele.h`): a DEC axis beyond 90° means the tube has gone to the
east of the pier. Until the mount knows the time and longitude, it behaves like v0.2 (shortest GoTo, never a flip).
Once `:SC`, `:SL`, `:SG` and `:Sg` have been received (graviton-software sends them on connection):

- **GoTo**: the mount picks the side where the counterweight stays down. A target more than 3 min west of the
  meridian (`HYSTERESIS_MERIDIEN_H`) puts the tube on the east side: that is the flip. The RA axis never takes the
  counterweight over the top.
- **Guiding and hand controller**: on the east side, the DEC motor runs reversed so that `:Mgn#` and `:Mn#` always go
  north.
- **Limit**: if tracking takes the tube 15 min past the meridian without a flip (`LIMITE_MERIDIEN_H`), tracking stops
  (`limit = 1` in `:GS#`) so that the tube does not hit the tripod. `:TQ#` or a GoTo restarts it.
- **Home and park**: power the mount on with the counterweight down and the tube pointing at the pole; graviton-software
  sends `:hF#` after the time. `:hP#` brings it back there at the end of the night and stops tracking. A sync
  (`:CM#`) keeps the pier side the mount believes it is on.

### Tests without the board

The geometry is tested on a PC, and the whole firmware runs on a PC as LX200 over stdin/stdout, with a clock sped up
60 times:

```bash
g++ -std=c++17 -o test_modele firmware/tests/test_modele_monture.cpp && ./test_modele
g++ -std=c++17 -O2 -o monture_pc firmware/tests/monture_pc.cpp
python firmware/tests/essai_monture_pc.py ./monture_pc
```

Checked this way: flip (target found again within 1″), north pulse on the east side, meridian limit, home and park,
v0.2 behaviour without the time. Not checked on the real EQ5: the real direction of the DEC motor (`INVERSER_DEC`) and
the 15 min limit; check them yourself with the tube watched.

## Build (`arduino-cli`)

```bash
arduino-cli compile --fqbn esp32:esp32:esp32c6:FlashMode=dio firmware/monture
```
