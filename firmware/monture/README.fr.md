# Contrôleur monture EQ5 — ESP32 / ESP32-C6 + 2 × TMC2209 (ou DRV8825 / A4988)

*[English](README.md) · Français*

Firmware minimaliste sans dépendance externe pour motoriser une monture équatoriale **Sky-Watcher EQ5** (roue `144` dents, prise directe `1:1`) avec deux moteurs **NEMA 17** (`1,8°` / `200` pas/tour, `1,5 A`) pilotés par deux drivers **BIGTREETECH TMC2209** (`1/64 → 1/256` StealthChop, actif par défaut — validé sur banc), **DRV8825** (`1/32`) ou **A4988** (`1/16`).

## Architecture matérielle recommandée

Un microcontrôleur dédié (**ESP32** ou **ESP32-C6** séparé de celui du focuser) assure des impulsions `STEP/DIR` régulières et sans à-coups sur les deux axes, indépendamment des rafraîchissements série du focuser.

### Câblage (`config.h`)

| Signal | Broche ESP32-C6 | Destination |
| --- | --- | --- |
| `RA_STEP` / `RA_DIR` | GPIO `10` / GPIO `11` | Driver **AD** (`TMC2209`, `DRV8825` ou `A4988`) |
| `DEC_STEP` / `DEC_DIR` | GPIO `2` / GPIO `3` | Driver **DEC** (`TMC2209`, `DRV8825` ou `A4988`) |
| `EN` (partagé, actif bas) | GPIO `5` *(GPIO `4` aussi forcé à `0 V`)* | Bouton `STOP` *(fermé au repos)* → `EN` des 2 drivers *(+ pull-up `10 kΩ` vers `3,3 V`)* |
| `MS2_A` / `MS2_B` *(TMC2209 autonome)* | GPIO `6` / GPIO `7` *(+3,3 V continu)* | Broche `MS2` des 2 TMC2209 (`1/64` lissé `1/256`, `MS1/RX/TX/CLK` vides) |
| `TMC_RX` / `TMC_TX` *(option UART)* | GPIO `6` / GPIO `7` (`1 kΩ`) | Optionnel (`#define AVEC_TMC_UART` ; `tmc2209.h` bit-bang `9600` bauds sur `RX`) |

