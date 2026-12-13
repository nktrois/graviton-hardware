piece = "assemblage";   // assemblage, coupe, corps, capot, godet, moyeu, etoile

// Télescope : Sky-Watcher Maksutov 150/1800, molette arrière
bossage_d       = 43.0;   // disque noir encastré dans le barillet (mesuré ~43 mm)
molette_d       = 22.2;   // molette, sommets des lobes
molette_creux   = 20.2;   // molette, fond des creux
molette_lobes   = 8;
molette_saillie = 33.0;   // v0.7 : calibrée sur cotes réelles Mak 150 (réglet 3,3 cm + photos v0.4/v0.5)

// Fixation directe sur les 3 vis d'origine du disque noir (Mak 150)
mode_fixation   = "flasque_3vis"; // "flasque_3vis" (3 vis sur le disque) ou "collier" (pince M3)
bride_pcd       = 32.2;           // diamètre du cercle des 3 vis (mesuré photo : ~31–33 mm)
bride_vis_d     = 3.2;            // passage M2.5 et M3
bride_oblong    = 2.8;            // oblong radial (couvre PCD 29,4 à 35,0 mm)
bride_ep        = 2.0;            // épaisseur d'appui sous tête de vis (plus fine pour garder du filetage)
embase_d        = 41.5;           // épaulement bas qui rentre dans le logement du barillet

// Moteur 28BYJ-48
mot_d        = 28.2;
mot_h        = 19.5;
mot_entraxe  = 35;
mot_oreille  = 7;
mot_decalage = 8;         // l'axe de sortie est décalé du centre du moteur
mot_boitier  = 18;        // largeur du boîtier bleu des fils
axe_d        = 5.0;
axe_plat     = 3.0;
axe_long     = 9;         // longueur de l'axe sous la face du moteur

// Impression
jeu         = 0.25;
jeu_molette = 0.14;       // v0.6 : jeu assoupli sur la molette caoutchouc du Mak 150 (emmanchement doux)
jeu_coupleur = 0.28;      // v0.6 : jeu adouci par face pour l'étoile TPU dans les crabots PETG
insert_d = 4.2;           // inserts laiton M3 posés à chaud (M3 × 5 × Ø5)
insert_l = 5;
paroi = 3.2;
$fn   = 96;

// Empreinte gravée
logo        = "";         // chemin d'un SVG pour remplacer la maille et le texte
logo_texte  = "GRAVITON";
maille      = "cc";       // cs (cubique simple), cc (centrée), cfc (faces centrées)
maille_a    = 9;          // arête de la maille gravée
initiales   = "HL";
gravure     = 0.7;

// Finitions
chanfrein   = 1.2;
nervures    = 4;

// Accouplement à crabots avec étoile en TPU
crabots   = 3;
crabot_h  = 9.0;          // v0.7 : crabots télescopiques (+2 mm) tolérant 30,5 à 36,0 mm de molette
bras_l    = 2.2;          // largeur des bras de l'étoile
noyau_r   = 4.5;

collier_h  = 12;
platine_ep = 3.0;                 // v0.4+ : amincie (3 mm) + lamage central
godet_d    = molette_d + 2 * 2.0; // 26,2 mm
moyeu_d    = 25.6;                // v0.6+ : moyeu légèrement affiné (25,6 mm) pour jeu radial large dans Ø 30,0 mm
tube_int_d = (mode_fixation == "flasque_3vis") ? 40.4 : (godet_d + 2 * 1.2);
tube_d     = tube_int_d + 2 * paroi;
pas        = 360 / (2 * crabots);

