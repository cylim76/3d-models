// Miniature reach stacker inspired by the proportions of the SANY SRSC45 family.
// X points towards the container. All dimensions are in mm.
part = "assembled"; // [assembled, exploded, layout, chassis, cab, cab_glazing, boom, extension, spreader, front_wheel, rear_wheel, front_hub, rear_hub, extension_pin, container_shell, container_floor, container_panel, door_left, door_right, wordmark, cargo_lock]
boom_angle = 13; // [0:1:45]
show_container = true;
door_open = 0; // [0:1:105]
extension_level = 0; // [0:2]
wheel_rotation = 0; // [-360:360]
slide_clearance = 0.26; // [0.15:0.05:0.5]
axle_bore = 3.5;
hinge_bore = 3.4;
index_bore = 3.5;
show_hardware = false;

/* [Hidden] */
$fn = 40;
eps = 0.025;
body_red = "#D62D24";
frame_black = "#242A30";
glass_black = "#354450";
steel_grey = "#9EABB9";
spreader_yellow = "#F0BA26";
container_blue = "#16366C";
letter_white = "#F7F8FA";
cargo_size = [28,72,25.5];
roof_thickness = 2.2;
floor_thickness = 1.6;
catch_x = 6.3;
catch_y = 30.5;
catch_shift = 3.4;
catch_stem = 2.6;
catch_head = 4.6;
catch_head_z = -14.25;
cargo_roof_z = -10.95;
cargo_lock_at = [9.8,-11.1];
cargo_lock_bore = 3.15;
logo_z = 10.1;
panel_length = 65.2;
panel_height = 20.9;
panel_bottom = 2.12;
panel_inner_x = 14.10;
panel_gauge = 1.04;
panel_rail_y = panel_length/2+0.2;
door_axis = [14.42,38.9];
door_screw_pilot = 2.25;
door_bearing = 2.95;
door_back = 35.23;
hinge_boss = 4.4;
door_end_gap = 0.26;
door_low = hinge_boss+door_end_gap;
door_high = cargo_size.z-hinge_boss-door_end_gap;
door_bearing_depth = 4.02;
axles = [[31,11.5,23,5.1],[-33,9.5,19,7.6]];
boom_pivot = [-39,0,37];
body_floor = 7.3;
rear_axle_floor = 6;
body_deck = 24.7;
cab_position = [0,16.2,34.8];
cab_height = 19;
sleeve_tip = 100;
beam_start = 21;
beam_length = 96;
tip_eye = 95;
beam_width = 9.5;
beam_height = 6.2;
index_position = 92;
index_pitch = 12;
index_count = 3;
pivot_tab = 8.4;
spreader_width = 70;
spreader_x = 27;
wheel_gap = 0.52;
dual_gap = 0.38;
hub_plug_clearance = 0.16;

module box(p,size) {
    translate(p) cube(size);
}

module rounded_box(p,size,r) {
    translate(p) linear_extrude(height=size.z)
        offset(r=r) translate([r,r]) square([size.x-2*r,size.y-2*r]);
}

module along_y(x,y,z,d,h) {
    translate([x,y,z]) rotate([-90,0,0]) cylinder(d=d,h=h);
}

module wheel_arch(a,thick) {
    inner=a.z/2+0.8;
    outer=inner+2.2;
    translate([0,18.2+thick,0]) rotate([90,0,0])
        linear_extrude(height=thick) polygon(concat(
            [for (i=[12:3:168]) [a.x+outer*cos(i),a.y+outer*sin(i)]],
            [for (i=[168:-3:12]) [a.x+inner*cos(i),a.y+inner*sin(i)]]
        ));
}

