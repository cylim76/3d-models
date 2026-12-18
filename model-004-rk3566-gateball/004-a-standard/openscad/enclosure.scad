use <../../../libraries/openscad/screw_mount.scad>
use <../../../libraries/openscad/model_label.scad>

part = "assembled"; // [assembled,slide,exploded,layout,base,lid]

// PCB top view per DC-A566B-V02, p. 9. Origin: lower-left PCB corner.
// The I/O face is at +Y. All dimensions in mm.
pcb_size = [120, 90, 1.6];
pcb_holes = [[10,12], [110,12], [10,73], [110,73]];
pcb_hole_d = 3.8;
standoff_shift_y = 3.4; // Toward the main I/O wall.
standoff_centres = [for (hole = pcb_holes) hole + [0,standoff_shift_y]];
back_height = 3;
front_height = 8;

wall = 2.4;
floor_t = 2.4;
lid_t = 2.4;
standoff_h = back_height + 2;
roof_clearance = 3.5;
corner_r = 2.5;
cavity_corner_r = 0.7;
boss_d = 7;
pilot_d = 2.7; // M3 plastic pilot. Check on the actual print before assembly.
slide_gap = 0.25;
slide_ramp_inset = 0.24;
slide_depth = 1.15;
slide_land = 0.30;
slide_back_setback = 0.8;
slide_stop_inset = 0.8;
slide_grip_d = 16;
slide_grip_depth = 3;
lid_bump_r = 2;
lid_bump_pitch = 40;
front_support_size = [3, 4, 3]; // X width, Y depth, Z height of the block.
front_support_round = 0.6;
front_support_clearance = 0.1;
show_vents = true;
vent_size = [40, 2];
vent_rows = 12;
vent_pitch = 4;
vent_web = 10; // Solid strip between the columns, centred on the RK3566 PCB.
brand = "LUCAS DESIGN";
model_version = "M004-A V0.7";
label_depth = 0.4;

bay_w = 35;       // Width clear of the divider, before lid tabs.
divider_t = 2;
divider_h = 8;
wire_gap = [36, 58]; // Along Y; leaves a floor-level opening for the harness.
esp32_size = [25, 59, 16]; // Measured total envelope, including pins and antenna.
esp32_support_inset = [4, 15]; // From the divider and rear inner wall to the first centre.
esp32_support_pitch = [23.5, 50.5];
esp32_support_d = 5;
esp32_support_h = 9;
esp32_pilot_d = 2.4; // For M2.6 plastic self-tapping screws.
esp32_pilot_depth = 4.5;
antenna_hole_d = 7.1;     // Trial clearance for an SMA bulkhead.
antenna_from_blank_end = 10;
antenna_from_io_end = 14;

// The rear wall moves toward +Y. The cover and rail entry use the same rear edge.
rear_wall_shift = 2.9;
cavity_min = [-0.8, -0.8 + rear_wall_shift];
divider_x = pcb_size.x + 4;
bay_x = divider_x + divider_t;
cavity_max = [bay_x + bay_w, pcb_size.y + 2.8];
esp32_support_origin = [bay_x,cavity_min.y]+esp32_support_inset;
esp32_min = esp32_support_origin+(esp32_support_pitch-[esp32_size.x,esp32_size.y])/2;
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
lid_bump_y = cover_front_y-7;
lid_bump_columns = [for (i = [0:3]) (cavity_min.x+cavity_max.x)/2+(i-1.5)*lid_bump_pitch];
eps = 0.02;
$fn = 36;

// Rectangular ports: [center X from PCB left in top view, width, Z bottom, Z top].
// Dimensions include the clearance added to all ports except the DC port.
hdmi_port = [64.05, 16.0, 0.1, 6.8];
rj45_port = [93.60, 17.5, -4.8, 7.7];
dc_port = [113.1, 10.2, -0.8, 7.6];
ports = [
    [8.95,  15.5, -0.45, 7.55], // USB1
    [25.85, 15.5, -0.45, 7.55], // USB2
    [45,    17.0, -0.5, 2.7], // TF with extra clearance on both X edges
    [44.5,  17.0, -pcb_size.z - 2.5, -pcb_size.z + 0.5], // USIM below PCB
    hdmi_port, rj45_port, dc_port
];
audio_x = 79;
audio_z = 2.45; // Previous opening center above PCB top, pending measurement.
audio_d = 6;
io_recess_margin = 1;
io_recess_extra_side = 1.5; // Extra lateral clearance for the shifted PCB.
io_skin_t = 0.8;
front_support_gaps = [
    [hdmi_port.x+hdmi_port.y/2, audio_x-audio_d/2],
    [rj45_port.x+rj45_port.y/2, dc_port.x-dc_port.y/2]
];

