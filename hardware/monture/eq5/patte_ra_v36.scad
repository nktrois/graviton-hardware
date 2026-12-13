// Patte AD (axe d'ascension droite) v0.36 pour monture EQ5, version une couleur.
// Arbre en (61,8 ; 47,7), passage du moyeu Ø 38 (jeu radial 6 mm autour du moyeu Ø 26),
// réglage 2D de la lanterne (lumières ±4 mm en Y dans la patte avec écrou M3 coulissant logé par l'arrière,
// + lumières ±3 mm en Z de la lanterne). Vis M3 x 16 + écrou M3 ; montage : vis à peine serrées, faire tourner
// l'axe à la main, puis serrer.
// Sabot : jeu 0,4 mm par côté sur la partie étroite, 0,2 mm sur la partie large, 0,5 mm en longueur au fond ;
// la face Y = 0, plaquée par la vis M3, sert de référence.
// Gravures 1,2 mm : liseré du contour, pattes autour des lumières, repères de centrage, version, tête de Gluon
// (face lanterne), GRAVITON AD et maille cubique de Graviton (dessus du pont). Elles peuvent être remplies
// d'une seconde couleur : vue = "incrustations" donne exactement le volume gravé.
// Impression : vue = "impression" (couchée sur le flanc -Y), ASA, supports arborescents.
vue = "assemblage";   // assemblage, piece, impression
$fn = 96;

face_x = 28; arbre_y = 61.8; arbre_z = 47.7; appui = 21 + 6;   // moyeu DEC
lant_x = face_x + appui;
bride_ep = 10; bride_x = lant_x - bride_ep;
jeu = 0.4; bl = 20 - 2*jeu; bL = 24; bh = 11.5; el = 40 - 2*0.2;   // partie large 39,6 au lieu de 40
jeu_l = 0.5;          // sabot raccourci de 0,5 au fond (Y = 58) ; la face Y = 0, plaquée par la vis M3, reste la référence
eL = 34; haut = bL + eL;
m3x = 2.5; m3z = 4.5; cl = 9; cL = 14; t = 6; m6d = 7.2; m6a = 5; m6b = 20;
levre_h = 3.5; levre_jeu = 0.5; pont_ep = 11; pont_y = [0, 46];
levre_z = bh + levre_h + levre_jeu;   // dessous du pont au-dessus des lèvres
oreille = 30.5; passage = 38;
reglage = 4;          // course ±4 mm en Y des vis de lanterne
ecrou_pl = 5.8; ecrou_ep = 3;   // logement d'écrou M3 (5,5 sur plats + jeu), profondeur depuis l'arrière