### Option 1 — Drivers TMC2209 autonomes `1/64 → 1/256` (`MICROPAS = 64`, actif par défaut)
- **`VIO = +3,3 V` obligatoire** sur chaque TMC2209 ; **`GPIO 6 / 7` → `MS2`** (`+3,3 V` fourni par l'ESP32) avec **`MS1`, `RX`, `TX`, `CLK` laissés vides** (`1/64` micropas natif interpolé à `1/256` en **StealthChop** silencieux + réduction automatique du courant au repos).
- **Tension `VREF`** mesurée sur le potentiomètre : **`1,15–1,30 V`** d'usine ($\approx 820\text{–}910\text{ mA}$ RMS, adapté aux NEMA 17 `1,5 A` crête).

### Option 2 — Drivers TMC2209 en mode UART (`#define AVEC_TMC_UART`, `MICROPAS = 64`)
Le module `tmc2209.h` (sans bibliothèque externe) configure le micropas `1/64 → 1/256`, **StealthChop** et les courants RMS (`900 mA` suivi, `500 mA` maintien) sur la broche **`RX` (`PDN_UART`)** via résistance série `1 kΩ` entre TX et RX :
- **Driver AD (`TMC_ADDR_RA = 0`)** : `MS1 = GND` (ou vide), `MS2 = GND` (ou vide)
- **Driver DEC (`TMC_ADDR_DEC = 1`)** : `MS1 = VIO (3,3 V)`, `MS2 = GND` (ou vide)

### Option 3 — Drivers DRV8825 (`MICROPAS = 32`)
- Pont **`SLP = RST = M0 = M1 = M2 = 3,3 V`** (`1/32` de pas) sur chaque DRV8825 ; laisser **`FLT` non connecté**.
- **Réglage `VREF`** : **`0,50 V`** (`I_max = 2 × VREF = 1,0 A` sur shunt `R100`).

### Option 4 — Drivers A4988 (`MICROPAS = 16`)
- Pont **`RESET ↔ SLEEP`** sur chaque A4988 + **`MS1 = MS2 = MS3 = 3,3 V`** (`1/16` de pas) + **`VDD = 3,3 V`**.
- **Réglage `VREF`** (`~1,0 A` max) : `0,75–0,80 V` (`R100`), `1,50–1,60 V` (`R200`), `0,38–0,40 V` (`R050`).

> [!IMPORTANT]
> **Alimentation** : alimenter `VMOT`/`VS` en **12 V DC** (avec un condensateur électrolytique **`47 à 100 µF / ≥ 25 V`** au plus près de chaque module, **bande blanche `−` sur `GND`**) et `VIO`/`VDD` en **`3,3 V`**. Toujours brancher les moteurs **avant** le `12 V` et ne jamais les débrancher sous tension.

## Résolution mécanique en prise directe (1:1)

Avec des NEMA 17 `200` pas/tour (`1,8°`) sur la roue `144` dents de l'EQ5 :

- **Mode TMC2209 (`1/64 → 1/256`, défaut) :** **`1 843 200` micropas / tour complet** (`0,703 "` / micropas, `0,176 "` interpolé), vitesse sidérale `21,39 micropas/s` (`15,04 "/s`).
- **Mode DRV8825 (`1/32`) :** **`921 600` micropas / tour complet** (`1,41 "` / micropas), vitesse sidérale `10,70 micropas/s`.
- **Mode A4988 (`1/16`) :** **`460 800` micropas / tour complet** (`2,81 "` / micropas), vitesse sidérale `5,35 micropas/s`.
- Si une démultiplication externe par poulies/courroie est ajoutée plus tard, il suffit d'ajuster `REDUCTION_EXTERNE` dans `config.h`.

## Protocole série (`9600` bauds)

Compatible **LX200** + extensions Graviton, piloté nativement par [graviton-software](https://github.com/nktrois/graviton-software), le logiciel de bureau de Graviton :

| Commande | Action | Réponse |
| --- | --- | --- |
| `:GVP#` / `:GVN#` | Nom et version du contrôleur | `Graviton-EQ5#` / `0.3.5#` |
| `:GR#` / `:GD#` | Lire AD (`HH:MM:SS`) et DEC (`±DD*MM:SS`) | Chaîne terminée par `#` |
| `:GS#` | Statut compact Graviton (`suivi,goto,ra_h,dec_deg,pas_ra,pas_dec,côté,butée,parquée`) | Chaîne terminée par `#` |
| `:Gm#` | Côté du pilier (`W` avant le méridien, `E` après retournement) | `W#` / `E#` |
| `:hF#` / `:hP#` / `:hR#` | Monture en position de départ (contrepoids en bas, tube vers le pôle) / parcage puis suivi coupé / sortie du parc | Aucune / `1` ou `0` / Aucune |
| `:SG±HH#` / `:SCMM/JJ/AA#` / `:SLHH:MM:SS#` | Décalage TU, date, heure locale (TU = locale + décalage) | `1` / `0` |
| `:SgDDD*MM#` / `:St±DD*MM#` | Longitude (positive vers l'**ouest**, convention LX200), latitude | `1` / `0` |
| `:SrHH:MM:SS#` / `:Sd±DD*MM:SS#` | Définir les coordonnées cibles | `1` / `0` |
| `:MS#` / `:CM#` / `:Q#` | Lancer GoTo / Synchroniser / Stopper | `0` / `Synced#` |
| `:D#` | État du pointage | `\|#` si GoTo actif, sinon `#` |
| `:Mg[n\|s\|e\|w]XXXX#` | Impulsion **PulseGuide** (`XXXX` en ms, jusqu'à `10000 ms`) | Aucune |
| `:Mn#` / `:Ms#` / `:Me#` / `:Mw#` / `:Qn#`... | Déplacements manuels et arrêt par axe | Aucune |
| `:RG#` / `:RC#` / `:RM#` / `:RS#` | Vitesses manuelles (`1×`, `16×`, `64×`, vitesse max) | Aucune |
| `:XV#` / `:XV<n>#` | Lire / régler la vitesse max des GOTO, du parc et du mode rapide (`1` à `360×`, `64×` au démarrage, non mémorisée) | `064#` / `1` |
| `:TQ#` / `:TL#` / `:Td#` | Suivi sidéral / lunaire / arrêt | `1` |
| `:Tc±R,±D#` | Compensation prédictive continue AD / DEC (`"/s`, max `±20`) | `1` / `0` |

## Corrections 0.3.1 à 0.3.5

- **0.3.5** : `:XV<n>#` règle la vitesse max en direct (`1` à `360×`), `:XV#` la relit ; `:RS#` la suit. Elle revient à
  `VITESSE_MAX_SIDERAL` (`64×`) à chaque démarrage. Script d'essai : `firmware/tests/essai_vitesse.py`.
- **0.3.4** : GOTO, parc et mode rapide plafonnés à `64×`, avec une rampe de `0,3 °/s²`. Lors d'un essai à vide, l'axe DEC
  perdait des pas à `360×`. Au banc laser, Mak 150 monté, aucune perte de pas mesurée jusqu'à `360×` en AD
  et jusqu'à `192×` en DEC (vitesse la plus haute essayée sur cet axe).

- **0.3.3** : homme mort facultatif. Après `:hW<ms>#` (réponse `1`), un mouvement manuel (`:Mn/Ms/Me/Mw#`) s'arrête seul
  s'il n'est pas renvoyé dans ce délai : si le logiciel plante ou si l'USB se débranche, la monture ne part pas toute
  seule. `:hW0#` le coupe ; il est coupé au démarrage, pour les logiciels qui envoient `:Me#` une seule fois.
- **0.3.2** : sens des GOTO, de la raquette et du guidage en AD. Le suivi fait tourner le moteur dans le sens + en
  gardant l'AD constante ; un mouvement vers l'ouest tourne donc le moteur dans ce même sens et fait baisser l'AD.
  Avant, les GOTO en AD partaient en miroir. Les essais PC comptent maintenant les vrais pas moteur
  (`GRAVITON_COMPTER_PAS=1`) et vérifient ce sens (`essai_sens_physique`).
- **0.3.1** : un déplacement manuel en Déc s'arrête au pôle au lieu de le franchir (le bouton N changeait de sens
  d'un appui à l'autre).

## Côté du pilier et méridien (v0.3)

Les axes sont suivis en coordonnées mécaniques (`modele.h`) : l'axe DEC au-delà de 90° veut dire que
le tube est passé à l'est du pilier. Tant que la monture ne connaît pas l'heure et la longitude, elle
se comporte comme la v0.2 (GOTO au plus court, jamais de retournement). Une fois `:SC`, `:SL`, `:SG` et
`:Sg` reçus (graviton-software les envoie à la connexion) :

- **GOTO** : la monture choisit le côté où le contrepoids reste en bas. Une cible passée de plus de
  3 min à l'ouest du méridien (`HYSTERESIS_MERIDIEN_H`) fait passer le tube côté est : c'est le
  retournement. L'axe AD ne fait jamais passer le contrepoids par le haut.
- **Guidage et raquette** : côté est, le moteur DEC tourne à l'envers pour que `:Mgn#` et `:Mn#`
  montent toujours vers le nord.
- **Butée** : si le suivi emmène le tube 15 min après le méridien sans retournement
  (`LIMITE_MERIDIEN_H`), le suivi s'arrête (`butée = 1` dans `:GS#`) pour que le tube ne touche pas le
  trépied. `:TQ#` ou un GOTO le relancent.
- **Départ et parc** : on allume la monture contrepoids en bas, tube vers le pôle, et graviton-software
  envoie `:hF#` après l'heure. `:hP#` la ramène là en fin de nuit et coupe le suivi. Une
  synchronisation (`:CM#`) garde le côté du pilier où la monture se croit.

### Essais sans la carte

La géométrie se teste sur PC, et le firmware entier tourne sur PC en LX200 sur stdin/stdout, avec une
horloge accélérée 60 fois :

```bash
g++ -std=c++17 -o test_modele firmware/tests/test_modele_monture.cpp && ./test_modele
g++ -std=c++17 -O2 -o monture_pc firmware/tests/monture_pc.cpp
python firmware/tests/essai_monture_pc.py ./monture_pc
```

Vérifié ainsi : retournement (cible retrouvée à moins de 1″), impulsion nord côté est, butée du
méridien, départ et parcage, comportement de la v0.2 sans heure. Non vérifiés sur la vraie EQ5 : le sens réel du moteur
DEC (`INVERSER_DEC`) et la limite de 15 min ; contrôlez-les vous-même, tube surveillé.

## Compilation (`arduino-cli`)

```bash
arduino-cli compile --fqbn esp32:esp32:esp32c6:FlashMode=dio firmware/monture
```
