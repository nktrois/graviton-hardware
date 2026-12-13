// Collection 02 : douze embouts supplementaires pour axes Ø6 a meplat.
// Repere commun : Z=0 cote monture, decor principal vers +Z.
include <interface.scad>
use <maille_graviton.scad>
modele="maille";
piece="assemblage"; // bleu, noir, complet, interface
$fn=64;

module boule(p,r=2.2)translate(p)sphere(r=r,$fn=32);
module tige(p,q,d=2) {
    v=q-p;
    translate(p)rotate([0,acos(v[2]/norm(v)),atan2(v[1],v[0])])cylinder(d=d,h=norm(v),$fn=20);
}
module tore(r=11,t=1.5)rotate_extrude($fn=64)translate([r,0])circle(r=t,$fn=20);
module peau(z,h,r,ep=1.1)difference(){translate([0,0,z])cylinder(r=r,h=h);translate([0,0,z-0.1])cylinder(r=r-ep,h=h+0.2);}

// Huit sommets, douze aretes et un atome au centre, relies aux huit sommets.
module sommets_cc()for(x=[-7,7],y=[-7,7],z=[18,32])boule([x,y,z]);
module aretes_cc() {
    for(y=[-7,7],z=[18,32])tige([-7,y,z],[7,y,z],1.9);
    for(x=[-7,7],z=[18,32])tige([x,-7,z],[x,7,z],1.9);
    for(x=[-7,7],y=[-7,7])tige([x,y,18],[x,y,32],1.9);
}
module centre_cc(){
    boule([0,0,25],2.7);
    for(x=[-7,7],y=[-7,7],z=[18,32])tige([0,0,25],[x,y,z],1.9);
}
module maille_volume(){
    sommets_cc();aretes_cc();centre_cc();
    translate([0,0,16])cylinder(d=7,h=9);
}

module cristal(){
    translate([0,0,15])cylinder(r1=5,r2=13,h=9,$fn=6);
    translate([0,0,24])cylinder(r1=13,r2=0.8,h=16,$fn=6);
}
module liaisons_molecule(){
    for(p=[[8,6,32],[-8,6,32],[0,-9,32],[0,0,17]])tige([0,0,26],p,2.4);
    boule([0,0,26],3.7);
}
module molecule(){
    boule([0,0,26],5.3);liaisons_molecule();
    for(p=[[8,6,32],[-8,6,32],[0,-9,32],[0,0,17]])boule(p,3.3);
    translate([0,0,16])cylinder(d=7,h=9);
}
module helice(a=0){
    translate([0,0,18])rotate([0,0,a])linear_extrude(height=17,twist=145,slices=34,convexity=12)
    hull(){translate([5,0])circle(r=1.8,$fn=20);translate([10.3,0])circle(r=1.8,$fn=20);}
}
module spirale(){
    translate([0,0,15])cylinder(r=5.5,h=21);
    translate([0,0,16])cylinder(r=12.1,h=2.5);
    translate([0,0,34.5])cylinder(r=12.1,h=2.5);
    for(a=[0,120,240])helice(a);
}
module coupelle(){
    rotate_extrude()polygon(concat(
        [for(i=[0:29])let(r=i/2)[r,20+r*r/36]],
        [for(i=[29:-1:0])let(r=i/2)[r,22+r*r/36]]));
}
module foyer_antenne(){
    translate([0,0,21])cylinder(r=1.5,h=14);
    boule([0,0,35],2.6);
    for(a=[0,120,240])rotate([0,0,a])tige([13.2,0,26.8],[0,0,34],1.8);
}
module antenne(){coupelle();foyer_antenne();translate([0,0,18])cylinder(r=6,h=4);}
module panneaux(){for(s=[-1,1])translate([s*10,0,25.2])cube([7,16,2.4],center=true);}
module satellite(){
    translate([0,0,25])boite([14,14,14],1.5);
    panneaux();
    translate([0,0,32])cylinder(r1=4,r2=2,h=4);
}
module cellules(){
    for(s=[-1,1],x=[-1.6,1.6],y=[-5.3,-1.8,1.8,5.3])
        translate([s*10+x,y,25.8])cube([2.6,2.7,1.2],center=true);
    for(y=[-3.5,0,3.5])translate([0,y,31.7])cube([9,1.2,1.0],center=true);
}
module roue(){translate([0,0,16])cylinder(r=14,h=8);translate([0,0,24])cylinder(r=3.8,h=3);}
module filtres(){for(a=[0:60:300])rotate([0,0,a])translate([8.7,0,22.7])cylinder(r=3.05,h=1.5);}
module denture(){
    linear_extrude(12)polygon([for(i=[0:47])let(a=i*7.5,r=(i%4==1||i%4==2)?14:11.5)[r*cos(a),r*sin(a)]]);
}
module engrenage(){translate([0,0,16])denture();translate([0,0,28])cylinder(r=6,h=4);}
module facade_engrenage(){
    translate([0,0,26.8])difference(){cylinder(r=10,h=1.3);cylinder(r=6,h=1.5);}
    translate([0,0,30.8])cylinder(r=4.5,h=1.4);
}
module anneaux_orbite(){
    translate([0,0,27]){
        tore();rotate([65,0,0])tore();rotate([-65,0,0])tore();
        tige([-11,0,0],[11,0,0],2.4);
    }
}
module orbite(){anneaux_orbite();boule([0,0,27],6);translate([0,0,16])cylinder(r=4,h=11);}
module soucoupe(){
    rotate_extrude()polygon([[0,16],[6,16],[14.5,22],[14.5,24],[7,28],[0,28]]);
    intersection(){boule([0,0,28],6);translate([-8,-8,28])cube([16,16,8]);}
}
module lentille(){translate([0,0,19])cylinder(r=8,h=13);}
module balise(){
    translate([0,0,16])cylinder(r=11.5,h=4);
    lentille();
    translate([0,0,30])cylinder(r=11,h=3);
    translate([0,0,33])cylinder(r1=11,r2=1.5,h=6);
    for(a=[0,90,180,270])rotate([0,0,a])translate([9,0,19])cylinder(r=1.4,h=13,$fn=24);
}
module sceau(){translate([0,0,16])cylinder(r=14,h=8);}

