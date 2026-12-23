// Original miniature counterbalance forklift. All dimensions are in mm.
// Change "part" to export each component. X points towards the forks.

/* [View and pose] */
part = "assembled"; // [assembled, exploded, layout, chassis, seat, steering, side_fender_left, side_fender_right, overhead_guard, front_wheel, rear_wheel, front_hub, rear_hub, mast, fork_carriage, mast_cap, lift_pin, speed_display, speed_module, control_console, control_lever, controls]
fork_level = 3; // [0:7]
mast_tilt = 0; // [-7:1:7]
wheel_rotation = 0; // [-360:360]
show_axles = false;

/* [Preview colours] */
// Hex colours for the assembly preview. Choose actual filament in the slicer.
body_colour = "#F67A21";
dark_colour = "#222831";
steel_colour = "#BBC3CB";
rubber_colour = "#15171A";
hub_colour = "#8797A7";
led_colour = "#DA2727";

/* [Fit] */
slide_clearance = 0.25; // [0.1:0.05:0.5]
wheel_bore = 3.5; // [3.2:0.1:4]
guard_clearance = 0.2; // [0.1:0.05:0.4]
index_bore = 3.6; // [3.4:0.1:4]
press_interference = 0.4; // [0.2:0.05:0.6]

/* [Hidden] */
$fn = 48;
eps = 0.02;
body_width = 36;
body_floor = 4;
deck_z = 17;
seat_lift = 2.5;
seat_shift = 1.65;
steering_lift = 1.8;
axles = [[21.5, 13, 26], [-23, 10, 20]]; // X, Z, tyre diameter.
wheel_width = 7.8;
wheel_gap = 0.5;
guard_mounts = [-6.8, 15];
guard_side = 14.5;
guard_peg = 3.8;
guard_peg_depth = 3.5;
fender_socket = 2.5;
display_width = 32;
display_height = 15;
display_depth = 3.8;
display_mount_y = 14.35;
display_socket_d = 2.65;
display_back = -19.15;
display_text_height = 0.8;
control_at = [5.6,-9.4,deck_z];
control_height = 4.2;
control_pitch = 3.6;
control_bore = 1.95;
control_mount_bore = 2.6;
lever_height = 5.65;
guard_height = 38;
display_mount_z = guard_height-3.05;
roof_posts = [-16, 9];
fender_mounts = [-8,2];

mast_x = 35.7;
mast_z = 8;
pivot = [4.4,0,4.3]; // Mast-local coordinates.
pivot_bore = 3.4;
tilt_arc_radius = 6.6;
tilt_limit = 7;
tilt_clamp_bore = 3.3;
hinge_gap = 0.28;
tongue_width = 9.8;
cheek_width = 3.3;
cheek_y = tongue_width/2+hinge_gap;
hinge_x = mast_x+pivot.x;
hinge_z = mast_z+pivot.z;
rail_y = 13.5;
rail_start = 8;
rail_top = 67;
carriage_height = 12.4;
carriage_bottom = 8.4;
index_pitch = 6;
index_count = 8;
pin_axis_z = 6.4; // Relative to the fork carriage.
pin_d = 3.15;
pin_length = 13.8;
cap_depth = 3.2;
fork_x = 13;
fork_length = 33.5;
fork_y = 9.8;
fork_width = 5.4;
fork_top = 3.8;
fork_tip_thickness = 1.6;
fork_taper_length = 10;
fork_bottom = 0.035;
fork_rise = fork_top-fork_tip_thickness-fork_bottom;
fork_radius = (fork_taper_length*fork_taper_length+fork_rise*fork_rise)/(2*fork_rise);
pin_x = 13.4;
level = min(index_count-1,max(0,round(fork_level)));
carriage_z = carriage_bottom+level*index_pitch;

hub_socket_depth = 1.75;
hub_peg_height = 1.6;
hub_face_height = 1;
hub_clearance = 0.15;

module box(at,size) {
    translate(at) cube(size);
}

module rounded_box(at,size,r) {
    translate(at) linear_extrude(height=size.z)
        offset(r=r) translate([r,r]) square([size.x-2*r,size.y-2*r]);
}

module along_x(x,y,z,d,h) {
    translate([x,y,z]) rotate([0,90,0]) cylinder(d=d,h=h);
}

