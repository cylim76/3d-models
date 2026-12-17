use <../../../libraries/openscad/screw_mount.scad>

part = "assembled"; // [assembled,slide,exploded,layout,base,lid]

// PCB top view per DC-A566B-V02, p. 9. Origin: lower-left PCB corner.
// The I/O face is at +Y. All dimensions in mm.
pcb_size = [120, 90, 1.6];
pcb_holes = [[10,12], [110,12], [10,73], [110,73]];
pcb_hole_d = 3.8;
back_height = 3;
front_height = 8;

wall = 2.4;
floor_t = 2.4;
lid_t = 2.4;
standoff_h = back_height + 2;
roof_clearance = 3.5;
corner_r = 2.5;
boss_d = 7;
pilot_d = 2.7; // M3 plastic pilot. Check on the actual print before assembly.
slide_gap = 0.25;
slide_depth = 1.15;
slide_land = 0.30;
slide_back_setback = 0.8;
slide_stop_inset = 0.8;
slide_grip_d = 16;
slide_grip_depth = 3;
show_vents = true;
vent_size = [40, 2];
vent_rows = 12;
vent_pitch = 4;
vent_web = 10; // Solid strip between the columns, centred on the RK3566 PCB.

bay_w = 35;       // Width clear of the divider, before lid tabs.
divider_t = 2;
divider_h = 8;
wire_gap = [36, 58]; // Along Y; leaves a floor-level opening for the harness.
esp32_size = [25, 59, 16]; // Measured total envelope, including pins and antenna.
esp32_y = 32;             // Long axis along Y; blank RXB6 area at the -Y end.
antenna_hole_d = 6.5;     // Trial clearance for an SMA bulkhead.
antenna_from_blank_end = 20;
antenna_from_io_end = 30;

// Inner cavity limits. Extra space on the right for the edge header,
// and behind the PCB for the external connectors shown in the drawing.
cavity_min = [-0.8, -0.8];
divider_x = pcb_size.x + 4;
bay_x = divider_x + divider_t;
cavity_max = [bay_x + bay_w, pcb_size.y + 2.8];
outer_min = cavity_min - [wall, wall];
outer_max = cavity_max + [wall, wall];
vent_columns = [for (side = [-1, 1])
    (pcb_size.x + side*(vent_size.x + vent_web))/2];
vent_first_y = (pcb_size.y - (vent_rows-1)*vent_pitch)/2;
pcb_top = floor_t + standoff_h + pcb_size.z;
rim_z = pcb_top + front_height + roof_clearance;
lid_z = rim_z + lid_t;
cover_back_y = outer_min.y + slide_back_setback;
channel_entry_y = outer_min.y + corner_r + 0.2;
channel_end_y = cavity_max.y - slide_stop_inset;
cover_front_y = channel_end_y - slide_gap;
eps = 0.02;
$fn = 36;

// Rectangular ports: [center X from PCB left in top view, width, Z bottom, Z top].
// The USB pair uses a 2.4 mm edge gap around its original X and Z midpoint.
ports = [
    [8.95,  14.5, 0.05, 7.05], // USB1
    [25.85, 14.5, 0.05, 7.05], // USB2
    [45,    15.0,  0, 2.2], // TF above PCB, 4.15 mm from HDMI
    [44.5,  16.0, -pcb_size.z - 2.0, -pcb_size.z], // USIM below PCB, same HDMI-side edge
    [64.15, 15.0,  0.6, 6.3], // HDMI: 4.15 mm gap to the audio connector body
    [93.75, 16.5, -4.3, 7.2], // RJ45: 6 mm gap to the DC opening
    [113.1, 10.2,  0.7, 9.1]  // DC: near edge X = 108, height = 8.4
];
audio_x = 79;    // 3.3 mm gap from the edge of the 6.4 mm connector body to RJ45.
audio_z = 2.45; // Previous opening center above PCB top, pending measurement.
audio_d = 5;