module chassis() {
    difference() {
        union() {
            rounded_box([-54.5,-19,body_floor],[104.5,38,body_deck-body_floor],3.6);
            rounded_box([-39.6,-18.55,rear_axle_floor],[13.2,37.1,4.65],2.3);
            hull() {
                rounded_box([-55,-18.7,15.7],[26,37.4,1.5],6);
                rounded_box([-54.7,-18.5,24.2],[23.7,37,1.8],5.2);
                rounded_box([-51.4,-16.9,28.25],[18.5,33.8,1.1],4.6);
            }
            rounded_box([-20,-10,body_deck-0.3],[42,20,2.4],2);
            rounded_box([-11,9.2,23.85],[23,14,1.68],1.45);
            hull() {
                rounded_box([-11.1,9.45,body_deck-0.2],[22.2,13.65,1.3],1.6);
                rounded_box([-9.45,10.05,cab_position.z-1.1],[18.9,12.3,1.1],1.5);
            }
            rounded_box([-11.3,21.9,27.8],[9,3.05,1.2],0.55);
            rounded_box([-11.3,21.1,30.85],[9,3.05,1.2],0.55);
            rounded_box([27,-16.8,body_deck-0.4],[19,33.6,1.75],1.6);
            for (s=[-1,1]) {
                scale([1,s,1]) {
                    wheel_arch(axles[0],11.45);
                    wheel_arch(axles[1],8.05);
                    hull() {
                        box([boom_pivot.x-7,pivot_tab,body_deck-2.2],[14,3.3,2.4]);
                        along_y(boom_pivot.x,pivot_tab,boom_pivot.z,9.7,3.3);
                    }
                    rounded_box([-13,18.4,8],[12.5,6.25,1.7],0.8);
                    rounded_box([-13,18.4,12.6],[12.5,5.1,1.7],0.8);
                }
            }
        }
        for (a=axles) along_y(a.x,-42,a.y,axle_bore,84);
        along_y(boom_pivot.x,-13,boom_pivot.z,hinge_bore,26);
        for (s=[-1,1],z=[22.4,24.55,26.7])
            box([-49,s*17.7-1.3,z],[13,2.6,0.75]);
        for (z=[20.5,23.05,25.55])
            box([-56,-8.7,z],[4.2,17.4,0.85]);
    }
}

module cab_outline(z,h,bevel) {
    rounded_box([-11.5+bevel,-7+bevel,z],[23-2*bevel,14-2*bevel,h],1.3);
}

module cab() {
    difference() {
        hull() {
            cab_outline(0,0.85,0);
            cab_outline(cab_height-0.7,0.7,0.9);
        }
        box([-9.05,-5.32,-eps],[18.1,10.64,cab_height-2.15]);
        box([-15,-4.18,3.15],[30,8.36,cab_height-6.35]);
        box([-8.25,-10,3.15],[16.5,20,cab_height-6.35]);
    }
}

module cab_glazing() {
    hull() {
        rounded_box([-8.95,-5.21,0],[17.9,10.42,0.8],0.55);
        rounded_box([-8.65,-5.05,cab_height-3.25],[17.3,10.1,0.75],0.55);
    }
}

module wheel(a) {
    d=a.z;
    w=a[3];
    difference() {
        union() {
            cylinder(d1=d-1.2,d2=d,h=0.8);
            translate([0,0,0.77]) cylinder(d=d,h=w-1.54);
            translate([0,0,w-0.8]) cylinder(d1=d,d2=d-1.2,h=0.8);
        }
        translate([0,0,-eps]) cylinder(d=axle_bore,h=w+2*eps);
        translate([0,0,w-1.38]) cylinder(d=d*0.49+2*hub_plug_clearance,h=1.42);
        for (i=[0:18:342])
            rotate([0,0,i]) box([d/2-0.50,-0.48,0.9],[1.1,0.96,w-1.8]);
    }
}

module hub(a) {
    d=a.z;
    difference() {
        union() {
            cylinder(d=d*0.57,h=0.85);
            translate([0,0,0.83]) cylinder(d=d*0.49,h=1.27);
        }
        translate([0,0,-eps]) cylinder(d=axle_bore,h=2.15);
        for (i=[0:60:300])
            rotate([0,0,i]) translate([d*0.197,0,-eps]) cylinder(d=0.9,h=0.40,$fn=16);
    }
}

module telescopic_boom() {
    difference() {
        union() {
            hull() {
                along_y(0,-7.75,0,11.8,15.5);
                box([4,-7.75,-5.8],[4,15.5,11.6]);
            }
            hull() {
                box([3,-7.3,-5.7],[35,14.6,11.4]);
                box([45,-6.5,-5.1],[sleeve_tip-45,13,10.2]);
            }
        }
        box([17,-beam_width/2-slide_clearance,-beam_height/2-slide_clearance],
            [sleeve_tip-16,beam_width+2*slide_clearance,beam_height+2*slide_clearance]);
        along_y(0,-8,0,hinge_bore,16);
        along_y(index_position,-7.4,0,index_bore,14.8);
    }
}

