// Array of slot cutters; subtract from the target solid.
module ventilation(count=5, length=20, width=2, pitch=5, depth=5) {
    assert(count>=1 && length>0 && width>0 && pitch>=width && depth>0);
    for(i=[0:count-1])
        translate([0,i*pitch,0]) cube([length,width,depth]);
}
