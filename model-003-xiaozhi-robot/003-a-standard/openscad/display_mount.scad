// Parameters and helpers for the printed two-axis display mount.
swivel_y = 43;
yaw_limit = 25;
swivel_base_h = 4.5;
swivel_gap = 0.25;
hinge_height = 35.5;
head_pivot_y = head_size.y+18;
head_pivot_z = 26;
pitch_step = 7.5;
pitch_min = -7.5;
pitch_max = 22.5;
dock_wall = 4.2;
dock_step = 5;
dock_centers = [-8,8];
disk_half = 3.5;
disk_r = 10.2;
journal_r = 2.85;
journal_end = 10.0;
guide_r = journal_r+0.25;
tooth_h = 0.52;
pitch_face = 4.2;
unlock_travel = 1.45;
pitch_shim_t = 1.40;
right_ear_inner = 7.8;
ear_outer = 12.4;
gear_color = "#387D78";
slider_color = "#C89949";
keeper_color = "#CB745D";

module axis_x(x, length, d) {
    translate([x,0,0]) rotate([0,90,0]) cylinder(d=d,h=length);
}

module screen_mount_slots() {
    for (dx=dock_centers) {
        x = base_size.x/2+dx;
        translate([x,head_size.y+eps,head_pivot_z-dock_step])
            rotate([90,0,0]) cylinder(d=7.8,h=dock_wall+2*eps);
        hull()
            for (z=[head_pivot_z-dock_step,head_pivot_z])
                translate([x,head_size.y+eps,z])
                    rotate([90,0,0]) cylinder(d=4.5,h=dock_wall+2*eps);
    }
    translate([base_size.x/2-2,head_size.y-0.9,head_pivot_z+9])
        cube([4,1.0,2.5]);
}

module radial_face_teeth(phase=0) {
    // Annular face serrations. The rim stays cylindrical.
    for (a=[phase:pitch_step:360-pitch_step+phase])
        rotate([a,0,0])
            hull()
                for (level=[[-eps,2.0],[tooth_h-eps,1.15]])
                    translate([level.x,0,0]) rotate([0,90,0])
                        linear_extrude(height=eps)
                            polygon([for (p=[[7.3,-level.y],[10,-level.y],
                                             [10,level.y],[7.3,level.y]])
                                [-p.x*sin(p.y),p.x*cos(p.y)]]);
}

module tilt_disk() {
    axis_x(-disk_half,2*disk_half,2*disk_r);
    axis_x(-journal_end,2*journal_end,2*journal_r);
    translate([disk_half,0,0]) radial_face_teeth();
    mirror([1,0,0]) translate([disk_half,0,0]) radial_face_teeth();
    translate([0,-5.45,0]) axis_x(-4.76,4.76-disk_half+eps,1.55);
}

module screen_connector() {
    translate([base_size.x/2,head_pivot_y,head_pivot_z]) {
        tilt_disk();
        panel_y = head_size.y-head_pivot_y;
        translate([-13,panel_y+0.07,-6])
            cube([26,2.3,12]);
        hull() {
            translate([-disk_half,panel_y+2,-4.5]) cube([2*disk_half,eps,9]);
            translate([-disk_half,-6.5,-6]) cube([2*disk_half,eps,12]);
        }
        for (x=dock_centers) {
            translate([x,panel_y-dock_wall-0.28,0])
                rotate([-90,0,0]) cylinder(d=4,h=dock_wall+0.50);
            translate([x,panel_y-dock_wall-1.6,0])
                rotate([-90,0,0]) cylinder(d=7.2,h=1.45);
        }
        // Lift the top tongue slightly to slide the screen back off its shoe.
        translate([-1.75,panel_y+0.07,5.7])
            cube([3.5,1.15,6.7]);
        translate([-1.65,panel_y-0.74,9.35])
            cube([3.3,0.9,1.55]);
    }
}

module top_entry(x,length) {
    axis_x(x,length,2*guide_r);
    translate([x,-guide_r,0])
        cube([length,2*guide_r,15]);
}

module pitch_fork() {
    difference() {
        union() {
            translate([-ear_outer,-11.1,-11.8])
                cube([ear_outer-pitch_face,23,24.2]);
            translate([right_ear_inner,-11.1,-11.8])
                cube([ear_outer-right_ear_inner,23,24.2]);
            // This back bridge keeps the ears rigid during adjustment.
            translate([-ear_outer,10.75,-11.8])
                cube([2*ear_outer,5,9.3]);
            translate([-pitch_face,0,0])
                radial_face_teeth(pitch_step/2);
            // The right cheek's tail slides across this rear guide.
            translate([4,11.7,-3.1]) cube([5.6,4.05,5.15]);
        }
        top_entry(-ear_outer-eps,ear_outer-pitch_face+tooth_h+2*eps);
        top_entry(right_ear_inner-eps,ear_outer-right_ear_inner+2*eps);
        for (a=[pitch_min:2.5:pitch_max-2.5])
            hull()
                for (b=[a,a+2.5])
                    rotate([-b,0,0])
                        translate([0,-5.45,0])
                            axis_x(-4.95,0.75+eps,1.95);
        translate([-ear_outer-eps,-5.65,5.2])
            cube([ear_outer-pitch_face+0.11,11.3,2.35]);
        translate([3.9,11.5,-2.1]) cube([5.8,2.95,3.55]);
    }
}

module pitch_rosette() {
    difference() {
        union() {
            axis_x(pitch_face,2.05,2*disk_r+0.3);
            translate([pitch_face,-0.1,-1.8])
                cube([2.05,14.3,3.0]);
            translate([pitch_face,0,0]) mirror([1,0,0])
                radial_face_teeth(pitch_step/2);
        }
        top_entry(pitch_face-tooth_h-eps,2.05+tooth_h+2*eps);
    }
}