// The core clears the socket. Local ribs set the specified diametric overlap.
module press_fit_ribs(socket,h) {
    inner=socket/2-0.19;
    outer=(socket+press_interference)/2;
    for (a=[0:90:270])
        rotate([0,0,a]) hull() {
            box([inner,-0.23,0.24],[eps,0.46,h-0.97]);
            box([outer-eps,-0.15,h*0.41],[eps,0.3,h*0.12]);
        }
}

module press_stem(socket,h,square_profile=false) {
    core=socket-0.17;
    scale_factor=square_profile ? sqrt(2) : 1;
    facets=square_profile ? 4 : 48;
    rotate([0,0,square_profile ? 45 : 0]) {
        cylinder(d=core*scale_factor,h=h-0.5,$fn=facets);
        translate([0,0,h-0.53])
            cylinder(d1=core*scale_factor,d2=(core-0.42)*scale_factor,
                     h=0.53,$fn=facets);
    }
    press_fit_ribs(socket,h);
}

module steering_wheel() {
    translate([17,0,25.3+steering_lift]) rotate([0,-31,0]) {
        rotate_extrude() translate([2.95,0]) circle(d=1.25,$fn=16);
        translate([-2.95,-0.65,-0.55]) cube([5.9,1.3,1.1]);
        translate([0,0,-1.9]) cylinder(d=2.8,h=2.5);
    }
}

module seat() {
    translate([seat_shift,0,seat_lift]) {
        rounded_box([-11.5,-5.2,19.15],[10,10.4,2.6],1.7);
        hull() {
            rounded_box([-12.3,-5.1,21.05],[2.8,10.2,0.8],0.75);
            rounded_box([-13.7,-4.75,29.2],[2.5,9.5,0.9],0.75);
        }
    }
}

module steering() {
    rounded_box([16.06,-1.53,22.9],[3.1,3.06,0.75],0.5);
    translate([17.6,0,23.38]) rotate([0,-12,0]) cylinder(d=2.9,h=1.9+steering_lift);
    steering_wheel();
}

module chassis() {
    difference() {
        union() {
            rounded_box([-34,-body_width/2,body_floor],[68,body_width,deck_z-body_floor],3.4);
            hull() {
                rounded_box([-35,-17.7,8.5],[22.7,35.4,1],7);
                rounded_box([-35.5,-18,16.1],[23.8,36,1.5],7);
                rounded_box([-33.8,-17.6,28.8],[20.6,35.2,1],6);
            }
            hull() {
                rounded_box([-33.75,-17.6,28.3],[20.75,35.2,1.5],6);
                rounded_box([-30.5,-15.4,33.7],[17.2,30.8,1.3],5);
            }
            hull() {
                rounded_box([17.5,-17.85,15.7],[16.4,35.7,1.4],2.8);
                rounded_box([19.8,-16.7,20],[13.7,33.4,1.3],2.7);
            }
            rounded_box([-13+seat_shift,-5,16.8],[12,10,2.35+seat_lift],1.5);
            hull() {
                rounded_box([13,-10,16.8],[13.5,20,1.2],1.5);
                rounded_box([15.3,-7,21.4],[9,14,1.5],1.5);
            }
            for (side=[-1,1])
                rounded_box([0,side*16.8-1.25,8.5],[10,2.5,2.6],0.9);
            tilt_yoke();
        }
        for (a=axles)
            translate([a.x,-body_width/2-0.7,a.y]) rotate([-90,0,0])
                cylinder(d=wheel_bore,h=body_width+1.4);
        for (dx=[-4.25,4.25])
            translate([control_at.x+dx,control_at.y,deck_z-2.65])
                cylinder(d=control_mount_bore,h=2.65+eps);
        for (x=guard_mounts,side=[-1,1]) {
            socket=guard_peg+2*guard_clearance;
            box([x-socket/2,side*guard_side-socket/2,deck_z-guard_peg_depth-0.25],
                [socket,socket,guard_peg_depth+0.5]);
        }
        for (z=[21.2,23.6,26])
            box([-36.5,-8,z],[4.8,16,0.95]);
        for (side=[-1,1]) {
            translate([-3,side*17.4,8.25]) scale([1.75,1,1])
                cylinder(d=11,h=5.95,$fn=36);
            for (z=[23.2,25.6,28])
                box([-28,side*16.8-1.05,z],[10.8,2.1,0.85]);
            for (x=fender_mounts)
                translate([x,side*18.1,15.65]) rotate([side*90,0,0])
                    cylinder(d=fender_socket,h=3.1);
        }
    }
}

module along_y(x,y,z,d,h,facets=48) {
    translate([x,y,z]) rotate([-90,0,0]) cylinder(d=d,h=h,$fn=facets);
}

