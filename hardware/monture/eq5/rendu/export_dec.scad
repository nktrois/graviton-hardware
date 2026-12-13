include <../pattes_v07.scad>
vue = "rien";
quoi = "patte";
module moteur_plein() translate([0, 0, z_plat]) { linear_extrude(nema_long) empreinte_nema(nema_cote, nema_chanfrein); translate([0,0,nema_long]) cylinder(d=22, h=2); translate([0, 0, -nema_axe_long]) cylinder(d = nema_axe_d, h = nema_axe_long); }
if (quoi == "patte") patte_v07();
if (quoi == "lanterne") lanterne();
if (quoi == "noix") translate([0, 0, z_noix]) rotate([0, 0, 180]) noix_eq5();
if (quoi == "etoile") translate([0, 0, z_crab]) etoile();
if (quoi == "moyeu") translate([0, 0, z_moyeu + moyeu_h]) moyeu_nema();
if (quoi == "moteur") moteur_plein();
if (quoi == "capot") translate([0, 0, z_plat]) capot();
if (quoi == "carter") carter_plein();
