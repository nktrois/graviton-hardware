// Motorisation monture Sky-Watcher EQ5 — v0.5.1
// NEMA 17 réel (42,3 × 42,3 × 37 mm, ~45 mm hors-tout avec prise JST-PH arrière, arbre Ø 5 mm × 21 mm à très léger méplat).
// v0.5.1 (contre-vérification complète sur photos + réglet EQ5 blanche, 100 % rétrocompatible lanterne / moyeu_nema / capot / etoile v0.4) :
//   - Empilement axial recalé (z_base = 21,0 mm, dos semelle z = 14,5 mm) : dégage la patte DEC +10..11 mm, le bossage AD à vis
//     argentée (z ~ 12,5–13 mm), la lèvre arrière AD (~11–12 mm) et le rebord de poche + nervure avant (-20..-22 mm).
//   - patte_dec : fixation usine dans le canal en U sous la queue d'aronde (languette 20 × 7,5 mm, oblong M6/M8 x = 26,5..38,5 mm).
//   - patte_ra  : contournement avant (-X, pont x = -30,5..-23,5 mm) et plaque d'appui au fond de la poche carrée 42,5 mm (+X, oblong horizontal M6/M8 × 40).
//   - noix_eq5  : universelle DEC/AD, étagée Ø 12 mm -> cône 45° -> Ø 26 mm (100 % sans support, dégage la patte DEC), alésage en D (Ø 6 mm, méplat 4,65 mm).

piece               = "assemblage"; // assemblage, coupe, vue_eclatee, lanterne, lanterne_dessous, patte, capot, capot_dessus, moyeu_nema, noix_eq5, etoile
axe                 = "DEC";        // "DEC" (patte_dec) ou "RA" (patte_ra)
avec_monture_fantome = false;       // true pour afficher l'enveloppe fantôme mesurée de l'EQ5 (contrôle collision)

// --- Moteur NEMA 17 (mesures réelles sur pièce) ---
nema_cote      = 42.3;
nema_chanfrein = 5.0;
nema_entraxe   = 31.0;    // 4 trous M3 aux coins (±15,5 ; ±15,5)
nema_pilote    = 22.8;    // centrage Ø 22 mm (+ jeu Z-ASA/ABS)
nema_long      = 37.5;    // corps mesuré 37 mm (+0,5 mm de marge)
nema_axe_d     = 5.0;     // arbre moteur Ø 5 mm
nema_axe_plat  = 0;       // 0 = alésage 100 % cylindrique (compatible arbre rond ou très léger méplat)
nema_axe_long  = 21.0;    // longueur réelle mesurée : 2,1 cm (21 mm)

// --- Vis sans fin Sky-Watcher EQ5 (mesures réelles au réglet) ---
vsf_axe_d      = 6.0;     // arbre laiton Ø 6 mm
vsf_axe_plat   = 4.65;    // épaisseur au méplat en D (réel mesuré ~4,5 mm -> alésage 4,925 mm avec jeu)
vsf_saillie    = (axe == "DEC") ? 16.0 : 15.0; // saillie utile mesurée : 16,0 mm en DEC, 15,0 mm en AD

// --- Fixation DEC (canal en U usine sous la queue d'aronde, sans toucher aux vis de réglage VSF) ---
dec_bord_x     = 28.25;   // centre du bloc DEC et du canal en U (z = -28,25 mm depuis z = 0)
dec_u_larg     = 20.0;    // largeur de la languette dans le U mesuré ~24 mm (-38,25 .. -18,25 mm)
dec_u_top_y    = 38.5;    // face supérieure au contact du bossage de plafond du U (y ~ 39,5 mm)
dec_u_ep       = 7.5;     // épaisseur de la languette (y = 31,0 .. 38,5 mm, strictement au-dessus de la collerette)
dec_x_pont     = 19.5;    // avant pont (+4,0 mm devant la collerette horizontale x = 15,5 mm)
dec_vis_d      = 8.5;     // passe vis M6 ou M8 + rondelle/écrou libre en dessous

// --- Fixation RA / AD (poche carrée 42,5 mm sous le bloc VSF, vis longue M6/M8 × 40 mm selon notice EQ5) ---
ra_mur_x       = 8.0;     // face d'appui plane (+X = ARRIÈRE) contre le mur de fond de la poche carrée
ra_rim_x       = -23.5;   // face interne du pont avant (-X = AVANT, dégage le rebord -16..-18 mm et la nervure -20..-22 mm)
ra_slot_y      = 47.5;    // décalage vertical (-Y) du centre du trou ovale usine EQ5 sous l'axe VSF
ra_slot_z      = 31.0;    // recul axial (-Z) du centre de la poche (z = -9,5 .. -52,5 mm)
ra_vis_d       = 8.5;     // passe vis longue M6 × 40 ou M8 × 40 mm

