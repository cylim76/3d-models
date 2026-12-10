// v1: flush tongue at X=0; free end Y=0, root at +arm length.
module cantilever_cut(arm=12,width=5,gap=0.65,lid=2.4,flex=1) {
    assert(arm>width && lid>flex && gap>0);
    difference() {
        union() {
            translate([-width/2-gap,0,-0.03]) cube([width+2*gap,arm,lid+0.06]);
            translate([0,0,-0.03]) cylinder(r=width/2+gap,h=lid+0.06,$fn=32);
        }
        union() {
            translate([-width/2,0,-0.06]) cube([width,arm+0.05,lid+0.12]);
            translate([0,0,-0.06]) cylinder(r=width/2,h=lid+0.12,$fn=32);
        }
    }
    // Rounded slot ends; reduce tongue from inside, with thickened root.
    for(x=[-width/2-gap/2,width/2+gap/2])
        translate([x,arm,-0.03]) cylinder(d=gap,h=lid+0.06,$fn=20);
    translate([-width/2-gap/2,-width/2-gap/2,flex]) cube([width+gap,arm+width/2-1,lid-flex+0.06]);
}
module cantilever_stem(flex=1,reach=7.1,d=3) {
    assert(reach>flex);
    translate([0,0,flex-0.03]) cylinder(d=d,h=reach-flex+0.03,$fn=28);
}
