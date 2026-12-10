// v1: emboss in the local +Z direction.
module model_label(brand="LUCAS DESIGN",version="M001-A V0.2",piece="BASE",size=2.4,depth=0.35,detail_size=1.8,stroke=0) {
    for(i=[0:2]) let(line=[brand,version,piece][i])
        translate([0,-i*3.1,-0.02]) linear_extrude(height=depth+0.02)
            offset(delta=stroke)
                text(line,size=i==0?size:detail_size,font="Liberation Sans:style=Bold",
                     halign="center",valign="center");
}
