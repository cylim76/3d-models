use <../../../libraries/openscad/rounded_box.scad>
/* [Enclosure] */
length=150;
width=100;
height=35;
wall=2;
radius=4;
clearance=0.3;
// Demonstration only: hardware measurements pending.
assert(wall>0 && radius>=wall && radius<min(length,width)/2 && height>wall);
difference() {
    rounded_box([length,width,height],radius);
    translate([wall,wall,wall])
        rounded_box([length-2*wall,width-2*wall,height],radius-wall);
}
