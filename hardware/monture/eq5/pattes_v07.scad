// Pattes moteur EQ5 v0.7 : une plaque vissée dans les deux trous taraudés de la face des vis de réglage
// de la vis sans fin, juste à côté de l'arbre, qui porte directement la semelle de la lanterne.
//
// Pourquoi : les v0.5/v0.6 tenaient par un long bras plié (plusieurs coudes à 90° en série, sections de
// 7-8 mm, une seule vis dans un oblong) qui fléchissait et laissait le moteur se désaxer. Ici, deux vis
// sur une même face bloquent toute rotation, et l'effort passe par un seul angle massif.
//
// Repère (le même que monture_eq5.scad) : axe Z = arbre laiton, z = 0 sur la face d'où il sort, moteur
// vers +Z ; la semelle de la lanterne occupe z = 14,5 .. 21 mm. +X : vers la face des vis de réglage.
// Même pièce pour la DEC et l'AD si les deux carters ont les mêmes trous ; sinon deux jeux de cotes.
//
// Cotes DEC : relevées sur les photos au réglet du 28/11 (vue de face de la face des vis, sans perspective)
// et, pour D, sur une mesure au réglet. Les incertitudes restantes sont absorbées par des oblongs :
// ±4 mm le long de l'arbre dans la plaque, ±1,5 mm en hauteur, et ±3 mm des oblongs de la lanterne.
// Montage : moteur, lanterne et moyeu posés d'abord sur l'arbre (ils se centrent seuls), puis on serre
// les deux vis de la plaque là où elle tombe. Faire un essai en PETG avant l'ASA.

include <monture_eq5.scad>      // reprend les cotes communes (lanterne, inserts, z_base…) ; rien n'y est modifié
piece = "rien";                 // n'affiche pas les pièces de monture_eq5.scad
vue   = "patte";                // patte, assemblage, impression, coupe

// --- Cotes du carter DEC (schéma mesures_pattes.png) ---
A_entraxe   = 52.5;   // A : entraxe des deux trous taraudés (photo de face, réglet sur la face)
B_bord      = 2.0;    // B : trou le plus proche -> face d'où sort l'arbre (0 à 4 mm selon les photos : oblong ±4)
C_hauteur   = 14.5;   // C : ligne des trous à 14,5 mm de l'axe, côté queue d'aronde (+Y). 30/11 : 16,5 mettait toute la patte ~2 mm trop bas, vis en butée dans les lumières et moteur précontraint
D_face      = 15.5;   // D : axe de l'arbre -> face des vis (mesure au réglet ; lanterne ±3 mm pour le reste)
vis_d       = 4.0;    // E : taraudages M4 de la monture (vérifié au montage de la première pièce, 29/11)
vis_jeu_d   = 4.8;    // passage M4 (4,5 trop juste en impression, 30/11)
lamage_d    = 10.4;   // rondelle M4 (DIN 125, Ø 9) + jeu
dz_trous    = -2.7;   // sur la première pièce, les deux taraudages tombaient 2,7 mm plus loin du moteur (photo)
oblong_long = 4.0;    // ±4 mm le long de l'arbre (30/11 : ±1,5 trop court, le moteur se précontraignait ; place prévue par jeu_long)
oblong_haut = 1.5;    // ±1,5 mm en hauteur
F_taraud    = 6.0;    // F : vis M3 × 12 = 6,5 mm de plaque + rondelle 0,8 + ~4,7 mm en prise (M3 × 16 si le taraudage est assez profond)
fenetre_h   = 14.0;   // hauteur laissée libre autour des vis de réglage (têtes CHC Ø 10 mm + clé)
jeu_long    = 4.0;    // oblong le long de l'arbre : ±4 mm
jeu_haut    = 1.5;    // jeu en hauteur : ±1,5 mm (hauteur des trous estimée sur photo ; oblong de 6,4 mm)

