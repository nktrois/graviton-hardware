# Motorisation de la Sky-Watcher EQ5

*[English](README.md) · Français*

Version actuelle : **axe DEC v0.7 validé** sur une vraie EQ5, **axe AD v0.36 monté et testé**
sur la monture, moyeux monture à vis sans tête M4 sur
inserts laiton.

<p align="center"><img src="apercu/rendu_eclate.jpg" width="560" alt="Vue éclatée du bloc moteur"></p>

Un NEMA 17 court tourne directement chaque vis sans fin de l'EQ5 (roue de `144` dents), sans courroie ni
réduction. Entre les deux, un accouplement à crabots avec une étoile en TPU 95A rattrape les défauts
d'alignement. Deux TMC2209 en `1/64` (interpolé `1/256`) donnent `0,70″` par micropas. Le bloc moteur est le même
sur les deux axes ; seule la patte qui le tient contre le carter change. Le firmware LX200 est dans
[`firmware/monture/`](../../../firmware/monture/README.md).

## Matériel réel monté sur l'EQ5

Imprimé en **ASA** (étoiles en TPU 95A) sur une **Flashforge Creator 5 Pro**, inserts laiton posés à chaud :

| Axe DEC | Axe AD (v0.36) | Bloc moteur assemblé |
| :---: | :---: | :---: |
| ![Axe DEC monté](axe-dec/apercu/photo_dec_valide_2.jpg) | ![Axe AD v0.36 monté](axe-ad/apercu/photo_ad_1.jpg) | ![Bloc moteur](apercu/photo_bloc_moteur_eq5.jpg) |

