// Generic screw boss; dimensions in mm.
module screw_mount(height=6, outer_d=7, hole_d=3.2) {
    assert(height>0 && outer_d>hole_d && hole_d>0);
    difference() {
        cylinder(h=height,d=outer_d,$fn=48);
        translate([0,0,-0.01]) cylinder(h=height+0.02,d=hole_d,$fn=48);
    }
}
