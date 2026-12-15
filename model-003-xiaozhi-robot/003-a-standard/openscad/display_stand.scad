// Fixed stand and removable screen interface for 003-A.
dock_wall = 4.2;
dock_step = 5;
dock_centers = [-8,8];
screen_dock_z = 26;
stand_center_y = 43;
stand_foot = [52,24.5,4.6];
stand_front_height = 6.4;
stand_joint_floor = 1.25;
stand_joint_gap = 0.18;
stand_joint_sizes = [[22,11],[30,16.1]];
stand_rise = 10;
stand_cable_d = 16;
stand_cable_lower_z = 19.5;
// Cubic control sections: [height, front/back centre, width, depth].
stand_neck_controls = [[4.4,1.5,31,17],[12.8,1.5,30,16],
                       [23.4,-4.7,28.8,13.5],[31.5,-12.1,27,9]];
stand_neck_steps = 18;
key_head = [11.4,8,2.2];
key_fit = 0.2;
stand_color = "#C5BBAA";
key_color = "#777166";

module screen_mount_slots() {
    for (dx=dock_centers) {
        x = base_size.x/2+dx;
        translate([x,head_size.y+eps,screen_dock_z-dock_step])
            rotate([90,0,0]) cylinder(d=7.8,h=dock_wall+2*eps);
        hull()
            for (z=[screen_dock_z-dock_step,screen_dock_z])
                translate([x,head_size.y+eps,z])
                    rotate([90,0,0]) cylinder(d=4.5,h=dock_wall+2*eps);
    }
    translate([base_size.x/2-2,head_size.y-0.9,screen_dock_z+9])
        cube([4,1.0,2.5]);
}

module fixed_screen_pose() {
    translate([0,-17.5,34+stand_rise]) rotate([-screen_tilt,0,0])
        translate([-base_size.x/2,-head_size.y,-screen_dock_z]) children();
}

module screen_support_fasteners() {
    translate([base_size.x/2,head_size.y,screen_dock_z]) {
        for (x=dock_centers) {
            translate([x,-dock_wall-0.28,0])
                rotate([-90,0,0]) cylinder(d=4,h=dock_wall+0.65);
            translate([x,-dock_wall-1.6,0])
                rotate([-90,0,0]) cylinder(d=7.2,h=1.45);
        }
        // Lift the tongue to release the screen from the two fixed studs.
        translate([-1.75,0.07,5.7])
            cube([3.5,1.15,6.7]);
        translate([-1.65,-0.74,9.35])
            cube([3.3,0.9,1.55]);
    }
}

module stand_neck_section(section) {
    z = section[0];
    y = section[1];
    centered_slot(0,y,z,section[2],section[3],2*eps,3.5);
}

function stand_neck_at(t) = let(u=1-t)
    u*u*u*stand_neck_controls[0]+3*u*u*t*stand_neck_controls[1]+
    3*u*t*t*stand_neck_controls[2]+t*t*t*stand_neck_controls[3]+
    [stand_rise*t,0,0,0];

module stand_curved_neck() {
    for (i=[0:stand_neck_steps-1]) hull() {
        stand_neck_section(stand_neck_at(i/stand_neck_steps));
        stand_neck_section(stand_neck_at((i+1)/stand_neck_steps));
    }
    // The upper section grows directly into the screen's mounting surface.
    hull() {
        stand_neck_section(stand_neck_at(1));
        fixed_screen_pose()
            translate([base_size.x/2-13,head_size.y+0.07,screen_dock_z-6])
                rounded_prism(26,3.5,12,1.35);
    }
}

module stand_base() {
    front = -stand_foot.y/2;
    shoulder = front+keyboard_track_depth+1.1;
    blend = stand_front_height-stand_foot.z;
    intersection() {
        centered_slot(0,0,0,stand_foot.x,stand_foot.y,stand_front_height,6);
        translate([-stand_foot.x/2,0,0]) rotate([90,0,90])
            linear_extrude(height=stand_foot.x)
                polygon([[front,0],[-front,0],[-front,stand_foot.z],
                         [shoulder+blend,stand_foot.z],[shoulder,stand_front_height],
                         [front,stand_front_height]]);
    }
}