// --- Choix de conception ---
plaque_ep   = 11.5;   // épaisseur renforcée de la plaque contre le carter
plaque_h    = fenetre_h + 2 * 7.0;   // deux longerons de 7 mm au-dessus et au-dessous des vis de réglage
plaque_haut = 24.0;   // la plaque s'arrête sous la collerette du carter (y = 24,5 mm)
bossage_d   = 14.0;   // matière autour de chaque vis
anneau_ext  = 39.0;   // anneau de semelle fermé, paroi 4,5 mm (alésage 30 mm qui dégage la noix Ø 26)
jeu_noix_x  = D_face; // le coin massif reste devant la face du carter (dégage la noix r 13 et le surplomb du carter)

// --- Languette dans le canal en U (au-dessus de la collerette), serrée par une grosse vis M6 ---
// Mesures au réglet : U de 20,0 mm de large centré à z = -32,5 mm, fermé du côté +X ;
// paroi percée du trou ovale à y = 39,5 mm. La position du trou le long du U (x) est incertaine (20 à
// 28 mm selon les estimations) : l'oblong couvre x = 18 .. 31 mm.
avec_languette = true;
u_centre_z  = -32.5;
u_larg      = 19.2;   // languette : 0,4 mm de jeu par côté dans le U de 20,0 mm
u_y_bas     = 31.0;   // dessus de la collerette
u_y_haut    = 38.5;   // 1 mm sous la paroi percée (y = 39,5) : la vis plaque la languette contre elle
u_x_fin     = 36.0;   // bout de la languette côté poutre (entrée du couloir de l'écrou)
u_x_debut   = 10.0;   // la languette entre dans le U jusqu'à x = 10 mm, comme la v0.6 qui est entrée en vrai
u_vis_d     = 6.6;    // passage M6 : vis par l'extérieur du U (tête dehors), écrou prisonnier dans la languette
u_oblong    = [21.0, 31.5];   // trou ovale réel 22,5..33,5 mm (centre 28) ; dégage la collerette x <= 15,5 mm
u_ecrou_s   = 10.3;   // couloir de l'écrou M6 (10 mm sur plats + jeu) : il ne peut pas tourner
u_ecrou_h   = 5.4;    // hauteur de l'écrou M6 (5 mm) + jeu
u_poutre_y  = 23.5;   // bas de la poutre qui porte la languette : au-dessus des têtes des vis de réglage (y <= 22)
u_poutre_x  = 36.0;   // la poutre occupe x = D_face .. 36 entre la collerette et le U (zone libre du carter)
u_tete_d    = 12.0;   // logement de la tête de vis M6 sous la languette

// Semelle de 9 mm au lieu de 6,5 (épaissie côté carter, la lanterne reste à z_base) : 2,6 fois plus raide en
// flexion, inclinaison du moteur estimée à ~0,07° en PETG. Le surplomb du carter s'arrête à z = 10,5 mm.
sem_ep    = 9.0;
noix_encoche_a = -90;     // encoche d'accès à la vis de la noix en -Y (laisse les oreilles M3 intactes)
z_sem_v07 = z_base - sem_ep;    // 12,0 mm

z_trou1 = -B_bord;
z_trou2 = -B_bord - A_entraxe;
z_bas   = z_trou2 - jeu_long - bossage_d / 2;   // fin de la plaque côté carter
y_bas   = -1.0;                                 // longeron inférieur épaissi (10,5 mm : y = -1,0..9,5 mm)
y_haut  = min(C_hauteur + plaque_h / 2, plaque_haut);

module semelle_v07() {
    // Oreilles (±30,5 ; 0) à inserts M3 posés par +Z, comme les versions précédentes :
    // la lanterne, le moyeu, l'étoile et le capot ne changent pas.
    difference() {
        // Semelle pleine (enveloppe de l'anneau et des deux oreilles) : l'oreille opposée au carter ne pend
        // plus au bout d'un anneau fin, toute la semelle travaille.
        hull() {
            translate([0, 0, z_sem_v07]) cylinder(d = anneau_ext, h = sem_ep);
            for (sx = [-1, 1]) translate([sx * oreille_u, 0, z_sem_v07]) cylinder(d = 13.0, h = sem_ep);
        }
        translate([0, 0, z_sem_v07 - 1]) cylinder(d = 30.0, h = sem_ep + 2);
        for (sx = [-1, 1])
            translate([sx * oreille_u, 0, z_base - insert_l]) logement_insert(insert_l, chanf_haut = true);
    }
}