z_bossage       = (mode_fixation == "flasque_3vis") ? 4.5 : collier_h;
godet_fond      = 2.0;    // épaisseur du plafond du godet sous les crabots
godet_h         = (mode_fixation == "flasque_3vis") ? 20.0 : (molette_saillie + 1); // v0.7 : court (prise 18 mm en haut de molette, bas à z = 15 mm : ne bute jamais !)
z_godet         = (mode_fixation == "flasque_3vis") ? (molette_saillie - (godet_h - godet_fond)) : (z_bossage + 1.5); // 15,0 mm en flasque_3vis (10 mm au-dessus des 3 vis !)
z_crabots       = z_godet + godet_h;                      // 35,0 mm (crabots godet 35..44 mm)
jeu_axial_coupl = 3.5;                                    // v0.7 : 3,5 mm libres au-dessus des crabots godet (couvre molette 30,5 à 36,0 mm)
z_moyeu         = z_crabots + crabot_h + jeu_axial_coupl; // 47,5 mm (crabots moyeu 38,5..47,5 -> recouvrement nominal 5,5 mm)
moyeu_h         = 8.5;                                    // 6,0 mm méplat + 2,5 mm lamage rond Ø 5,4 mm pour le collet rond du 28BYJ-48
z_vis_moyeu     = 3.5;                                    // vis M3 radiale pile au centre du méplat (7,2 mm sous face moteur)
marge_moteur    = 2.2;                                    // garde sous la face acier 28BYJ-48 (dégage le bossage laiton Ø 9 × 1,5 mm)
z_platine       = z_moyeu + moyeu_h + marge_moteur - platine_ep; // 55,2 mm -> z_moteur = 58,2 mm (+2,9 mm vs v0.5, clé Allen standard OK)
passage_d       = 30.0;                                   // alésage élargi à Ø 30,0 mm (1,9 mm/côté godet, 2,2 mm/côté moyeu) -> 0 frottement !
capot_decal     = 2.2;                // berceau bas auto-centrant (2,2 mm) : oreilles grand ouvertes pour visser, capot posé bord à bord
jupe_h          = 5.5;                // collerette d'emboîtement arrière/avant du capot
jupe_ep         = 2.6;
insert_moteur_l = 5.8;                // profondeur logement insert laiton M3 (M3 × 5 × Ø4,2)

module profil_molette(d_out, d_in, n) {
    r = (d_out + d_in) / 4;
    a = (d_out - d_in) / 4;
    polygon([for (i = [0:359]) let(rr = r + a * cos(n * i)) [rr * cos(i), rr * sin(i)]]);
}

module axe_D(l) {
    intersection() {
        cylinder(d = axe_d + jeu, h = l);
        translate([-(axe_d + 1) / 2, -(axe_plat + jeu) / 2, 0]) cube([axe_d + 1, axe_plat + jeu, l]);
    }
}

module crabots_(phase, d_ext = godet_d) {
    r_out = d_ext / 2;
    difference() {
        intersection() {
            for (k = [0:crabots - 1])
                rotate(phase + k * 2 * pas - pas / 2)
                    rotate_extrude(angle = pas) translate([noyau_r + 0.4, 0]) square([r_out - noyau_r - 0.4, crabot_h]);
            // Chanfrein conique en bout de crabots pour auto-centrer l'emboîtement à l'aveugle
            cylinder(r1 = r_out + 1.5, r2 = r_out - 1.2, h = crabot_h + 0.01);
        }
        // Dégagements placés ENTRE les secteurs de godet (0,120,240) et moyeu (60,180,300) + évasement d'entrée
        for (i = [0:2 * crabots - 1])
            rotate(i * pas + pas / 2) {
                translate([0, -(bras_l + 2 * jeu_coupleur) / 2, -1])
                    cube([r_out + 1, bras_l + 2 * jeu_coupleur, crabot_h + 2]);
                translate([0, 0, crabot_h - 1.6])
                    hull() {
                        translate([0, -(bras_l + 2 * jeu_coupleur) / 2, 0])
                            cube([r_out + 1, bras_l + 2 * jeu_coupleur, 0.01]);
                        translate([0, -(bras_l + 2 * jeu_coupleur + 2.4) / 2, 1.7])
                            cube([r_out + 1, bras_l + 2 * jeu_coupleur + 2.4, 0.01]);
                    }
            }
    }
}

boitier_saillie = 4.5;     // le boîtier bleu dépasse du moteur de ~4 mm

module profil_capot(retrait = 0) {
    offset(delta = -retrait) hull() {
        circle(d = mot_d + 2 * paroi);
        for (s = [-1, 1]) translate([s * mot_entraxe / 2, 0]) circle(d = mot_oreille + 2);
        translate([0, mot_d / 2 + boitier_saillie]) square([mot_boitier + 2 * paroi, 2 * paroi], center = true);
    }
}

