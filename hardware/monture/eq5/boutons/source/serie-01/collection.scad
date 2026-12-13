// Serie 1 : embouts decoratifs bicolores, axe Ø6 a meplat.
// Interface reprise de ../00-graviton.scad ; aucun changement de cote.
// Z=0 cote monture, visage/decor principal vers +Z.
modele="graviton";
piece="assemblage"; // bleu, noir, complet, interface, controle_couleurs
$fn=64;
ales_d=6.14; dos_plat=4.69; ales_prof=15.5;
anneaux_z=[5.9,7.9,9.9];
function rb(z)=z<4.8?6:min(13,6+z-4.8);

module embase() rotate_extrude() polygon([[0,0],[6,0],[6,4.8],[13,11.8],[13,13],[0,13]]);
module col() translate([0,0,12]) cylinder(d=16,h=8);
module boite(s,r=3) hull() for(x=[-s[0]/2+r,s[0]/2-r],y=[-s[1]/2+r,s[1]/2-r])
    translate([x,y,-s[2]/2]) cylinder(r=r,h=s[2]);
module rr(w,h,r=2) offset(r=r,$fn=32) square([w-2*r,h-2*r],center=true);
module gravite() for(z=anneaux_z) intersection(){embase();difference(){translate([0,0,z])cylinder(r=20,h=0.9);translate([0,0,z-0.1])cylinder(r=rb(z)-1,h=1.1);}}
module percages() {
    intersection(){
        translate([0,0,-0.5]) cylinder(d=ales_d,h=ales_prof+0.5,$fn=48);
        translate([-5,-5,-0.6])cube([10,5+1.62,ales_prof+0.7]);
    }
    translate([0,0,-0.1])cylinder(d1=ales_d+1.35,d2=ales_d,h=0.9,$fn=48);
    for(ang=[0,135])translate([0,0,11])rotate([0,0,ang])rotate([-90,0,0]){
        cylinder(d=4.3,h=26,$fn=32);
        translate([0,0,4])cylinder(d=5.6,h=5.3,$fn=32);
        translate([0,0,8.4])cylinder(d1=5.6,d2=7,h=0.85,$fn=32);
        translate([0,0,9.2])cylinder(d=8,h=26,$fn=32);
    }
}
// --- Gluon : cotes du boitier reel x 0,30 ---
g_W=20.4; g_H=22.5; g_D=19.8; g_z0=16;
g_ecran_y=1.8;                      // ecran a 6 mm au-dessus du milieu de la facade (x 0,30)
module gluon_collerette()translate([0,g_H/2-0.01,g_z0+g_D/2])rotate([-90,0,0])translate([0,0,0])linear_extrude(1.4)rr(10.2,10.2,0.8);
module gluon_bouton(){
    gluon_collerette();
    translate([0,g_H/2+1.39,g_z0+g_D/2])rotate([-90,0,0])linear_extrude(2.6)rr(7.8,7.8,0.9);
}
// --- Muon : favicon 64 px -> tuile de 25 mm ---
m_t=25; m_k=m_t/64; m_z0=15; m_ep=9;
function M(x,y)=[(x-32)*m_k,(32-y)*m_k];
module trait2(a,b,w)hull(){translate(a)circle(d=w,$fn=16);translate(b)circle(d=w,$fn=16);}
module muon_anneau()rotate(22)difference(){scale([24*m_k+0.6,8.5*m_k+0.6])circle(r=1,$fn=96);scale([24*m_k-0.6,8.5*m_k-0.6])circle(r=1,$fn=96);}
module muon_cadre(){   // rectangle 42 x 38 en pointilles (traits 2,2 mm, vides 1,4 mm)
    w=42*m_k; h=38*m_k; d=2.2; g=1.4;
    for(c=[[[-w/2,-h/2],[w/2,-h/2]],[[w/2,-h/2],[w/2,h/2]],[[w/2,h/2],[-w/2,h/2]],[[-w/2,h/2],[-w/2,-h/2]]]){
        L=norm(c[1]-c[0]); u=(c[1]-c[0])/L; n=floor((L+g)/(d+g)); r=(L-(n*d+(n-1)*g))/2;
        for(i=[0:n-1])trait2(c[0]+u*(r+i*(d+g)),c[0]+u*(r+i*(d+g)+d),0.9);
    }
}
function qb(t)=(1-t)*(1-t)*M(22.5,28.5)+2*(1-t)*t*M(32,31.5)+t*t*M(41.5,28.5);
module muon_bande()for(i=[0:9])trait2(qb(i/10),qb((i+1)/10),0.9);
module anneau_saturne()translate([0,0,25])rotate([25,0,0])difference(){cylinder(r=15.5,h=2.2,center=true);cylinder(r=9,h=3,center=true);}