// Measured from the +X PCB edge when facing the -Y connector row.
rear_row_inset = 1.7;
rear_row_width = 107;
rear_side_insert_inset = 12; // Estimated from the photo, after the top-entry socket.
rear_connector_height = 5;
rear_window_clearance = 0.5;
side_slot_size = [65, 5];
side_slot_back_inset = 16; // Right edge of slot from the rear PCB edge, in +Y.

assert(pilot_d < pcb_hole_d && boss_d > pcb_hole_d);
assert(slide_depth < wall && slide_land + slide_depth + slide_gap < lid_t);
assert(rim_z - slide_gap > pcb_top + max([for (p = ports) p[3]]));
assert(bay_w >= esp32_size.x);
assert(esp32_y >= cavity_min.y + corner_r &&
       esp32_y + esp32_size.y <= cavity_max.y - 0.7);
assert(rim_z - floor_t >= esp32_size.z + 1.5);
assert(cavity_min.y < wire_gap[0] && wire_gap[0] < wire_gap[1] &&
       wire_gap[1] < cavity_max.y);
assert(part == "assembled" || part == "slide" || part == "exploded" || part == "layout" ||
       part == "base" || part == "lid");

module footprint(lo, hi, r, h) {
    linear_extrude(height = h)
        translate(lo + [r,r])
            offset(r = r) square(hi - lo - [2*r,2*r]);
}

module bay_divider() {
    for (span = [[cavity_min.y, wire_gap[0]], [wire_gap[1], cavity_max.y]])
        translate([divider_x, span[0] - eps, floor_t - eps])
            cube([divider_t, span[1] - span[0] + 2*eps, divider_h + eps]);
}

module bay_antenna_holes() {
    z = (floor_t + rim_z) / 2;
    for (y = [outer_min.y + antenna_from_blank_end, outer_max.y - antenna_from_io_end])
        translate([outer_max.x + eps, y, z])
            rotate([0,-90,0])
                cylinder(d = antenna_hole_d, h = wall + 2*eps);
    translate([bay_x + bay_w/2, outer_min.y - eps, z])
        rotate([-90,0,0])
            cylinder(d = antenna_hole_d, h = wall + 2*eps);
}

module rear_connector_window() {
    x_min = pcb_size.x - rear_row_inset - rear_row_width - rear_window_clearance;
    x_max = pcb_size.x - rear_side_insert_inset + rear_window_clearance;
    z_min = pcb_top - rear_window_clearance;

    translate([x_min, cavity_min.y + eps, z_min])
        rotate([90,0,0])
            footprint([0,0], [x_max - x_min, rear_connector_height + 2*rear_window_clearance],
                      1, wall + 2*eps);
}

// The first end's centre is the local origin. The second lies along +X.
module capsule_profile(size) {
    hull()
        for (x = [0, size.x - size.y])
            translate([x,0]) circle(d = size.y);
}

module side_connector_slot() {
    end_r = side_slot_size.y/2;
    translate([outer_min.x - eps, side_slot_back_inset + end_r, pcb_top + end_r])
        rotate([90,0,90])
            linear_extrude(height = wall + 2*eps)
                capsule_profile(side_slot_size);
}

// Both panels use the same XY pattern. The cover is flipped only along Z.
module panel_vents(thickness) {
    end_offset = (vent_size.x-vent_size.y)/2;
    radius = vent_size.y/2;
    margin = wall/2;
    assert(vent_size.x > vent_size.y && vent_rows >= 1);
    assert(vent_pitch-vent_size.y >= margin && vent_web >= margin);
    assert(vent_columns[0]-vent_size.x/2 >= cavity_min.x+margin);
    assert(vent_columns[1]+vent_size.x/2 <= divider_x-margin);
    assert(vent_first_y-radius >= max(cavity_min.y,cover_back_y+slide_grip_depth)+margin);
    assert(vent_first_y+(vent_rows-1)*vent_pitch+radius <= cover_front_y-margin);