// Joins the pivot to the front of the body. Only the right cheek has a clamp slot.
module tilt_yoke() {
    for (side=[-1,1]) {
        y0=side==1 ? cheek_y : -cheek_y-cheek_width;
        difference() {
            hull() {
                box([30.5,y0,hinge_z-5.1],[3.4,cheek_width,5.2]);
                along_y(hinge_x,y0,hinge_z,5.3,cheek_width);
                if (side==1)
                    along_y(hinge_x+tilt_arc_radius,y0,hinge_z-0.2,5.5,cheek_width);
            }
            along_y(hinge_x,y0-eps,hinge_z,pivot_bore,cheek_width+2*eps);
            if (side==1)
                for (a=[-tilt_limit:1:tilt_limit-1])
                    hull()
                        for (b=[a,a+1])
                            along_y(hinge_x+tilt_arc_radius*cos(b),y0-eps,
                                    hinge_z+tilt_arc_radius*sin(b),
                                    tilt_clamp_bore,cheek_width+2*eps);
        }
    }
}

module overhead_guard() {
    guard_frame();
    for (s=[-1,1])
        translate([display_back+0.24,s*display_mount_y,display_mount_z])
            rotate([0,-90,0]) press_stem(display_socket_d,2.72);
}

module guard_frame() {
    for (i=[0:1],side=[-1,1]) {
        x=guard_mounts[i];
        y=side*guard_side;
        top=roof_posts[i];
        translate([x,y,0.65]) rotate([180,0,0])
            press_stem(guard_peg+2*guard_clearance,guard_peg_depth+0.65,square_profile=true);
        hull() {
            box([x-2.2,y-2.05,0],[4.4,4.1,1.1]);
            box([top-2.1,y-1.8,guard_height-2],[4.2,3.6,2.8]);
        }
    }
    box([display_back,-16.35,guard_height-5.15],[4.15,32.7,5.45]);
    difference() {
        rounded_box([-19,-17.4,guard_height-0.5],[34.5,34.8,3.4],2.5);
        for (x=[-14,-7,0,7])
            rounded_box([x,-12.5,guard_height-0.6],[4.1,25,3.6],1.5);
    }
    for (side=[-1,1])
        rounded_box([10.8,side*12.25-2,guard_height-2.7],[4,4,2.4],1);
}

module fender_arc(a, first, last) {
    inner=a.z/2+0.9;
    outer=inner+2.55;
    polygon(concat(
        [for (t=[first:3:last]) [a.x+outer*cos(t),a.y+outer*sin(t)]],
        [for (t=[last:-3:first]) [a.x+inner*cos(t),a.y+inner*sin(t)]]
    ));
}

module right_fender() {
    translate([0,27.5,0]) rotate([90,0,0])
        linear_extrude(height=9.5) {
            fender_arc(axles[0],18,174);
            fender_arc(axles[1],12,168);
        }
    // Narrow spine connects the two wings inside the wheel offset.
    translate([0,18.41,0]) rotate([90,0,0])
        linear_extrude(height=0.375)
            polygon([[-14,13],[-10,9.6],[4,9.6],[9,13.2],[9,19.15],[-13.6,17.4]]);
    rounded_box([-10.2,18.1,10],[15.2,7,1.8],1.1);
    for (x=[-7.7:2.4:2])
        rounded_box([x,19.2,11.65],[0.75,4.5,0.65],0.3);
    for (x=fender_mounts)
        translate([x,18.34,15.65]) rotate([90,0,0])
            press_stem(fender_socket,2.65);
}

module side_fender(side) {
    if (side==1) right_fender();
    else mirror([0,1,0]) right_fender();
}

module wheel(d) {
    r=d/2;
    difference() {
        union() {
            cylinder(r1=r-0.7,r2=r,h=0.9);
            translate([0,0,0.8]) cylinder(r=r,h=wheel_width-1.6);
            translate([0,0,wheel_width-0.9]) cylinder(r1=r,r2=r-0.7,h=0.9);
        }
        translate([0,0,-eps]) cylinder(d=wheel_bore,h=wheel_width+1);
        for (a=[0:18:359])
            rotate([0,0,a]) box([r-0.65,-0.55,1.5],[1.35,1.1,wheel_width-3]);
        translate([0,0,wheel_width-hub_socket_depth])
            cylinder(d=d*0.49+2*hub_clearance,h=hub_socket_depth+eps);
    }
}