module pitch_shim() {
    x = right_ear_inner-pitch_shim_t-0.03;
    difference() {
        union() {
            translate([x,-8.3,-5]) cube([pitch_shim_t,16.6,17.6]);
            translate([x-0.4,4.8,12.48]) cube([2.2,4.2,3.1]);
        }
        axis_x(x-eps,pitch_shim_t+2*eps,2*guide_r+0.4);
        translate([x-eps,-guide_r-0.2,-5-eps])
            cube([pitch_shim_t+2*eps,2*guide_r+0.4,5+eps]);
    }
}

module axle_keeper() {
    translate([-ear_outer-0.7,-5.45,5.42]) cube([8.0,10.9,1.9]);
    translate([-ear_outer-2.1,-4.4,5.05]) cube([1.65,8.8,2.7]);
}

module stop_track() {
    for (a=[-yaw_limit:5:yaw_limit-5])
        hull()
            for (b=[a,a+5])
                rotate([0,0,b])
                    translate([0,10.2,swivel_base_h-1.32])
                        cylinder(d=3.05,h=1.32+eps);
}

module swivel_base() {
    difference() {
        union() {
            hull() {
                cylinder(d=25.8,h=swivel_base_h);
                for (x=[-dock_x,dock_x])
                    translate([x,neck_y-swivel_y,0])
                        cylinder(d=10.9,h=swivel_base_h);
            }
            for (x=[-dock_x,dock_x])
                centered_slot(x,neck_y-swivel_y,-dock_pin.z,dock_pin.x,dock_pin.y,
                              dock_pin.z+eps,0.9);
        }
        translate([0,0,-eps]) cylinder(d=8.5,h=swivel_base_h+2*eps);
        translate([0,0,-eps]) cylinder(d=14,h=2.02);
        stop_track();
    }
}

module swivel_stem() {
    // Shaft and end flange leave an annular recess for the underside clip.
    translate([0,0,-2.88]) cylinder(d=8.0,h=2.9);
    translate([0,0,-4.08]) cylinder(d=6.05,h=1.22);
    translate([0,0,-4.56]) cylinder(d1=7.45,d2=8.0,h=0.49);
}

module swivel_clip() {
    difference() {
        cylinder(d=12.45,h=1.05);
        translate([0,0,-eps]) cylinder(d=6.25,h=1.05+2*eps);
        translate([-2.95,-7,-eps]) cube([5.9,7,1.05+2*eps]);
    }
}

module neck_profile(w,d,z) {
    translate([0,0,z]) scale([w/2,d/2,1]) cylinder(r=1,h=eps);
}

module rotating_stand() {
    z0 = swivel_base_h+swivel_gap;
    translate([0,0,z0]) {
        cylinder(d=25.3,h=3.0);
        swivel_stem();
        translate([0,10.2,-1.1]) cylinder(d=2.35,h=1.12);
    }
    hull() {
        neck_profile(25.3,25.3,z0+2.7);
        neck_profile(19,15,14.5);
        translate([-ear_outer,-8,hinge_height-11.4]) cube([2*ear_outer,19,eps]);
    }
    translate([0,0,hinge_height]) pitch_fork();
}

module head_pose(tilt=screen_tilt) {
    rotate([-tilt,0,0]) translate([-base_size.x/2,-head_pivot_y,-head_pivot_z])
        children();
}

module screen_head(show_screen=false,bezel_pull=0,adapter=true) {
    color(color_monitor) monitor_shell();
    if (adapter) color(gear_color) screen_connector();
    translate([0,-bezel_pull,0]) {
        color(color_monitor) screen_bezel();
        if (show_screen) display_preview();
    }
}

module display_mount(show_screen=false,spread=0,show_head=true) {
    translate([base_size.x/2,swivel_y,0]) {
        color(color_body) swivel_base();
        color(keeper_color) translate([0,0,0.7-5*spread]) swivel_clip();
        rotate([0,0,screen_yaw]) translate([0,0,8*spread]) {
            color(color_monitor) rotating_stand();
            translate([0,0,hinge_height]) {
                color(slider_color) translate([12*spread,0,0]) pitch_rosette();
                color(keeper_color) translate([21*spread,0,11*spread]) pitch_shim();
                color(keeper_color) translate([-9*spread,0,0]) axle_keeper();
                if (show_head)
                    translate([0,0,19*spread]) head_pose(spread ? 0 : screen_tilt)
                        screen_head(show_screen,8*spread);
                else
                    translate([0,0,19*spread]) head_pose(spread ? 0 : screen_tilt)
                        color(gear_color) screen_connector();
            }
        }
    }
}

module display_print_layout() {
    translate([0,base_size.y+10,head_size.y])
        rotate([-90,0,0]) color(color_monitor) monitor_shell();
    translate([base_size.x,base_size.y+10+head_size.z,0])
        rotate([90,0,0]) color(color_monitor) screen_bezel();
    translate([24,169,dock_pin.z]) color(color_body) swivel_base();
    translate([80,183,4.56-swivel_base_h-swivel_gap])
        color(color_monitor) rotating_stand();
    translate([111,170,10.2]) rotate([0,0,90])
        translate([-base_size.x/2,-head_pivot_y,-head_pivot_z])
            color(gear_color) screen_connector();
    translate([156,180,pitch_face+2.05]) rotate([0,90,0])
        color(slider_color) pitch_rosette();
    translate([185,180,right_ear_inner-pitch_shim_t-0.43+2.2]) rotate([0,90,0])
        color(keeper_color) pitch_shim();
    translate([205,205,-5.05]) color(keeper_color) axle_keeper();
    translate([201,165,0]) color(keeper_color) swivel_clip();
}
