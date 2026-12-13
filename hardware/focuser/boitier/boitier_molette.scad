// Pupitre de commande Graviton — variante molette EC11 + OLED 0,96" + plaque 150 x 100 mm.
// v0.4 : boitier elargi, zone carte libre 156 x 106 mm sans aucun pilier, inserts laiton M3 verticaux
// poses par le dessus au fer, vis du capot verticales, berceau microrupteur ouvert, grande fenetre USB.
piece = "assemblage";   // assemblage, base, panneau, panneau_plat, vue_panneau, vue_eclatee, vue_dessus

// Zone libre pour la carte (plaque 150 x 100 ou breadboard) : aucun pilier ni conge dedans
plaque_l  = 150;
plaque_p  = 100;
plaque_ep = 1.6;
zone_l    = 156;
zone_p    = 106;
plaque_garde = 4.0;       // hauteur des 4 plots sous la carte (soudures dessous)
plots_plaque = true;      // false pour une breadboard posee a plat sur le fond
plot_entraxe = [142, 92]; // trous de coin d'une plaque a pastilles 150 x 100

// Gabarit
paroi  = 2.4;
fond   = 2.4;
bande  = 13;              // bande avant et arriere reservee aux piliers d'inserts
L  = zone_l + 2 * paroi + 3.2;              // 164 mm
P  = zone_p + 2 * paroi + 2 * bande + 1.2;  // 138 mm
h_avant   = 48;           // >= 40 mm libres au-dessus de la carte
h_arriere = 72;
rayon     = 8;
panneau_ep = 3;

// Inserts laiton M3 (M3 x 5 x O4 ou M3 x 6 x O4,5 : percage 4,2)
insert_d = 4.2;
insert_l = 6;
pilier_d = 11.5;          // >= 3,6 mm de matiere autour de l'insert
vis_d    = 3.4;
tete_d   = 6.8;           // tete M3 CHC / bombee + jeu

// Encodeur EC11, microrupteur AF, LEDs et OLED 0,96"
enc_d      = 7.2;
led_d      = 5.2;
oled_w     = 25.5;
oled_h     = 13.5;
oled_entraxe = 23.0;
oled_trou  = 1.9;         // vis M2 auto-taraudeuse dans la colonnette
oled_col_d = 6.6;
sw_fente_l = 26;          // fenetre levier : couvre levier 2 cm + galet
sw_fente_w = 8;
sw_fente_decal = 3;       // decalage de la fenetre vers le bout du levier
sw_entraxe = 9.5;
sw_reglage = 3;           // oblongs M2 verticaux : reglage en hauteur du microrupteur

// Passages sur les flancs
usb_l = 30;               // grande fenetre USB (cote droit) : fiche surmoulee passe boitier ferme
usb_h = 20;
usb_z = 10;               // centre USB au-dessus de la carte
usb_chanf = 2.0;
moteur_encoche_l = 14;
moteur_encoche_h = 12;

gravure  = 0.7;
logo_texte = "GRAVITON";
maille     = "cc";
$fn = 64;

t     = (h_arriere - h_avant) / P;
pente = atan(t);
L_pan = P / cos(pente);
ep_z  = panneau_ep / cos(pente);

piliers = [for (sx = [-1, 1], y = [paroi + bande / 2, P - paroi - bande / 2]) [sx * (L / 2 - paroi - 7.2), y]];

function z_dessous(y) = h_avant - ep_z + t * y;  // dessous du panneau
function z_dessus(y)  = h_avant + t * y;          // dessus du panneau

module empreinte_sol() {
    offset(r = rayon) offset(delta = -rayon) translate([-L / 2, 0]) square([L, P]);
}

module sous_pente(h0) {
    multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [0, t, 1, h0], [0, 0, 0, 1]])
        translate([-500, -500, -1000]) cube([1000, 1000, 1000]);
}

module sur_panneau(u, v) {
    translate([u, v * cos(pente), h_avant + v * sin(pente)]) rotate([pente, 0, 0]) children();
}

v_bas  = L_pan * 0.36;
v_haut = L_pan * 0.72;
enc_u  = -38;
af_u   = 38;
logo_u = -38;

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
            trait(f[i], f[(i + 1) % 4], 0.6);
            trait(b[i], b[(i + 1) % 4], 0.6);
            trait(f[i], b[i], 0.6);
        }
        for (q = concat(f, b)) translate(q) circle(d = atome, $fn = 24);
        if (type == "cc") translate([(a + k) / 2, (a + k) / 2]) circle(d = atome * 1.15, $fn = 24);
    }
}

module cadre_2d(w, h, r, ep) {
    difference() {
        offset(r = r) square([w - 2 * r, h - 2 * r], center = true);
        offset(r = r - ep) square([w - 2 * r, h - 2 * r], center = true);
    }
}