module empreinte_platine() {
    hull() {
        translate([0, mot_decalage, 0]) cylinder(d = mot_d + 2 * paroi, h = platine_ep);
        for (s = [-1, 1]) translate([s * mot_entraxe / 2, mot_decalage, 0]) cylinder(d = mot_oreille + 2, h = platine_ep);
        cylinder(d = tube_d, h = platine_ep);
    }
}

module conge() {
    r_t = tube_d / 2;
    R = bossage_d / 2 + paroi;
    c = R - r_t;
    rotate_extrude() difference() {
        translate([r_t - 0.5, collier_h - 0.01]) square([c + 0.5, c]);
        translate([R, collier_h + c]) circle(r = c);
    }
}

module nervure() {
    r_t = tube_d / 2;
    R = bossage_d / 2 + paroi;
    rotate([90, 0, 0]) linear_extrude(2.8, center = true)
        polygon([[r_t - 1, collier_h], [R - 1.2, collier_h], [r_t - 1, collier_h + 20]]);
}

module initiales_() {
    r = (mode_fixation == "flasque_3vis") ? tube_d / 2 : (bossage_d / 2 + paroi);
    zh = (mode_fixation == "flasque_3vis") ? 26 : (collier_h / 2);
    ang_hl = (mode_fixation == "flasque_3vis") ? -90 : 180;
    rotate(ang_hl) translate([r - gravure, 0, zh]) rotate([90, 0, 90])
        linear_extrude(gravure + 1) text(initiales, size = 4.5, font = "Liberation Sans:style=Bold",
                                         halign = "center", valign = "center");
}

module trous_flasque_3vis() {
    r = bride_pcd / 2;
    w_tete = 6.0;
    for (ang = [90, -30, -150]) rotate(ang) {
        // Oblong de serrage dans l'embase
        hull() {
            translate([r - bride_oblong / 2, 0, -1]) cylinder(d = bride_vis_d, h = bride_ep + 2);
            translate([r + bride_oblong / 2, 0, -1]) cylinder(d = bride_vis_d, h = bride_ep + 2);
        }
        // Dégagement tête de vis + rondelle (M2.5 / M3 CHC) jusqu'au chambrage intérieur
        hull() {
            translate([r - bride_oblong / 2, 0, bride_ep]) cylinder(d = w_tete, h = 6);
            translate([r + bride_oblong / 2, 0, bride_ep]) cylinder(d = w_tete, h = 6);
        }
        // Puits vertical débouchant pour clé Allen (dégagé sur toute la hauteur à travers le guide central)
        translate([r, 0, z_bossage + 1.0]) cylinder(d = 7.2, h = z_platine - z_bossage + platine_ep + capot_decal + jupe_h + 4);
    }
}

