# Firmware du focuser

*[English](README.md) · Français*

Croquis Arduino pour n'importe quel ESP32 DevKit.

- Marche avec un **28BYJ-48 + ULN2003** ou un **NEMA + driver STEP/DIR** (TMC2209, DRV8825, A4988) : une ligne à changer dans `config.h`.
- **Boîtier de commande :** appui bref = petit pas, appui maintenu = mouvement continu, FAST bascule lent / rapide (avec LED), bouton AUTOFOCUS câblé (sans action dans ce firmware).
- **Protocole Moonlite** en USB à 9600 bauds : utiliser le pilote Moonlite dans NINA, ASCOM ou INDI.
- **Compensation du jeu :** les mouvements vers l'intérieur dépassent puis reviennent, pour toujours arriver du même côté.
- Accélération progressive, position sauvegardée en mémoire, moteur coupé au repos.

| Fonction | Broche ESP32 |
|---|---|
| ULN2003 IN1–IN4 | 19, 18, 5, 17 |
| STEP / DIR / EN | 26 / 27 / 25 |
| Bouton avant / arrière / fast / autofocus (vers la masse) | 32 / 33 / 13 / 14 |
| LED fast / autofocus | 4 / 23 |
| LED de la carte (moteur en mouvement) | 2 |

Le focuser imprimé qui va avec : [`hardware/focuser/mak150/`](../../hardware/focuser/mak150/README.fr.md).

Logiciel sous licence [PolyForm Noncommercial 1.0.0](../../LICENSE), usage non commercial uniquement.
