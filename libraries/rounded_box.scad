// Rounded XY outline, flat top/bottom.
module rounded_box(size=[100,60,25], radius=3) {
    assert(min(size)>0 && radius>=0 && radius<min(size[0],size[1])/2);
    if(radius==0) cube(size);
    else linear_extrude(height=size[2])
        translate([radius,radius])
        offset(r=radius,$fn=48)
        square([size[0]-2*radius,size[1]-2*radius]);
}