module corps() {
    z_moteur = z_platine + platine_ep;
    z_capot  = z_moteur + capot_decal;
    z_insert_bas = z_moteur - insert_moteur_l - 1.2;
    z_guide_bas  = z_bossage + 6.0;
    chanf_int_h  = (tube_int_d - passage_d) / 2;
    difference() {
        union() {
            if (mode_fixation == "collier") {
                cylinder(d1 = bossage_d + 2 * paroi - 1.2, d2 = bossage_d + 2 * paroi, h = 0.6);
                translate([0, 0, 0.6]) cylinder(d = bossage_d + 2 * paroi, h = collier_h - 0.6);
                for (i = [0:nervures - 1]) rotate(45 + i * 360 / nervures) nervure();
                conge();
                cylinder(d = tube_d, h = z_platine);
                hull() {
                    translate([bossage_d / 2 + paroi - 1, -7, 0]) cube([9, 14, collier_h]);
                    translate([bossage_d / 2 + paroi - 5, -12, 0]) cube([1, 24, collier_h]);
                }
            } else {
                // Embase étagée qui rentre dans le logement du barillet et s'évase dès z = 1,8 mm
                cylinder(d1 = embase_d - 0.8, d2 = embase_d, h = 0.4);
                translate([0, 0, 0.4]) cylinder(d = embase_d, h = 1.4);
                translate([0, 0, 1.8]) cylinder(d1 = embase_d, d2 = tube_d, h = 3.4);
                translate([0, 0, 5.2]) cylinder(d = tube_d, h = z_platine - 5.2);
            }
            hull() {
                translate([0, 0, z_platine]) empreinte_platine();
                translate([0, 0, z_platine - 9]) cylinder(d = tube_d, h = 0.01);
            }
            translate([0, 0, z_platine]) empreinte_platine();
            // Colonnes coniques intérieures (sans support) recevant les 2 inserts laiton M3 du moteur
            for (s = [-1, 1]) translate([s * mot_entraxe / 2, mot_decalage, 0]) {
                translate([0, 0, z_insert_bas - 7.5]) cylinder(d1 = 3.2, d2 = 11.2, h = 7.51);
                translate([0, 0, z_insert_bas]) cylinder(d = 11.2, h = z_moteur - z_insert_bas);
            }
            // Bossage conique avant (0, -19,5) pour l'insert laiton M3 du cache avant (garde paroi 2,4 mm sur Ø 30 mm)
            translate([0, -19.5, 0]) {
                translate([0, 0, z_insert_bas - 6.0]) cylinder(d1 = 3.2, d2 = 8.8, h = 6.01);
                translate([0, 0, z_insert_bas]) cylinder(d = 8.8, h = z_moteur - z_insert_bas);
            }
            // Berceau arrière/oreilles (Y >= 0) pour loger les têtes M3 + emboîter le capot
            intersection() {
                union() {
                    hull() {
                        translate([0, 0, z_platine]) empreinte_platine();
                        translate([0, mot_decalage, z_moteur]) linear_extrude(0.01) profil_capot(-jupe_ep);
                    }
                    translate([0, mot_decalage, z_moteur])
                        linear_extrude(capot_decal + jupe_h) profil_capot(-jupe_ep);
                }
                translate([-60, 0, z_platine - 1]) cube([120, 60, platine_ep + capot_decal + jupe_h + 2]);
            }
        }
        if (mode_fixation == "collier") {
            translate([0, 0, -1]) cylinder(d = bossage_d + jeu, h = collier_h + 1.01);
            translate([0, 0, collier_h - 0.01]) cylinder(d1 = bossage_d - 4, d2 = passage_d, h = 6);
            cylinder(d = passage_d, h = z_platine + 0.01);
            translate([bossage_d / 2 - 2, -1, -1]) cube([15, 2, collier_h + 2]);
            translate([bossage_d / 2 + paroi + 3.5, 0, collier_h / 2]) rotate([90, 0, 0]) {
                cylinder(d = 3.4, h = 20, center = true);
                translate([0, 0, 4]) cylinder(d = 6.2, h = 10);
                translate([0, 0, -1 - insert_l - 0.5]) cylinder(d = insert_d, h = insert_l + 0.5);
            }
        } else {
            // Alésage bas molette, chambre des 3 têtes de vis Mak, puis alésage large Ø 30,0 mm sans frottement
            translate([0, 0, -1]) cylinder(d = molette_d + 2.4, h = z_bossage + 2.5);
            translate([0, 0, z_bossage + 0.8])
                cylinder(d = tube_int_d, h = z_guide_bas - z_bossage - 0.79);
            translate([0, 0, z_guide_bas])
                cylinder(d1 = tube_int_d, d2 = passage_d, h = chanf_int_h + 0.01);
            translate([0, 0, z_guide_bas + chanf_int_h])
                cylinder(d = passage_d, h = z_platine - z_guide_bas - chanf_int_h + 1);
            trous_flasque_3vis();
        }
        // Logement du moteur 28BYJ-48 avec cônes d'auto-centrage + côtés (±X) grand ouverts pour visser les oreilles
        translate([0, mot_decalage, z_moteur]) {
            cylinder(d = mot_d + 0.6, h = capot_decal + 1);
            // Entonnoir de guidage du corps moteur (centre automatiquement le moteur en X/Y quand on le pose)
            translate([0, 0, 1.8]) cylinder(d1 = mot_d + 0.6, d2 = mot_d + 3.0, h = 2.0);
            translate([-mot_boitier / 2 - jeu, 0, 0])
                cube([mot_boitier + 2 * jeu, mot_d / 2 + boitier_saillie + jeu, capot_decal + jupe_h + 2]);
            translate([-4.5, mot_d / 2 - 1, 0])
                cube([9, 25, capot_decal + jupe_h + 2]);
            // Empreintes basses auto-centrantes des 2 oreilles (h = 2,2 mm) avec chanfrein d'entrée : aligne les trous M3 tout seul
            for (s = [-1, 1]) {
                hull() {
                    cylinder(d = mot_oreille + 0.8, h = 2.2);
                    translate([s * mot_entraxe / 2, 0, 0]) cylinder(d = mot_oreille + 0.8, h = 2.2);
                }
                hull() {
                    translate([0, 0, 1.0]) cylinder(d1 = mot_oreille + 0.8, d2 = mot_oreille + 2.4, h = 1.3);
                    translate([s * mot_entraxe / 2, 0, 1.0]) cylinder(d1 = mot_oreille + 0.8, d2 = mot_oreille + 2.4, h = 1.3);
                }
                // Dégagement total des ailes gauche/droite au-dessus de z_moteur + 2,2 mm pour poser et visser les 2 vis M3 sans obstacle
                translate([s > 0 ? 13.0 : -53.0, -25, 2.2]) cube([40, 50, capot_decal + jupe_h + 2]);
            }
        }
        // Dégagement central sous la face moteur + entonnoir d'entrée (Ø 32,0 -> 30,0 mm) pour guider le moyeu
        translate([0, 0, z_platine - 1])
            cylinder(d = passage_d, h = platine_ep + capot_decal + jupe_h + 3);
        translate([0, 0, z_moteur - 1.6])
            cylinder(d1 = passage_d, d2 = passage_d + 2.0, h = 1.65);
        // Emboîtement du capot (z_capot .. z_capot + jupe_h) avec chanfrein d'entrée
        translate([0, mot_decalage, z_capot]) {
            linear_extrude(jupe_h + 1) offset(delta = 0.20) profil_capot();
            translate([0, 0, jupe_h - 0.8]) linear_extrude(1.0) offset(delta = 0.70) profil_capot();
        }
        // Insert laiton M3 à l'avant (0, -19,5) posé par le haut au fer pour visser le cache avant
        translate([0, -19.5, z_moteur]) {
            translate([0, 0, -insert_moteur_l]) cylinder(d = insert_d, h = insert_moteur_l + 1);
            translate([0, 0, -0.8]) cylinder(d1 = insert_d, d2 = insert_d + 1.4, h = 1.0);
        }
        // 2 inserts laiton M3 posés par le haut au fer pour fixer les oreilles du moteur 28BYJ-48
        for (s = [-1, 1]) translate([s * mot_entraxe / 2, mot_decalage, z_moteur]) {
            translate([0, 0, -insert_moteur_l]) cylinder(d = insert_d, h = insert_moteur_l + 1);
            translate([0, 0, -0.8]) cylinder(d1 = insert_d, d2 = insert_d + 1.4, h = 1.0);
            translate([0, 0, -insert_moteur_l - 4]) cylinder(d = 3.2, h = 5);
        }
        // Fenêtres latérales (±X) d'accès tournevis alignées sur la hauteur de la vis M3 du moyeu
        for (a = [0, 180]) rotate(a) translate([0, 0, z_moyeu + z_vis_moyeu])
            rotate([0, 90, 0]) cylinder(d = 7.5, h = tube_d);
        initiales_();
    }
}