// Measured from the +X PCB edge when facing the -Y connector row.
rear_row_inset = 1.7;
rear_row_width = 107;
rear_side_insert_inset = 12; // Estimated from the photo, after the top-entry socket.
rear_connector_height = 5;
rear_window_clearance = 0.5;
side_slot_size = [74, 6];
side_slot_back_y = 7; // Rear edge in the original PCB coordinate system.

assert(pilot_d < pcb_hole_d && boss_d > pcb_hole_d);
assert(slide_depth < wall && slide_land + slide_depth + slide_gap < lid_t);
assert(slide_ramp_inset >= 0 && slide_ramp_inset < slide_land+slide_gap);
assert(rim_z - slide_gap > pcb_top + max([for (p = ports) p[3]]));
assert(esp32_min.x >= bay_x && esp32_min.x+esp32_size.x <= cavity_max.x);
assert(esp32_min.y >= cavity_min.y+corner_r && esp32_min.y+esp32_size.y <= cavity_max.y-0.7);
assert(rim_z - floor_t >= esp32_size.z + 1.5);
assert(floor_t+esp32_support_h < rim_z);
assert(esp32_pilot_d > 0 && esp32_pilot_d < esp32_support_d);
assert(esp32_pilot_depth > 0 && esp32_pilot_depth < esp32_support_h);
assert(cavity_min.y < wire_gap[0] && wire_gap[0] < wire_gap[1] &&
       wire_gap[1] < cavity_max.y);
assert(part == "assembled" || part == "slide" || part == "exploded" || part == "layout" ||
       part == "base" || part == "lid");

module footprint_outline(lo, hi, r) {
    translate(lo + [r,r])
        offset(r = r) square(hi - lo - [2*r,2*r]);
}

module footprint(lo, hi, r, h) {
    linear_extrude(height = h)
        footprint_outline(lo, hi, r);
}

module bay_divider() {
    for (span = [[cavity_min.y, wire_gap[0]], [wire_gap[1], cavity_max.y]])
        translate([divider_x, span[0] - eps, floor_t - eps])
            cube([divider_t, span[1] - span[0] + 2*eps, divider_h + eps]);
}

module esp32_supports() {
    for (dx = [0,esp32_support_pitch.x], dy = [0,esp32_support_pitch.y])
        translate([esp32_support_origin.x+dx,esp32_support_origin.y+dy,floor_t-eps])
            difference() {
                cylinder(d = esp32_support_d, h = esp32_support_h+eps);
                translate([0,0,esp32_support_h+eps-esp32_pilot_depth])
                    cylinder(d = esp32_pilot_d, h = esp32_pilot_depth+eps);
            }
}

module enclosure_mark(piece, z) {
    // Read from the main I/O side, over the bay clear of the ESP32 footprint.
    translate([bay_x+bay_w/2,cover_front_y-13,z])
        rotate([0,0,180])
            model_label(brand,model_version,piece,
                        size = 3, depth = label_depth, detail_size = 2.3, stroke = 0.08);
}

module io_wall_recesses() {
    side_margin = io_recess_margin+io_recess_extra_side;
    left = min(min([for (p = ports) p[0]-p[1]/2]), audio_x-audio_d/2)-side_margin;
    right = max(max([for (p = ports) p[0]+p[1]/2]), audio_x+audio_d/2)+side_margin;
    bottom = pcb_top + min(min([for (p = ports) p[2]]), audio_z-audio_d/2)-io_recess_margin;
    top = pcb_top + max(max([for (p = ports) p[3]]), audio_z+audio_d/2)+io_recess_margin;