// --- Accouplement souple à crabots 5 mm <-> 6 mm ---
coupleur_d     = 26.0;
moyeu_h        = 14.0;    // côté arbre NEMA Ø 5 mm (loge l'insert M3 à 16,9 mm sous face moteur)
crabot_h       = 7.0;
noix_vis_m4    = true;    // moyeu côté monture : vis sans tête M4 sur inserts M4 × 5 (false = M3 × 5)
noix_rallonge  = 0.0;     // rallonge du moyeu côté monture (noix). DEC avec patte v0.7 : 6 mm (il manquait ~8 mm ;
                          // le reste se règle en faisant glisser le moyeu moteur sur son axe). Le moyeu moteur ne change pas.
crabots        = 3;
bras_l         = 2.2;
noyau_r        = 4.8;
jeu_coupleur   = 0.22;
jeu_axe        = 0.25;    // jeu alésage compatible Z-ASA / ABS / PETG

// --- Lanterne et visserie 100 % inserts laiton M3 × 5 ---
embase_ep      = 6.5;     // épaisseur de la semelle pour inserts M3 × 5 + fond fermé 1,0 mm
z_base         = 21.0;    // plan d'appui lanterne (dos semelle z = 14,5 mm, dégage tous reliefs monture)
lanterne_h     = 36.5;    // hauteur exacte invariante de la lanterne v0.4 (43,0 - 6,5)
platine_ep     = 5.0;
lanterne_d     = 35.0;    // Ø 35 mm : laisse les 4 trous NEMA (r = 21,92 mm) largement dégagés
lanterne_int   = 29.4;    // dégage coupleur Ø 26 mm + jeu radial
oreille_u      = 30.5;    // entraxe ±30,5 mm (hors platine NEMA 50,3 mm) : vissage droit depuis +Z
oblong_align   = 6.0;     // réglage latéral ±3,0 mm en X sur les oreilles basses de la lanterne
capot_oreille  = 29.5;    // oreilles capot à 90° en (0, ±29,5)
insert_d       = 4.2;     // inserts laiton M3 × 5 (Ø 5 mm ext.)
insert_l       = 5.5;
$fn            = 72;

// --- Gravure ---
logo_texte     = "GRAVITON";
maille         = "cc";
maille_a       = 9;
initiales      = "HL";
gravure        = 0.7;

pas        = 360 / (2 * crabots);
z_sem_back = z_base - embase_ep;                           // 14,5 mm
z_noix     = 2.5;
z_crab     = z_base + 5.5;                                 // 26,5 mm
noix_h     = z_crab - z_noix;                              // 24,0 mm
z_moyeu    = z_base + 13.1;                                // 34,1 mm
z_plat     = z_base + max(lanterne_h, 13.1 + nema_axe_long + 2.4); // 57,5 mm (hauteur utile lanterne 36,5 mm)

module empreinte_nema(cote, chanf) {
    hull() for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * (cote / 2 - chanf), sy * (cote / 2 - 1)]) circle(r = 1);
        translate([sx * (cote / 2 - 1), sy * (cote / 2 - chanf)]) circle(r = 1);
    }
}

module logement_insert(long = insert_l, chanf_haut = true) {
    // Alésage calibré + cône d'entrée pour guider l'insert laiton M3 au fer à souder
    cylinder(d = insert_d, h = long + 0.2);
    if (chanf_haut)
        translate([0, 0, long - 0.8]) cylinder(d1 = insert_d, d2 = insert_d + 1.4, h = 0.85);
    else
        translate([0, 0, -0.05]) cylinder(d1 = insert_d + 1.4, d2 = insert_d, h = 0.85);
}

// Empreinte en D asymétrique (un seul méplat vers +Y) pour arbre moteur Ø 5 mm
module axe_D(l, d, plat) {
    y_flat = plat - d / 2 + jeu_axe / 2;
    intersection() {
        cylinder(d = d + jeu_axe, h = l);
        translate([-(d + 2) / 2, -(d + 2) / 2, -0.1])
            cube([d + 2, (d + 2) / 2 + y_flat, l + 0.2]);
    }
}

module crabots_(phase) {
    r_out = coupleur_d / 2;
    difference() {
        intersection() {
            for (k = [0:crabots - 1])
                rotate(phase + k * 2 * pas - pas / 2)
                    rotate_extrude(angle = pas) translate([noyau_r + 0.4, 0]) square([r_out - noyau_r - 0.4, crabot_h]);
            // Biseau conique sur les pointes de crabots pour engager l'étoile TPU à l'aveugle
            cylinder(r1 = r_out + 1.5, r2 = r_out - 1.2, h = crabot_h + 0.01);
        }
        for (i = [0:2 * crabots - 1])
            rotate(i * pas + pas / 2) {
                translate([0, -(bras_l + 2 * jeu_coupleur) / 2, -1])
                    cube([r_out + 1, bras_l + 2 * jeu_coupleur, crabot_h + 2]);
                translate([0, 0, crabot_h - 1.6]) hull() {
                    translate([0, -(bras_l + 2 * jeu_coupleur) / 2, 0])
                        cube([r_out + 1, bras_l + 2 * jeu_coupleur, 0.01]);
                    translate([0, -(bras_l + 2 * jeu_coupleur + 2.4) / 2, 1.7])
                        cube([r_out + 1, bras_l + 2 * jeu_coupleur + 2.4, 0.01]);
                }
            }
    }
}

