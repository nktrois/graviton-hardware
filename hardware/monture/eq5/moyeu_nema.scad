// Moyeu côté MOTEUR (sur l'axe NEMA 17 Ø 5 mm) : pièce d'origine, identique sur les deux axes, ne change pas.
// Géométrie : module moyeu_nema de monture_eq5.scad. Serrage par 2 vis M3 sur inserts à 120°.
include <monture_eq5.scad>
piece = "rien";
rotate([180, 0, 0]) moyeu_nema();
