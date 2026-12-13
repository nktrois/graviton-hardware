// Bouton « Graviton » pour les bouts d'arbre libres de la monture : le logo de graviton-planetaire
// (ressources/logo.svg) en volume, posé sur le bas du moyeu monture.
// Base : exactement le profil du moyeu monture (noix_eq5 de monture_eq5.scad), en plus court : Ø 12 qui entre dans
// l'entaille du collet, cône à 45° jusqu'au Ø 26, même alésage en D Ø 6,14 sur 15,5 mm et mêmes vis sans tête M4
// sur inserts M4 (0° sur le méplat et 135°, plan à 11 mm). Trois anneaux noirs sur le cône : les courbes du puits
// de gravité du logo.
// Tête : ronde (ASA bleu, le vert du logo n'étant pas chargé), visière noire aux coins arrondis, deux yeux laissés
// en bleu. Expression au choix, comme dans l'application.
// Impression : comme le moyeu, Ø 12 sur le plateau, visage vers le haut.
// Repère : arbre suivant Z, Z = 0 sur le bout du Ø 12 (côté monture) ; Y = haut de la tête.
piece      = "assemblage";   // assemblage, corps, noir
expression = "neutre";       // neutre, heureux
$fn = 120;

// --- base = bas du moyeu monture ---
coupleur_d = 26.0;
ales_d = 6.14; dos_plat = 4.69; ales_prof = 15.5;
z_col  = 13.0;                       // haut du collier Ø 26 (le moyeu, lui, monte à 24 puis porte les crabots)
anneaux_z = [5.9, 7.9, 9.9]; anneau_ep = 0.9; anneau_prof = 1.0;
function rayon_base(z) = z < 4.8 ? 6.0 : min(coupleur_d / 2, 6.0 + (z - 4.8));
module base() rotate_extrude() polygon([[0, 0], [6.0, 0], [6.0, 4.8], [coupleur_d / 2, 11.8], [coupleur_d / 2, z_col], [0, z_col]]);

// --- tête : cercle r 82 du logo -> r 14 ---
r_tete = 14; z_tete = z_col + 9.5;
k = r_tete / 82;                      // échelle logo -> mm (repère du SVG : centre de la tête en (128, 112))
inlay = 1.4;
module tete() translate([0, 0, z_tete]) sphere(r = r_tete);
module corps_plein() union() { base(); tete(); }

// logo : coordonnées SVG -> mm sur la face (x à droite, y vers le haut)
function L(x, y) = [(x - 128) * k, (112 - y) * k];
module rect_arrondi(x, y, w, h, r) translate(L(x + w / 2, y + h / 2)) offset(r = r * k, $fn = 24) square([(w - 2 * r) * k, (h - 2 * r) * k], center = true);
module oeil_2d(x) {
    if (expression == "heureux")   // yeux en arc, comme logo_heureux.svg
        difference() { rect_arrondi(x, 93, 30, 46, 10); translate(L(x + 15, 139)) scale([15 * k, 22 * k]) circle(r = 1, $fn = 48); }
    else rect_arrondi(x, 93, 30, 46, 10);
}
module visiere_2d() difference() { rect_arrondi(66, 78, 124, 76, 26); oeil_2d(91); oeil_2d(135); }

module visiere() difference() {
    intersection() { tete(); linear_extrude(60) visiere_2d(); }
    translate([0, 0, -inlay]) tete();
}
module anneaux() for (z = anneaux_z) intersection() {
    base();
    difference() {
        translate([0, 0, z]) cylinder(r = coupleur_d, h = anneau_ep);
        translate([0, 0, z - 0.1]) cylinder(r = rayon_base(z) - anneau_prof, h = anneau_ep + 0.2);
    }
}
module noir() { visiere(); anneaux(); }

module percages() {
    intersection() {
        translate([0, 0, -0.5]) cylinder(d = ales_d, h = ales_prof + 0.5, $fn = 48);
        translate([-5, -5, -0.6]) cube([10, 5 + 1.62, ales_prof + 0.7]);
    }
    translate([0, 0, -0.1]) cylinder(d1 = ales_d + 1.35, d2 = ales_d, h = 0.9, $fn = 48);
    // vis sans tête M4 sur inserts M4 × 5, comme le moyeu monture (0° sur le méplat, 135°)
    for (ang = [0, 135]) translate([0, 0, 11.0]) rotate([0, 0, ang]) rotate([-90, 0, 0]) {
        cylinder(d = 4.3, h = coupleur_d, $fn = 32);
        translate([0, 0, 4.0]) cylinder(d = 5.6, h = 5.3, $fn = 32);
        translate([0, 0, 4.0 + 5.2 - 0.8]) cylinder(d1 = 5.6, d2 = 7.0, h = 0.85, $fn = 32);
        translate([0, 0, 4.0 + 5.2]) cylinder(d = 8.0, h = coupleur_d, $fn = 32);
    }
}
module corps() difference() { corps_plein(); noir(); percages(); }

if (piece == "assemblage") { color("#2E54DD") corps(); color("#1B1B1B") difference() { noir(); percages(); } }
else if (piece == "corps") corps();
else if (piece == "noir") difference() { noir(); percages(); }