module godet() {
    prof_molette = (mode_fixation == "flasque_3vis") ? (godet_h - godet_fond) : (molette_saillie - 1.5); // 18,0 mm en haut de molette
    difference() {
        union() {
            cylinder(d = godet_d, h = godet_h);
            translate([0, 0, godet_h]) crabots_(0);
            translate([0, 0, godet_h]) cylinder(r = noyau_r - 0.3, h = 0.6);
        }
        translate([0, 0, -0.01]) linear_extrude(prof_molette)
            offset(delta = jeu_molette) profil_molette(molette_d, molette_creux, molette_lobes);
        // Chanfrein d'entrée évasé en bas pour guider la molette caoutchouc sans accrocher
        translate([0, 0, -0.01]) linear_extrude(height = 1.51, scale = (molette_d + 2 * jeu_molette) / (molette_d + 2 * (jeu_molette + 0.8)))
            offset(delta = jeu_molette + 0.8) profil_molette(molette_d, molette_creux, molette_lobes);
    }
}

module moyeu() {
    z_vis = z_vis_moyeu;              // 3,5 mm du bas : pile au centre du méplat (7,2 mm sous face moteur)
    r_siege = 6.5;                    // lamage profond jusqu'à r = 6,5 mm (à 5,0 mm du méplat à r = 1,5 mm)
    difference() {
        union() {
            cylinder(d = moyeu_d, h = moyeu_h);
            mirror([0, 0, 1]) crabots_(pas, moyeu_d);
        }
        // Empreinte en D sur 6,0 mm + lamage rond Ø 5,4 mm en haut pour avaler le collet rond du 28BYJ-48
        translate([0, 0, -0.01]) axe_D(moyeu_h - 2.5 + 0.02);
        translate([0, 0, moyeu_h - 2.5]) cylinder(d = axe_d + 0.4, h = 2.6);
        translate([0, 0, moyeu_h - 3.3]) cylinder(d1 = axe_plat + jeu, d2 = axe_d + 0.4, h = 0.81);
        // Logement d'insert laiton M3 (r = 1,5 .. 6,5 mm) débouchant directement sur le méplat + lamage tête M3
        translate([0, 0, z_vis]) rotate([-90, 0, 0]) {
            cylinder(d = 3.3, h = moyeu_d);
            translate([0, 0, 1.4]) cylinder(d = insert_d, h = r_siege - 1.4 + 0.1);
            translate([0, 0, r_siege - 0.7]) cylinder(d1 = insert_d, d2 = insert_d + 1.2, h = 0.75);
            translate([0, 0, r_siege]) cylinder(d = 7.6, h = moyeu_d);
        }
    }
}

