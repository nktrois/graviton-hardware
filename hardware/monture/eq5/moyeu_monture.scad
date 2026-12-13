// Moyeu côté MONTURE (sur l'arbre en laiton de la vis sans fin, Ø 6 mm avec méplat en D) : c'est lui qui varie.
// Géométrie : module noix_eq5 de monture_eq5.scad. Vis sans tête M4 sur inserts M4 (noix_vis_m4), sur le méplat.
//   noix_rallonge = -1.5 : moyeu monture AD -> stl/moyeu_monture.stl
//                          (01/12 : sur la monture il fallait 3 rondelles M3 sous la lanterne, soit ~1,5 mm)
//   noix_rallonge = 6    : moyeu monture rallongé pour la DEC v0.7    -> stl/moyeu_monture_dec.stl
include <monture_eq5.scad>
piece = "rien";
noix_rallonge = 6;
noix_eq5();
