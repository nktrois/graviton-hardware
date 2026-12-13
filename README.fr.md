# Graviton hardware

*[English](README.md) · Français*

Fait partie du projet [Graviton](https://github.com/nktrois/graviton). Logiciel de bureau : [graviton-software](https://github.com/nktrois/graviton-software).

<p align="center"><img src="hardware/monture/eq5/apercu/graviton-mount-boomerang.gif" width="460" alt="Monture EQ5 en mouvement, boomerang accéléré"></p>
<p align="center"><em>La vraie monture EQ5 pilotée par Graviton, vitesse × 12, aller et retour.</em></p>

Motorisation de télescope sur ESP32, entièrement imprimée en 3D : une prise directe sur les deux axes d'une monture
manuelle **Sky-Watcher EQ5** et un focuser motorisé pour un **Maksutov 150/1800**, pour l'imagerie planétaire.
Tout ce qui est sur cette page est imprimé, monté et fonctionne sur le vrai matériel.

> [!IMPORTANT]
> **Testé au banc et de jour, pas encore sous le ciel de nuit.** Les pièces, les deux firmwares et l'autofocus
> fonctionnent sur le vrai télescope. Le projet continue de grandir ; ce qui marche déjà est partagé dès
> maintenant pour ceux qui veulent construire une EQ5 motorisée. À utiliser **sous surveillance** : le firmware n'a pas de butées,
> restez à côté de la monture pendant chaque GOTO.

| Axe DEC sur l'EQ5 | Axe AD sur l'EQ5 (v0.36) | Focuser sur le Mak 150 |
| :---: | :---: | :---: |
| ![Axe DEC monté](hardware/monture/eq5/axe-dec/apercu/photo_dec_valide_2.jpg) | ![Axe AD v0.36 monté](hardware/monture/eq5/axe-ad/apercu/photo_ad_1.jpg) | ![Focuser monté](hardware/focuser/mak150/apercu/photo_focuser_profil.jpg) |
| **Bloc moteur** | **Boîtier électronique** | **Boutons des bouts d'arbre** |
| ![Bloc moteur EQ5](hardware/monture/eq5/apercu/photo_bloc_moteur_eq5.jpg) | ![Boîtier EQ5](hardware/monture/eq5/apercu/photo_boitier_eq5.jpg) | ![Bouton sur la monture](hardware/monture/eq5/boutons/apercus/00-graviton-monture.jpg) |

| Setup complet (les deux moteurs AD + DEC) | Vue d'ensemble avec focuser et caméra |
| :---: | :---: |
| ![Setup complet Mak 150 sur EQ5 motorisée](hardware/monture/eq5/apercu/photo_setup_complet.jpg) | ![Vue d'ensemble Mak 150, focuser et EQ5 motorisée](hardware/monture/eq5/apercu/photo_setup_complet_droit.jpg) |

## Ce qui marche aujourd'hui

| Partie | État | Page |
|---|---|---|
| **EQ5, axe DEC** | ✅ patte v0.7, validée sur la monture | [axe DEC](hardware/monture/eq5/axe-dec/README.fr.md) |
| **EQ5, axe AD** | ✅ patte v0.36, montée et testée sur la monture | [axe AD](hardware/monture/eq5/axe-ad/README.fr.md) |
| **Boîtier électronique EQ5** | ✅ imprimé, câblage validé sur banc | [EQ5](hardware/monture/eq5/README.fr.md#boîtier-électronique) |
| **Firmware de la monture** | ✅ v0.3.5, LX200, deux axes | [firmware/monture](firmware/monture/README.md) |
| **Focuser Mak 150** | ✅ v0.7, imprimé et monté | [focuser](hardware/focuser/mak150/README.fr.md) |
| **Boîtier de commande du focuser** | ✅ v0.4, imprimé et utilisé (molette, écran OLED) | [boîtier](hardware/focuser/boitier/README.fr.md) |
| **Firmware du focuser** | ✅ protocole Moonlite (NINA, ASCOM, INDI) | [firmware/focuser](firmware/focuser/README.fr.md) |
| **Boutons des bouts d'arbre** | ✅ 9 modèles bicolores imprimés | [boutons](hardware/monture/eq5/boutons/README.fr.md) |

## Sur l'imprimante

[![Imprimé avec Vitrous](https://img.shields.io/badge/imprim%C3%A9_avec-Vitrous-2E54DD)](https://github.com/nktrois/vitrous)

Les pièces de la monture et les boutons sont imprimés en ASA sur une Flashforge Creator 5 Pro ; les impressions
ci-dessous ont été tranchées, lancées et filmées avec [Vitrous](https://github.com/nktrois/vitrous), l'application
libre de pilotage d'imprimante du même auteur. Le focuser et le boîtier électronique ont été imprimés en PETG sur
une Creality Ender 3. Pourquoi l'ASA, et comment imprimer la monture en PETG solide si votre imprimante n'a pas
d'enceinte : [choix de la matière](hardware/monture/eq5/README.fr.md#choix-de-la-matière).

| Patte DEC v0.7, 1 h 32 | Patte AD en ASA bleu, 3 h 12 | 8 boutons sur un plateau, 5 h 18 |
| :---: | :---: | :---: |
| ![Timelapse patte DEC](hardware/monture/eq5/apercu/timelapse_patte_dec_v07.gif) | ![Timelapse patte AD](hardware/monture/eq5/apercu/timelapse_patte_ra_v34.gif) | ![Timelapse boutons](hardware/monture/eq5/boutons/apercus/timelapse_boutons.gif) |

## Le principe

- **Monture** : un NEMA 17 court tourne directement chaque vis sans fin de l'EQ5, sans courroie ni réduction, par
  un accouplement à crabots avec étoile en TPU. Deux TMC2209 donnent `0,70″` par micropas. L'ESP32-C6 parle
  LX200, avec une commande de vitesse continue, une limite au méridien, un arrêt au pôle et un homme mort pour le
  pilotage à distance.
- **Focuser** : un `28BYJ-48` entraîne directement la molette de mise au point du Mak, vissé à la place des vis
  d'origine du barillet, sans perçage. Le firmware parle Moonlite : n'importe quel logiciel d'astro le reconnaît.

**Dernières mesures** : jeu du focuser 257 ± 20 pas (désormais absorbé par l'approche de
l'autofocus), et débattements de la monture autour du pôle (les blocs moteurs touchent la monture dans une zone
combinée).

## Organisation du dépôt

```
hardware/monture/eq5/   la monture : axes DEC et AD, bloc moteur, boîtier, boutons, rendus
hardware/focuser/       le focuser du Mak 150, son boîtier de commande et le choix du moteur
firmware/monture/       firmware LX200 de l'ESP32-C6 (deux axes)
firmware/focuser/       firmware Moonlite du focuser
```


## Licence

Plans et code ouverts, **gratuits pour un usage non commercial**. Firmwares et logiciel sous [PolyForm Noncommercial License 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0) (`LICENSE`) ; CAO, fichiers STL et documentation sous [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.fr) (`LICENSE-HARDWARE`). Vous pouvez le construire, le modifier et le partager pour un usage personnel, éducatif ou de recherche. **Le vendre, ou l'utiliser dans un produit commercial, demande mon accord écrit : pour un usage commercial, contactez-moi.**
