// Millimetres. XY origin is the PCB's USB-end left corner in the reference photo.
part = "layout"; // [layout,assembled,exploded,base,lid,buttons]
board_w = 25;
board_l = 52;
total_l = 59;
board_t = 2;
below_pcb_center = 9;
above_pcb_center = 7;

usb_x = [5, 20];
usb_open_w = 11.2;
usb_z_bottom = -0.6; // Relative to the top of the PCB
usb_z_top = 4.8;

button_xy = [[7.8, 13.0], [18.0, 13.0]]; // BOOT, RESET; estimated from photo
switch_top = [2.5, 2.5]; // Switch cap heights above PCB; adjust after trial fit
switch_gap = 0.4;
antenna_under_offset = 0; // Antenna underside relative to PCB underside

wall = 2.2;
floor_t = 2;
lid_t = 2.4;
side_gap = 0.5;
front_gap = 0.5;
rear_gap = 0.6;
pin_clearance = 1.5;
top_clearance = 1.5;
lid_gap = 0.25;
lip_h = 1.2;
lip_t = 1.1;
button_d = 4.6;
button_hole_d = 5.2;
flange_d = 7;
flange_t = 1.2;
button_proud = 1.8;
eps = 0.02;
$fn = 40;

x0 = -side_gap - wall;
y0 = -front_gap - wall;
ow = board_w + 2 * (side_gap + wall);
ol = total_l + front_gap + rear_gap + 2 * wall;
pcb_mid = floor_t + pin_clearance + below_pcb_center;
pcb_bottom = pcb_mid - board_t / 2;
pcb_top = pcb_mid + board_t / 2;
rim_z = pcb_mid + above_pcb_center + top_clearance;
lip_w = ow - 2 * (wall + lid_gap);
lip_l = ol - 2 * (wall + lid_gap);

module base() {
    difference() {
        union() {
            difference() {
                translate([x0, y0, 0]) cube([ow, ol, rim_z]);
                translate([x0 + wall, y0 + wall, floor_t])
                    cube([ow - 2 * wall, ol - 2 * wall, rim_z]);
            }
            // Support the front edge between USB sockets, away from GPIO pins.
            translate([board_w / 2 - 2.5, -front_gap - eps, floor_t - eps])
                cube([5, front_gap + 2.5, pcb_bottom - floor_t + eps]);
            // Support the tip of the antenna. Tune height if the PCBs are stepped.
            translate([board_w / 2 - 3, total_l - 2, floor_t - eps])
                cube([6, rear_gap + 2 + eps,
                      pcb_bottom + antenna_under_offset - floor_t + eps]);
        }
        for (cx = usb_x)
            translate([cx - usb_open_w / 2, y0 - eps, pcb_top + usb_z_bottom])
                cube([usb_open_w, wall + 2 * eps, usb_z_top - usb_z_bottom]);
    }
}

module lid() {
    difference() {
        union() {
            translate([x0, y0, 0]) cube([ow, ol, lid_t]);
            translate([x0 + wall + lid_gap, y0 + wall + lid_gap, lid_t - eps])
                difference() {
                    cube([lip_w, lip_l, lip_h + eps]);
                    translate([lip_t, lip_t, -eps])
                        cube([lip_w - 2 * lip_t, lip_l - 2 * lip_t, lip_h + 3 * eps]);
                }
            // Restrain the PCB above the support between the USB sockets.
            translate([board_w / 2 - 1.1, 0.2, lid_t - eps])
                cube([2.2, 1.5, rim_z - pcb_top - 0.35 + eps]);
        }
        for (xy = button_xy)
            translate([xy[0], xy[1], -eps])
                cylinder(d = button_hole_d, h = lid_t + 2 * eps);
    }
}

function stem_l(i) = rim_z - pcb_top - switch_top[i] - switch_gap - flange_t;

module printable_button(i) {
    // Print head-down. Taper into the flange so the overhang is self-supporting.
    head_h = lid_t + button_proud;
    bevel_h = (flange_d - button_d) / 2;
    stem_print_l = stem_l(i) - bevel_h;
    // The taper starts at the lid's inner face in the nominal assembly.
    assert(stem_print_l > 0, "Switch is too tall for the current button geometry");
    union() {
        cylinder(d = button_d, h = head_h);
        translate([0, 0, head_h - eps])
            cylinder(d1 = button_d, d2 = flange_d, h = bevel_h + eps);
        translate([0, 0, head_h + bevel_h - eps])
            cylinder(d = flange_d, h = flange_t + eps);
        translate([0, 0, head_h + bevel_h + flange_t - eps])
            cylinder(d = 3.3, h = stem_print_l + eps);
    }
}

module buttons() {
    for (i = [0:1])
        translate([i * 10, 0, 0]) printable_button(i);
}

if (part == "base") base();
if (part == "lid") lid();
if (part == "buttons") buttons();
if (part == "layout") {
    base();
    translate([ow + 6, 0, 0]) lid();
    translate([ow * 2 + 8, 4, 0]) buttons();
}
if (part == "assembled") {
    base();
    color("silver") translate([0, 0, rim_z + lid_t]) mirror([0, 0, 1]) lid();
    for (i = [0:1])
        color("orange")
            translate([button_xy[i][0], button_xy[i][1], rim_z + lid_t + button_proud])
                mirror([0, 0, 1]) printable_button(i);
}

// Preview only: retain physical geometry, separate the existing components.
if (part == "exploded") {
    base();
    color("silver") translate([0, 0, rim_z + lid_t + 15]) mirror([0,0,1]) lid();
    for (i = [0:1])
        color("orange") translate([button_xy[i][0], button_xy[i][1], rim_z + lid_t + button_proud + 26])
            mirror([0,0,1]) printable_button(i);
}