// The visible face sits on the build plate. It shares the wheel's axle hole.
module hub(d) {
    difference() {
        union() {
            cylinder(d=d*0.57,h=hub_face_height);
            translate([0,0,hub_face_height-eps])
                cylinder(d=d*0.49,h=hub_peg_height+eps);
        }
        translate([0,0,-eps]) cylinder(d=wheel_bore,h=hub_face_height+hub_peg_height+2*eps);
        for (a=[0:60:359])
            rotate([0,0,a]) translate([d*0.2,0,-eps])
                cylinder(d=0.95,h=0.42,$fn=18);
    }
}

// T guide, viewed in section. The sloped shoulder can print up from the back.
module guide_profile() {
    polygon([[0,-1.5],[3,-1.5],[4.6,-3],[8,-3],
             [8,3],[4.6,3],[3,1.5],[0,1.5]]);
}

module mast() {
    difference() {
        union() {
            // Thin transverse sill clears the chassis cheeks throughout the tilt.
            box([0,-16.5,rail_start-0.3],[8.4,33,0.51]);
            hull() {
                box([0,-tongue_width/2,rail_start-0.5],[8.4,tongue_width,1]);
                along_y(pivot.x,-tongue_width/2,pivot.z,7.3,tongue_width);
            }
            hull() {
                along_y(pivot.x,-tongue_width/2,pivot.z,6.3,tongue_width);
                along_y(pivot.x+tilt_arc_radius,-tongue_width/2,pivot.z,8,tongue_width);
            }
            for (side=[-1,1])
                translate([0,side*rail_y,rail_start-eps])
                    linear_extrude(height=rail_top-rail_start+eps) guide_profile();
            box([0.055,-3.55,rail_start-0.24],[4.245,7.1,rail_top-rail_start-1.76]);
            for (z=[24,42.6,61])
                box([0.04,-rail_y,z],[2.61,rail_y*2,2.5]);
        }
        along_y(pivot.x,-tongue_width/2-eps,pivot.z,pivot_bore,tongue_width+2*eps);
        along_y(pivot.x+tilt_arc_radius,-tongue_width/2-eps,pivot.z,
                tilt_clamp_bore,tongue_width+2*eps);
        along_y(pivot.x+tilt_arc_radius,-tongue_width/2-eps,pivot.z,6.59,2.6,6);
        for (i=[0:index_count-1])
            along_x(-eps,0,carriage_bottom+i*index_pitch+pin_axis_z,index_bore,4.3+2*eps);
    }
}

module guide_shoe(y) {
    difference() {
        box([3.2,y-4.45,0.02],[7.3,8.9,carriage_height-0.045]);
        translate([0,y,-eps])
            linear_extrude(height=carriage_height+2*eps)
                offset(delta=slide_clearance) guide_profile();
    }
}

module one_fork(y) {
    tip=fork_x+fork_length;
    translate([0,y+fork_width/2,0]) rotate([90,0,0])
        linear_extrude(height=fork_width)
            polygon(concat(
                [[11.7,fork_bottom]],
                [for (i=[0:20])
                    let(x=i*fork_taper_length/20)
                        [tip-fork_taper_length+x,
                         fork_bottom+fork_radius-sqrt(fork_radius*fork_radius-x*x)]],
                [[tip,fork_top],[12.97,fork_top],[12.97,10.4],[11.7,10.4]]
            ));
}

module fork_carriage() {
    difference() {
        union() {
            for (side=[-1,1]) {
                guide_shoe(side*rail_y);
                one_fork(side*fork_y);
            }
            translate([9.95,0,0]) rotate([90,0,90])
                linear_extrude(height=3.45) difference() {
                    translate([-18.05,0]) square([36.1,carriage_height]);
                    for (y=[-14,-4.5,4.5,14])
                        translate([y-2.3,3.9]) square([4.6,5.8]);
                }
        }
        along_x(9.9,0,pin_axis_z,index_bore,3.6);
    }
}

module mast_cap() {
    union() {
        mast_cap_shell();
        for (side=[-1,1],edge=[-1,1])
            translate([6.2,side*rail_y+edge*(3-press_interference/2+0.32),1.46])
                sphere(r=0.32,$fn=24);
    }
}

module mast_cap_shell() {
    difference() {
        rounded_box([-0.6,-17.1,0],[11.2,34.2,5.6],0.6);
        for (side=[-1,1])
            translate([0,side*rail_y,-eps])
                linear_extrude(height=cap_depth+eps) offset(delta=0.15) guide_profile();
    }
}