module sliding_extension() {
    difference() {
        union() {
            box([0,-beam_width/2,-beam_height/2],[beam_length-2,beam_width,beam_height]);
            along_y(tip_eye,-beam_width/2,0,beam_height,beam_width);
            box([beam_length-5,-beam_width/2,-beam_height/2],[4.1,beam_width,beam_height]);
        }
        along_y(tip_eye,-beam_width/2-eps,0,hinge_bore,beam_width+2*eps);
        for (i=[0:index_count-1])
            along_y(index_position-beam_start-i*index_pitch,-beam_width/2-eps,0,
                    index_bore,beam_width+2*eps);
    }
}

module spreader() {
    difference() {
        union() {
            for (s=[-1,1]) {
                rounded_box([-spreader_x/2,s*11.1-2.25,-10.7],[spreader_x,4.5,4.3],0.7);
                rounded_box([-8.1,s*(spreader_width/2-5.1)-4.9,-10.7],[16.2,10,3.7],0.9);
                translate([s*7,0,0])
                    rounded_box([-1.85,-spreader_width/2+0.6,-10.7],[3.7,spreader_width-1.2,4.3],0.65);
                hull() {
                    box([-4.5,s*6.35-1.42,-7.8],[9,2.84,1.5]);
                    along_y(0,s*6.35-1.42,0,7.6,2.84);
                }
                for (t=[-1,1])
                    translate([s*catch_x,t*catch_y,catch_head_z]) {
                        cylinder(d1=catch_head-0.7,d2=catch_head,h=0.42);
                        translate([0,0,0.38]) cylinder(d=catch_head,h=0.45);
                        translate([0,0,0.8]) cylinder(d=catch_stem,h=3.03);
                    }
            }
            rounded_box([-8.4,-12.2,-9],[16.8,24.4,2.3],1.2);
        }
        along_y(0,-9,0,hinge_bore,18);
        translate([cargo_lock_at.x,cargo_lock_at.y,-11])
            cylinder(d=cargo_lock_bore,h=7);
    }
}

module container_shell() {
    w=cargo_size.x;
    len=cargo_size.y;
    height=cargo_size.z;
    wall=1.42;
    difference() {
        union() {
            rounded_box([-w/2,-len/2,floor_thickness],[w,len,height-floor_thickness],1);
            for (s=[-1,1]) {
                scale([s,1,1]) {
                    for (t=[-1,1]) scale([1,t,1]) {
                        box([13.84,panel_rail_y,1.62],[1.87,1.07,22.22]);
                        box([15.31,panel_rail_y-0.65,1.62],[0.42,1.69,22.22]);
                    }
                    box([13.81,-33.74,23.18],[1.91,67.48,0.75]);
                    door_boss(0);
                    door_boss(height-hinge_boss);
                }
                for (x=[-12.7,11.85])
                    box([x,s*(len/2-0.20)-0.47,2.35],[1.18,0.94,21.64]);
                for (z=[2.15,23.35])
                    box([-13.05,s*(len/2-0.26)-0.45,z],[26.1,0.9,0.92]);
            }
            for (x=[-7.5,-2.1,2.1,7.5])
                box([x-0.36,-36.5,4.4],[0.72,0.68,16.8]);
        }
        rounded_box([-w/2+wall,-len/2+wall,-eps],
            [w-2*wall,len-2*wall,height-roof_thickness+eps],0.7);
        box([-12.86,34.18,hinge_boss],[25.72,4.45,height-2*hinge_boss]);
        for (s=[-1,1]) {
            for (t=[-1,1]) {
                x=s*catch_x;
                y=t*catch_y;
                translate([x-catch_shift,y,height-roof_thickness-eps])
                    cylinder(d=catch_head+0.64,h=roof_thickness+2*eps);
                hull()
                    for (px=[x-catch_shift,x])
                        translate([px,y,height-roof_thickness-eps])
                            cylinder(d=catch_stem+0.57,h=roof_thickness+2*eps);
            }
        }
        translate([cargo_lock_at.x,cargo_lock_at.y,height-roof_thickness-eps])
            cylinder(d=cargo_lock_bore,h=roof_thickness+2*eps);
    }
}

module door_boss(z0) {
    difference() {
        hull() {
            rounded_box([12.82,34.21,z0],[2.31,2.7,hinge_boss],0.52);
            translate([door_axis.x,door_axis.y,z0]) cylinder(d=5.05,h=hinge_boss);
        }
        translate([door_axis.x,door_axis.y,z0-eps])
            cylinder(d=door_screw_pilot,h=hinge_boss+2*eps);
    }
}

