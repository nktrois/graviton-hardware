# Axe AD de l'EQ5 : patte v0.36

*[English](README.md) · Français*

![Axe AD, rendu légendé](../apercu/rendu_ra.jpg)

**Statut : v0.36 montée et testée sur la monture.** Le sabot entre dans la poche à la main, le moyeu tourne sans
toucher la bride, et le moteur entraîne l'axe AD sans point dur.

| Patte v0.36 montée avec moyeu et étoile TPU | Gros plan sur le sabot et la gravure GRAVITON AD |
| :---: | :---: |
| ![Patte AD v0.36 montée sur l'EQ5](apercu/photo_ad_1.jpg) | ![Patte AD v0.36, gravure GRAVITON AD](apercu/photo_ad_2.jpg) |

Le bloc moteur est le même que sur l'axe DEC : un NEMA 17 court tourne directement la vis sans fin d'AD, par un
accouplement à crabots avec étoile en TPU 95A. Seule la patte change. Le carter d'origine de l'axe AD est retiré et la patte imprimée prend sa place : son
**sabot** se loge dans la poche qu'il couvrait, entre les deux rails ; un **pont** passe par-dessus les lèvres de la poche jusqu'à une **bride** coaxiale à
l'arbre, sur laquelle se visse la lanterne.

## Notes de conception

- **Position de l'arbre** mesurée sur une pièce d'essai montée sur la monture.
- **Passage du moyeu Ø 38** dans la bride : 6 mm de jeu radial autour du moyeu monture Ø 26.
- **Réglage de la lanterne dans deux directions** : lumières de ±4 mm dans la patte, le long de la poche, avec un
  écrou M3 coulissant logé par l'arrière, plus les lumières de ±3 mm des oreilles de la lanterne dans l'autre sens.
- **Jeu du sabot** : 0,4 mm par côté sur la partie étroite, 0,2 mm sur la partie large, 0,5 mm en longueur au fond.
  La face plaquée contre la paroi côté loquet par la vis M3 reste la référence.
- **Gravures** de 1,2 mm (liseré du contour, pattes autour des lumières, repères de centrage, version, tête de
  Gluon, `GRAVITON AD` et la maille cubique). Elles peuvent être remplies d'une seconde couleur :
  `vue = "incrustations"` donne exactement le volume gravé.

## Pièces à imprimer

| Pièce | Qté | Matière | STL |
|---|---|---|---|
| Patte AD v0.36 | × 1 | ASA | [`patte_ra_v36.stl`](../stl/patte_ra_v36.stl) |
| Lanterne (porte le moteur) | × 1 | ASA | [`lanterne.stl`](../stl/lanterne.stl) |
| Moyeu monture AD (raccourci de 1,5 mm, vis M4) | × 1 | ASA noir | [`moyeu_monture.stl`](../stl/moyeu_monture.stl) |
| Moyeu moteur (arbre NEMA Ø 5) | × 1 | ASA | [`moyeu_nema.stl`](../stl/moyeu_nema.stl) |
| Étoile d'accouplement | × 1 | TPU 95A | [`etoile.stl`](../stl/etoile.stl) |
| Capot ajouré | × 1 | ASA | [`capot.stl`](../stl/capot.stl) |

Réglages : ASA sur Flashforge Creator 5 Pro, profil solide (5 périmètres, remplissage 40 %), **supports
arborescents**, enceinte fermée. La patte s'imprime couchée sur le flanc (`vue = "impression"`).

| Impression de la patte en ASA bleu, 3 h 12 ([MP4](../apercu/timelapse_patte_ra_v34.mp4)) |
| :---: |
| ![Timelapse patte AD](../apercu/timelapse_patte_ra_v34.gif) |

*Essai v0.34, même corps que la v0.36 avant les dernières corrections.*

## Quincaillerie

- **Sabot dans la poche** : 1 vis **M6** dans la lumière le long de la poche, grosse rondelle sur le pont, écrou
  sous le fond ; 1 vis **M3 × 6** horizontale dans le trou taraudé de la paroi côté loquet, serrée depuis la cavité
  ouverte sur le dessus.
- **Lanterne sur la bride** : 2 vis **M3 × 16** et 2 **écrous M3**, glissés dans leurs logements par l'arrière de
  la bride.
- **Moyeu monture** : 2 inserts laiton **M4 × 5** (ou × 6) et 2 vis sans tête **M4 × 8** sur le méplat.
- **Moyeu moteur** : 2 vis M3 à 120° sur l'arbre du moteur.

## Montage, dans cet ordre

1. Le moyeu monture sur l'arbre laiton en D, vis M4 sur le méplat.
2. Le sabot dans la poche, entre les rails, le pont posé sur les lèvres ; le pousser contre la paroi côté loquet.
3. La vis M3 horizontale dans la paroi côté loquet.
4. La vis M6 et sa rondelle, sans serrer à fond.
5. Les deux écrous M3 dans leurs logements à l'arrière de la bride.
6. Le bloc moteur (moteur, moyeu moteur, étoile, lanterne) sur la bride, ses 2 vis M3 × 16 à peine engagées. Faire
   tourner l'axe à la main quelques tours pour que la lanterne trouve sa place dans les deux lumières, puis serrer
   en alternant.

**Ne pas serrer à fond les vis sur la monture** : la patte tient sans bouger et l'axe tourne librement.

## Cotes principales

Repère de `patte_ra_v36.scad` : fond de la poche = plan XY ; X en travers, centré sur le sabot ; Y le long
(0 = paroi côté loquet) ; Z vers le haut.

| Cote | Valeur |
|---|---|
| Sabot, partie étroite (l × L) | 19,2 × 24 mm |
| Sabot, partie large (l × L) | 39,6 × 33,5 mm |
| Hauteur du sabot | 11,5 mm |
| Face d'où sort l'arbre | X 28 |
| Axe de l'arbre | Y 61,8, Z 47,7 (d'après l'essai v0.34, ±2 mm, dans la course des lumières) |
| Passage du moyeu dans la bride | Ø 38 |
| Oreilles de la lanterne | ±30,5 mm ; lumières de la patte ±4 mm en Y, de la lanterne ±3 mm |

## Sources CAO

- Patte : [`patte_ra_v36.scad`](../patte_ra_v36.scad) (`vue` = `assemblage`, `piece`, `impression`,
  `incrustations`, `impression_incrustations`)
- Moyeu monture : [`moyeu_monture.scad`](../moyeu_monture.scad) avec `noix_rallonge = -1.5`
- Lanterne, étoile, moyeu moteur, capot : [`monture_eq5.scad`](../monture_eq5.scad) (variable `piece`)
- Rendu : scène `ra` de [`rendu/rendre_eq5.py`](../rendu/README.md)

Matériel sous licence [CC BY-NC-SA 4.0](../../../../LICENSE-HARDWARE), usage non commercial uniquement.