module demi_coupleur(axe_d, axe_plat, phase_crab, h_moy, z_vis) {
    r_siege = 7.5; // lamage profond Ø 7,6 mm jusqu'à r = 7,5 mm : une vis M3×6/8 serre directement l'arbre
    difference() {
        union() {
            cylinder(d = coupleur_d, h = h_moy);
            translate([0, 0, h_moy]) crabots_(phase_crab);
            translate([0, 0, h_moy]) cylinder(r = noyau_r - 0.3, h = 0.6);
        }
        if (axe_plat > 0) {
            h_plat_ok = min(h_moy - 2.0, z_vis + 2.5);
            translate([0, 0, -0.5]) cylinder(d = axe_d + jeu_axe, h = h_moy + 2);
            intersection() {
                translate([0, 0, h_moy - h_plat_ok - 0.5]) cylinder(d = axe_d + jeu_axe, h = h_plat_ok + 1);
                translate([-(axe_d + 2) / 2, -(axe_d + 2) / 2, -1])
                    cube([axe_d + 2, (axe_d + 2) / 2 + (axe_plat - axe_d / 2 + jeu_axe / 2), h_moy + 3]);
            }
        } else {
            translate([0, 0, -0.5]) cylinder(d = axe_d + jeu_axe, h = h_moy + 2);
        }
        // Logement d'insert laiton M3 rapproché (+Y) + lamage tête CHC Ø 7,6 mm
        translate([0, 0, z_vis]) rotate([-90, 0, 0]) {
            cylinder(d = 3.3, h = coupleur_d);
            translate([0, 0, axe_d / 2 - 0.5]) cylinder(d = insert_d, h = r_siege - (axe_d / 2 - 0.5) + 0.1);
            translate([0, 0, r_siege - 0.8]) cylinder(d1 = insert_d, d2 = insert_d + 1.4, h = 0.85);
            translate([0, 0, r_siege]) cylinder(d = 7.6, h = coupleur_d);
        }
    }
}

// noix_eq5 v2 : universelle DEC & AD, étagée sans support (Ø 12 -> cône 45° -> Ø 26 mm),
// alésage en D ajusté (Ø 6,14 mm, dos-plat 4,69 mm), 2 vis M3 à 0° et 120° (plan z_local = 9,0 mm, verrouillage 3 points).
// Orientation : -Y en DEC (rotate 180° dans assemblage), +Y en AD (en face de l'encoche clé Allen).
module noix_eq5() {
    d_ales  = vsf_axe_d + 0.14; // 6,14 mm : réduit le jeu radial au serrage tout en glissant librement en ASA
    r_siege = 7.7;
    z_vis   = 9.0;
    y_flat  = 1.62;             // 3,07 + 1,62 = 4,69 mm dos-plat
    difference() {
        union() {
            // Profil de révolution sans discontinuité ni support (crabots vers +Z)
            rotate_extrude()
                polygon([
                    [0, 0],
                    [6.0, 0],
                    [6.0, 4.8],
                    [coupleur_d / 2, 11.8],
                    [coupleur_d / 2, noix_h + noix_rallonge],
                    [noyau_r - 0.3, noix_h + noix_rallonge],
                    [noyau_r - 0.3, noix_h + noix_rallonge + 0.6],
                    [0, noix_h + noix_rallonge + 0.6]
                ]);
            translate([0, 0, noix_h + noix_rallonge]) crabots_(0);
        }
        // Alésage en D borgne profondeur 15,5 mm (engage 13,5 mm en DEC / 12,5 mm en AD, laisse 8,5 mm pleins sous crabots)
        intersection() {
            translate([0, 0, -0.5]) cylinder(d = d_ales, h = 16.0);
            translate([-(vsf_axe_d + 4) / 2, -(vsf_axe_d + 4) / 2, -0.6])
                cube([vsf_axe_d + 4, (vsf_axe_d + 4) / 2 + y_flat, 16.2]);
        }
        // Chanfrein d'entrée conique 0,8 mm respectant le méplat
        intersection() {
            translate([0, 0, -0.1]) cylinder(d1 = d_ales + 1.35, d2 = d_ales, h = 0.90);
            hull() {
                translate([-(vsf_axe_d + 4) / 2, -(vsf_axe_d + 4) / 2, -0.1])
                    cube([vsf_axe_d + 4, (vsf_axe_d + 4) / 2 + y_flat + 0.675, 0.01]);
                translate([-(vsf_axe_d + 4) / 2, -(vsf_axe_d + 4) / 2, 0.80])
                    cube([vsf_axe_d + 4, (vsf_axe_d + 4) / 2 + y_flat, 0.01]);
            }
        }
        // Vis sans tête sur inserts laiton. M4 (30/11) : serrage bien plus fort sur le méplat, insert M4 × 5 (Ø 5,6, commence à 4 mm de l'axe : 0,9 mm de cloison avec l'alésage)
        // plus résistant à l'arrachement dans l'ASA. Plan remonté à z = 11 pour que l'insert reste dans la matière du
        // cône ; 0° (sur le méplat) et 135° pour garder une cloison entre les deux logements près de l'axe.
        // M3 (ancien) : inserts M3 × 5 à 0° et 120°, plan z = 9.
        if (noix_vis_m4)
            for (ang = [0, 135])
                translate([0, 0, 11.0]) rotate([0, 0, ang]) rotate([-90, 0, 0]) {
                    cylinder(d = 4.3, h = coupleur_d);
                    translate([0, 0, 4.0]) cylinder(d = 5.6, h = 5.2 + 0.1);
                    translate([0, 0, 4.0 + 5.2 - 0.8]) cylinder(d1 = 5.6, d2 = 7.0, h = 0.85);
                    translate([0, 0, 4.0 + 5.2]) cylinder(d = 8.0, h = coupleur_d);
                }
        else
            for (ang = [0, 120])
                translate([0, 0, z_vis]) rotate([0, 0, ang]) rotate([-90, 0, 0]) {
                    cylinder(d = 3.3, h = coupleur_d);
                    translate([0, 0, 2.7]) cylinder(d = insert_d, h = r_siege - 2.7 + 0.1);
                    translate([0, 0, r_siege - 0.8]) cylinder(d1 = insert_d, d2 = insert_d + 1.4, h = 0.85);
                    translate([0, 0, r_siege]) cylinder(d = 6.4, h = coupleur_d);
                }
    }
}