module etoile() {
    r_out = moyeu_d / 2 - 0.5;
    cylinder(r = noyau_r, h = crabot_h - 0.6);
    for (i = [0:2 * crabots - 1])
        rotate(i * pas + pas / 2) translate([0, -bras_l / 2, 0]) cube([r_out, bras_l, crabot_h - 0.6]);
}

module trait(a, b, w) {
    hull() { translate(a) circle(d = w, $fn = 16); translate(b) circle(d = w, $fn = 16); }
}

module maille_cubique(a, type) {
    k = a * 0.42;
    f = [[0, 0], [a, 0], [a, a], [0, a]];
    b = [for (q = f) q + [k, k]];
    w = 0.6;
    atome = a * 0.24;
    translate([-(a + k) / 2, -(a + k) / 2]) {
        for (i = [0:3]) {
            trait(f[i], f[(i + 1) % 4], w);
            trait(b[i], b[(i + 1) % 4], w);
            trait(f[i], b[i], w);
        }
        for (q = concat(f, b)) translate(q) circle(d = atome, $fn = 24);
        c = [(a + k) / 2, (a + k) / 2];
        if (type == "cc") translate(c) circle(d = atome * 1.15, $fn = 24);
        if (type == "cfc")
            for (q = [[a / 2, a / 2], [a / 2 + k, a / 2 + k], [a / 2 + k / 2, k / 2], [a / 2 + k / 2, a + k / 2],
                      [k / 2, a / 2 + k / 2], [a + k / 2, a / 2 + k / 2]])
                translate(q) circle(d = atome * 0.85, $fn = 24);
    }
}

module empreinte() {
    if (logo != "")
        resize([maille_a * 2, 0], auto = true) import(logo, center = true);
    else {
        translate([0, 3.2]) maille_cubique(maille_a, maille);
        translate([0, -9.2]) text(logo_texte, size = 2.7, font = "Liberation Sans:style=Bold",
                                  spacing = 1.08, halign = "center", valign = "center");
    }
}