module door_bearing_boss(z0) {
    hull() {
        box([11.65,36.39,z0],[0.89,0.26,door_bearing_depth]);
        translate([door_axis.x,door_axis.y,z0])
            cylinder(d=4.5,h=door_bearing_depth);
    }
}

module container_door(side) {
    scale([side,1,1])
        difference() {
            union() {
                box([0.68,door_back,door_low],[11.73,1.42,door_high-door_low]);
                for (x=[2.45,8.35])
                    box([x,36.58,door_low+1.05],[0.82,0.7,door_high-door_low-2.1]);
                door_bearing_boss(door_low);
                door_bearing_boss(door_high-door_bearing_depth);
            }
            translate([door_axis.x,door_axis.y,door_low-eps])
                cylinder(d=door_bearing,h=door_bearing_depth-0.38);
            translate([door_axis.x,door_axis.y,door_high-door_bearing_depth+0.42])
                cylinder(d=door_bearing,h=door_bearing_depth-0.37+eps);
        }
}

module swing_door(side,angle,spread=0) {
    p=[side*door_axis.x,door_axis.y,0];
    translate([side*spread*0.42,spread*0.63,0])
        translate(p) rotate([0,0,-side*angle]) translate(-p) container_door(side);
}

module container_panel() {
    rounded_box([-panel_length/2,0,0],[panel_length,panel_height,panel_gauge],0.45);
    for (u=[-29:3.4:29])
        for (range=[[1.25,6.1],[16.85,3.05]])
            rounded_box([u,range[0],panel_gauge-0.05],[1.18,range[1],0.47],0.24);
}

module container_floor() {
    difference() {
        rounded_box([-15.35,-cargo_size.y/2,0],[30.7,cargo_size.y,floor_thickness],1);
        for (s=[-1,1]) scale([s,1,1])
            box([11.57,33.92,-eps],[5.7,3,floor_thickness+2*eps]);
    }
    for (s=[-1,1]) scale([s,1,1]) {
        rounded_box([14.03,-31.5,floor_thickness-0.1],[1.21,63,0.58],0.42);
        for (y=[-19,19])
            box([11.37,y-1.6,floor_thickness-0.04],[1.13,3.2,1.12]);
    }
}

module wordmark() {
    linear_extrude(height=0.8) union() {
        text("PANTOS",size=7.2,font="Liberation Sans:style=Bold",halign="center",spacing=1.04);
        translate([-20.8,-0.49]) square([41.6,0.95]);
    }
}

module cargo_lock() {
    cylinder(d=5.5,h=2.3);
    translate([0,0,2.22]) cylinder(d=2.63,h=8.85);
    translate([0,0,11.02]) cylinder(d1=2.63,d2=1.8,h=0.7);
}

module suspended_cargo(spread=0) {
    translate([0,0,cargo_roof_z-cargo_size.z-spread*0.95]) {
        color(container_blue) container_shell();
        color(container_blue) translate([0,0,-spread*0.75]) container_floor();
        for (s=[-1,1]) {
            color(container_blue) {
                translate([s*(panel_inner_x+spread*0.5),0,panel_bottom])
                    rotate([90,0,s*90]) container_panel();
                swing_door(s,door_open,spread);
            }
            color(letter_white)
                translate([s*(panel_inner_x+panel_gauge+spread*0.76),0,logo_z])
                    rotate([90,0,s*90]) wordmark();
        }
    }
}

module index_pin() {
    cylinder(d=6.3,h=2.5);
    translate([0,0,2.4]) cylinder(d=3.08,h=13.3);
    translate([0,0,15.65]) cylinder(d1=3.08,d2=2.3,h=0.65);
}

module wheel_set(spread=0) {
    for (i=[0:1],s=[-1,1]) {
        a=axles[i];
        w=a[3];
        side_y=19+wheel_gap+spread;
        translate([a.x,s*side_y,a.y]) rotate([s<0 ? 90 : -90,0,0])
            rotate([0,0,s*wheel_rotation]) {
                color(frame_black) wheel(a);
                if (i==0)
                    color(frame_black) translate([0,0,w+dual_gap+spread*0.23]) wheel(a);
                rim=(i==0 ? 2*w+dual_gap+spread*0.23 : w);
                color(steel_grey) translate([0,0,rim+0.85+spread*0.23])
                    rotate([180,0,0]) hub(a);
            }
        if (show_hardware)
            color(steel_grey) along_y(a.x,-31,a.y,3,62);
    }
}

module arm_pose(angle,spread=0) {
    translate(boom_pivot+[0,0,spread]) rotate([0,-angle,0]) children();
}

