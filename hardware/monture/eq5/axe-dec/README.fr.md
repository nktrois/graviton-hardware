# Axe DEC de l'EQ5 : validé sur la monture

*[English](README.md) · Français*

<p align="center"><img src="apercu/tournant_dec_valide.gif" width="420" alt="Axe DEC validé, rendu à 360°"></p>

**Statut : validé sur une vraie Sky-Watcher EQ5.** La patte se monte sans forcer et tient
sans bouger. Le moteur entraîne la vis sans fin de déclinaison en prise directe, sans point dur et sans
précontraindre l'accouplement. C'est la version à imprimer pour motoriser l'axe DEC.

| Monté sur l'EQ5 | Vue plus large, avec le bouton Graviton sur l'arbre libre |
| :---: | :---: |
| ![Axe DEC monté, gros plan](apercu/photo_dec_valide_1.jpg) | ![Axe DEC monté, vue large](apercu/photo_dec_valide_2.jpg) |

Un NEMA 17 court tourne directement la vis sans fin DEC (roue de `144` dents). Entre les deux, un
accouplement à crabots avec une étoile en TPU 95A rattrape les petits défauts d'alignement. La patte tient
au carter par les deux taraudages M4 de la face des vis de réglage et par une languette serrée dans le canal
en U.

## Pièces à imprimer

| Pièce | Qté | Matière | STL |
|---|---|---|---|
| Patte DEC v0.7 | × 1 | ASA | [`patte_dec_v07.stl`](../stl/patte_dec_v07.stl) |
| Lanterne (porte le moteur) | × 1 | ASA | [`lanterne.stl`](../stl/lanterne.stl) |
| Moyeu monture DEC (rallongé de 6 mm, vis M4) | × 1 | ASA | [`moyeu_monture_dec.stl`](../stl/moyeu_monture_dec.stl) |
| Moyeu moteur (axe NEMA Ø 5) | × 1 | ASA | [`moyeu_nema.stl`](../stl/moyeu_nema.stl) |
| Étoile d'accouplement | × 1 | TPU 95A | [`etoile.stl`](../stl/etoile.stl) |
| Capot ventilé | × 1 | ASA | [`capot.stl`](../stl/capot.stl) |

Réglages utilisés : ASA, profil solide (5 parois, 40 % de remplissage), **supports arborescents**, enceinte
à 60 °C. La patte s'imprime semelle à plat sur le plateau.

## Visserie

- Patte sur le carter : 2 vis CHC **M4 × 12** et 2 rondelles **M4 Ø 9** (DIN 125), plus 1 vis CHC
  **M6 × 20 à 25** et son **écrou M6**, prisonnier dans la languette.
- Moyeu monture : 2 inserts laiton **M4 × 5** (ou × 6) et 2 vis sans tête **M4 × 8** sur le méplat de l'arbre.
- Lanterne : 2 inserts laiton **M3 × 5** dans la semelle de la patte, et les vis M3 de la lanterne.
- Moyeu moteur : 2 vis M3 à 120° sur l'axe du moteur.

## Montage, dans cet ordre

1. Moteur, moyeu moteur, étoile, lanterne et moyeu monture sur l'arbre laiton. Le moyeu monture se glisse sur
   l'arbre en D, ses vis M4 serrent sur le méplat.
2. Glisser l'écrou M6 dans le couloir de la languette. Présenter la patte : la languette entre au fond du U, la
   plaque vient à plat contre la face des vis de réglage.
3. Les deux vis M4 de la plaque, avec leurs rondelles.
4. La vis M6 du U en dernier, par l'extérieur : elle plaque la languette sans tirer sur l'alignement.
5. Centrer la lanterne : ses 2 vis M3 à peine engagées, faire tourner l'arbre à la main plusieurs tours, puis
   serrer en alternant. L'étoile doit rester juste en contact, sans être écrasée.

**L'écrou M6, l'étape délicate :** la vis entre par l'extérieur du U et cherche l'écrou à l'aveugle. Pousser
l'écrou au fond de son couloir avec un petit tournevis pendant qu'on visse ; s'il tourne au serrage, le bloquer
avec une petite clé plate passée par le bout de la languette.

**À vérifier au premier montage :** la plaque porte à plat sur la face, sans jour ; la languette entre dans le U
sans forcer ; les vis CHC de réglage restent accessibles par la fenêtre ; le moteur tourne à la main sans point
dur sur un tour complet.

## Cotes validées

| Cote | Valeur |
|---|---|
| Entraxe des deux taraudages M4 | 52,5 mm |
| Ligne des trous → axe de l'arbre DEC | **14,5 mm** |
| Lumières M4 | Ø 4,8, ±4 mm le long de l'arbre, ±1,5 mm en hauteur, lamage Ø 10,4 |
| Moyeu monture | alésage en D Ø 6,14, rallonge de 6 mm, 2 vis M4 à 0° et 135° |

## Sources CAO

- Patte : [`pattes_v07.scad`](../pattes_v07.scad)
- Moyeu monture : [`moyeu_monture.scad`](../moyeu_monture.scad) avec `noix_rallonge = 6`
- Lanterne, étoile, moyeu moteur, capot : [`monture_eq5.scad`](../monture_eq5.scad) (variable `piece`)
- Rendu à 360° : scène `tournant` de [`rendu/rendre_eq5.py`](../rendu/README.fr.md)

Matériel sous licence [CC BY-NC-SA 4.0](../../../../LICENSE-HARDWARE), usage non commercial uniquement.