module moyeu_nema() {
    boss_h = z_plat - (z_moyeu + moyeu_h) - 3.5; // 5,9 mm : s'arrête à 1,5 mm sous le bossage pilote NEMA
    z_vis_world = z_moyeu + 8.5;                  // 28,1 mm -> 14,9 mm sous la face moteur (en plein sur l'arbre 21 mm)
    z_vis_local = (z_moyeu + moyeu_h) - z_vis_world; // 5,5 mm depuis z_local=0
    mirror([0, 0, 1]) difference() {
        union() {
            difference() {
                union() {
                    cylinder(d = coupleur_d, h = moyeu_h);
                    translate([0, 0, moyeu_h]) crabots_(pas);
                    translate([0, 0, moyeu_h]) cylinder(r = noyau_r - 0.3, h = 0.6);
                    if (boss_h > 0) translate([0, 0, -boss_h]) cylinder(d = 14, h = boss_h + 0.1);
                }
                // Alésage 100 % cylindrique débouchant (compatible arbre rond ou léger méplat, longueur 20..24 mm)
                translate([0, 0, -boss_h - 1]) cylinder(d = nema_axe_d + jeu_axe, h = boss_h + moyeu_h + 3.0);
                translate([0, 0, -boss_h - 0.05]) cylinder(d1 = nema_axe_d + jeu_axe + 1.2, d2 = nema_axe_d + jeu_axe, h = 0.8);
            }
        }
        // 2 logements d'inserts laiton M3 à 120° (appui 3 points sans jeu sur arbre rond / léger méplat) + lamages Ø 7,6 mm
        for (ang = [0, 120])
            translate([0, 0, z_vis_local]) rotate([0, 0, ang]) rotate([-90, 0, 0]) {
                cylinder(d = 3.3, h = coupleur_d);
                translate([0, 0, nema_axe_d / 2 - 0.5]) cylinder(d = insert_d, h = 7.5 - (nema_axe_d / 2 - 0.5) + 0.1);
                translate([0, 0, 7.5 - 0.8]) cylinder(d1 = insert_d, d2 = insert_d + 1.4, h = 0.85);
                translate([0, 0, 7.5]) cylinder(d = 7.6, h = coupleur_d);
            }
    }
}

module etoile() {
    r_out    = coupleur_d / 2 - 0.5;
    bras_tpu = bras_l + 0.20; // 2,40 mm dans rainure 2,64 mm (0,12 mm/côté : sans jeu en TPU 95A)
    difference() {
        union() {
            cylinder(r = noyau_r, h = crabot_h - 0.4);
            for (i = [0:2 * crabots - 1])
                rotate(i * pas + pas / 2) translate([0, -bras_tpu / 2, 0]) cube([r_out, bras_tpu, crabot_h - 0.4]);
        }
        // Dégagement central débouchant Ø 6,2 mm : avale la pointe d'arbre NEMA 17 sans jamais soulever l'étoile
        translate([0, 0, -1]) cylinder(d = 6.2, h = crabot_h + 2);
    }
}

module nervure_platine(h_nerv = 10.0) {
    r_f = lanterne_d / 2 - 0.6;
    r_p = (nema_cote + 8) / 2 - 0.6;
    z_top = z_plat - platine_ep + 0.2;
    rotate([90, 0, 0]) linear_extrude(3.8, center = true)
        polygon([[r_f, z_top - h_nerv], [r_p, z_top], [r_f, z_top]]);
}

