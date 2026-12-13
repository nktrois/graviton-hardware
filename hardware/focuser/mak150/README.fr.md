# Focuser motorisé du Maksutov 150/1800

*[English](README.md) · Français*

**Statut : v0.7 imprimée et montée sur un vrai Sky-Watcher Maksutov 150/1800.**

| Rendu de l'assemblage | Monté sur le Mak 150, de profil | De face |
| :---: | :---: | :---: |
| ![Rendu du focuser](apercu/assemblage.png) | ![Focuser monté de profil](apercu/photo_focuser_profil.jpg) | ![Focuser monté de face](apercu/photo_focuser_face.jpg) |

Un `28BYJ-48` entraîne directement la molette de mise au point à l'arrière du Mak, par un accouplement à crabots
avec une étoile en TPU 95A. Le corps se visse à la place des 3 vis d'origine du disque noir du barillet, sans
perçage. En pas complet (environ 2 048 pas par tour), 60 000 pas couvrent toute la course du Mak 150. Le firmware
parle le protocole Moonlite : NINA, ASCOM et INDI y voient un focuser standard.

![Vue en coupe](apercu/coupe.png)

## Pièces à imprimer

| Pièce | Matière | Rôle | STL |
|---|---|---|---|
| Corps | PETG | embase vissée sur le barillet, porte le moteur | [`corps.stl`](stl/corps.stl) |
| Godet | PETG | coiffe le haut de la molette | [`godet.stl`](stl/godet.stl) |
| Moyeu | PETG | demi-accouplement sur l'axe du moteur | [`moyeu.stl`](stl/moyeu.stl) |
| Étoile | TPU 95A | étoile souple entre les crabots | [`etoile.stl`](stl/etoile.stl) |
| Cache | PETG | ferme l'avant du corps | [`cache.stl`](stl/cache.stl) |
| Capot | PETG | couvre le moteur, gravé `GRAVITON` | [`capot.stl`](stl/capot.stl) |

Impression : sur une Creality Ender 3, PETG, couches de 0,2 mm, 4 parois, 40 % de remplissage, sans support (corps debout, capot gravure
contre le plateau). Étoile en TPU 95A à 100 %.

## Visserie

4 inserts laiton **M3** posés au fer :
- 2 pour le moteur ;
- 1 pour le cache ;
- 1 au fond du moyeu, qui serre le méplat de l'axe.

Avec eux, des vis **M3 × 6 ou × 8**, et les 3 vis du barillet (celles d'origine, ou environ 10 mm si elles ne
prennent plus).

## Montage

1. Poser les 4 inserts au fer.
2. Déposer les 3 vis du disque noir, poser le corps et revisser par le passage central.
3. Emmancher le godet à fond sur la molette. S'il a du jeu, un tour de ruban adhésif fin autour de la molette.
4. Le moyeu sur l'axe du moteur, vis serrée sur le méplat ; l'étoile sur le godet ; le moteur par le dessus,
   2 vis M3.
5. Le cache, puis le capot emboîté. Le jeu (réducteur du moteur et miroir primaire) mesuré sur notre Mak 150 est de
   257 ± 20 pas. L'autofocus de Graviton l'absorbe en arrivant toujours du même côté, donc `JEU` dans
   [`config.h`](../../../firmware/focuser/config.h) reste à 0 ; avec un autre logiciel, réglez `JEU` à peu près à cette valeur.

## Cotes relevées sur le Mak 150

| Cote | Valeur |
|---|---|
| Disque noir du barillet / épaulement de centrage | Ø 43,0 / Ø 41,5 mm |
| Cercle des 3 vis d'origine | Ø 32,2 mm (oblongs de 29,4 à 35,0) |
| Molette (sommet des lobes / fond des creux, 8 lobes) | Ø 22,2 / Ø 20,2 mm |
| Saillie de la molette | 33 mm (l'accouplement accepte 30,5 à 36) |

## Sources

Toutes les cotes sont en tête de [`focuser_mak150.scad`](focuser_mak150.scad). Pour générer une pièce :

```bash
openscad -D 'piece="corps"' -o stl/corps.stl focuser_mak150.scad
```

Pièces : `corps`, `cache`, `capot`, `godet`, `moyeu`, `etoile` ; vues `assemblage` et `coupe`. Gravure du capot
réglable (`maille`, `logo_texte`, `gravure`).

Matériel sous licence [CC BY-NC-SA 4.0](../../../LICENSE-HARDWARE), usage non commercial uniquement.
