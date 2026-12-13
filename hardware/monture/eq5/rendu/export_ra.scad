// Export des pièces de l'axe AD (patte v0.36) pour les rendus Blender, dans le repère du bloc moteur :
// arbre de la monture suivant Z, comme export_dec.scad (plan d'appui de la lanterne en z = z_base).
// patte_ra_v36.scad est dessinée dans le repère de la poche (X largeur, Y longueur, Z hauteur, arbre suivant +X en
// (arbre_y, arbre_z), face d'appui de la lanterne en x = lant_x) : on l'y ramène par vers_local().
include <../monture_eq5.scad>
use <../patte_ra_v36.scad>
piece = "rien";
noix_rallonge = -1.5;      // moyeu monture AD raccourci de 1,5 mm
quoi = "patte";

// cotes de patte_ra_v36.scad
ra_arbre_y = 61.8; ra_arbre_z = 47.7; ra_face_lanterne = 28 + 21 + 6;   // lant_x = face_x + appui
module vers_local() multmatrix([[0, 0, 1, -ra_arbre_z],
                                [0, -1, 0, ra_arbre_y],
                                [1, 0, 0, z_base - ra_face_lanterne],
                                [0, 0, 0, 1]]) children();

module moteur_plein() translate([0, 0, z_plat]) { linear_extrude(nema_long) empreinte_nema(nema_cote, nema_chanfrein); translate([0,0,nema_long]) cylinder(d=22, h=2); translate([0, 0, -nema_axe_long]) cylinder(d = nema_axe_d, h = nema_axe_long); }
if (quoi == "patte") vers_local() piece();
if (quoi == "lanterne") lanterne();
if (quoi == "noix") translate([0, 0, z_noix]) noix_eq5();
if (quoi == "etoile") translate([0, 0, z_crab]) etoile();
if (quoi == "moyeu") translate([0, 0, z_moyeu + moyeu_h]) moyeu_nema();
if (quoi == "moteur") moteur_plein();
if (quoi == "capot") translate([0, 0, z_plat]) capot();
if (quoi == "controle") { vers_local() piece(); lanterne(); translate([0, 0, z_noix]) noix_eq5(); }
