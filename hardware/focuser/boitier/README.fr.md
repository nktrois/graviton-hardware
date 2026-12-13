# Boîtier de commande du focuser

*[English](README.md) · Français*

**État : v0.4 imprimée en PETG et utilisée avec le focuser sur le Mak 150.**

| Vue éclatée | Fermé | Logement de la carte |
| :---: | :---: | :---: |
| ![Vue éclatée](apercu/console_exploded.png) | ![Boîtier fermé](apercu/console_closed.png) | ![Logement de la carte](apercu/console_bay.png) |

Un pupitre incliné qui contient toute l'électronique du focuser : l'ESP32-C6, la carte ULN2003 du `28BYJ-48`, un
écran OLED 0,96" SSD1306, un encodeur rotatif EC11, un microrupteur à levier de 2 cm et deux LED 5 mm. Un câble
USB-C part vers le PC (il alimente aussi le moteur), un câble part vers le focuser.

- **Molette** : on tourne pour déplacer le focuser ; un clic bascule entre lent et rapide (LED `FAST` allumée en rapide).
- **Écran** : position, vitesse et état de la connexion ; animation Graviton au démarrage.
- **Levier `AUTOFOCUS`** : câblé, avec sa LED ; sans action dans le firmware actuel.
- **Depuis le PC** : NINA, ASCOM, INDI ou graviton-software le pilotent en USB avec le protocole Moonlite.

Encombrement `164 × 138 mm`, `48 mm` de haut à l'avant et `72 mm` à l'arrière.

## Les pièces

| Fichier | Impression |
|---|---|
| [`stl/base_molette.stl`](stl/base_molette.stl) | PETG, à plat sur le fond, sans support |
| [`stl/panneau_molette.stl`](stl/panneau_molette.stl) | PETG, gravure vers le haut, sans support |

Source : [`boitier_molette.scad`](boitier_molette.scad) (OpenSCAD). La variable `piece` choisit `base`, `panneau`,
`assemblage` ou les vues.

- Le logement de la carte est un rectangle libre de `156 × 106 mm`, sans aucun pilier dedans : il prend une plaque
  à pastilles entière de `150 × 100 mm` sur quatre plots M3 (entraxe `142 × 92 mm`, `4 mm` de haut), ou une
  breadboard posée à plat avec `plots_plaque = false`.
- Le panneau tient sur quatre piliers d'angle avec inserts laiton M3 verticaux (trous `Ø 4,2 mm`), posés par le
  dessus au fer à souder, vers 215 °C dans le PETG.
- Sous le panneau : quatre colonnettes M2 pour l'écran et une équerre M2 à oblongs pour le microrupteur.
- Une grande fenêtre USB-C de `30 × 20 mm` sur le flanc droit, une encoche de `14 × 12 mm` à l'arrière pour le câble moteur.

| Panneau, dessus | Panneau, dessous |
| :---: | :---: |
| ![Panneau](apercu/panneau_molette.png) | ![Dessous du panneau](apercu/panneau_dessous_molette.png) |

Matériel : 8 inserts laiton M3 (4 piliers + 4 plots de carte), vis M3 et M2, une plaque à pastilles `150 × 100 mm`.

## Câblage

![Schéma de câblage](apercu/circuit_molette.svg)

| Composant | Broche | ESP32-C6 |
|---|---|---|
| ULN2003 | IN1, IN2, IN3, IN4 | GPIO 19, 18, 5, 20 |
| ULN2003 | + / − | 5V (USB) / GND, cavalier J1 fermé |
| OLED 0,96" SSD1306 | VCC / GND / SDA / SCL | 3V3 / GND / GPIO 21 / GPIO 22 |
| Encodeur EC11, rotation | A · C · B | GPIO 4 · GND · GPIO 6 |
| Encodeur EC11, clic (FAST) | SW1 / SW2 | GPIO 7 / GND |
| Microrupteur AF | NO / COM | GPIO 12 / GND |
| LED FAST | + / − | GPIO 23 via 330 Ω / GND |
| LED AF | + / − | GPIO 8 via 330 Ω / GND |

Les boutons n'ont pas besoin de résistance : le firmware active les résistances internes de l'ESP32. Les broches
sont celles de [`firmware/focuser/config.h`](../../../firmware/focuser/config.h).

Matériel sous licence [CC BY-NC-SA 4.0](../../../LICENSE-HARDWARE), usage non commercial uniquement.