module tete() {
    if(modele=="graviton") {
        translate([0,0,23]) sphere(r=14);
        for(s=[-1,1]) translate([s*12.5,0,22]) sphere(r=2);
    }
    if(modele=="muon") {   // icone de Muon Planetaire (favicon.svg) en volume : tuile, planete en dome
        translate([0,0,m_z0+m_ep/2])boite([m_t,m_t,m_ep],14*m_k);
        translate([0,0,m_z0+m_ep])scale([1,1,0.6])sphere(r=11*m_k,$fn=64);
    }
    if(modele=="gluon") {   // le reveil Gluon (github nktrois/gluon, boitier 68 x 66 x 75) a 30 %
        translate([0,0,g_z0+g_D/2])boite([g_W,g_H,g_D],1.2);   // facade (ecran) vers +Z, dessus du reveil vers +Y
        gluon_bouton();
    }
    if(modele=="saturne") {
        translate([0,0,25])sphere(r=10.5);
        anneau_saturne();
    }
    if(modele=="mak") {
        translate([0,0,15])cylinder(d=25,h=20);
        translate([9,7,21])cylinder(d=5.5,h=14);
        translate([0,0,35])cylinder(d=26,h=2);
    }
    if(modele=="nema") {
        translate([0,0,24])boite([24,24,18],4);
        translate([0,0,32])cylinder(d=15,h=3.5);
    }
    if(modele=="capsule") {
        translate([0,0,15])cylinder(d=21,h=12);
        translate([0,0,27])cylinder(d1=21,d2=7,h=11);
        translate([0,0,37.5])sphere(r=3.5);
        for(a=[0,120,240])rotate([0,0,a])hull(){
            translate([9,-1.3,16])cube([6.5,2.6,2]);
            translate([9,-1.3,23])cube([1,2.6,3]);
        }
    }
    if(modele=="observatoire") {
        translate([0,0,15])cylinder(d=26,h=9);
        intersection(){translate([0,0,23])sphere(r=14);translate([-20,-20,23])cube([40,40,20]);}
    }
}

module sourire_oeil(x)translate([x,1.3])difference(){rr(4,6,1.4);translate([0,-3])scale([2.5,2.6])circle(r=1);}
module motif_face() {
    if(modele=="graviton")difference(){rr(21,13,4);sourire_oeil(-4);sourire_oeil(4);}
    if(modele=="muon") {
        // fond sombre de l'icone ; anneau incline, cadre pointille du capteur et disque de la planete restent bleus
        difference(){
            rr(m_t,m_t,14*m_k);
            muon_anneau();
            muon_cadre();
            circle(r=11*m_k+0.2,$fn=64);
        }
        muon_bande();
    }
    if(modele=="gluon") {
        // ecran carre noir, deux yeux arrondis laisses en bleu (comme sur l'OLED)
        translate([0,g_ecran_y])difference(){
            rr(10.6,10.6,0.8);
            for(x=[-1.75,1.75])translate([x,-0.6])rr(2.7,3.5,0.8);
        }
        // bandeau du bas : aerations a gauche et a droite, grille du haut-parleur au centre
        for(s=[-1,1],y=[-7.4,-8.9,-10.4])translate([s*6.3,y])rr(4.2,0.8,0.35);
        for(q=[[0,0],[1.4,0],[-1.4,0],[0,1.4],[0,-1.4]])translate([0,-8.9]+q)circle(d=0.9,$fn=16);
    }
    if(modele=="mak") {
        difference(){circle(r=10.5);translate([-3,3])circle(r=2.3);}
        translate([9,7])circle(r=2.2);
    }
    if(modele=="nema") {
        difference(){circle(r=6);translate([-1,1])circle(r=2.5);}
        for(x=[-8,8],y=[-8,8])translate([x,y])circle(r=1.6);
    }
    if(modele=="capsule") translate([0,2.5])rr(7,11,3.0);
    if(modele=="observatoire") {
        rr(4.5,25,1.6);
        translate([-7,-5])circle(r=1.8);
    }
}
module face_noire()intersection(){
    difference(){tete();translate([0,0,-1.4])tete();}
    linear_extrude(60)motif_face();
}
module bandes() {
    if(modele=="gluon") {
        gluon_collerette();
        // aerations du flanc droit
        for(y=[-6.6,-8.4,-10.2])translate([g_W/2-1.2,y-0.4,g_z0+g_D/2-5])cube([1.4,0.8,10]);
    }
    if(modele=="mak")difference(){translate([0,0,16])cylinder(d=25,h=2);translate([0,0,15.9])cylinder(d=22.2,h=2.2);}
    if(modele=="nema")translate([0,0,23])difference(){boite([24,24,9],4);boite([21.2,21.2,11],2.6);}
    if(modele=="capsule")difference(){translate([0,0,17])cylinder(d=21,h=1.4);translate([0,0,16.9])cylinder(d=18.2,h=1.6);}
    if(modele=="observatoire")difference(){translate([0,0,19])cylinder(d=26,h=1.4);translate([0,0,18.9])cylinder(d=23.2,h=1.6);}
    if(modele=="saturne")anneau_saturne();
}
module plein(){embase();col();tete();}
module decor()intersection(){plein();union(){gravite();face_noire();bandes();}}
module bleu()difference(){plein();decor();percages();}
module noir()difference(){decor();percages();}
module complet()difference(){plein();percages();}
if(piece=="bleu")bleu();
if(piece=="noir")noir();
if(piece=="complet")complet();
if(piece=="assemblage"){color("#2E54DD")bleu();color("#1B1B1B")noir();}
if(piece=="interface")intersection(){complet();translate([-20,-20,-1])cube([40,40,14]);}
if(piece=="controle_couleurs")intersection(){bleu();noir();}
