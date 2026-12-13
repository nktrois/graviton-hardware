// Boîtier électronique de la monture EQ5 — v0.4 (Option A : plaque à pastilles 150 × 100 mm entière, sorties câbles moteurs réduites à 7 × 5,5 mm)
// ESP32-C6 + 2 × TMC2209 (UART) + 2 × condensateurs 47/100 µF + alim 12 V DC5521 + interrupteur / LED 12 V + sorties RA/DEC.
// 100 % inserts laiton M3 × 5 (posés verticalement par le haut au fer), zone carte 100 % libre 156 × 106 mm,
// hauteur utile 39,5 mm au-dessus de la plaque (fils Dupont verticaux + radiateurs TMC2209).

piece = "assemblage";   // assemblage, vue_eclatee, vue_dessus, base, couvercle, coupe

// --- Zone carte 100 % libre (plaque à pastilles 150 × 100 mm entière, identique au focuser) ---
plaque_l     = 150.0;
plaque_p     = 100.0;
plaque_ep    = 1.6;
zone_l       = 156.0;
zone_p       = 106.0;
plaque_garde = 5.5;          // v0.3 : plots 5,5 mm × Ø 8,5 mm pour recevoir des inserts M3 × 5 sans entamer le fond
plots_plaque = true;         // true = 4 plots M3 entraxe 142 × 92 mm (false pour breadboard à plat)
plot_entraxe = [142.0, 92.0];

// --- Gabarit boîtier EQ5 Option A ---
paroi        = 2.4;
fond         = 2.4;
couvercle_ep = 3.0;
rayon        = 7.0;
L            = 184.0;        // laisse ~159,1 mm libres en X entre les 4 piliers d'angle (±84,8, pilier_d = 10,5)
P            = 112.0;        // intérieur Y = 107,2 mm >= zone_p (106 mm)
H            = 52.0;         // 39,5 mm libres au-dessus de la plaque

// --- Inserts laiton M3 × 5 (Ø 4,2 mm) et visserie ---
insert_d     = 4.2;
insert_l     = 6.0;
pilier_d     = 10.5;
vis_d        = 3.4;
tete_d       = 6.8;          // lamage horizontal M3 CHC / bombée

// --- Passages, témoin 12 V et fixation trépied ---
usb_l              = 30.0;   // grande fenêtre USB-C évasée sur flanc gauche (-X) pour les 2 ports USB-C ESP32-C6
usb_h              = 20.0;
usb_chanf          = 2.0;
jack_d             = 11.2;   // prise jack 12 V DC5521 à visser sur flanc droit (+X)
avec_inter_12v     = false;  // interrupteur à bascule 12 V optionnel (false par défaut : bouton STOP sur couvercle)
avec_led_12v       = true;   // témoin LED 12 V courte sur couvercle (Ø 3,2 mm + lamage Ø 5,4 mm par-dessous)
led_d              = 3.2;
led_base_d         = 5.4;
avec_stop          = true;   // bouton poussoir autobloquant STOP sur couvercle (coupure ENABLE 3,3 V — jamais sur 12 V !)
stop_corps         = 8.4;    // logement carré dessous 8,4 × 8,4 mm (couvre boutons 7×7 et 8×8 mm)
stop_tige_d        = 5.4;    // passage libre rond Ø 5,4 mm pour tige bleue ~3,3 × 3,3 mm (diagonale 4,7 mm)
connecteurs_moteur = "encoche"; // "encoche" (passe-câbles ouverts haut 7 × 5,5 mm) ou "gx12" (Ø 12,2 mm)
encoche_moteur_l   = 7.0;      // passage fin pour nappe 4 fils NEMA 17 (~5,5 × 1,8 mm) posée par le haut
encoche_moteur_h   = 5.5;
encoche_moteur_r   = 2.0;      // fond arrondi anti-cisaillement
sortie_moteur_x    = 36.0;   // entraxe ±36 mm à l'arrière (+Y) pour câbles RA et DEC
fente_velcro_l     = 22.0;   // fente sangle Velcro / collier sur les 2 pattes basses trépied
fente_velcro_w     = 4.5;

// --- Gravure et ventilation ---
logo_texte   = "GRAVITON · EQ5";
maille       = "cc";
gravure      = 0.7;
$fn          = 64;