module plaque() {
    // Plaque contre la face des vis, de la fin du carter (z_bas) jusqu'au dos de la semelle (z_base).
    translate([D_face, y_bas, z_bas]) cube([plaque_ep, y_haut - y_bas, z_base - z_bas]);
}

module coin() {
    // Angle massif plaque <-> semelle hors du carter (z = 0 .. z_base) : reste à x >= 15,5 mm sous z = 12.
    hull() {
        translate([jeu_noix_x, y_bas, 0]) cube([D_face + plaque_ep - jeu_noix_x, y_haut - y_bas, z_base]);
        translate([oreille_u, 0, z_sem_v07]) cylinder(d = 13.0, h = sem_ep);
    }
    // Renfort de liaison anneau <-> plaque strictement au niveau de la semelle (z = 12..21 mm, dégage le surplomb z <= 10,5 mm)
    hull() {
        translate([jeu_noix_x, y_bas, z_sem_v07]) cube([D_face + plaque_ep - jeu_noix_x, y_haut - y_bas, sem_ep]);
        translate([12.0, 12.0, z_sem_v07]) cylinder(d = 14.0, h = sem_ep);
        translate([oreille_u, 0, z_sem_v07]) cylinder(d = 13.0, h = sem_ep);
    }
    // Gousset sous la fenêtre, côté extérieur (+X), sur toute la longueur du carter : arêtes extérieures
    // arrondies (R 2 en bas, R 2,5 en haut), même section qu'avant au milieu.
    hull() {
        barre_arrondie(D_face + plaque_ep - 0.01, D_face + plaque_ep + 3.0, y_bas, y_bas + 10.5, z_bas + 2, z_base, 2.0);
        barre_arrondie(D_face + plaque_ep, D_face + plaque_ep + 8.5, y_bas, y_bas + 10.5, 0, z_base, 2.5);
    }
}

// Barre le long de Z dont les deux arêtes côté x_ext sont arrondies (rayon r)
module barre_arrondie(x_int, x_ext, y0, y1, z0, z1, r) {
    hull() {
        translate([x_int, y0, z0]) cube([0.01, y1 - y0, z1 - z0]);
        for (y = [y0 + r, y1 - r]) translate([x_ext - r, y, z0]) cylinder(r = r, h = z1 - z0, $fn = 32);
    }
}

// Arrondi d'une arête : outil à retrancher. Arête au point p, le long de l'axe donné ; s1, s2 = ±1 = côté
// où se trouve l'extérieur sur les deux autres axes (z : x puis y ; x : y puis z ; y : x puis z).
module arrondi(p, axe, s1, s2, r, l) {
    m = axe == "z" ? [[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 1, 0]]
      : axe == "x" ? [[0, 0, 1, 0], [1, 0, 0, 0], [0, 1, 0, 0]]
      :              [[1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, 0]];
    translate(p) multmatrix(m) scale([s1, s2, 1])
        difference() {
            translate([-r, -r, -0.01]) cube([r + 1, r + 1, l + 0.02]);
            translate([-r, -r, -1]) cylinder(r = r, h = l + 2, $fn = 32);
        }
}