| Setup complet (les deux moteurs AD + DEC) | Vue d'ensemble sur trépied |
| :---: | :---: |
| ![Setup complet Mak 150 sur EQ5 motorisée](apercu/photo_setup_complet.jpg) | ![Vue d'ensemble Mak 150 et EQ5 motorisée](apercu/photo_setup_complet_droit.jpg) |

## Les deux axes

| Axe DEC : patte v0.7 | Axe AD : patte v0.36 |
| :---: | :---: |
| ![Axe DEC, rendu légendé](apercu/rendu_dec.jpg) | ![Axe AD, rendu légendé](apercu/rendu_ra.jpg) |
| ✅ validé · [page de l'axe DEC](axe-dec/README.fr.md) | ✅ monté et testé · [page de l'axe AD](axe-ad/README.fr.md) |

*Rendus Blender Cycles des vrais fichiers STL ([scripts](rendu/README.md)). Le carter DEC en gris est l'enveloppe
mesurée au réglet ; celui de l'AD est laissé de côté pour montrer le sabot.*

Chaque page d'axe donne les pièces, la visserie, l'ordre de montage et les cotes relevées sur la monture.

## Les pièces

| Pièce | Qté | Matière | Rôle | CAO | STL |
|---|---|---|---|---|---|
| Patte DEC v0.7 | × 1 | ASA | plaque sur les 2 taraudages M4 + languette serrée dans le canal en U | [`pattes_v07.scad`](pattes_v07.scad) | [`patte_dec_v07.stl`](stl/patte_dec_v07.stl) |
| Patte AD v0.36 | × 1 | ASA | sabot dans la poche, pont et bride coaxiale à l'arbre ; passage du moyeu Ø 38, réglage 2D de la lanterne (lumières ±4 mm avec écrous M3 coulissants + lumières ±3 mm de la lanterne) | [`patte_ra_v36.scad`](patte_ra_v36.scad) | [`patte_ra_v36.stl`](stl/patte_ra_v36.stl) |
| Lanterne | × 2 | ASA | tour Ø 35 qui porte le moteur, oreilles M3 à ±30,5 avec oblongs ±3 | [`monture_eq5.scad`](monture_eq5.scad) | [`lanterne.stl`](stl/lanterne.stl) |
| Moyeu monture AD | × 1 | ASA noir | sur l'arbre laiton Ø 6 en D, raccourci de 1,5 mm | [`moyeu_monture.scad`](moyeu_monture.scad) `noix_rallonge = -1.5` | [`moyeu_monture.stl`](stl/moyeu_monture.stl) |
| Moyeu monture DEC | × 1 | ASA noir | le même, rallongé de 6 mm | [`moyeu_monture.scad`](moyeu_monture.scad) `noix_rallonge = 6` | [`moyeu_monture_dec.stl`](stl/moyeu_monture_dec.stl) |
| Moyeu moteur | × 2 | ASA | demi-accouplement sur l'axe NEMA Ø 5 | [`moyeu_nema.scad`](moyeu_nema.scad) | [`moyeu_nema.stl`](stl/moyeu_nema.stl) |
| Étoile | × 2 | TPU 95A | étoile souple entre les crabots | [`monture_eq5.scad`](monture_eq5.scad) | [`etoile.stl`](stl/etoile.stl) |
| Capot | × 2 | ASA | capot ventilé gravé `GRAVITON`, fente pour la prise JST-PH | [`monture_eq5.scad`](monture_eq5.scad) | [`capot.stl`](stl/capot.stl) |

## Visserie commune

- **Moyeux monture** : alésage en D Ø 6,14 ; 2 inserts laiton **M4 × 5** (ou × 6) et 2 vis sans tête **M4 × 8**, à
  0° (sur le méplat) et 135°.
- **Moyeux moteur** : 2 vis M3 à 120° sur l'axe du moteur.
- **Lanternes** : 2 vis M3 chacune ; en DEC dans des inserts laiton M3 × 5 de la patte, en AD (v0.36) vis M3 × 16
  et écrous M3 coulissants dans les lumières de la patte.
- Fixation de chaque patte sur le carter : voir la page de son axe.

## Impression

- ASA sur Flashforge Creator 5 Pro, profil solide (5 parois, 40 % de remplissage), **supports arborescents**,
  enceinte fermée.
- Le boîtier électronique est en PETG, imprimé sur une Creality Ender 3.
- Couleurs : moyeux en ASA noir, pattes et pièces fonctionnelles en ASA bleu.
- Étoiles en TPU 95A.

### Choix de la matière

- **ASA pour les pièces de la monture.** La monture vit dehors : l'ASA est choisi pour sa tenue aux UV, et surtout
  parce qu'il flue moins que le PETG sous la charge permanente des pattes : le moteur reste aligné avec la vis sans
  fin nuit après nuit.
- **TPU 95A pour les étoiles.** L'accouplement doit rester souple pour encaisser le petit défaut d'alignement entre
  le moteur et la vis sans fin. Ne pas l'imprimer dans une matière rigide.
- **PETG pour le focuser et le boîtier.** Ils portent peu de charge ; le PETG suffit et s'imprime sur n'importe
  quelle imprimante ouverte.

**L'ASA, c'est compliqué chez vous ?** Il se rétracte et demande une enceinte fermée et chaude, que beaucoup
d'imprimantes n'ont pas. Essayez plutôt un PETG bien solide :

- 6 parois, 5 couches dessus et dessous, 50 à 60 % de remplissage gyroïde ;
- buse en haut de la plage de votre filament pour bien souder les couches, peu de ventilation ;
- la même orientation qu'en ASA (patte AD couchée sur le flanc, supports arborescents) ;
- vérifier les vis et l'alignement après les premières nuits : le PETG flue davantage sous charge.

La monture n'a pas été essayée en PETG : si vous la montez ainsi, dites-nous comment elle tient.

| Patte DEC v0.7 : 1 h 32 ([MP4](apercu/timelapse_patte_dec_v07.mp4)) | Patte AD en ASA bleu (v0.34, même corps que la v0.36) : 3 h 12 ([MP4](apercu/timelapse_patte_ra_v34.mp4)) | Capot `GRAVITON` |
| :---: | :---: | :---: |
| ![Timelapse patte DEC](apercu/timelapse_patte_dec_v07.gif) | ![Timelapse patte AD](apercu/timelapse_patte_ra_v34.gif) | ![Capot](apercu/photo_capot_nema_eq5.jpg) |

## Boîtier électronique

| Boîtier fermé | Boîtier ouvert | Imprimé (Ender 3, PETG) |
| :---: | :---: | :---: |
| ![Boîtier, rendu](apercu/rendu_boitier_v04.jpg) | ![Boîtier, vue éclatée](apercu/rendu_boitier_eclate_v04.jpg) | ![Boîtier réel](apercu/photo_boitier_eq5.jpg) |

[`boitier_monture.scad`](boitier_monture.scad) (v0.4), STL [`base`](stl/boitier_monture_base.stl) et
[`couvercle`](stl/boitier_monture_couvercle.stl). Boîtier de `184 × 112 × 52 mm` fixé sur un pied du trépied par
sangles Velcro. Il reçoit une plaque à pastilles `150 × 100 mm` entière sur 4 plots M3, avec `39,5 mm` libres
au-dessus de la carte (ESP32-C6 sur barrettes, radiateurs des TMC2209, condensateurs).

- **Flanc gauche** : fenêtre pour les 2 ports USB-C de l'ESP32-C6.
- **Flanc droit** : jack `12 V` DC5521.
- **Arrière** : deux encoches `RA` et `DEC` de `7 × 5,5 mm` pour les nappes moteurs (ou connecteurs GX12 avec
  `connecteurs_moteur = "gx12"`).
- **Couvercle** : bouton d'arrêt d'urgence `STOP` autobloquant (coupe `ENABLE`), LED témoin `12 V`, fentes de
  ventilation au-dessus des drivers. Pas d'écran : tout le pilotage passe par le PC en LX200.

### Câblage (`firmware/monture/config.h`, validé sur banc)

| Module | Broche | ESP32-C6 / alimentation |
|---|---|---|
| Driver AD (TMC2209) | `STEP` / `DIR` | GPIO 10 / 11 |
| Driver DEC (TMC2209) | `STEP` / `DIR` | GPIO 2 / 3 |
| Bobines moteur | `B2 B1 A1 A2` | rouge, vert, bleu, noir |
| Les deux drivers + bouton `STOP` | `EN` (actif bas) | GPIO 5 → `STOP` (fermé au repos) → `EN`, pull-up 10 kΩ vers 3,3 V (jamais le 12 V) ; GPIO 4 forcé à 0 V |
| Micropas `1/64` → `1/256` | `MS2` | GPIO 6 / 7 à 3,3 V ; `MS1`, `RX`, `TX`, `CLK` libres ; `VREF ≈ 1,15–1,30 V` (820–910 mA) |
| UART (option `AVEC_TMC_UART`) | `PDN_UART` | GPIO 6 / 7 (ou 20 / 21) via 1 kΩ |
| Puissance | `VMOT` | 12 V, condensateur 47–100 µF / ≥ 25 V au plus près de chaque TMC2209 |
| Logique | `VIO` / `GND` | 3,3 V de l'ESP32-C6 (obligatoire) ; masse commune 12 V / ESP32 |
| Témoin 12 V | LED 3 mm | résistance 2,2 kΩ entre +12 V et GND |

## Boutons des bouts d'arbre

Une fois les moteurs posés, deux bouts d'arbre laiton restent nus : 9 boutons bicolores, tous imprimés, à visser dessus, dans
[`boutons/`](boutons/README.fr.md). Le n° 00 est celui monté sur la monture.

## Générer les STL

```bash
openscad -D 'vue="impression"' -o stl/patte_dec_v07.stl pattes_v07.scad
openscad -D 'vue="impression"' -o stl/patte_ra_v36.stl patte_ra_v36.scad
openscad -D noix_rallonge=-1.5 -o stl/moyeu_monture.stl moyeu_monture.scad
openscad -D noix_rallonge=6 -o stl/moyeu_monture_dec.stl moyeu_monture.scad
openscad -D 'piece="lanterne"' -o stl/lanterne.stl monture_eq5.scad
```

Pièces de `monture_eq5.scad` : `lanterne`, `capot`, `moyeu_nema`, `noix_eq5`, `etoile`, plus `assemblage`, `coupe`
et `vue_eclatee` pour les vues. Les rendus se refont avec les scripts de [`rendu/`](rendu/README.md).

Matériel sous licence [CC BY-NC-SA 4.0](../../../LICENSE-HARDWARE), usage non commercial uniquement.
