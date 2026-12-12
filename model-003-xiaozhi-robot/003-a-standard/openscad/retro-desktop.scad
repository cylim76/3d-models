use <../../../libraries/openscad/rounded_shell.scad>

// 003-A V0.2, concept dimensions in mm. Front is -Y.
part = "assembled"; // [assembled,exploded,layout,head,body]
base_size = [100,72,24];
wall = 2.4;
deck_t = 2.4;
head_size = [86,50,56];
head_y = 16;
screen_tilt = 8;
neck_y = 37;
neck_h = 19;
screen_window = [65,39]; // Placeholder for the visible area.
screen_module = [70,45,5];
s3_size = [52,26,10];
speaker_size = [36,12,16];
mic_size = [14,12,5];
dock_x = 19;
dock_pin = [9,6,1.6];
dock_gap = 0.3;
eps = 0.02;
$fn = 36;

function pin_x() = [base_size.x/2-dock_x,base_size.x/2+dock_x];

module centered_slot(x,y,z,w,d,h,r) {
    translate([x-w/2,y-d/2,z]) rounded_prism(w,d,h,r);
}

module chassis() {
    difference() {
        rounded_shell(base_size.x,base_size.y,base_size.z,wall,wall,5,1);
        // Speaker grille on the left, clear of the microphone.
        for (z=[6:3.4:19.6])
            translate([7,-eps,z]) rotate([-90,0,0])
                rounded_prism(39,1.35,wall+2*eps,0.65);
        // Temporary rear lead opening, to be set from the S3 PCB and cable.
        translate([76,base_size.y-wall-eps,5]) rotate([-90,0,0])
            translate([0,-8,0]) rounded_prism(14,8,wall+2*eps,1.5);
    }
}

module deck() {
    difference() {
        union() {
            rounded_prism(base_size.x,base_size.y,deck_t,5);
            // Four underside locator blocks for the concept lid.
            for (x=[wall+0.35,base_size.x-wall-0.35-7],
                 y=[7,base_size.y-14])
                translate([x,y,-1.2]) cube([7,7,1.2+eps]);
        }
        for (x=pin_x())
            centered_slot(x,neck_y,-eps,dock_pin.x+2*dock_gap,
                          dock_pin.y+2*dock_gap,deck_t+2*eps,1);
        centered_slot(base_size.x/2,neck_y,-eps,14,6,deck_t+2*eps,1);
        for (x=[79:3:85])
            translate([x,12,-eps]) cylinder(d=1.4,h=deck_t+2*eps);
    }
}

module monitor_profile(width,height,r,y,center_z) {
    translate([base_size.x/2-width/2,y,center_z-height/2])
        rotate([90,0,0]) rounded_prism(width,height,eps,r);
}

module monitor_shell() {
    difference() {
        union() {
            hull() {
                monitor_profile(head_size.x-4,head_size.z-3,8,0,head_size.z/2);
                monitor_profile(head_size.x,head_size.z,8,5,head_size.z/2);
                monitor_profile(head_size.x-2,head_size.z-1,7,17,head_size.z/2);
                monitor_profile(head_size.x-14,head_size.z-9,8,39,head_size.z/2);
                monitor_profile(head_size.x-28,head_size.z-16,8,head_size.y,head_size.z/2);
            }
        }
        // A tapered open rear cavity keeps material along the tapered walls.
        hull() {
            monitor_profile(screen_module.x+3,screen_module.y+2,4,4.1,head_size.z/2);
            monitor_profile(screen_module.x+3,screen_module.y+2,4,13,head_size.z/2);
            monitor_profile(head_size.x-21,head_size.z-16,6,38,head_size.z/2);
            monitor_profile(head_size.x-34,head_size.z-22,6,head_size.y+eps,head_size.z/2);
        }
        // Shaped bezel suggests the original CRT glass while accepting a flat screen.
        hull() {
            monitor_profile(screen_window.x+3,screen_window.y+3,6,-eps,head_size.z/2);
            monitor_profile(screen_window.x,screen_window.y,4,4.3,head_size.z/2);
        }
        centered_slot(base_size.x/2,21,-eps,13,7,7,1);
    }
}

module display_preview() {
    // Dark mock screen behind the window, drawn as a hardware envelope.
    color("#132835")
        translate([base_size.x/2-screen_module.x/2,4.4,(head_size.z-screen_module.y)/2])
            cube([screen_module.x,screen_module.z,screen_module.y]);
    for (x=[base_size.x/2-10,base_size.x/2+10])
        color("#56D9F1") translate([x-2.3,4.38,head_size.z/2-4])
            rotate([90,0,0]) rounded_prism(4.6,8,0.01,2);
}

module hardware_envelopes() {
    color("#2A887A") translate([43,41,wall+0.2]) cube(s3_size);
    color("#6F7175") translate([8.5,wall+0.4,4.2]) cube(speaker_size);
    color("#9B73B5") translate([75,7,base_size.z-6]) cube(mic_size);
}

color_body="#DDD0BC";
color_monitor="#E5DAC8";
module neck_profile(w,d,z) {
    translate([base_size.x/2,neck_y,z]) scale([w/2,d/2,1])
        cylinder(r=1,h=eps);
}

module monitor_stand() {
    difference() {
        union() {
            hull() {
                neck_profile(52,32,0);
                neck_profile(49,29,2.5);
                neck_profile(32,22,4.5);
            }
            // Curved wineglass-like waist built as a series of tangent transitions.
            for (profile=[
                [32,22,4.5,23,17,7.5],
                [23,17,7.5,18,14,11.5],
                [18,14,11.5,20,16,15.5],
                [20,16,15.5,31,20,neck_h],
                [31,20,neck_h,36,23,neck_h+2.2]
            ])
                hull() {
                    neck_profile(profile[0],profile[1],profile[2]);
                    neck_profile(profile[3],profile[4],profile[5]);
                }
            for (x=pin_x())
                centered_slot(x,neck_y,-dock_pin.z,dock_pin.x,dock_pin.y,
                              dock_pin.z+1,0.9);
        }
        centered_slot(base_size.x/2,neck_y,-eps,10,6,neck_h+2.3,1);
    }
}

module monitor_pose() {
    translate([0,head_y,neck_h+1.5]) rotate([-screen_tilt,0,0]) children();
}

module monitor(show_screen=false) {
    color(color_monitor) union() {
        monitor_stand();
        monitor_pose() monitor_shell();
    }
    if (show_screen) monitor_pose() display_preview();
}

if (part=="assembled") {
    color(color_body) chassis();
    color(color_body) translate([0,0,base_size.z+0.08]) deck();
    translate([0,0,base_size.z+deck_t+0.16]) monitor(true);
}
if (part=="exploded") {
    color(color_body) chassis();
    hardware_envelopes();
    color(color_body) translate([0,0,base_size.z+15]) deck();
    translate([0,0,base_size.z+deck_t+40]) monitor(true);
}
if (part=="layout") {
    color(color_body) chassis();
    color(color_body) translate([base_size.x+10,0,1.2]) deck();
    translate([0,base_size.y+10,dock_pin.z]) monitor();
}
if (part=="head") monitor();
if (part=="body") color(color_body) chassis();