module reach_stacker(exploded=false) {
    spread=exploded ? 13 : 0;
    angle=min(45,max(0,boom_angle));
    stage=min(index_count-1,max(0,round(extension_level)));
    reach=beam_start+stage*index_pitch+spread*1.4;
    color(body_red) chassis();
    wheel_set(spread);
    color(body_red) translate(cab_position+[0,0,spread]) cab();
    color(glass_black) translate(cab_position+[0,0,spread*0.48]) cab_glazing();
    arm_pose(angle,spread) {
        color(frame_black) telescopic_boom();
        color(steel_grey) translate([reach,0,0]) sliding_extension();
        color(spreader_yellow)
            translate([index_position,8.8+spread*1.2,0]) rotate([90,0,0]) index_pin();
        color(spreader_yellow)
            translate([reach+tip_eye,0,-spread*1.2]) rotate([0,angle,0]) {
                spreader();
            }
        translate([reach+tip_eye,0,-spread*1.2]) rotate([0,angle,0]) {
            if (show_container) {
                suspended_cargo(spread);
                color(spreader_yellow)
                    translate([cargo_lock_at.x,cargo_lock_at.y,-3.95+spread*0.72])
                        rotate([180,0,0]) cargo_lock();
            }
        }
    }
    if (show_hardware && !exploded) color(steel_grey) {
        along_y(boom_pivot.x,-14,boom_pivot.z,3,28);
        arm_pose(angle) along_y(reach+tip_eye,-9.5,0,3,19);
    }
}

module print_piece(name) {
    if (name=="chassis") translate([0,0,-rear_axle_floor]) chassis();
    if (name=="cab") translate([0,0,cab_height]) rotate([180,0,0]) cab();
    if (name=="cab_glazing") cab_glazing();
    if (name=="boom") translate([0,0,5.9]) telescopic_boom();
    if (name=="extension") translate([0,0,beam_height/2]) sliding_extension();
    if (name=="spreader") translate([0,0,-catch_head_z]) spreader();
    if (name=="front_wheel") wheel(axles[0]);
    if (name=="rear_wheel") wheel(axles[1]);
    if (name=="front_hub") hub(axles[0]);
    if (name=="rear_hub") hub(axles[1]);
    if (name=="extension_pin") index_pin();
    if (name=="container_shell") translate([0,0,cargo_size.z]) rotate([180,0,0]) container_shell();
    if (name=="container_floor") container_floor();
    if (name=="container_panel") container_panel();
    if (name=="door_left" || name=="door_right")
        translate([0,0,-door_back]) rotate([90,0,0])
            container_door(name=="door_left" ? -1 : 1);
    if (name=="wordmark") wordmark();
    if (name=="cargo_lock") cargo_lock();
}

module layout() {
    color(body_red) {
        print_piece("chassis");
        translate([110,-2,0]) print_piece("cab");
    }
    color(frame_black) {
        translate([-37,45,0]) print_piece("boom");
        for (i=[0:3]) translate([-45+i*27,70,0]) print_piece("front_wheel");
        for (i=[0:1]) translate([73+i*26,70,0]) print_piece("rear_wheel");
    }
    color(glass_black) translate([110,17,0]) print_piece("cab_glazing");
    color(steel_grey) {
        translate([-42,99,0]) print_piece("extension");
        for (i=[0:1]) {
            translate([-35+i*18,119,0]) print_piece("front_hub");
            translate([4+i*18,119,0]) print_piece("rear_hub");
        }
    }
    color(spreader_yellow) {
        translate([100,110,0]) rotate([0,0,90]) print_piece("spreader");
        translate([103,131,0]) print_piece("extension_pin");
        translate([115,131,0]) print_piece("cargo_lock");
    }
    color(container_blue) {
        translate([-38,170,0]) print_piece("container_shell");
        translate([0,170,0]) print_piece("container_floor");
        for (i=[0:1]) translate([62,165+24*i,0]) print_piece("container_panel");
        translate([109,161,0]) print_piece("door_left");
        translate([120,161,0]) print_piece("door_right");
    }
    color(letter_white)
        for (i=[0:1]) translate([150,151+i*14,0]) print_piece("wordmark");
}

if (part=="assembled") reach_stacker();
if (part=="exploded") reach_stacker(true);
if (part=="layout") layout();
if (part=="cargo_open")
    translate([0,0,cargo_size.z-cargo_roof_z]) suspended_cargo();
print_piece(part);