module stand_track_insert() {
    translate([-stand_foot.x/2,-stand_foot.y/2,0])
        keyboard_track_insert(stand_foot.x)
            translate([stand_foot.x/2,stand_foot.y/2,0]) stand_base();
}

module stand_joint(socket=false) {
    gap = socket ? stand_joint_gap : 0;
    low = stand_joint_floor + (socket ? 0 : stand_joint_gap);
    hull() {
        centered_slot(0,stand_neck_controls[0][1],low,
                      stand_joint_sizes[0].x+2*gap,stand_joint_sizes[0].y+2*gap,eps,2);
        centered_slot(0,stand_neck_controls[0][1],stand_foot.z,
                      stand_joint_sizes[1].x+2*gap,stand_joint_sizes[1].y+2*gap,2*eps,2);
    }
}

module stand_neck() {
    difference() {
        union() {
            stand_joint();
            intersection() {
                union() {
                    stand_curved_neck();
                    fixed_screen_pose() screen_support_fasteners();
                }
                translate([-100,-100,stand_foot.z]) cube([200,200,100]);
            }
        }
        hull() for (z=[stand_cable_lower_z,stand_cable_lower_z+stand_rise])
            translate([0,-stand_foot.y,z]) rotate([-90,0,0])
                cylinder(d=stand_cable_d,h=2*stand_foot.y,$fn=96);
    }
}

module stand_neck_print_pose() {
    translate([0,0,-stand_joint_floor-stand_joint_gap]) stand_neck();
}

module fixed_stand(assembled=false,track_offset=0,neck_offset=0) {
    difference() {
        stand_base();
        stand_joint(socket=true);
        translate([-stand_foot.x/2,-stand_foot.y/2,0]) keyboard_track_pocket(stand_foot.x);
        for (x=[-dock_x,dock_x])
            centered_slot(x,neck_y-stand_center_y,-eps,
                          key_head.x+2*key_fit,key_head.y+2*key_fit,
                          key_head.z+key_fit+eps,1.2);
    }
    if (assembled) {
        color(keyboard_insert_color) translate([0,-track_offset,0]) stand_track_insert();
        color(stand_color) translate([0,0,neck_offset]) stand_neck();
    }
}

module stand_key() {
    centered_slot(0,0,0,key_head.x,key_head.y,key_head.z,1.0);
    centered_slot(0,0,-dock_pin.z,dock_pin.x,dock_pin.y,dock_pin.z+eps,0.8);
}

module screen_head(show_screen=false,bezel_pull=0) {
    color(color_monitor) monitor_shell();
    translate([0,-bezel_pull,0]) {
        color(color_monitor) screen_bezel();
        if (show_screen) display_preview();
    }
}

module display_mount(show_screen=false,spread=0) {
    translate([base_size.x/2,stand_center_y,0]) {
        for (x=[-dock_x,dock_x])
            color(key_color) translate([x,neck_y-stand_center_y,-6*spread]) stand_key();
        color(stand_color) fixed_stand(true,8*spread,11*spread);
        translate([0,-12*spread,24*spread]) fixed_screen_pose()
            screen_head(show_screen,8*spread);
    }
}

module standalone_display(keyboard_offset=0) {
    color(stand_color) fixed_stand(true);
    fixed_screen_pose() screen_head(true);
    keyboard_in_track(keyboard_offset,center_x=0,front_y=-stand_foot.y/2);
}

module display_print_layout() {
    translate([0,base_size.y+10,head_size.y])
        rotate([-90,0,0]) color(color_monitor) monitor_shell();
    translate([base_size.x,base_size.y+10,0])
        color(color_monitor) screen_bezel_print_pose();
    color(stand_color) translate([42,176,0]) fixed_stand();
    for (x=[87,106])
        color(key_color) translate([x,165,key_head.z]) rotate([180,0,0]) stand_key();
}