module capot() {
    h = mot_h + 4;
    difference() {
        hull() {
            linear_extrude(h - chanfrein) profil_capot();
            translate([0, 0, h - 0.01]) linear_extrude(0.01) profil_capot(chanfrein);
        }
        translate([0, 0, -1]) cylinder(d = mot_d + 2 * jeu, h = h - 1.6 + 1);
        for (s = [-1, 1]) translate([s * mot_entraxe / 2, 0, 0]) {
            translate([0, 0, -1]) cylinder(d = 7.4, h = 3.6);
            translate([0, 0, -1]) cylinder(d = 3.4, h = h + 2);
            translate([0, 0, h - 3]) cylinder(d = 6.2, h = 4);
        }
        translate([-mot_boitier / 2 - jeu, 0, -1]) cube([mot_boitier + 2 * jeu, mot_d / 2 + boitier_saillie + jeu, mot_h + 1]);
        translate([-4, mot_d / 2, -1]) cube([8, 20, 5]);
        translate([0, 0, h - gravure]) linear_extrude(gravure + 1) empreinte();
    }
}

module cache() {
    z_moteur = z_platine + platine_ep;
    z_capot  = z_moteur + capot_decal;
    // Cache avant amovible (Y <= -0,35) posé à plat sur z_moteur après moteur+moyeu, vissé sur corps (M3) + bloqué sous capot
    difference() {
        intersection() {
            union() {
                // Semelle + patte de vissage avant (0, -19,5) + entretoise
                translate([0, 0, z_moteur]) hull() {
                    cylinder(d = passage_d + 3.6, h = 2.6);
                    translate([0, -19.5, 0]) cylinder(d = 8.4, h = 2.6);
                }
                translate([0, 0, z_moteur]) hull() {
                    cylinder(d = passage_d + 3.6, h = 2.0);
                    translate([0, mot_decalage, 0]) linear_extrude(2.0) profil_capot(-jupe_ep);
                }
                translate([0, 0, z_moteur + 2.0]) hull() {
                    translate([0, 0, 0]) cylinder(d = passage_d + 3.6, h = 0.01);
                    translate([0, mot_decalage, capot_decal - 2.0]) linear_extrude(0.01) profil_capot(-jupe_ep);
                }
                // Collerette avant prolongeant celle du corps jusqu'à z_capot + jupe_h
                translate([0, mot_decalage, z_moteur + 2.0])
                    linear_extrude(capot_decal - 2.0 + jupe_h) profil_capot(-jupe_ep);
            }
            // Limité strictement devant le berceau du corps (jeu 0,35 mm sur la coupe Y = 0)
            translate([-50, -50, z_moteur - 1])
                cube([100, 49.65, capot_decal + jupe_h + 3]);
        }
        // Trou de passage vis M3 (M3 × 8 / 10 / 12) directement dans la platine du corps
        translate([0, -19.5, z_moteur - 1]) cylinder(d = 3.4, h = 5.0);
        // Dégagement large autour du corps du moteur 28BYJ-48 (zéro poussée latérale)
        translate([0, mot_decalage, z_moteur - 1])
            cylinder(d = mot_d + 1.2, h = capot_decal + 2);
        // Logement du bord avant du capot (appuyé à z = z_capot)
        translate([0, mot_decalage, z_capot]) {
            linear_extrude(jupe_h + 1) offset(delta = 0.25) profil_capot();
            translate([0, 0, jupe_h - 0.8]) linear_extrude(1.0) offset(delta = 0.75) profil_capot();
        }
    }
}

module assemblage() {
    color("#2b2b2b") corps();
    color("#d9822b") translate([0, 0, z_godet]) godet();
    color("#4a8fd9") translate([0, 0, z_crabots + 0.6]) etoile();
    color("#d9822b") translate([0, 0, z_moyeu]) moyeu();
    color("#454b54") cache();
    color("#3a3a3a") translate([0, mot_decalage, z_platine + platine_ep + capot_decal]) capot();
}

if (piece == "assemblage") assemblage();
else if (piece == "coupe") difference() { assemblage(); translate([0, -100, -1]) cube([100, 200, 200]); }
else if (piece == "corps") corps();
else if (piece == "cache") translate([0, 0, -(z_platine + platine_ep)]) cache();
else if (piece == "capot") rotate([180, 0, 0]) capot();
else if (piece == "godet") godet();
else if (piece == "moyeu") rotate([180, 0, 0]) moyeu();
else if (piece == "etoile") etoile();
else if (piece == "capot_dessus") capot();