module lanterne() {
    // Lanterne universelle DEC & RA, posée sur semelle_patte à z = z_base (19,5 mm) jusqu'à z_plat (56,0 mm).
    // Oreilles basses en ±X (oblongs ±3 mm, vissage droit M3 depuis +Z) ; oreilles capot à 90° en ±Y.
    difference() {
        union() {
            // Fût cylindrique élancé Ø 35 mm (z = z_base .. z_plat - platine_ep)
            translate([0, 0, z_base]) cylinder(d = lanterne_d, h = z_plat - platine_ep - z_base + 0.2);
            // Platine supérieure NEMA 17 + 4 nervures cardinales (les 4 vis de coin ±15,5 restent 100 % libres dessous)
            translate([0, 0, z_plat - platine_ep])
                linear_extrude(platine_ep) empreinte_nema(nema_cote + 8, nema_chanfrein);
            for (ang = [0, 180]) rotate(ang) nervure_platine(10.0);
            for (ang = [90, 270]) rotate(ang) nervure_platine(4.8);
            // 2 oreilles hautes de capot à 90° en (0, ±29,5)
            for (sy = [-1, 1])
                translate([0, sy * capot_oreille, z_plat - platine_ep - 3.0]) cylinder(d = 10.5, h = platine_ep + 3.0);
            // 2 oreilles basses en (±30,5, 0) : épaisseur 5,5 mm (z = z_base..z_base+5,5), vissées par devant (+Z -> -Z)
            for (sx = [-1, 1]) hull() {
                translate([sx * (oreille_u + oblong_align / 2), 0, z_base]) cylinder(d = 12.5, h = 5.5);
                translate([sx * (oreille_u - oblong_align / 2), 0, z_base]) cylinder(d = 12.5, h = 5.5);
                translate([sx * (lanterne_d / 2 - 2), 0, z_base]) cylinder(d = 15.0, h = 8.5);
            }
        }
        // Alésage central continu Ø 29,4 mm (chambre coupleurs + pilote NEMA Ø 22,6 mm)
        translate([0, 0, z_base - 1]) cylinder(d = lanterne_int, h = z_plat - z_base - platine_ep + 1.5);
        translate([0, 0, z_plat - platine_ep - 0.5]) cylinder(d = nema_pilote, h = platine_ep + 1.2);
        // 4 perçages NEMA 17 totalement dégagés par dessous (r = 21,92 mm > 17,5 mm fût -> accès clé Allen libre)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * nema_entraxe / 2, sy * nema_entraxe / 2, z_plat - platine_ep - 1])
                cylinder(d = 3.4, h = platine_ep + 2);
            // Léger lamage de passage douille/clé sous la platine
            translate([sx * nema_entraxe / 2, sy * nema_entraxe / 2, z_plat - platine_ep - 2])
                cylinder(d = 7.2, h = 2.05);
        }
        // 2 inserts laiton M3 × 5 des oreilles hautes (posés par le haut +Z au fer)
        for (sy = [-1, 1])
            translate([0, sy * capot_oreille, z_plat - insert_l]) logement_insert(insert_l + 0.5, chanf_haut = true);
        // 2 lumières oblongues ±3 mm dans les oreilles basses (±30,5, 0) : passage M3 par devant (+Z)
        for (sx = [-1, 1]) {
            translate([0, 0, z_base - 1]) hull() {
                translate([sx * (oreille_u - oblong_align / 2), 0, 0]) cylinder(d = 3.4, h = 11.0);
                translate([sx * (oreille_u + oblong_align / 2), 0, 0]) cylinder(d = 3.4, h = 11.0);
            }
            // Dégagement semi-circulaire droit sur les bords ±X de la platine NEMA pour clé Allen longue à la verticale
            translate([sx * 27.5, 0, z_plat - platine_ep - 1]) cylinder(d = 8.0, h = platine_ep + 2);
        }
        // 2 larges fenêtres latérales sur ±Y : accès libre à moyeu_nema sans entamer la nervure
        for (sy = [-1, 1])
            translate([-10.0, sy > 0 ? 5.0 : -lanterne_d - 5.0, z_base + 1.5])
                cube([20.0, lanterne_d, z_plat - platine_ep - z_base - 6.5]);
        // Initiales HL sur la face +X du fût
        translate([lanterne_d / 2 - gravure, 0, z_base + 14.5])
            rotate([90, 0, 90]) linear_extrude(gravure + 1)
                text(initiales, size = 4.5, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    }
}