    for (x = vent_columns, row = [0:vent_rows-1]) {
        y = vent_first_y+row*vent_pitch;
        for (hole = pcb_holes)
            assert(norm([max(0, abs(x-hole.x)-end_offset), y-hole.y])
                   >= boss_d/2+radius+margin, "Floor vent too close to a mounting post");
        translate([x-end_offset,y,-eps])
            linear_extrude(height = thickness+2*eps)
                capsule_profile(vent_size);
    }
}

// Installed cross section. Each 45 degree face is printable in the respective
// flat build orientation. The wider underside retains the cover vertically.
module slide_prism(back, front, groove = false) {
    clearance = groove ? slide_gap : 0;
    left = cavity_min.x + slide_gap - clearance;
    right = cavity_max.x - slide_gap + clearance;
    bottom = rim_z - clearance;
    land_top = rim_z + slide_land + clearance;
    ramp_top = land_top + slide_depth;
    top = lid_z + (groove ? eps : 0);
    translate([0, front, 0])
        rotate([90,0,0])
            linear_extrude(height = front-back)
                polygon([[left-slide_depth,bottom], [right+slide_depth,bottom],
                         [right+slide_depth,land_top], [right,ramp_top],
                         [right,top], [left,top], [left,ramp_top],
                         [left-slide_depth,land_top]]);
}

module base() {
    difference() {
        union() {
            difference() {
                footprint(outer_min, outer_max, corner_r, lid_z);
                translate([0,0,floor_t])
                    footprint(cavity_min, cavity_max, 0.7, rim_z - slide_gap - floor_t + eps);
                slide_prism(outer_min.y - eps, channel_end_y, groove = true);
                // Open the rear mouth past the rounded corners to guide the lid in.
                translate([outer_min.x-eps, outer_min.y-eps, rim_z-2*slide_gap])
                    cube([outer_max.x-outer_min.x+2*eps, channel_entry_y-outer_min.y+eps,
                          lid_t+2*slide_gap+eps]);
            }
            bay_divider();
            // The pilot holes stop at the floor.
            for (p = pcb_holes)
                translate([p.x,p.y,floor_t - eps])
                    screw_mount(standoff_h + eps, boss_d, pilot_d);
        }
        for (p = ports)
            translate([p[0] - p[1]/2, cavity_max.y - eps, pcb_top + p[2]])
                cube([p[1], wall + 2*eps, p[3] - p[2]]);
        translate([audio_x, cavity_max.y - eps, pcb_top + audio_z])
            rotate([-90,0,0])
                cylinder(d = audio_d, h = wall + 2*eps);
        bay_antenna_holes();
        rear_connector_window();
        side_connector_slot();
        if (show_vents) panel_vents(floor_t);
    }
}

module lid() {
    // Print with the exterior face on the bed.
    difference() {
        translate([0,0,lid_z]) mirror([0,0,1])
            slide_prism(cover_back_y, cover_front_y);
        translate([(cavity_min.x+cavity_max.x)/2,
                   cover_back_y - slide_grip_d/2 + slide_grip_depth, -eps])
            cylinder(d = slide_grip_d, h = lid_t + 2*eps);
        if (show_vents) panel_vents(lid_t);
    }
}

module fit_lid(lift = 0, withdrawal = 0) {
    translate([0,-withdrawal,lid_z+lift]) mirror([0,0,1]) lid();
}

if (part == "base" || part == "layout" || part == "assembled" || part == "slide" || part == "exploded")
    color("steelblue") base();
if (part == "lid") lid();
if (part == "layout") translate([outer_max.x - outer_min.x + 8,0,0]) lid();
if (part == "assembled") color("lightgray") fit_lid();
if (part == "slide") color("lightgray") fit_lid(withdrawal = 30);
if (part == "exploded") color("lightgray") fit_lid(27);
