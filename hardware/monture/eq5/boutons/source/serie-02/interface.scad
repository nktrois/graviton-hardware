// Interface commune : cotes de la serie 1 et du bouton imprime.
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
