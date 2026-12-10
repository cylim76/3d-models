use <../../../libraries/openscad/screw_mount.scad>

part = "assembled"; // [assembled,exploded,layout,base,lid]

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
lip_gap = 0.25;
lip_h = 1.6;
lip_t = 1.8;
show_vents = true;

bay_w = 35;       // Width clear of the divider, before lid tabs.
divider_t = 2;
divider_h = 8;
wire_gap = [36, 58]; // Along Y; leaves a floor-level opening for the harness.
esp32_size = [25, 59, 16]; // Measured total envelope, including pins and antenna.
esp32_y = 32;             // Long axis along Y; blank RXB6 area at the -Y end.

// Inner cavity limits. Extra space on the right for the edge header,
// and behind the PCB for the external connectors shown in the drawing.
cavity_min = [-0.8, -0.8];
divider_x = pcb_size.x + 4;
bay_x = divider_x + divider_t;
cavity_max = [bay_x + bay_w, pcb_size.y + 2.8];
outer_min = cavity_min - [wall, wall];
outer_max = cavity_max + [wall, wall];
pcb_top = floor_t + standoff_h + pcb_size.z;
rim_z = pcb_top + front_height + roof_clearance;
eps = 0.02;
$fn = 36;

// [center X from PCB left, opening width, bottom and top above PCB top].
// X centers: add 10 mm (left mounting-hole axis) to the p. 9 chain.
// Width and vertical allowances are estimates for the first fit.
ports = [
    [9,     15.2, -0.6, 7.7], // USB1
    [25.8,  15.2, -0.6, 7.7], // USB2
    [45,    15.0, -2.8, 2.1], // TF
    [63.9,  15.4, -0.6, 6.7], // HDMI
    [78.7,  11.0, -0.5, 5.4], // 3.5 mm audio
    [93.5,  18.0, -3.4, 8.0], // RJ45
    [112.6, 13.0, -0.6, 8.4]  // DC
];

assert(pilot_d < pcb_hole_d && boss_d > pcb_hole_d);
assert(lip_h < roof_clearance);
assert(bay_w >= esp32_size.x + 2 * (lip_t + lip_gap));
assert(esp32_y >= cavity_min.y + corner_r &&
       esp32_y + esp32_size.y <= cavity_max.y - 0.7);
assert(rim_z - floor_t >= esp32_size.z + 1.5);
assert(cavity_min.y < wire_gap[0] && wire_gap[0] < wire_gap[1] &&
       wire_gap[1] < cavity_max.y);
assert(part == "assembled" || part == "exploded" || part == "layout" ||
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

module base() {
    difference() {
        union() {
            difference() {
                footprint(outer_min, outer_max, corner_r, rim_z);
                translate([0,0,floor_t])
                    footprint(cavity_min, cavity_max, 0.7, rim_z);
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
    }
}

module lid() {
    // Print with the exterior face on the bed; tabs point inward in use.
    difference() {
        union() {
            footprint(outer_min, outer_max, corner_r, lid_t);
            for (x = [cavity_min.x + lip_gap, cavity_max.x - lip_gap - lip_t],
                 y = [10, 72])
                translate([x,y,lid_t - eps])
                    cube([lip_t,12,lip_h + eps]);
        }
        if (show_vents)
            for (y = [28:6:58])
                translate([pcb_size.x/2,y,-eps])
                    linear_extrude(height = lid_t + 2*eps)
                        hull()
                            for (x = [-16,16])
                                translate([x,0]) circle(d = 2.5, $fn = 20);
    }
}

module fit_lid(lift) {
    translate([0,0,rim_z + lid_t + lift]) mirror([0,0,1]) lid();
}

if (part == "base" || part == "layout" || part == "assembled" || part == "exploded")
    color("steelblue") base();
if (part == "lid") lid();
if (part == "layout") translate([outer_max.x - outer_min.x + 8,0,0]) lid();
if (part == "assembled") color("lightgray") fit_lid(0.1); // Display seam.
if (part == "exploded") color("lightgray") fit_lid(27);