module semelle_patte(echancrure_y = -1) {
    // Semelle commune posée de z = z_sem_back (14,5 mm) à z = z_base (21,0 mm).
    // Anneau compact Ø 35 mm centré sur l'arbre VSF (alésage Ø 30 mm passe noix_eq5 Ø 26 mm avec latitude ±2 mm)
    // + 2 oreilles fixes en (±30,5, 0) munies d'inserts laiton M3 posés par devant (+Z), fond fermé 1,0 mm.
    difference() {
        union() {
            translate([0, 0, z_sem_back]) cylinder(d = lanterne_d, h = embase_ep);
            for (sx = [-1, 1]) hull() {
                translate([sx * oreille_u, 0, z_sem_back]) cylinder(d = 13.0, h = embase_ep);
                translate([sx * (lanterne_d / 2 - 2), 0, z_sem_back]) cylinder(d = 14.0, h = embase_ep);
            }
        }
        // Alésage central Ø 30,0 mm : dégage noix_eq5 Ø 26 mm (+ marge réglage X)
        translate([0, 0, z_sem_back - 1]) cylinder(d = 30.0, h = embase_ep + 2);
        // Encoche clé Allen (largeur 9,5 mm, z = 14,0..18,0 mm) : laisse 3,0 mm d'anneau continu au sommet
        translate([-4.75, echancrure_y < 0 ? -lanterne_d / 2 - 2 : 11.0, z_sem_back - 0.5])
            cube([9.5, lanterne_d / 2, 4.0]);
        // Inserts laiton M3 × 5 posés par devant (+Z) dans les 2 oreilles (±30,5, 0) : fond 1,0 mm fermé côté monture
        for (sx = [-1, 1])
            translate([sx * oreille_u, 0, z_base - insert_l]) logement_insert(insert_l, chanf_haut = true);
    }
}

module patte() {
    if (axe == "DEC") {
        // Axe DEC (côté gauche : +Z = gauche vers moteur, -Z = bloc DEC, +Y = haut vers queue d'aronde, +X = avant).
        // Fixation usine dans le canal en U sous la queue d'aronde par vis traversante M6/M8 + rondelle + écrou,
        // sans jamais toucher aux vis CHC chrome ni à la vis sans tête noire de réglage de jeu VSF.
        z_u_c   = -dec_bord_x;                  // -28,25 mm
        z_u_min = z_u_c - dec_u_larg / 2;       // -38,25 mm
        z_u_max = z_u_c + dec_u_larg / 2;       // -18,25 mm
        y_u_bot = dec_u_top_y - dec_u_ep;       // 31,0 mm
        difference() {
            union() {
                semelle_patte(-1);
                // Cou de liaison renforcé (strictement au-dessus de l'oreille +X à y=0 : y >= 7,5 mm)
                hull() {
                    translate([10.5, 7.5, z_sem_back]) cube([7.0, 10.0, embase_ep]);
                    translate([dec_x_pont, 12.0, z_sem_back]) cube([10.0, 10.5, embase_ep]);
                }
                // Pont horizontal avant rigidifié (10,0 × 17,5 mm : x = 19,5..29,5 mm, y = 12,0..29,5 mm, sous la joue U à y = 31,0 mm)
                translate([dec_x_pont, 12.0, z_u_max - 0.2])
                    cube([10.0, 17.5, z_base - (z_u_max - 0.2)]);
                // Voile arrière sous la languette (x = 19,5..24,0 mm, ép. 4,5 mm) + congé progressif côté +Z
                translate([dec_x_pont, 12.0, z_u_min])
                    cube([4.5, y_u_bot - 12.0 + 0.5, dec_u_larg + 0.2]);
                hull() {
                    translate([dec_x_pont, 12.0, z_u_max - 0.5]) cube([10.0, 17.5, 0.5]);
                    translate([dec_x_pont, 12.0, z_u_max - 7.5]) cube([4.5, 17.5, 0.5]);
                }
                // Languette horizontale engagée dans le canal en U (20 × 7,5 mm, x = 19,5..43,0 mm, coins avant arrondis r = 2,5 mm)
                translate([0, dec_u_top_y, 0]) rotate([90, 0, 0]) linear_extrude(dec_u_ep) hull() {
                    translate([dec_x_pont, z_u_min]) square([4.5, dec_u_larg]);
                    for (sz = [z_u_min + 2.5, z_u_max - 2.5])
                        translate([43.0 - 2.5, sz]) circle(r = 2.5);
                }
            }
            // Oblong vertical traversant la languette (x = 26,5 .. 35,0 mm, z = -28,25 mm) pour vis M6/M8 + rondelle/écrou (paroi avant 3,75 mm)
            translate([0, y_u_bot - 1.5, z_u_c]) rotate([-90, 0, 0]) hull() {
                translate([26.5, 0, 0]) cylinder(d = dec_vis_d, h = dec_u_ep + 3.0);
                translate([35.0, 0, 0]) cylinder(d = dec_vis_d, h = dec_u_ep + 3.0);
            }
            // Réalésage central Ø 30,0 mm propre à travers les recouvrements de semelle
            translate([0, 0, z_sem_back - 1]) cylinder(d = 30.0, h = embase_ep + 2);
        }
    } else {
        // Axe RA (AD), capot plastique blanc déposé (+Z = droite vers moteur, +X = arrière mur de fond, -X = avant ouvert).
        // Contournement par l'avant (-X) et plaque d'appui au fond de la poche carrée 42,5 mm (+X),
        // serrée par vis longue M6 × 40 ou M8 × 40 mm traversant la lumière oblongue du carter (+X -> -X + rondelle/écrou).
        z_plaque_min = -ra_slot_z - 17.0;       // -48,0 mm (largeur 37,5 mm dans poche de 42,5 mm)
        z_plaque_max = -10.5;                   // 1,0 mm à l'intérieur de la paroi droite à z = -9,5 mm
        difference() {
            union() {
                semelle_patte(1);
                // Cou de liaison avant-bas renforcé (strictement sous l'oreille -X à y=0 : y <= -8,5 mm)
                hull() {
                    translate([-17.5, -17.5, z_sem_back]) cube([7.5, 9.0, embase_ep]);
                    translate([ra_rim_x - 8.5, -56.5, z_sem_back]) cube([8.5, 18.0, embase_ep]);
                }
                // Pont de contournement avant rigidifié (8,5 × 18,0 mm : x = -32,0..-23,5 mm, y = -56,5..-38,5 mm)
                translate([ra_rim_x - 8.5, -56.5, -18.5])
                    cube([8.5, 18.0, z_base + 18.5]);
                // Joue d'entrée dans la poche reliant le pont avant au mur de fond (ép. 7,5 mm : z = -18,5 .. -11,0 mm)
                translate([ra_rim_x - 8.5, -56.5, -18.5])
                    cube([ra_mur_x - (ra_rim_x - 8.5), 18.0, 7.5]);
                // Plaque d'appui plane au mur de fond (x = 0,0 .. +8,0 mm, y = -57,5 .. -37,5 mm, face avant libre pour rondelle + écrou)
                translate([ra_mur_x - 8.0, -57.5, z_plaque_min])
                    cube([8.0, 20.0, z_plaque_max - z_plaque_min]);
            }
            // Fenêtre oblongue généreuse selon Z dans la plaque d'appui (vis longue M6/M8 × 40, hauteur 10,5 mm)
            translate([ra_mur_x - 9.5, -ra_slot_y, 0]) rotate([0, 90, 0]) hull() {
                for (dz = [24.0, 38.0], dy = [-1.0, 1.0])
                    translate([dz, dy, 0]) cylinder(d = ra_vis_d, h = 11.5);
            }
            // Réalésage central Ø 30,0 mm propre à travers les recouvrements de semelle
            translate([0, 0, z_sem_back - 1]) cylinder(d = 30.0, h = embase_ep + 2);
        }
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
            trait(f[i], f[(i + 1) % 4], 0.6);
            trait(b[i], b[(i + 1) % 4], 0.6);
            trait(f[i], b[i], 0.6);
        }
        for (q = concat(f, b)) translate(q) circle(d = atome, $fn = 24);
        if (type == "cc") translate([(a + k) / 2, (a + k) / 2]) circle(d = atome * 1.15, $fn = 24);
    }
}