module gravure_panneau() {
    translate([logo_u - 16, v_haut]) maille_cubique(10, maille);
    translate([logo_u - 2, v_haut])
        text(logo_texte, size = 6.2, font = "Liberation Sans:style=Bold", halign = "left", valign = "center");
    translate([28, v_haut]) cadre_2d(34, 22, 3, 0.7);
    translate([enc_u, v_bas]) {
        cadre_2d(54, 38, 4, 0.7);
        translate([-8, -13]) text("FOCUS", size = 3.8, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
        translate([15, -7]) text("FAST", size = 3.5, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    }
    translate([af_u, v_bas]) {
        cadre_2d(54, 38, 4, 0.7);
        translate([0, -13]) text("AUTOFOCUS", size = 3.8, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    }
    translate([L / 2 - 16, 12]) text("HL", size = 3.2, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
}

// Pilier d'insert colle aux parois (coin plein, imprimable sans support du fond jusqu'au panneau)
module pilier(p) {
    sx = p[0] > 0 ? 1 : -1;
    sy = p[1] < P / 2 ? -1 : 1;
    hull() {
        translate([p[0], p[1], 0]) cylinder(d = pilier_d, h = h_arriere + 10);
        translate([p[0] - pilier_d / 2, sy < 0 ? 0 : P - 1, 0]) cube([pilier_d, 1, h_arriere + 10]);
        translate([sx < 0 ? -L / 2 : L / 2 - 1, p[1] - pilier_d / 2, 0]) cube([1, pilier_d, h_arriere + 10]);
    }
}

module base() {
    difference() {
        union() {
            difference() {
                intersection() {
                    linear_extrude(height = h_arriere + 10) empreinte_sol();
                    sous_pente(h_avant - ep_z);
                }
                intersection() {
                    translate([0, 0, fond]) linear_extrude(height = h_arriere + 10) offset(delta = -paroi) empreinte_sol();
                    sous_pente(h_avant - ep_z + 1);
                }
            }
            intersection() {
                union() for (p = piliers) pilier(p);
                linear_extrude(height = h_arriere + 10) empreinte_sol();
                sous_pente(h_avant - ep_z);
            }
            if (plots_plaque)
                for (sx = [-1, 1], sy = [-1, 1])
                    translate([sx * plot_entraxe[0] / 2, P / 2 + sy * plot_entraxe[1] / 2, fond - 0.01])
                        cylinder(d = 8, h = plaque_garde + 0.01);
        }
        // Inserts M3 verticaux, poses par le dessus au fer, avec cone d'entree
        for (p = piliers) translate([p[0], p[1], z_dessous(p[1])]) {
            translate([0, 0, -insert_l - 1.5]) cylinder(d = insert_d, h = insert_l + 1.5 + 5);
            translate([0, 0, -0.8]) cylinder(d1 = insert_d, d2 = insert_d + 1.6, h = 0.81 + 5);
        }
        // Inserts M3 courts (M3 x 5) dans les plots de la carte
        if (plots_plaque)
            for (sx = [-1, 1], sy = [-1, 1])
                translate([sx * plot_entraxe[0] / 2, P / 2 + sy * plot_entraxe[1] / 2, fond + plaque_garde - 5.5])
                    cylinder(d = insert_d, h = 6);
        // Grande fenetre USB au milieu du flanc droit + chanfrein exterieur
        z_usb = fond + plaque_garde + plaque_ep + usb_z;
        translate([L / 2 - paroi - 1, P / 2 - usb_l / 2, z_usb - usb_h / 2]) cube([paroi + 2, usb_l, usb_h]);
        translate([L / 2 - usb_chanf, P / 2, z_usb]) rotate([0, 90, 0])
            linear_extrude(usb_chanf + 0.01, scale = [(usb_h + 2 * usb_chanf) / usb_h, (usb_l + 2 * usb_chanf) / usb_l])
                square([usb_h, usb_l], center = true);
        // Encoche passe-fil moteur au dos, ouverte en haut
        translate([-moteur_encoche_l / 2, P - paroi - 1, h_arriere - ep_z - moteur_encoche_h])
            cube([moteur_encoche_l, paroi + 2, moteur_encoche_h + 1]);
    }
}

module panneau() {
    difference() {
        union() {
            intersection() {
                linear_extrude(height = h_arriere + 10) empreinte_sol();
                difference() { sous_pente(h_avant); sous_pente(h_avant - ep_z); }
            }
            // Colonnettes OLED renforcees
            sur_panneau(28, v_haut)
                for (sx = [-1, 1], sy = [-1, 1])
                    translate([sx * oled_entraxe / 2, sy * oled_entraxe / 2, -panneau_ep - 4.5])
                        cylinder(d = oled_col_d, h = 4.7);
            // Equerre microrupteur AF : simple paroi d'appui, ouverte sur les cotes et en bas
            sur_panneau(af_u - 8, v_bas + 2)
                translate([0, 5.2, -panneau_ep - 7.5]) cube([24, 3.0, 15.2], center = true);
        }
        sur_panneau(0, 0) translate([0, 0, -gravure]) linear_extrude(height = gravure + 1) gravure_panneau();
        // Vis M3 verticales dans les inserts, assise de tete horizontale
        for (p = piliers) translate([p[0], p[1], 0]) {
            translate([0, 0, z_dessous(p[1]) - 1]) cylinder(d = vis_d, h = 20);
            translate([0, 0, z_dessus(p[1] - tete_d / 2) - 0.4]) cylinder(d = tete_d, h = 20);
        }
        // Fenetre OLED + avant-trous M2
        sur_panneau(28, v_haut) {
            translate([0, 0, -panneau_ep / 2]) cube([oled_w, oled_h, panneau_ep + 2], center = true);
            for (sx = [-1, 1], sy = [-1, 1])
                translate([sx * oled_entraxe / 2, sy * oled_entraxe / 2, -panneau_ep - 5.0])
                    cylinder(d = oled_trou, h = 5.2);
        }
        // Molette EC11 + LED FAST
        sur_panneau(enc_u - 8, v_bas + 2) translate([0, 0, -panneau_ep - 1]) cylinder(d = enc_d, h = panneau_ep + 2);
        sur_panneau(enc_u + 15, v_bas + 4) translate([0, 0, -panneau_ep - 1]) cylinder(d = led_d, h = panneau_ep + 2);
        // Fenetre levier AF elargie et decalee + oblongs M2 verticaux dans l'equerre
        sur_panneau(af_u - 8, v_bas + 2) {
            translate([sw_fente_decal, 0, -panneau_ep / 2])
                hull() for (dx = [-(sw_fente_l - sw_fente_w) / 2, (sw_fente_l - sw_fente_w) / 2])
                    translate([dx, 0, 0]) cylinder(d = sw_fente_w, h = panneau_ep + 2, center = true);
            for (dx = [-sw_entraxe / 2, sw_entraxe / 2])
                hull() for (dz = [0, sw_reglage])
                    translate([dx, 5.2, -panneau_ep - 7.5 - dz]) rotate([90, 0, 0]) cylinder(d = 2.2, h = 6.0, center = true);
        }
        sur_panneau(af_u + 15, v_bas + 4) translate([0, 0, -panneau_ep - 1]) cylinder(d = led_d, h = panneau_ep + 2);
    }
}

module plaque_fantome() {
    %translate([-plaque_l / 2, P / 2 - plaque_p / 2, fond + plaque_garde]) cube([plaque_l, plaque_p, plaque_ep]);
}

if (piece == "base") color("#2b2e33") base();
else if (piece == "panneau") color("#3b4048") panneau();
else if (piece == "panneau_plat") rotate([-pente, 0, 0]) translate([0, 0, -h_avant]) color("#3b4048") panneau();
else if (piece == "vue_dessous_panneau") color("#4a7c59") render() rotate([180, 0, 0]) translate([0, -P, 0]) rotate([-pente, 0, 0]) translate([0, 0, -h_avant]) panneau();
else if (piece == "vue_panneau") {
    rotate([-pente, 0, 0]) translate([0, 0, -h_avant]) {
        color("#2f6f7e") panneau();
        sur_panneau(0, 0) translate([0, 0, -gravure + 0.05]) color("#d8a620") linear_extrude(height = gravure) gravure_panneau();
    }
} else if (piece == "vue_dessus") {
    color("#2b2e33") base();
    color("#2d6a4f") translate([-plaque_l / 2, P / 2 - plaque_p / 2, fond + plaque_garde]) cube([plaque_l, plaque_p, plaque_ep]);
} else if (piece == "vue_eclatee") {
    color("#2b2e33") base();
    translate([0, 0, 26]) color("#2d6a4f") translate([-plaque_l / 2, P / 2 - plaque_p / 2, fond + plaque_garde]) cube([plaque_l, plaque_p, plaque_ep]);
    translate([0, 0, 52]) {
        color("#2f6f7e") panneau();
        sur_panneau(0, 0) translate([0, 0, -gravure + 0.05]) color("#d8a620") linear_extrude(height = gravure) gravure_panneau();
    }
} else if (piece != "rien") {
    color("#2b2e33") base();
    color("#3b4048") panneau();
    plaque_fantome();
}