piliers = [
    [-84.8, 8.0],
    [ 84.8, 8.0],
    [-84.8, 104.0],
    [ 84.8, 104.0]
];

module empreinte_sol(m = 0) {
    offset(r = max(1, rayon - m)) offset(delta = -rayon)
        translate([-L / 2 + m, m]) square([L - 2 * m, P - 2 * m]);
}

module logement_insert(long = insert_l) {
    cylinder(d = insert_d, h = long + 0.2);
    translate([0, 0, long - 0.8]) cylinder(d1 = insert_d, d2 = insert_d + 1.4, h = 0.85);
}

module pilier_coin(p) {
    sx = p[0] > 0 ? 1 : -1;
    sy = p[1] > P / 2 ? 1 : -1;
    hull() {
        translate([p[0], p[1], 0]) cylinder(d = pilier_d, h = H - couvercle_ep);
        translate([p[0] - pilier_d / 2, sy < 0 ? 0 : P - 1, 0]) cube([pilier_d, 1, H - couvercle_ep]);
        translate([sx < 0 ? -L / 2 : L / 2 - 1, p[1] - pilier_d / 2, 0]) cube([1, pilier_d, H - couvercle_ep]);
    }
}

module patte_trepied(y_ext, signe_y) {
    // Patte plate imprimée à plat sans support (Z = 0..3,2 mm), avec fente sangle Velcro 22 × 4,5 mm
    difference() {
        hull() {
            translate([0, y_ext + signe_y * 5.0, 0])
                linear_extrude(3.2) offset(r = 3) square([fente_velcro_l + 6, 7], center = true);
            translate([0, y_ext - signe_y * 1.5, 0])
                linear_extrude(3.2) square([fente_velcro_l + 14, 2], center = true);
        }
        translate([0, y_ext + signe_y * 5.0, -1]) linear_extrude(5.2) hull() {
            translate([-(fente_velcro_l - fente_velcro_w) / 2, 0]) circle(d = fente_velcro_w);
            translate([(fente_velcro_l - fente_velcro_w) / 2, 0]) circle(d = fente_velcro_w);
        }
    }
}

