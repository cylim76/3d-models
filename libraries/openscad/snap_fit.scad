// v1: local X is outward, local Z is inward from lid plane (print upright).
module snap_tab(w=5,t=1,h=5.4,hook=0.6) {
    assert(h>3 && t>0 && hook>0);
    union() {
        translate([-t,-w/2,-0.02]) cube([t,w,h+0.02]);
        // tapered root gusset (inside); ramped insertion nose, retaining shoulder
        hull() {
            translate([-t-0.45,-w/2,-0.02]) cube([t+0.45,w,0.15]);
            translate([-t,-w/2,0.7]) cube([t,w,0.05]);
        }
        hull() {
            translate([-0.04,-w/2,h-2.0]) cube([hook+0.04,w,0.4]);
            translate([-0.04,-w/2,h-0.05]) cube([0.08,w,0.05]);
        }
        // bottom of retaining shoulder has a printable 45-degree ramp
        hull() {
            translate([-0.04,-w/2,h-2.6]) cube([0.08,w,0.05]);
            translate([-0.04,-w/2,h-2.0]) cube([hook+0.04,w,0.05]);
        }
    }
}
module snap_recess(w=5.6,depth=0.7,height=2.8) {
    // X outward; Z assembled vertical. Positive wall starts at X=0.
    translate([-0.03,-w/2,0]) cube([depth+0.03,w,height]);
}