// Knob faces the user when assembled. Print the knob flat on the bed.
module lift_pin() {
    union() {
        cylinder(d=7.4,h=2.6,$fn=24);
        translate([0,0,2.5]) cylinder(d=pin_d,h=pin_length-0.55);
        translate([0,0,pin_length+1.9]) cylinder(d1=pin_d,d2=2.25,h=0.7);
    }
}

module led_segment(a,b,stroke=1.02) {
    hull() {
        translate(a) circle(d=stroke,$fn=18);
        translate(b) circle(d=stroke,$fn=18);
    }
}

module speed_legend() {
    y=4.25;
    for (v=[-y,0,y])
        led_segment([-10.05,v],[-5.38,v]);
    led_segment([-10.87,1.02],[-10.87,y-1.02]);
    led_segment([-4.56,-y+1.02],[-4.56,-1.02]);
    translate([0,-2.5]) speed_unit();
}

module speed_unit() {
    // Stroke font avoids thin serifs and broken toolpaths on a 0.4 mm nozzle.
    unit_stroke=0.8;
    led_segment([-1.6,-1.55],[-1.6,1.92],unit_stroke);         // k
    led_segment([-1.6,-0.48],[0.04,0.78],unit_stroke);
    led_segment([-1.3,-0.31],[0.04,-1.55],unit_stroke);
    for (x=[1.45,2.65,3.85])                                  // m
        led_segment([x,-1.55],[x,0.79],unit_stroke);
    led_segment([1.45,0.79],[3.85,0.79],unit_stroke);
    led_segment([5.1,-1.73],[6.47,1.84],unit_stroke);           // /
    led_segment([7.8,-1.55],[7.8,1.92],unit_stroke);            // h
    led_segment([7.8,0.79],[9.65,0.79],unit_stroke);
    led_segment([9.65,0.79],[9.65,-1.55],unit_stroke);
}

module speed_display() {
    color("#171B20") difference() {
        rounded_box([-display_width/2,-display_height/2,0],
                    [display_width,display_height,display_depth],1.2);
        for (s=[-1,1])
            translate([s*display_mount_y,0,-eps]) cylinder(d=display_socket_d,h=2.65+eps);
    }
    color(led_colour) translate([0,0,display_depth-eps])
        linear_extrude(height=display_text_height+eps) speed_legend();
}

module control_console() {
    difference() {
        rounded_box([-7.18,-2.58,0],[14.36,5.16,control_height],1.02);
        for (i=[0:3])
            translate([(i-1.5)*control_pitch,0,control_height-2.16])
                cylinder(d=control_bore,h=2.16+eps);
    }
    for (dx=[-4.25,4.25])
        translate([dx,0,0.18]) rotate([180,0,0])
            press_stem(control_mount_bore,2.45);
}

module control_lever() {
    translate([0,0,0.17]) rotate([180,0,0]) press_stem(control_bore,2.05);
    cylinder(d=2.48,h=0.62);
    translate([0,0,0.55]) cylinder(d1=1.82,d2=1.57,h=4.13);
    hull() {
        translate([0,0,4.52]) cylinder(d=2.6,h=0.36);
        translate([0,0,lever_height-0.45]) cylinder(d=2.28,h=0.45);
    }
}

module hand_controls(spread=0) {
    color(dark_colour) control_console();
    for (i=[0:3])
        color(steel_colour)
            translate([(i-1.5)*control_pitch,0,control_height+spread]) control_lever();
}

module running_gear(spread=0) {
    for (a=axles,side=[-1,1])
        translate([a.x,side*(body_width/2+wheel_gap+spread),a.y])
            rotate([side<0 ? 90 : -90,0,0])
                rotate([0,0,side*wheel_rotation]) {
                    color(rubber_colour) wheel(a.z);
                    color(hub_colour) translate([0,0,wheel_width+hub_face_height+spread*0.35])
                        rotate([180,0,0]) hub(a.z);
                }
    if (show_axles)
        for (a=axles)
            color(steel_colour)
                translate([a.x,-30,a.y]) rotate([-90,0,0]) cylinder(d=3,h=60);
}