module empreinte_capot() {
    translate([0, 4]) maille_cubique(maille_a, maille);
    translate([0, -10]) text(logo_texte, size = 3.2, font = "Liberation Sans:style=Bold",
                              spacing = 1.05, halign = "center", valign = "center");
}

module capot() {
    h_capot = nema_long + 6.0;
    c_ext = nema_cote + 4 + 2 * 2.2;
    difference() {
        union() {
            linear_extrude(h_capot) empreinte_nema(c_ext, nema_chanfrein);
            // 2 oreilles en ±Y alignées sur la lanterne (0, ±29,5) + gousset à 45° pour impression 100 % sans support
            for (sy = [-1, 1]) {
                hull() {
                    translate([0, sy * capot_oreille, 0]) cylinder(d = 11.5, h = 4.5);
                    translate([0, sy * (c_ext / 2 - 2), 0]) cylinder(d = 11.5, h = 4.5);
                }
                hull() {
                    translate([0, sy * capot_oreille, 4.4]) cylinder(d = 11.5, h = 0.2);
                    translate([-5.75, sy > 0 ? c_ext / 2 - 1.0 : -c_ext / 2, 4.4]) cube([11.5, 1.0, 10.0]);
                }
            }
        }
        translate([0, 0, -1]) linear_extrude(h_capot - 2.8 + 1) empreinte_nema(nema_cote + 1.2, nema_chanfrein);
        for (sy = [-1, 1]) {
            translate([0, sy * capot_oreille, -1]) cylinder(d = 3.4, h = 7);
            translate([0, sy * capot_oreille, 4.5]) cylinder(d = 7.2, h = 14);
        }
        // Fentes d'aération sur ±Y et -X (dégagement thermique stator, au-dessus des goussets)
        for (sy = [-1, 1], dz = [18, 25.5, 33])
            translate([0, sy * c_ext / 2, dz]) cube([22, 8, 3.5], center = true);
        for (dz = [18, 25.5, 33])
            translate([-c_ext / 2, 0, dz]) cube([8, 22, 3.5], center = true);
        // Fente pleine hauteur (20 mm) sur +X : passe le bourrelet de la fiche JST-PH (~45 mm) jusqu'au fond + branchement câble
        translate([nema_cote / 2 - 2, -10, -1]) cube([c_ext / 2 - nema_cote / 2 + 5, 20, h_capot - 3.5 + 1]);
        translate([0, 0, h_capot - gravure]) linear_extrude(gravure + 1) empreinte_capot();
    }
}