module tete(){
    if(modele=="maille")maille_volume();
    if(modele=="cristal")cristal();
    if(modele=="molecule")molecule();
    if(modele=="spirale")spirale();
    if(modele=="antenne")antenne();
    if(modele=="satellite")satellite();
    if(modele=="filtres")roue();
    if(modele=="engrenage")engrenage();
    if(modele=="orbite")orbite();
    if(modele=="ovni")soucoupe();
    if(modele=="balise")balise();
    if(modele=="sceau")sceau();
}
module accents(){
    if(modele=="maille")centre_cc();
    if(modele=="cristal")translate([0,0,23])cylinder(r=15,h=1.4,$fn=6);
    if(modele=="molecule")liaisons_molecule();
    if(modele=="spirale"){helice(0);peau(35.5,1.5,12.1);}
    if(modele=="antenne"){
        foyer_antenne();
        difference(){coupelle();translate([0,0,-0.8])coupelle();}
    }
    if(modele=="satellite")cellules();
    if(modele=="filtres"){filtres();peau(19,1.2,14);}
    if(modele=="engrenage")facade_engrenage();
    if(modele=="orbite")anneaux_orbite();
    if(modele=="ovni"){
        translate([-8,-8,27.8])cube([16,16,9]);
        peau(22.5,1.2,14.5);
    }
    if(modele=="balise")lentille();
    if(modele=="sceau"){
        translate([0,0,23.1])linear_extrude(0.9)maille_cubique(12,"cc");
        peau(18,1.2,14);
    }
}
module plein(){embase();col();tete();}
module decor()intersection(){plein();union(){gravite();accents();}}
module bleu()difference(){plein();decor();percages();}
module noir()difference(){decor();percages();}
module complet()difference(){plein();percages();}
if(piece=="bleu")bleu();
if(piece=="noir")noir();
if(piece=="complet")complet();
if(piece=="assemblage"){color("#2E54DD")bleu();color("#1B1B1B")noir();}
if(piece=="interface")intersection(){complet();translate([-20,-20,-1])cube([40,40,14]);}