module finitions() {
    x_pl = D_face + plaque_ep;
    // bout de la plaque côté carter (z = z_bas) : les trois arêtes libres arrondies
    arrondi([D_face - 1, y_haut, z_bas], "x", 1, -1, 3, x_pl + 6 - D_face);
    arrondi([D_face - 1, y_bas, z_bas], "x", -1, -1, 3, x_pl + 6 - D_face);
    arrondi([x_pl, y_bas - 1, z_bas], "y", 1, -1, 3, y_haut - y_bas + 2);
    // arête extérieure haute de la plaque, sous la poutre de la languette
    arrondi([x_pl, y_haut, z_bas - 1], "z", 1, 1, 3, u_centre_z - u_larg / 2 - 1.5 - z_bas);
    // gravure sur le flanc du gousset (0,6 mm)
    translate([x_pl + 8.5 - 0.6, y_bas + 5.25, 5.5]) rotate([0, 90, 0])
        linear_extrude(1) text("DEC", size = 3.6, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
}

module languette() {
    // Le U est juste au-dessus des vis de réglage : rien ne descend devant elles. Une poutre horizontale passe
    // au-dessus de leurs têtes, de l'angle massif jusqu'au U, et porte la languette posée à plat dans le U.
    // Côté angle (z = 2), la partie qui dépasse de la plaque descend en pente à 45° : imprimable sans support.
    z0 = u_centre_z - u_larg / 2;
    x_pl = D_face + plaque_ep;
    hull() {
        translate([D_face, u_poutre_y, z0]) cube([plaque_ep, u_y_bas - u_poutre_y, 2.0 - z0]);
        translate([x_pl, u_poutre_y, z0]) cube([u_poutre_x - x_pl, u_y_bas - u_poutre_y, 2.0 - (u_poutre_x - x_pl) - z0]);
    }
    // Languette à plat dans le U : de x = 10 (au fond du U) jusqu'au bout de la poutre. Au-dessus de la
    // collerette (x < 15,5) elle reste à y >= 31 ; au-dessus de la poutre elle y descend de 0,5 mm pour s'y souder.
    translate([u_x_debut, u_y_bas, u_centre_z - u_larg / 2]) cube([D_face - u_x_debut + 0.01, u_y_haut - u_y_bas, u_larg]);
    translate([D_face, u_y_bas - 0.5, u_centre_z - u_larg / 2]) cube([u_x_fin - D_face, u_y_haut - u_y_bas + 0.5, u_larg]);
}

module percages_languette() {
    // Oblong de la vis M6 dans le dessus de la languette (côté paroi percée du U)
    translate([0, u_y_bas, u_centre_z]) rotate([-90, 0, 0]) hull()
        for (x = u_oblong) translate([x, 0, 0]) cylinder(d = u_vis_d, h = u_y_haut - u_y_bas + 2);
    // Entonnoir à l'entrée de l'oblong : la vis M6, passée à l'aveugle par la paroi du U, est guidée vers l'écrou
    translate([0, u_y_haut + 0.01, u_centre_z]) rotate([90, 0, 0]) hull()
        for (x = u_oblong) translate([x, 0, 0]) cylinder(d1 = u_vis_d + 2.0, d2 = u_vis_d, h = 1.0);
    // Couloir de l'écrou prisonnier : descendu pour garder ~2,6..3,6 mm au-dessus et ~6,0 mm dessous.
    // Il entre par le bout de la languette (x = 36) et glisse jusqu'au trou ; ses plats l'empêchent de tourner.
    translate([u_oblong[0] - u_ecrou_s / 2, u_y_haut - 3.6 - u_ecrou_h, u_centre_z - u_ecrou_s / 2])
        cube([u_x_fin - u_oblong[0] + u_ecrou_s / 2 + 1, u_ecrou_h, u_ecrou_s]);
}

module percages() {
    // Oblongs : ±jeu_long le long de l'arbre, ±jeu_haut en hauteur ; lamage pour vis CHC + rondelle large
    for (z = [z_trou1 + dz_trous, z_trou2 + dz_trous])
        translate([D_face - 1, C_hauteur, z]) rotate([0, 90, 0]) {
            hull() for (dz = [-oblong_long, oblong_long], dy = [-oblong_haut, oblong_haut])
                translate([-dz, dy, 0]) cylinder(d = vis_jeu_d, h = plaque_ep + 20);
            hull() for (dz = [-oblong_long, oblong_long], dy = [-oblong_haut, oblong_haut])
                translate([-dz, dy, 6.5 + 1]) cylinder(d = lamage_d, h = 30);   // tête M4 + rondelle Ø 9 à 6,5 mm de D_face
        }
    // Fenêtre ouverte vers le haut (les trous ne sont qu'à 8 mm sous la collerette : pas de place pour une
    // traverse) : CHC et vis sans tête de réglage accessibles sans démonter. Plaque en peigne : traverse du
    // bas + bossages des vis.
    translate([D_face - 1, C_hauteur - fenetre_h / 2, z_trou2 + jeu_long + bossage_d / 2])
        cube([plaque_ep + 12, y_haut - (C_hauteur - fenetre_h / 2) + 1, (z_trou1 - z_trou2) - 2 * jeu_long - bossage_d]);
    // Rien ne doit toucher la noix ni l'arbre
    translate([0, 0, -1]) cylinder(d = 30.0, h = z_base + 2);
    // Encoche pour la clé de la vis sans tête de la noix (à 12,7 mm de la face, sous le bord de la semelle)
    if (noix_encoche_a != undef)
        rotate([0, 0, noix_encoche_a]) translate([0, -3.5, z_sem_v07 - 1]) cube([60, 7, 1 + 3.5]);
}

module patte_v07() {
    difference() {
        union() {
            semelle_v07();
            plaque();
            coin();
            if (avec_languette) languette();
        }
        percages();
        if (avec_languette) percages_languette();
        finitions();
    }
}

// Carter : l'enveloppe DEC relevée au réglet (monture_eq5.scad, même repère), plus l'écrou de l'arbre
module carter_fantome() {
    monture_fantome();
    %cylinder(d = 14.0, h = 4.0);
}

// Contrôle de collision : vide si la patte ne touche pas le carter (OpenSCAD refuse alors d'exporter)
module carter_plein() {
    translate([-13.5, -6.0, -56.5]) cube([27.0, 30.5, 56.5]);
    translate([-13.5, 24.5, -64.5]) cube([29.0, 6.5, 78.5]);
    translate([-13.5, 8.0, 0.0]) cube([29.0, 16.5, 10.5]);
    // Canal en U corrigé (20,0 mm centré à z = -32,5, paroi percée à y = 39,5, fond fermé vers x = 42) :
    // joues de part et d'autre, paroi au-dessus de la languette, fond au bout.
    translate([12.0, 31.0, -64.5]) cube([26.0, 19.5, 64.5 + u_centre_z - 10.0]);
    translate([12.0, 31.0, u_centre_z + 10.0]) cube([26.0, 19.5, 14.0 - (u_centre_z + 10.0)]);
    translate([12.0, 39.5, -64.5]) cube([26.0, 11.0, 78.5]);
    translate([42.0, 31.0, -64.5]) cube([6.0, 19.5, 78.5]);
    cylinder(d = 14.0, h = 4.0);
    translate([0, 0, 2.5]) cylinder(d = 26.5, h = 24.0);    // noix + crabots qui tournent
}

if (vue == "patte") patte_v07();
else if (vue == "collision") intersection() { patte_v07(); carter_plein(); }
// Pièce de test rapide : languette, poutre et haut de la plaque avec la vis proche. Si la languette entre dans
// le U et que la vis M5 proche tombe dans son oblong, la grande pièce (mêmes cotes) se montera.
else if (vue == "test") rotate([180, 0, 0]) translate([0, 0, -3]) intersection() {
    patte_v07();
    translate([-5, 7, -46]) cube([50, 33, 49]);
}
else if (vue == "assemblage") {
    carter_fantome();
    color("#2E54DD") patte_v07();
    color("#2b2b2b") lanterne();
    moteur_fantome();
}
else if (vue == "coupe") difference() {
    union() { carter_fantome(); color("#2E54DD") patte_v07(); }
    translate([-100, C_hauteur, -100]) cube([200, 100, 200]);
}
// Impression : face avant de la semelle (celle où se pose la lanterne) à plat sur le plateau, plaque vers le
// haut. Seule face plane qui ne croise pas le reste de la pièce : aucun support.
else if (vue == "impression") rotate([180, 0, 0]) translate([0, 0, -z_base]) patte_v07();
