// v1: matching rounded XY profiles; bottom exterior fillet only.
module rounded_profile(w,l,r) {
    assert(w>2*r && l>2*r && r>=0);
    if(r==0) square([w,l]);
    else translate([r,r]) offset(r=r,$fn=32) square([w-2*r,l-2*r]);
}
module rounded_prism(w,l,h,r) {
    linear_extrude(height=h) rounded_profile(w,l,r);
}
module rounded_bottom(w,l,h,r,b) {
    assert(b>0 && b<=r && h>b);
    // Four sampled quarter-circle transitions; top rim stays at nominal size.
    union() {
        for (i=[0:3]) hull() {
            for(j=[i,i+1]) {
                a=j*90/4; inset=b*(1-sin(a)); z=b*(1-cos(a));
                translate([inset,inset,z]) linear_extrude(height=0.02)
                    rounded_profile(w-2*inset,l-2*inset,r-inset);
            }
        }
        translate([0,0,b]) rounded_prism(w,l,h-b,r);
    }
}
module rounded_shell(w,l,h,wall,floor,r,b) {
    assert(wall>=b && floor>b && min(w,l)>2*wall);
    difference() {
        rounded_bottom(w,l,h,r,b);
        translate([wall,wall,floor]) rounded_prism(w-2*wall,l-2*wall,h,max(0,r-wall));
    }
}