module sabot() difference() {
    union() { translate([-bl/2,0,0]) cube([bl,bL+0.01,bh]); translate([-el/2,bL,0]) cube([el,eL-jeu_l,bh]); }
    hull() for (dx=[-1,1],dz=[-1,1]) translate([m3x+dx,-1,m3z+dz]) rotate([-90,0,0]) cylinder(d=3.4,h=t+2);
    translate([m3x-cl/2,t,-1]) cube([cl,cL,bh+2]);
    hull() for (y=[haut-m6a-m6d/2, haut-m6b+m6d/2]) translate([0,y,-1]) cylinder(d=m6d,h=bh+2);
}
// contour de la bride dans le plan (Y, Z) : pied sur le pont, disque autour de l'arbre, deux lobes pour les
// oreilles de la lanterne ; angles vifs arrondis (R 4) et creux adoucis (R 10)
module contour_bride() offset(r=-4) offset(r=14) offset(r=-10) union() {
    hull() { translate([pont_y[0], levre_z]) square([pont_y[1]-pont_y[0], bh + pont_ep - levre_z]); translate([arbre_y, arbre_z]) circle(r=24); }
    hull() { translate([arbre_y, arbre_z]) circle(r=24); for (s=[-1,1]) translate([arbre_y, arbre_z + s*oreille]) circle(r=10); }
    translate([arbre_y, arbre_z]) circle(r=24);
    // voile entre le pied et l'oreille basse
    hull() { translate([pont_y[1]-10, levre_z]) square([10, 1]); translate([arbre_y, arbre_z - oreille]) circle(r=10); }
}
module bride() rotate([90,0,90]) translate([0,0,bride_x]) linear_extrude(bride_ep) contour_bride();
// pont vu de dessus (X, Y) : arrondi côté sabot, s'élargit vers la bride
module contour_pont() offset(r=4) offset(delta=-4) polygon([[-bl/2, pont_y[0]], [bride_x+0.5, pont_y[0]], [bride_x+0.5, pont_y[1]], [-14, pont_y[1]], [-14, bL], [-bl/2, bL]]);
module pont() {
    translate([0,0,bh]) linear_extrude(pont_ep) intersection() { contour_pont(); translate([-50,0]) square([50+21, 100]); }
    translate([0,0,levre_z]) linear_extrude(bh+pont_ep-levre_z) intersection() { contour_pont(); translate([15,0]) square([100, 100]); }
}
// congé continu entre le dessus du pont et la bride (R 14), sur toute la longueur du pont
module conge() translate([0, pont_y[0], 0]) rotate([90,0,0]) mirror([0,0,1]) linear_extrude(pont_y[1]-pont_y[0]) difference() {
    translate([bride_x-14, bh+pont_ep-0.01]) square([14, 14]);
    translate([bride_x-14, bh+pont_ep+14]) circle(r=14);
}
// gravures (remplissables d'une seconde couleur) : profondeur 1,2, traits épaissis de 0,2 par côté
grav_p = 1.2; grav_o = 0.2;
gluon_y = 20; gluon_z = 26;     // tête de Gluon (face lanterne)
maille_x = 20; maille_y = 9;    // maille cubique (dessus du pont)
module texte(s, taille) offset(delta=grav_o) text(s, size=taille, font="Liberation Sans:style=Bold", halign="center", valign="center");
// motifs : tête du réveil Gluon (écran gravé, yeux en relief) et maille cubique du focuser Graviton
module rr2(l, h, r) offset(r=r) square([l-2*r, h-2*r], center=true);
module tete_gluon() difference() {
    rr2(11, 10, 1.6);
    for (s=[-1,1]) translate([s*1.9, 0]) rr2(2.6, 3.6, 0.9);
}
module trait(a, b, w) hull() { translate(a) circle(d=w, $fn=16); translate(b) circle(d=w, $fn=16); }
module maille_cubique(a) {
    k = a*0.42; w = 1.0; atome = max(1.6, a*0.24);
    f = [[0,0],[a,0],[a,a],[0,a]]; b = [for (q=f) q+[k,k]];
    translate([-(a+k)/2, -(a+k)/2]) {
        for (i=[0:3]) { trait(f[i], f[(i+1)%4], w); trait(b[i], b[(i+1)%4], w); trait(f[i], b[i], w); }
        for (q=concat(f, b)) translate(q) circle(d=atome, $fn=24);
    }
}
module gravures() {
    // quatre repères de centrage autour du passage
    for (a=[0:90:270]) translate([lant_x-grav_p, arbre_y, arbre_z]) rotate([a,0,0])
        translate([0, -0.6, passage/2+1.5]) cube([grav_p+1, 1.2, 3]);
    // numéro de version sur la face extérieure de la bride, sous la lanterne
    translate([lant_x-grav_p, arbre_y-21, bh+pont_ep+2.5]) rotate([90,0,90]) linear_extrude(grav_p+1) texte("v0.36", 3);
    // face lanterne : liseré de 1,6 mm sur tout le contour et pattes autour des lumières de réglage
    rotate([90,0,90]) translate([0,0,lant_x-grav_p]) linear_extrude(grav_p+1) {
        difference() { contour_bride(); offset(delta=-1.6) contour_bride(); }
        for (s=[-1,1]) translate([arbre_y, arbre_z+s*oreille]) hull() for (dy=[-reglage, reglage]) translate([dy,0]) circle(r=1.7+2.4);
    }
    // tête de Gluon sur le pied de la face lanterne
    translate([lant_x-grav_p, gluon_y, gluon_z]) rotate([90,0,90]) linear_extrude(grav_p+1) tete_gluon();
    // maille cubique sur le dessus du pont, sous GRAVITON AD
    translate([maille_x, maille_y, bh+pont_ep-grav_p]) linear_extrude(grav_p+1) maille_cubique(7);
    // dessus du pont
    translate([19, 24, bh+pont_ep-grav_p]) linear_extrude(grav_p+1) {
        translate([0, 5]) texte("GRAVITON", 3.8);
        translate([0, -3]) texte("AD", 3.8);
    }
}
module piece(avec_gravures=true) difference() {
    union() { sabot(); pont(); bride(); conge(); }
    // fenêtres : cavité M3 et lumière M6
    translate([m3x-cl/2, t, bh-1]) cube([cl, cL, pont_ep+2]);
    hull() for (y=[haut-m6a-m6d/2, haut-m6b+m6d/2]) translate([0,y,bh-1]) cylinder(d=16,h=pont_ep+2);
    // passage du moyeu et inserts M3 des oreilles (depuis la face lanterne)
    translate([bride_x-1, arbre_y, arbre_z]) rotate([0,90,0]) cylinder(d=passage, h=bride_ep+2);
    for (s=[-1,1]) translate([0, arbre_y, arbre_z+s*oreille]) rotate([0,90,0]) {
        // lumière M3 ±4 mm en Y (repère local : y = Y du modèle), traversante
        hull() for (dy=[-reglage, reglage]) translate([0,dy,bride_x-1]) cylinder(d=3.4, h=bride_ep+2, $fn=48);
        // logement d'écrou coulissant, ouvert à l'arrière ; plats contre les parois (largeur sur plats en Z)
        hull() for (dy=[-reglage, reglage]) translate([0,dy,bride_x-1]) rotate([0,0,30])
            cylinder(d=ecrou_pl/cos(30), h=ecrou_ep+1, $fn=6);
        // chanfrein 0,5 côté lanterne
        hull() for (dy=[-reglage, reglage]) translate([0,dy,lant_x-0.5]) cylinder(d1=3.4, d2=4.6, h=0.51, $fn=48);
    }
    // finitions : chanfrein 1 mm du passage côté lanterne, entrée chanfreinée de la lumière M6
    translate([lant_x-1, arbre_y, arbre_z]) rotate([0,90,0]) cylinder(d1=passage, d2=passage+2, h=1.01);
    hull() for (y=[haut-m6a-m6d/2, haut-m6b+m6d/2]) translate([0,y,bh-2.5]) cylinder(d1=m6d, d2=m6d+2, h=1.51);
    if (avec_gravures) gravures();
}
// incrustations : exactement le volume retiré par les gravures
module incrustations() intersection() { piece(false); gravures(); }
module references() {
    color("goldenrod") translate([face_x-5, arbre_y, arbre_z]) rotate([0,90,0]) cylinder(d=6, h=20);
    color("#222") translate([face_x+2.5, arbre_y, arbre_z]) rotate([0,90,0]) cylinder(d=26, h=37);
    color("#e8862a") translate([lant_x, arbre_y, arbre_z]) rotate([0,90,0]) {
        cylinder(d=35, h=36.5); hull() for (s=[-1,1]) translate([s*oreille,0,0]) cylinder(d=14, h=6.5);
    }
    color("#333") translate([lant_x+36.5, arbre_y-21.15, arbre_z-21.15]) cube([37.5, 42.3, 42.3]);
    color("#c8cdd3", 0.35) {
        difference() { translate([-36.5,-6,-30]) cube([73, haut+6, 30+bh-0.2]); translate([-21,0,0]) cube([42, haut, bh]); }
        translate([-36.5, haut, -30]) cube([face_x+36.5, 80, 140]);
    }
}
if (vue == "assemblage") { color("#2E54DD") piece(); references(); }
else if (vue == "piece") color("#2E54DD") piece();
else if (vue == "impression") rotate([90,0,0]) piece();
else if (vue == "incrustations") incrustations();
else if (vue == "impression_incrustations") rotate([90,0,0]) incrustations();   // couchée sur le flanc -Y (face Y = 0 au plateau)
