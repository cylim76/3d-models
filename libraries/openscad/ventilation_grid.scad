// v1: through-hole cutters. Local Z is wall normal; local X is slot length.
// A sampled quarter-circle flare at both mouths, not a chamfer.
function _ring_points(length,width,extra,n) =
    length==width ? [for(i=[0:2*n-1]) let(a=i*180/n) [(width/2+extra)*cos(a),(width/2+extra)*sin(a)]] :
    concat([for(i=[0:n]) let(a=-90+i*180/n) [(length-width)/2+(width/2+extra)*cos(a),(width/2+extra)*sin(a)]],
           [for(i=[0:n]) let(a=90+i*180/n) [-(length-width)/2+(width/2+extra)*cos(a),(width/2+extra)*sin(a)]]);
module rounded_through_hole(length,width,thickness,edge=0.3,n=12) {
    assert(length>=width && width>0 && edge>0 && thickness>2*edge);
    levels=concat([[-0.03,edge]], [for(a=[0:30:90]) [edge*(1-cos(a)),edge*(1-sin(a))]],
        [for(a=[90:-30:0]) [thickness-edge*(1-cos(a)),edge*(1-sin(a))]], [[thickness+0.03,edge]]);
    m=len(_ring_points(length,width,0,n)); k=len(levels);
    pts=[for(level=levels) for(p=_ring_points(length,width,level[1],n)) [p[0],p[1],level[0]]];
    faces=concat([[for(i=[0:m-1]) i]], [[for(i=[m-1:-1:0]) (k-1)*m+i]],
        [for(j=[0:k-2]) for(i=[0:m-1]) each [[j*m+i,(j+1)*m+i,(j+1)*m+(i+1)%m],[j*m+i,(j+1)*m+(i+1)%m,j*m+(i+1)%m]]]);
    polyhedron(points=pts,faces=faces,convexity=6);
}
function _in_round_rect(x,y,w,h,r,margin) =
    let(a=abs(x),b=abs(y),dx=max(0,a-(w/2-r)),dy=max(0,b-(h/2-r)))
    a<=w/2-margin && b<=h/2-margin && dx*dx+dy*dy<=pow(r-margin,2);
module ventilation_grid(cols,rows,pitch,diameter,thickness,region,corner=3,edge=0.3) {
    assert(corner>=diameter/2+edge && pitch>diameter+2*edge);
    for(i=[0:cols-1],j=[0:rows-1]) let(x=(i-(cols-1)/2)*pitch,y=(j-(rows-1)/2)*pitch)
        if(_in_round_rect(x,y,region[0],region[1],corner,diameter/2+edge))
            translate([x,y,0]) rounded_through_hole(diameter,diameter,thickness,edge);
}