module base() {
    z_usb  = 21.0; // v0.3 : centré sur l'ESP32-C6 monté sur barrettes femelles (z = 11..31 mm)
    z_jack = 28.0; // v0.3 : centré avec 11,5 mm libres au-dessus de la plaque
    difference() {
        union() {
            // Coque principale
            difference() {
                linear_extrude(H - couvercle_ep) empreinte_sol();
                translate([0, 0, fond]) linear_extrude(H) offset(delta = -paroi) empreinte_sol();
            }
            // 4 piliers d'angle collés aux parois, 100 % hors zone libre 156 × 106 mm
            intersection() {
                union() for (p = piliers) pilier_coin(p);
                linear_extrude(H - couvercle_ep) empreinte_sol();
            }
            // 4 plots bas pour plaque à pastilles 150 × 100 mm (inserts laiton M3 × 5)
            if (plots_plaque)
                for (sx = [-1, 1], sy = [-1, 1])
                    translate([sx * plot_entraxe[0] / 2, P / 2 + sy * plot_entraxe[1] / 2, fond - 0.01])
                        cylinder(d = 8.5, h = plaque_garde + 0.01);
            // 2 pattes basses à fente Velcro pour fixer au trépied EQ5
            patte_trepied(0, -1);
            patte_trepied(P, 1);
        }
        // Inserts M3 verticaux dans les 4 coins (posés par le dessus au fer)
        for (p = piliers)
            translate([p[0], p[1], H - couvercle_ep - insert_l]) logement_insert(insert_l);
        // Inserts M3 × 5 dans les 4 plots de fond (fond intact + chanfrein d'entrée)
        if (plots_plaque)
            for (sx = [-1, 1], sy = [-1, 1])
                translate([sx * plot_entraxe[0] / 2, P / 2 + sy * plot_entraxe[1] / 2, fond])
                    logement_insert(plaque_garde);
        // Grande fenêtre USB-C évasée sur flanc gauche (-X)
        translate([-L / 2 - 1, P / 2 - usb_l / 2, z_usb - usb_h / 2]) cube([paroi + 2, usb_l, usb_h]);
        translate([-L / 2 + usb_chanf, P / 2, z_usb]) rotate([0, -90, 0])
            linear_extrude(usb_chanf + 0.05, scale = [(usb_h + 2 * usb_chanf) / usb_h, (usb_l + 2 * usb_chanf) / usb_l])
                square([usb_h, usb_l], center = true);
        // Flanc droit (+X) : prise alimentation 12 V DC5521 (centrée par défaut) + interrupteur ON/OFF optionnel + gravures
        let (y_jack = avec_inter_12v ? (P / 2 - 14.0) : (P / 2)) {
            translate([L / 2 - paroi - 1, y_jack, z_jack]) rotate([0, 90, 0]) cylinder(d = jack_d, h = paroi + 2);
            translate([L / 2 - gravure, y_jack, z_jack - 12.0]) rotate([90, 0, 90])
                linear_extrude(gravure + 1)
                    text("12V", size = 3.8, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
        }
        if (avec_inter_12v) {
            translate([L / 2 - paroi - 1, P / 2 + 14.0, z_jack]) rotate([0, 90, 0]) cylinder(d = 6.3, h = paroi + 2);
            translate([L / 2 - gravure, P / 2 + 14.0, z_jack - 12.0]) rotate([90, 0, 90])
                linear_extrude(gravure + 1)
                    text("ON/OFF", size = 3.5, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
        }
        // 2 sorties câbles moteurs RA et DEC à l'arrière (+Y)
        for (sx = [-1, 1]) {
            if (connecteurs_moteur == "gx12")
                translate([sx * sortie_moteur_x, P + 1, fond + 22.0]) rotate([90, 0, 0])
                    cylinder(d = 12.2, h = paroi + 2);
            else
                translate([sx * sortie_moteur_x, P + 1, H - couvercle_ep])
                    rotate([90, 0, 0])
                        linear_extrude(paroi + 2)
                            hull() {
                                translate([-(encoche_moteur_l / 2 - encoche_moteur_r), -(encoche_moteur_h - encoche_moteur_r)])
                                    circle(r = encoche_moteur_r, $fn = 24);
                                translate([ (encoche_moteur_l / 2 - encoche_moteur_r), -(encoche_moteur_h - encoche_moteur_r)])
                                    circle(r = encoche_moteur_r, $fn = 24);
                                translate([-encoche_moteur_l / 2, -0.5])
                                    square([encoche_moteur_l, 1.5]);
                            }
        }
        // Gravure RA / DEC sur la face arrière (+Y) lisible de dos et à l'endroit
        for (pair = [[-sortie_moteur_x, "RA"], [sortie_moteur_x, "DEC"]])
            translate([pair[0], P - gravure, fond + 26.0]) rotate([90, 0, 180])
                linear_extrude(gravure + 1)
                    text(pair[1], size = 4.6, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    }
}

module trait(a, b, w) {
    hull() { translate(a) circle(d = w, $fn = 16); translate(b) circle(d = w, $fn = 16); }
}

module maille_cubique(a, type) {
    k = a * 0.42;
    f = [[0, 0], [a, 0], [a, a], [0, a]];
    b = [for (q = f) q + [k, k]];
    atome = a * 0.24;
    translate([-(a + k) / 2, -(a + k) / 2]) {
        for (i = [0:3]) {
            trait(f[i], f[(i + 1) % 4], 0.55);
            trait(b[i], b[(i + 1) % 4], 0.55);
            trait(f[i], b[i], 0.55);
        }
        for (q = concat(f, b)) translate(q) circle(d = atome, $fn = 24);
        if (type == "cc") translate([(a + k) / 2, (a + k) / 2]) circle(d = atome * 1.15, $fn = 24);
    }
}

module gravure_couvercle() {
    translate([-44, P / 2 + 18]) maille_cubique(10, maille);
    translate([-26, P / 2 + 18])
        text(logo_texte, size = 6.2, font = "Liberation Sans:style=Bold", halign = "left", valign = "center");
    if (avec_led_12v)
        translate([62, P / 2 - 4])
            text("12V", size = 3.8, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    if (avec_stop)
        translate([62, 26])
            text("STOP", size = 3.8, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    translate([-L / 2 + 22, 16])
        text("HL", size = 3.8, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
}

module couvercle() {
    difference() {
        linear_extrude(couvercle_ep) empreinte_sol();
        // 4 vis verticales M3 avec lamage horizontal pour tête CHC / bombée
        for (p = piliers) translate([p[0], p[1], 0]) {
            translate([0, 0, -1]) cylinder(d = vis_d, h = couvercle_ep + 2);
            translate([0, 0, couvercle_ep - 1.4]) cylinder(d = tete_d, h = 2.5);
        }
        // 7 fentes d'aération au-dessus des 2 TMC2209 (côté avant pour refroidir les radiateurs)
        for (dx = [-45, -30, -15, 0, 15, 30, 45])
            translate([dx, P / 2 - 18, -1]) linear_extrude(couvercle_ep + 2) hull() {
                translate([0, -9]) circle(d = 3.4);
                translate([0, 9]) circle(d = 3.4);
            }
        // Perçage témoin LED 12 V courte sur le couvercle (Ø 3,2 mm dessus + lamage Ø 5,4 mm conique dessous)
        if (avec_led_12v)
            translate([62, P / 2 + 6, 0]) {
                translate([0, 0, -0.01]) cylinder(d = led_base_d, h = 1.01);
                translate([0, 0, 1.0])   cylinder(d1 = led_base_d, d2 = led_d, h = 1.11);
                translate([0, 0, 2.0])   cylinder(d = led_d, h = couvercle_ep - 1.9);
            }
        // Logement bouton poussoir autobloquant STOP sur le couvercle (coupure matérielle ENABLE 3,3 V)
        if (avec_stop)
            translate([62, 36, 0]) {
                // Logement carré dessous 8,4 × 8,4 mm (prof. 1,2 mm) + transition vers passage tige Ø 5,4 mm
                translate([0, 0, -0.01]) linear_extrude(1.21)
                    offset(r = 0.5) offset(delta = -0.5) square([stop_corps, stop_corps], center = true);
                hull() {
                    translate([0, 0, 1.19]) linear_extrude(0.01)
                        offset(r = 0.5) offset(delta = -0.5) square([stop_corps, stop_corps], center = true);
                    translate([0, 0, 1.95]) cylinder(d = stop_tige_d, h = 0.01);
                }
                translate([0, 0, 1.9]) cylinder(d = stop_tige_d, h = couvercle_ep - 1.8);
            }
        // Gravure sur le dessus
        translate([0, 0, couvercle_ep - gravure]) linear_extrude(gravure + 0.5) gravure_couvercle();
    }
}

module carte_fantome() {
    %translate([-plaque_l / 2, P / 2 - plaque_p / 2, fond + plaque_garde]) cube([plaque_l, plaque_p, plaque_ep]);
}

if (piece == "base") color("#2b2e33") base();
else if (piece == "couvercle") color("#2f6f7e") couvercle();
else if (piece == "vue_dessus") {
    color("#2b2e33") base();
    color("#2d6a4f") translate([-plaque_l / 2, P / 2 - plaque_p / 2, fond + plaque_garde]) cube([plaque_l, plaque_p, plaque_ep]);
} else if (piece == "vue_eclatee") {
    color("#2b2e33") base();
    color("#2d6a4f") translate([-plaque_l / 2, P / 2 - plaque_p / 2, fond + plaque_garde + 20]) cube([plaque_l, plaque_p, plaque_ep]);
    translate([0, 0, H - couvercle_ep + 34]) {
        color("#2f6f7e") couvercle();
        translate([0, 0, couvercle_ep - gravure + 0.05]) color("#d8a620") linear_extrude(gravure) gravure_couvercle();
    }
} else if (piece == "coupe") {
    difference() {
        union() {
            color("#2b2e33") base();
            translate([0, 0, H - couvercle_ep]) color("#2f6f7e") couvercle();
        }
        translate([-150, -100, -1]) cube([300, 100 + P / 2, 100]);
    }
} else {
    color("#2b2e33") base();
    carte_fantome();
    translate([0, 0, H - couvercle_ep]) {
        color("#2f6f7e") couvercle();
        translate([0, 0, couvercle_ep - gravure + 0.05]) color("#d8a620") linear_extrude(gravure) gravure_couvercle();
    }
}