    assert(io_skin_t > 0 && io_skin_t < wall);
    assert(left > outer_min.x+io_skin_t && right < divider_x);
    assert(bottom > floor_t && top < rim_z-slide_gap);
    intersection() {
        union() {
            translate([left,cavity_max.y-eps,bottom])
                cube([right-left,wall+2*eps,top-bottom]);
            translate([outer_min.x-eps,outer_min.y-eps,bottom]) {
                // Right wall when facing the main I/O, and the rear wall.
                // Continue into the inner corner radius to join the three cuts.
                cube([wall+cavity_corner_r+2*eps,outer_max.y-outer_min.y+2*eps,top-bottom]);
                cube([outer_max.x-outer_min.x+2*eps,wall+2*eps,top-bottom]);
            }
        }
        // Follow the inset of the exterior through the rounded corner as well.
        translate([0,0,bottom-eps])
            linear_extrude(height = top-bottom+2*eps)
                offset(delta = -io_skin_t)
                    footprint_outline(outer_min,outer_max,corner_r);
    }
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
    translate([outer_min.x - eps, side_slot_back_y + end_r, pcb_top + end_r])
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
        for (hole = standoff_centres)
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
    inset = groove ? slide_ramp_inset : 0;
    left = cavity_min.x + slide_gap - clearance;
    right = cavity_max.x - slide_gap + clearance;
    bottom = rim_z - clearance;
    // On a 45-degree face, moving its line inward in X lowers its
    // intersections with the vertical lands by the same distance.
    land_top = rim_z + slide_land + clearance - inset;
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

module front_lid_supports() {
    root_y = outer_max.y-io_skin_t;
    tip_y = root_y-front_support_size.y;
    top_z = rim_z-front_support_clearance;
    shoulder_z = top_z-front_support_size.z;
    r = front_support_round;
    profile = concat(
        [[root_y+eps,shoulder_z-front_support_size.y-eps], [tip_y,shoulder_z]],
        [for (a = [180:-15:90]) [tip_y+r+r*cos(a),top_z-r+r*sin(a)]],
        [[root_y+eps,top_z]]
    );
    for (gap = front_support_gaps) {
        assert(gap.y-gap.x > front_support_size.x, "Front support must clear the ports");
        translate([(gap.x+gap.y-front_support_size.x)/2,0,0])
            rotate([90,0,90])
                linear_extrude(height = front_support_size.x)
                    polygon(profile);
    }
}

module base_body() {
    difference() {
        union() {
            difference() {
                footprint(outer_min, outer_max, corner_r, lid_z);
                translate([0,0,floor_t])
                    footprint(cavity_min, cavity_max, cavity_corner_r, rim_z - slide_gap - floor_t + eps);
                slide_prism(outer_min.y - eps, channel_end_y, groove = true);
                // Open the rear mouth past the rounded corners to guide the lid in.
                translate([outer_min.x-eps, outer_min.y-eps, rim_z-2*slide_gap])
                    cube([outer_max.x-outer_min.x+2*eps, channel_entry_y-outer_min.y+eps,
                          lid_t+2*slide_gap+eps]);
            }
            bay_divider();
            esp32_supports();
            enclosure_mark("RK3566 BASE", floor_t);
            // The pilot holes stop at the floor.
            for (p = standoff_centres)
                translate([p.x,p.y,floor_t - eps])
                    screw_mount(standoff_h + eps, boss_d, pilot_d);
        }
        io_wall_recesses();
    }
}

module base() {
    difference() {
        union() {
            base_body();
            front_lid_supports();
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

module lid_bump() {
    rotate_extrude()
        polygon(concat([[0,-eps],[lid_bump_r,-eps]],
                       [for (a = [0:5:90]) [lid_bump_r*cos(a),lid_bump_r*sin(a)]]));
}

module lid_bumps() {
    for (x = lid_bump_columns)
        translate([x,lid_bump_y,lid_t]) lid_bump();
}

module lid() {
    // Print with the exterior face on the bed.
    difference() {
        union() {
            translate([0,0,lid_z]) mirror([0,0,1])
                slide_prism(cover_back_y, cover_front_y);
            lid_bumps();
        }
        translate([(cavity_min.x+cavity_max.x)/2,
                   cover_back_y - slide_grip_d/2 + slide_grip_depth, -eps])
            cylinder(d = slide_grip_d, h = lid_t + 2*eps);
        if (show_vents) panel_vents(lid_t);
        enclosure_mark("RK3566 LID", 0);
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