module forklift(exploded=false) {
    spread=exploded ? 14 : 0;
    color(body_colour) chassis();
    color(dark_colour) translate([0,0,spread*0.43]) seat();
    color(dark_colour) translate([0,0,spread*0.71]) steering();
    translate(control_at+[0,0,spread*0.43]) hand_controls(spread*0.4);
    running_gear(spread);
    for (side=[-1,1])
        color(dark_colour) translate([0,side*spread*0.95,0]) side_fender(side);
    color(dark_colour) translate([0,0,deck_z+spread]) overhead_guard();
    translate([display_back-spread*0.5,0,deck_z+display_mount_z+spread])
        rotate([90,0,-90]) speed_display();
    translate([mast_x+spread,0,mast_z])
        translate(pivot) rotate([0,mast_tilt,0]) translate(-pivot) {
        color(dark_colour) mast();
        color(dark_colour) translate([0,0,rail_top-cap_depth+spread*1.7]) mast_cap();
        translate([spread*1.6,0,carriage_z]) {
            color(steel_colour) fork_carriage();
            color(body_colour) translate([pin_x+2.6+spread*0.9,0,pin_axis_z])
                rotate([0,-90,0]) lift_pin();
        }
    }
    if (show_axles && !exploded) {
        color(steel_colour) along_y(hinge_x,-11.8,hinge_z,3,23.6);
        color(steel_colour) along_y(hinge_x,-11.8,hinge_z,5.8,2.1);
        color(body_colour)
            along_y(hinge_x+tilt_arc_radius*cos(mast_tilt),9,
                    hinge_z-tilt_arc_radius*sin(mast_tilt),7.4,2.8,24);
    }
}

assert(carriage_bottom+(index_count-1)*index_pitch+carriage_height <
       rail_top-cap_depth, "The top fork position must clear the mast cap.");

if (part=="assembled") forklift();
if (part=="exploded") forklift(true);
module print_piece(name) {
    if (name=="chassis") translate([0,0,-body_floor]) chassis();
    if (name=="seat") translate([0,0,-19.15-seat_lift]) seat();
    if (name=="steering") translate([0,0,-22.9]) steering();
    if (name=="side_fender_left")
        translate([0,0,27.5]) rotate([90,0,0]) side_fender(-1);
    if (name=="side_fender_right")
        translate([0,0,27.5]) rotate([-90,0,0]) side_fender(1);
    if (name=="overhead_guard")
        translate([0,0,guard_height+2.9]) rotate([180,0,0]) overhead_guard();
    if (name=="front_wheel") wheel(axles[0].z);
    if (name=="rear_wheel") wheel(axles[1].z);
    if (name=="front_hub") hub(axles[0].z);
    if (name=="rear_hub") hub(axles[1].z);
    if (name=="mast") rotate([0,-90,0]) mast();
    // Upright tines keep the curved underside free of support scars.
    if (name=="fork_carriage") translate([0,0,-3.2]) rotate([0,-90,0]) fork_carriage();
    if (name=="mast_cap") translate([0,0,5.6]) rotate([180,0,0]) mast_cap();
    if (name=="lift_pin") lift_pin();
    if (name=="speed_display") speed_display();
    if (name=="control_console") translate([0,0,control_height]) rotate([180,0,0]) control_console();
    if (name=="control_lever") translate([0,0,lever_height]) rotate([180,0,0]) control_lever();
}

module print_layout() {
    color(body_colour) print_piece("chassis");
    color(body_colour) translate([48,28,0]) print_piece("lift_pin");
    color(dark_colour) {
        translate([0,42,0]) print_piece("overhead_guard");
        translate([0,80,0]) print_piece("side_fender_left");
        translate([0,106,0]) print_piece("side_fender_right");
        translate([27,139,0]) print_piece("mast");
        translate([33,142,0]) print_piece("mast_cap");
        translate([30,45,0]) print_piece("seat");
        translate([48,45,0]) print_piece("steering");
        translate([101,149,0]) print_piece("control_console");
    }
    for (i=[0:1]) {
        color(rubber_colour) {
            translate([74+i*30,1,0]) print_piece("front_wheel");
            translate([74+i*30,28,0]) print_piece("rear_wheel");
        }
        color(hub_colour) {
            translate([74+i*30,50,0]) print_piece("front_hub");
            translate([74+i*30,67,0]) print_piece("rear_hub");
        }
    }
    color(steel_colour) translate([81,97,0]) print_piece("fork_carriage");
    translate([101,166,0]) print_piece("speed_display");
    for (i=[0:3]) color(steel_colour) translate([85+i*7,133,0]) print_piece("control_lever");
}

if (part=="layout") print_layout();
if (part=="speed_module") speed_display();
if (part=="controls") hand_controls();
print_piece(part);
