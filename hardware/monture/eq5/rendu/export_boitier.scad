include <boitier_lib.scad>
piece = "rien";
quoi = "base";
ecl = 0;
if (quoi == "base") base();
if (quoi == "carte") translate([-plaque_l / 2, P / 2 - plaque_p / 2, fond + plaque_garde + (ecl ? 20 : 0)]) cube([plaque_l, plaque_p, plaque_ep]);
if (quoi == "couvercle") translate([0, 0, H - couvercle_ep + (ecl ? 34 : 0)]) couvercle();
if (quoi == "gravure") translate([0, 0, H - couvercle_ep + (ecl ? 34 : 0) + couvercle_ep - gravure + 0.05]) linear_extrude(gravure) gravure_couvercle();