module moteur_fantome() {
    %translate([0, 0, z_plat]) {
        linear_extrude(nema_long) empreinte_nema(nema_cote, nema_chanfrein);
        translate([nema_cote / 2, -7.5, nema_long - 10]) cube([3.0, 15, 8]);
        translate([0, 0, -nema_axe_long]) cylinder(d = nema_axe_d, h = nema_axe_long);
    }
}

// --- Enveloppe fantôme mesurée de l'EQ5 (contrôle collision via avec_monture_fantome = true) ---
module monture_fantome() {
    if (axe == "DEC") {
        %union() {
            // Bloc VSF DEC (z = -56,5 .. 0 mm)
            translate([-13.5, -6.0, -56.5]) cube([27.0, 30.5, 56.5]);
            // Collerette horizontale (z = -64,5..+14,0) + patte en surplomb +10,5 mm à y = 8,0..24,5 mm
            translate([-13.5, 24.5, -64.5]) cube([29.0, 6.5, 78.5]);
            translate([-13.5, 8.0, 0.0]) cube([29.0, 16.5, 10.5]);
            // Joues du canal en U (hors canal z = -40,5 .. -16,5) + plafond percé en (31,5 ; 39,5..50,5 ; -28,25)
            translate([15.5, 31.0, -64.5]) cube([25.5, 19.5, 24.0]);
            translate([15.5, 31.0, -16.5]) cube([25.5, 19.5, 24.5]);
            difference() {
                translate([15.5, 39.5, -40.5]) cube([25.5, 11.0, 24.0]);
                translate([31.5, 38.5, -28.25]) rotate([-90, 0, 0]) cylinder(d = 8.5, h = 13.0);
            }
            // Arbre laiton Ø 6 × 16 mm
            cylinder(d = 6.0, h = 16.0);
        }
    } else {
        %union() {
            // Bloc VSF AD (z = -56,5 .. 0 mm)
            translate([-13.5, -25.0, -56.5]) cube([29.0, 31.0, 56.5]);
            // Petit bossage à vis argentée (z ~ 13,0 mm) + lèvre arrière (+X, z = -10..+11,5 mm)
            translate([-12.0, -18.0, 0.0]) cube([20.0, 12.0, 13.0]);
            translate([12.0, -20.0, -10.0]) cube([26.0, 60.0, 21.5]);
            // Paroi droite, rebord avant et nervure longitudinale blanche en relief (-21,5 .. +8,0, z = -9,5 .. +12,0)
            translate([-21.5, -64.0, -9.5]) cube([29.5, 39.0, 21.5]);
            // Mur de fond (+X) de la poche carrée (z = -52,5 .. -9,5) percé par la lumière oblongue en (8,0 ; -47,5 ; -31,0)
            difference() {
                translate([ra_mur_x, -64.0, -52.5]) cube([9.5, 39.0, 43.0]);
                translate([ra_mur_x - 1.0, -ra_slot_y, -ra_slot_z]) rotate([0, 90, 0]) hull() {
                    translate([0, -4.0, 0]) cylinder(d = 7.0, h = 12.0);
                    translate([0, 4.0, 0]) cylinder(d = 7.0, h = 12.0);
                }
            }
            // Arbre laiton Ø 6 × 15 mm
            cylinder(d = 6.0, h = 15.0);
        }
    }
}

module assemblage() {
    if (avec_monture_fantome) monture_fantome();
    color("#3a3d42") patte();
    color("#2b2b2b") lanterne();
    color("#d9822b") translate([0, 0, z_noix]) rotate([0, 0, axe == "DEC" ? 180 : 0]) noix_eq5();
    color("#4a8fd9") translate([0, 0, z_crab]) etoile();
    color("#d9822b") translate([0, 0, z_moyeu + moyeu_h]) moyeu_nema();
    moteur_fantome();
    color("#32363c") translate([0, 0, z_plat]) capot();
}

module vue_eclatee() {
    color("#3a3d42") translate([0, 0, -18]) patte();
    color("#2b2b2b") lanterne();
    color("#d9822b") translate([0, 0, z_noix + 10]) noix_eq5();
    color("#4a8fd9") translate([0, 0, z_crab + 30]) etoile();
    color("#d9822b") translate([0, 0, z_moyeu + moyeu_h + 48]) moyeu_nema();
    color("#2f6f7e") translate([0, 0, z_plat + 54]) capot();
}

if (piece == "assemblage") assemblage();
else if (piece == "coupe") difference() { assemblage(); translate([0, -100, -65]) cube([100, 200, 230]); }
else if (piece == "vue_eclatee") vue_eclatee();
else if (piece == "lanterne") translate([0, 0, -z_base]) lanterne();
else if (piece == "lanterne_dessous") rotate([180, 0, 0]) translate([0, 0, -z_plat]) lanterne();
else if (piece == "patte") patte();
else if (piece == "capot") rotate([180, 0, 0]) capot();
else if (piece == "capot_dessus") capot();
else if (piece == "moyeu_nema") rotate([180, 0, 0]) moyeu_nema();
else if (piece == "noix_eq5") noix_eq5();
else if (piece == "etoile") etoile();
