use <../../../libraries/openscad/rounded_shell.scad>
use <../../../libraries/openscad/ventilation_grid.scad>

// 003-A V0.21, hardware-layout trial dimensions in mm. Front is -Y.
part = "assembled"; // [assembled,exploded,layout,head,body,front-fitted,lg-badge,mic-grille,s3-fit,amp-fit,bezel,bezel-print,lid,base-slide,stand,stand-print,stand-neck,stand-key,screen-shell,keyboard,keyboard-fit,standalone]
standalone_keyboard_offset = 0;
base_size = [100,72,27.6];
wall = 2.4;
deck_t = 2.4;
rail_front = 7;
rail_entry_y = base_size.y-5;
rail_outer = 3.4;
rail_lip_x = 4.35;
rail_gap = 0.25;
rail_stem_x = rail_lip_x+rail_gap;
rail_stem_t = 1.25;
rail_drop = 1.45;
rail_t = 1.35;
rail_z = base_size.z-rail_drop-rail_t;
head_size = [90,14,60];
screen_tilt = 8;
neck_y = 37;
// Screen dimensions are width, height, thickness, in landscape orientation (rotated clockwise when viewed from the front).
screen_window = [49,37];
screen_module = [78,49,5];
screen_glass = [64,49];
screen_mount_pitch = [72.4,41.2];
screen_pcb_hole_d = 2;
screen_lip_t = 1;
screen_face_to_pcb = 4; // From display face to the PCB front face.
screen_pcb_front = screen_lip_t+screen_face_to_pcb;
screen_pcb_back = screen_lip_t+screen_module.z;
screen_boss_d = 4.5;
screen_pilot_depth = 4.4;
screen_pilot_d = 1.45; // Trial hole for plastic thread-forming screws.
screen_chamfer = 0.45;
bezel_depth = 3;
bezel_locator_x = (base_size.x-head_size.x)/2+3.2;
bezel_locator_z = [17,43];
bezel_locator_size = [2.15,6.5,1.0]; // Width, height and engagement into the bezel.
bezel_slot_size = [2.10,7,1.25]; // 0.05 mm nominal press fit across the lug root.
screen_window_from_top = (screen_module.y-screen_window.y)/2; // Pending direct measurement.
screen_window_from_left = (screen_module.x-screen_window.x)/2;
screen_center_x = base_size.x/2-screen_module.x/2+screen_window_from_left+screen_window.x/2;
screen_center_z = (head_size.z+screen_module.y)/2-screen_window_from_top-screen_window.y/2;

// The USB end of the PCB is flush with the left inner wall.
s3_pcb = [57.2,28.1,1.7];
s3_component_h = 3;
s3_antenna_w = 18;
s3_seat_h = 1.5;
s3_origin = [wall,22,wall+s3_seat_h];
s3_post_x = 20; // From the left inner wall.
s3_post_pitch = 12;
s3_post_d = 4;
s3_corner_leg = 4; // Inboard length along each PCB edge.
s3_edge_gap = 0.3;
s3_corner_wall = 1.5;
s3_corner_rise = 2;
s3_corner_radius = 0.7;
s3_usb_span = 20.99; // Trial total span of both metal shells, confirm on the board.
s3_usb_shell_w = 8.9; // Trial individual width.
s3_usb_shell_h = 3.2;
s3_usb_opening = [10.2,4.4];
s3_usb_recess_wall = 1;
s3_usb_plug_pocket = [13.2,7.4]; // 001-A plug clearance around each center.
s3_usb_recess_rim_r = 0.5;

// Upright amplifier PCB against the right wall, with components facing inward.
amp_pcb = [18,18,1.6]; // Front-to-back width, height, provisional PCB thickness.
amp_usb_board_gap = 2.5;
amp_floor_gap = 3;
amp_edge_stop = [4,1.6,5.5]; // X, Y and height above the inner floor.
amp_edge_gap = 0.2; // Trial clearance to each vertical PCB edge.
amp_edge_lead = 0.4;
amp_hole_from_front_top = [3,3]; // Distances from the front and top PCB edges; trial.
amp_lower_hole_from_bottom = 3; // Only used by the preview.
amp_boss_reach = 6;
amp_boss_d = 7;
amp_pilot_d = 2.7;
amp_pilot_depth = 4.5;
amp_seat_x = base_size.x-wall-amp_boss_reach;

speaker_size = [69,30,16];
speaker_pin_pattern = [63.5,24]; // Hole centres, X and Y, with the speaker facing up.
speaker_hole_d = 4;
speaker_origin = [7.5,wall+0.7,base_size.z-1.6-speaker_size.z];
speaker_ear_setback = 2.5; // Estimated distance from speaker face to the bottom of an ear.
speaker_seat_z = speaker_origin.z+speaker_size.z-speaker_ear_setback;
speaker_pilot_d = 2.6; // Trial pilot for a short M3 plastic thread-forming screw.
speaker_pad_t = 5.6;
speaker_pad_half_depth = 2.5;
mic_d = 14;
mic_port_d = 2;
front_badge_z = base_size.z/2+1.5; // Clear the taller front edge of the sloping track.
mic_xz = [86.5,front_badge_z];
front_insert_depth = 0.8;
front_insert_clearance = 0.12; // Radial seat clearance away from the friction ribs.
front_insert_rib = 0.15; // Radial projection at each of the three local friction ribs.
lg_crown = 0.65; // Center height above the chassis face.
mic_socket_depth = 0.38;
mic_face_t = 0.68;
mic_dome_rise = 0.10;
mic_grille_r = 8.5;
mic_flat_rim_w = 0.55; // Flatten only the back of the unperforated outer rim.
mic_opening_r = 7.15; // Apothem of the acoustic opening behind the perforated insert.
mic_hole_rings = [[2.3,1.2,6,30],[4.1,1.5,12,15],[6.2,1.5,16,11.25]]; // Radius, hole diameter, count, phase.
lg_xz = [13.5,front_badge_z];
lg_badge_d = 16.2;
lg_badge_face_d = 15.6;
lg_edge_raise = 0.18;
lg_engrave_depth = 0.4;
lg_stroke = 1.05;
mic_pcb_t = 1.6;
mic_pcb_fit = 0.3;
mic_depth = 5;
dock_x = 19;
dock_pin = [9,6,1.6];
dock_gap = 0.3;
dock_hole_reduction = 0.6; // Total width and depth reduction of each locating pocket.
lid_key_hole_size = [dock_pin.x,dock_pin.y]
                 + [2*dock_gap-dock_hole_reduction,2*dock_gap-dock_hole_reduction];
// Rear views are mirrored relative to the front. These X positions are model coordinates.
rear_panel_y = 12.6;
rear_panel_z = 12.5;
rear_panel_size = [43,9];
rear_wire_ports = [[39,10,4.5],[61,5,4.5]]; // X, width, height; bare wire bundles.
// PH-style receptacle envelopes: confirm the actual housings before printing.
rear_socket_z = 12.3;
rear_sockets = [ // X, seat width/height, aperture width/height. From +X: 2, 4, 6 pins.
    [34,15.2,6.2,14,5],
    [47.5,11.2,6.2,10,5],
    [57,7.2,6.2,6,5]
];
socket_seat_depth = 6;
socket_rail_t = 1.6;
socket_tie_slot = [3,1.8];
socket_top_lip_t = 1;
socket_top_lip_reach = 1;
socket_side_lip = 1;
socket_side_lip_depth = 1;
// Placeholder for a 5 V USB-C sink breakout. Size to the actual module before printing.
usb_power_x = 83;
usb_power_z = 10;
usb_power_opening = [10,4];
usb_power_pcb = [15,14,1.6];
usb_power_tray_depth = socket_seat_depth;
usb_power_board_z = 6.5;
usb_power_side_gap = 0.35;
usb_power_pcb_front = base_size.y-wall-usb_power_pcb.y;
amp_board_yz = [usb_power_pcb_front-amp_usb_board_gap-amp_pcb.x,wall+amp_floor_gap];
amp_hole_yz = amp_board_yz+[amp_hole_from_front_top.x,amp_pcb.y-amp_hole_from_front_top.y];
eps = 0.02;
$fn = 36;

function pin_x() = [base_size.x/2-dock_x,base_size.x/2+dock_x];
function speaker_ear_xy(right,rear) = [
    speaker_origin.x+(speaker_size.x+(right ? 1 : -1)*speaker_pin_pattern.x)/2,
    speaker_origin.y+(speaker_size.y+(rear ? 1 : -1)*speaker_pin_pattern.y)/2
];

module both_sides() {
    children();
    translate([base_size.x,0,0]) mirror([1,0,0]) children();
}

module centered_slot(x,y,z,w,d,h,r) {
    translate([x-w/2,y-d/2,z]) rounded_prism(w,d,h,r);
}

// Rectangular XZ opening extruded towards the rear.
module rear_opening(x,y,z,w,h,d,r) {
    translate([x-w/2,y,z+h/2]) rotate([-90,0,0]) rounded_prism(w,h,d,r);
}

module socket_seat(port, left_rail, right_rail) {
    x = port[0];
    w = port[1];
    bottom = rear_socket_z-port[2]/2;
    inner_y = base_size.y-wall-socket_seat_depth;
    start_x = x-w/2-socket_rail_t;
    difference() {
        union() {
            translate([start_x,inner_y,wall-eps])
                cube([w+2*socket_rail_t,socket_seat_depth+eps,bottom-wall+eps]);
            // Only the two ends of the row have full-depth rails. A rail
            // between adjacent sockets would intrude into their housings.
            rails = concat(left_rail ? [start_x] : [], right_rail ? [x+w/2+eps] : []);
            for (rail_x=rails)
                translate([rail_x,inner_y,bottom-eps])
                    cube([socket_rail_t-eps,socket_seat_depth+eps,port[2]+2*eps]);
            // Rear-wall top stop with a flat underside aligned to the opening.
            translate([x-w/2+eps,base_size.y-wall-socket_top_lip_reach,bottom+port[2]])
                cube([w-2*eps,socket_top_lip_reach+eps,socket_top_lip_t]);
            // Two shoulders at the interior end keep the connector body in the seat.
            for (lip_x=[x-w/2-eps,x+w/2-socket_side_lip])
                translate([lip_x,inner_y,bottom-eps])
                    cube([socket_side_lip+eps,socket_side_lip_depth,port[2]+eps]);
        }
        // A cable tie runs across the seat below the socket and over its shell.
        translate([start_x-eps,inner_y+(socket_seat_depth-socket_tie_slot.x)/2,
                   bottom-socket_tie_slot.y-0.8])
            cube([w+2*socket_rail_t+2*eps,socket_tie_slot.x,socket_tie_slot.y]);
    }
}

module usb_power_tray() {
    rail_t = 1.6;
    inside_w = usb_power_pcb.x+2*usb_power_side_gap;
    tray_w = inside_w+2*rail_t;
    tray_left = usb_power_x-tray_w/2;
    inner_y = base_size.y-wall-usb_power_tray_depth;
    difference() {
        union() {
            translate([tray_left,inner_y,wall-eps])
                cube([tray_w,usb_power_tray_depth+eps,usb_power_board_z-wall+eps]);
            for (x=[tray_left,usb_power_x+inside_w/2])
                translate([x,inner_y,usb_power_board_z-eps])
                    cube([rail_t,usb_power_tray_depth+eps,usb_power_pcb.z+0.7+eps]);
        }
        translate([tray_left-eps,inner_y+(usb_power_tray_depth-socket_tie_slot.x)/2,
                   usb_power_board_z-socket_tie_slot.y-0.8])
            cube([tray_w+2*eps,socket_tie_slot.x,socket_tie_slot.y]);
    }
}

function s3_usb_y(side) =
    s3_origin.y+s3_pcb.y/2+side*(s3_usb_span-s3_usb_shell_w)/2;

module s3_usb_ports() {
    z = s3_origin.z+s3_pcb.z+s3_usb_shell_h/2;
    // The plug clearance pockets overlap, so make one flat-bottomed recess.
    recess_width = s3_usb_y(1)-s3_usb_y(-1)+s3_usb_plug_pocket.x;
    recess_depth = wall-s3_usb_recess_wall;
    rim = s3_usb_recess_rim_r;
    translate([0,(s3_usb_y(-1)+s3_usb_y(1))/2,z])
        rotate([90,0,90]) {
            // Sample a quarter-circle from the exterior face to the straight pocket.
            for (i=[0:5]) hull()
                for (angle=[i*15,(i+1)*15]) {
                    flare = rim*(1-sin(angle));
                    inset = rim*(1-cos(angle));
                    translate([-recess_width/2-flare,-s3_usb_plug_pocket.y/2-flare,inset-eps])
                        rounded_prism(recess_width+2*flare,s3_usb_plug_pocket.y+2*flare,
                                      2*eps,0.8+flare);
                }
            translate([-recess_width/2,-s3_usb_plug_pocket.y/2,rim-eps])
                rounded_prism(recess_width,s3_usb_plug_pocket.y,recess_depth-rim+eps,0.8);
        }
    for (side=[-1,1])
        translate([-eps,s3_usb_y(side)-s3_usb_opening.x/2,z-s3_usb_opening.y/2])
            rotate([90,0,90])
                rounded_prism(s3_usb_opening.x,s3_usb_opening.y,wall+2*eps,0.9);
}

module s3_corner_profile(thickness) {
    outside = s3_edge_gap+s3_corner_wall;
    reach = s3_corner_leg+outside;
    // Round convex corners while preserving the square relief at the PCB corner.
    offset(r=s3_corner_radius)
        offset(delta=-s3_corner_radius)
            union() {
                translate([-s3_corner_leg,-outside]) square([reach,thickness]);
                translate([outside-thickness,-outside]) square([thickness,reach]);
            }
}

module s3_corner_seat() {
    translate([0,0,-eps])
        linear_extrude(s3_seat_h+eps) s3_corner_profile(s3_corner_leg);
    translate([0,0,s3_seat_h-eps])
        linear_extrude(s3_corner_rise+eps) s3_corner_profile(s3_corner_wall);
}

module s3_mounts() {
    for (side=[-1,1])
        translate([wall+s3_post_x,s3_origin.y+(s3_pcb.y+side*s3_post_pitch)/2,wall-eps])
            cylinder(d=s3_post_d,h=s3_seat_h+eps);
    for (side=[-1,1])
        translate([s3_origin.x+s3_pcb.x,s3_origin.y+(1-side)*s3_pcb.y/2,wall])
            scale([1,side,1]) s3_corner_seat();
}

module speaker_wall_seat(center_from_wall) {
    pad_width = 6;
    reach = center_from_wall+speaker_pad_half_depth;
    // X points into the case. The underside rises at 45 degrees from the wall.
    hull() {
        translate([-eps,-pad_width/2,speaker_seat_z-speaker_pad_t-reach])
            cube([2*eps,pad_width,speaker_pad_t+reach]);
        translate([center_from_wall-speaker_pad_half_depth,-pad_width/2,speaker_seat_z-speaker_pad_t])
            cube([2*speaker_pad_half_depth,pad_width,speaker_pad_t]);
    }
}

module speaker_supports() {
    for (right=[false,true])
        let(p=speaker_ear_xy(right,false))
            translate([p.x,wall,0]) rotate([0,0,90]) speaker_wall_seat(p.y-wall);
    rear_left = speaker_ear_xy(false,true);
    // Relieve the lowest part of the ramp where the flush S3 ports pass below it.
    service_z = s3_origin.z+s3_pcb.z+max(s3_component_h,s3_usb_shell_h)+s3_corner_rise+0.6;
    difference() {
        translate([wall,rear_left.y,0]) speaker_wall_seat(rear_left.x-wall);
        translate([wall-eps,s3_origin.y-s3_edge_gap,wall-eps])
            cube([rear_left.x-wall+speaker_pad_half_depth+2*eps,
                  s3_pcb.y+2*s3_edge_gap,service_z-wall+eps]);
    }
}

module speaker_screw_pilots() {
    // Clear the lowest edge of the angled underside at the pilot radius.
    drill_depth = speaker_pad_t+speaker_pad_half_depth+speaker_pilot_d/2+0.3;
    for (p=[speaker_ear_xy(false,false),speaker_ear_xy(true,false),
            speaker_ear_xy(false,true)])
        translate([p.x,p.y,speaker_seat_z-drill_depth])
            cylinder(d=speaker_pilot_d,h=drill_depth+eps);
}

module chassis_slide_rib() {
    // Chamfer the underside of the guide where it grows out of the side wall.
    rib_front = rail_front-2;
    rib_length = rail_entry_y-rib_front+eps;
    hull() {
        translate([wall-eps,rib_front,rail_z-(rail_lip_x-wall)-0.8])
            cube([2*eps,rib_length,base_size.z-rail_z+
                       rail_lip_x-wall+0.8]);
        translate([rail_lip_x-eps,rib_front,rail_z-0.8])
            cube([eps,rib_length,base_size.z-rail_z+0.8]);
    }
}

module chassis_slide_groove() {
    mouth_width = rail_stem_x+rail_stem_t+rail_gap-rail_outer;
    translate([rail_outer,rail_front,rail_z-rail_gap])
        cube([mouth_width,base_size.y-rail_front+eps,rail_t+2*rail_gap]);
    // Above the groove, remove the rear rim locally so that the rail stem can pass.
    translate([rail_outer,rail_entry_y,rail_z-rail_gap])
        cube([mouth_width,base_size.y-rail_entry_y+eps,base_size.z-rail_z+rail_gap+eps]);
}

module mic_axis() {
    translate([mic_xz.x,0,mic_xz.y]) rotate([-90,0,0]) children();
}

module lg_mark() {
    g_radius = 6.1;
    g_inner_radius = g_radius-lg_stroke;
    polygon(concat(
        [for (a=[58:2:360]) [g_radius*cos(a),g_radius*sin(a)]],
        [for (a=[360:-2:58]) [g_inner_radius*cos(a),g_inner_radius*sin(a)]]
    ));
    translate([1.5,-lg_stroke/2]) square([4.55,lg_stroke]);
    translate([-lg_stroke/2,-3.15]) square([lg_stroke,6.28]);
    translate([-lg_stroke/2,-3.15]) square([1.78+lg_stroke/2,lg_stroke]);
    translate([-2.25,2.04]) circle(d=1.65);
}

module front_insert_ribs(radius,depth) {
    // The chamfered lead-ins are on the flat print-bed side of the inserts.
    for (angle=[30,150,270])
        rotate([0,0,angle])
            hull() {
                translate([radius-0.55,-0.8,0])
                    cube([0.48,1.6,eps]);
                translate([radius-0.55,-0.8,depth-0.16])
                    cube([0.55+front_insert_rib,1.6,0.12]);
            }
}

function spherical_rise(r,radius,rise) =
    let(sphere_r=(radius*radius+rise*rise)/(2*rise))
        rise-r*r/(sphere_r+sqrt(sphere_r*sphere_r-r*r));

module domed_disk(radius,edge_height,rise) {
    rotate_extrude($fn=96)
        polygon(concat([[0,0],[radius,0]],
            [for (i=[32:-1:0])
                let(r=radius*i/32)
                    [r,edge_height+spherical_rise(r,radius,rise)]]));
}

module lg_badge() {
    face_r = lg_badge_face_d/2;
    edge_h = front_insert_depth+lg_edge_raise;
    face_rise = lg_crown-lg_edge_raise;
    difference() {
        union() {
            cylinder(d=lg_badge_d,h=front_insert_depth+eps,$fn=96);
            translate([0,0,front_insert_depth])
                cylinder(d1=lg_badge_d,d2=lg_badge_face_d,h=lg_edge_raise,$fn=96);
            domed_disk(face_r,edge_h,face_rise);
            front_insert_ribs(lg_badge_d/2,front_insert_depth);
        }
        // Lower the same dome inside the mask for constant axial engraving depth.
        difference() {
            linear_extrude(height=front_insert_depth+lg_crown+eps) lg_mark();
            translate([0,0,-lg_engrave_depth]) domed_disk(face_r,edge_h,face_rise);
        }
    }
}

module mic_grille_shell() {
    // Both surfaces have the same curved profile across the perforated area.
    steps = 32;
    radii = [for (i=[0:steps]) mic_grille_r*i/steps];
    rotate_extrude($fn=96)
        polygon(concat(
            [for (r=radii)
                [r,r>=mic_grille_r-mic_flat_rim_w ? 0 : spherical_rise(r,mic_grille_r,mic_dome_rise)]],
            [for (i=[steps:-1:0])
                let(r=radii[i]) [r,mic_face_t+spherical_rise(r,mic_grille_r,mic_dome_rise)]]));
}

module mic_grille() {
    drill_h = mic_face_t+mic_dome_rise+2*eps;
    difference() {
        union() {
            mic_grille_shell();
            front_insert_ribs(mic_grille_r,mic_socket_depth);
        }
        translate([0,0,-eps])
            cylinder(d=mic_port_d,h=drill_h);
        for (ring=mic_hole_rings)
            let(radius=ring[0],diameter=ring[1],count=ring[2],phase=ring[3])
                for (i=[0:count-1])
                    rotate([0,0,phase+i*360/count])
                        translate([radius,0,-eps])
                            cylinder(d=diameter,h=drill_h);
    }
}

module front_insert_socket(center,radius,depth) {
    // A shallow ledge locates the insert. The left notch admits a small plastic pick.
    translate([center.x,0,center.y]) rotate([-90,0,0]) {
        translate([0,0,-eps])
            cylinder(r=radius+front_insert_clearance,h=depth+eps,$fn=96);
        translate([-radius-0.45,-1.25,-eps])
            cube([1.25,2.5,depth+0.40]);
    }
}

module front_insert_openings() {
    front_insert_socket(lg_xz,lg_badge_d/2,front_insert_depth);
    front_insert_socket(mic_xz,mic_grille_r,mic_socket_depth);
    // The grille covers the short top bridge of the octagonal opening.
    mic_axis() translate([0,0,mic_socket_depth-eps]) rotate([0,0,22.5])
        cylinder(r=mic_opening_r/cos(22.5),h=wall-mic_socket_depth+2*eps,$fn=8);
}

module front_inserts(pull=0) {
    color("#A85A58") translate([lg_xz.x,front_insert_depth-pull,lg_xz.y])
        rotate([90,0,0]) lg_badge();
    color("#9C8E7D") translate([mic_xz.x,mic_socket_depth-pull,mic_xz.y])
        rotate([90,0,0]) mic_grille();
}

module mic_mount() {
    side_clearance = 0.2;
    side_t = 1.5;
    guard_h = 4;
    retaining_lip = 0.65;
    slot_depth = mic_pcb_t+mic_pcb_fit;
    full_depth = slot_depth+1.2;
    // The round PCB drops in from above. The two rear lips retain its outer edge.
    for (side=[-1,1])
        translate([mic_xz.x+side*(mic_d/2+side_clearance+side_t/2),
                   wall,mic_xz.y-guard_h/2]) {
            hull() {
                translate([-side_t/2,-eps,-full_depth])
                    cube([side_t,2*eps,guard_h+full_depth]);
                translate([-side_t/2,0,0])
                    cube([side_t,full_depth,guard_h]);
            }
            translate([min(0,-side*retaining_lip)-side_t/2,slot_depth,0])
                cube([side_t+retaining_lip,full_depth-slot_depth,guard_h]);
        }
    // Rest the lower edge on a short shelf supported by the front wall.
    translate([mic_xz.x-2,wall,mic_xz.y-mic_d/2])
        hull() {
            translate([0,-eps,-slot_depth-1])
                cube([4,2*eps,slot_depth+1]);
            translate([0,0,-1])
                cube([4,slot_depth,1]);
        }
}

module amplifier_edge_stops() {
    for (rear=[false,true]) {
        stop_y = rear ? amp_board_yz.x+amp_pcb.x+amp_edge_gap
                      : amp_board_yz.x-amp_edge_gap-amp_edge_stop.y;
        translate([amp_seat_x-(amp_pcb.z+amp_edge_stop.x)/2,stop_y,wall-eps])
            hull() {
                cube([amp_edge_stop.x,amp_edge_stop.y,amp_edge_stop.z-amp_edge_lead+eps]);
                translate([0,rear ? amp_edge_lead : 0,amp_edge_stop.z])
                    cube([amp_edge_stop.x,amp_edge_stop.y-amp_edge_lead,eps]);
            }
    }
}

module amplifier_mount() {
    inner_x = base_size.x-wall;
    ramp_y = amp_hole_yz.x-amp_boss_d/2;
    ramp_tip_z = amp_hole_yz.y-amp_boss_d/2;
    ramp_root_x = inner_x-eps;
    ramp_root_z = max(wall-eps,ramp_tip_z-(ramp_root_x-amp_seat_x));
    ramp_top_z = amp_hole_yz.y+eps;
    difference() {
        union() {
            translate([amp_seat_x,amp_hole_yz.x,amp_hole_yz.y]) rotate([0,90,0])
                cylinder(d=amp_boss_d,h=amp_boss_reach+eps);
            // The 45-degree ramp supports the full lower half to the seating face.
            hull() {
                translate([ramp_root_x,ramp_y,ramp_root_z])
                    cube([2*eps,amp_boss_d,ramp_top_z-ramp_root_z]);
                translate([amp_seat_x,ramp_y,ramp_tip_z])
                    cube([2*eps,amp_boss_d,ramp_top_z-ramp_tip_z]);
            }
        }
        translate([amp_seat_x-eps,amp_hole_yz.x,amp_hole_yz.y]) rotate([0,90,0])
            cylinder(d=amp_pilot_d,h=amp_pilot_depth+eps);
    }
    amplifier_edge_stops();
}

module chassis() {
    difference() {
        union() {
            rounded_shell(base_size.x,base_size.y,base_size.z,wall,wall,5,1);
            for (i=[0:len(rear_sockets)-1])
                socket_seat(rear_sockets[i],i==0,i==len(rear_sockets)-1);
            usb_power_tray();
            speaker_supports();
            s3_mounts();
            amplifier_mount();
            mic_mount();
            both_sides() chassis_slide_rib();
            keyboard_track_backing();
        }
        for (port=rear_sockets)
            rear_opening(port[0],base_size.y-wall-eps,rear_socket_z,
                         port[3],port[4],wall+2*eps,0.7);
        speaker_screw_pilots();
        s3_usb_ports();
        front_insert_openings();
        both_sides() chassis_slide_groove();
        keyboard_track(base_size.x);
        rear_opening(usb_power_x,base_size.y-wall-eps,usb_power_z,
                     usb_power_opening.x,usb_power_opening.y,wall+2*eps,1.25);
    }
}

module deck_slide_rail() {
    tongue_x = rail_outer+rail_gap;
    y0 = rail_front;
    run = rail_entry_y-y0;
    translate([rail_stem_x,y0,-rail_drop-rail_t])
        cube([rail_stem_t,run,rail_drop+rail_t+eps]);
    // Narrow the leading 1.2 mm but leave a shoulder to contact the front stop.
    hull() {
        translate([rail_lip_x-0.3,y0,-rail_drop-rail_t])
            cube([rail_stem_x-rail_lip_x+0.3+eps,eps,rail_t]);
        translate([tongue_x,y0+1.2,-rail_drop-rail_t])
            cube([rail_stem_x-tongue_x+eps,run-1.2,rail_t]);
    }
    // This plug closes the visible portion of the relief cut at the rear rim.
    intersection() {
        translate([tongue_x,base_size.y-wall,-rail_drop-rail_t])
            cube([rail_stem_x+rail_stem_t-tongue_x,wall,rail_drop+rail_t+eps]);
        translate([0,0,-rail_drop-rail_t])
            rounded_prism(base_size.x,base_size.y,rail_drop+rail_t+eps,5);
    }
}

module speaker_grille() {
    center = [speaker_origin.x+speaker_size.x/2,speaker_origin.y+speaker_size.y/2];
    // Use the 001-A round hole profile and pitch over the centre of the speaker.
    for (row=[-3:3]) {
        last_col = abs(row)==3 ? 3 : 5;
        for (col=[-last_col:last_col])
            translate([center.x+col*3.5,center.y+row*3.5,0])
                rounded_through_hole(2,2,deck_t,0.3,6);
    }
}

module deck() {
    difference() {
        union() {
            rounded_prism(base_size.x,base_size.y,deck_t,5);
            both_sides() deck_slide_rail();
        }
        for (x=pin_x())
            centered_slot(x,neck_y,-eps,lid_key_hole_size.x,lid_key_hole_size.y,
                          deck_t+2*eps,1);
        speaker_grille();
    }
}

module deck_print_pose() {
    translate([0,base_size.y,deck_t]) rotate([180,0,0]) deck();
}

module monitor_profile(width,height,r,y,center_z,center_x=base_size.x/2) {
    translate([center_x-width/2,y,center_z-height/2])
        rotate([90,0,0]) rounded_prism(width,height,eps,r);
}

function screen_hole_centers() = [
    for (x=[-1,1],z=[-1,1])
        [base_size.x/2+x*screen_mount_pitch.x/2,
         head_size.z/2+z*screen_mount_pitch.y/2]
];

assert(screen_pilot_d<screen_pcb_hole_d && screen_chamfer<screen_lip_t);
assert((screen_mount_pitch.x-screen_boss_d)/2>screen_glass.x/2);
assert(screen_pcb_front<screen_pcb_back && screen_pcb_back+screen_pilot_depth<head_size.y-wall);

module bezel_locator_lugs() {
    both_sides() for (z=bezel_locator_z) hull() {
        rear_opening(bezel_locator_x,bezel_depth-bezel_locator_size.z,z,
                     bezel_locator_size.x-0.45,bezel_locator_size.y-0.7,eps,0.55);
        rear_opening(bezel_locator_x,bezel_depth,z,
                     bezel_locator_size.x,bezel_locator_size.y,0.55,0.65);
    }
}

module monitor_shell() {
    difference() {
        union() {
            difference() {
                hull() {
                    monitor_profile(head_size.x-2,head_size.z-1.5,5,bezel_depth+2*eps,head_size.z/2);
                    monitor_profile(head_size.x,head_size.z,5,5,head_size.z/2);
                    monitor_profile(head_size.x,head_size.z,5,8,head_size.z/2);
                    monitor_profile(head_size.x-5,head_size.z-5,4,head_size.y,head_size.z/2);
                }
                hull() {
                    monitor_profile(screen_module.x+3,screen_module.y+2,3,bezel_depth-2*eps,head_size.z/2);
                    monitor_profile(screen_module.x+3,screen_module.y+2,3,8.5,head_size.z/2);
                    monitor_profile(head_size.x-11,head_size.z-11,3,head_size.y-wall,head_size.z/2);
                }
            }
            for (p=screen_hole_centers())
                translate([p.x,screen_pcb_back,p.y]) rotate([-90,0,0])
                    cylinder(d=screen_boss_d,h=head_size.y-wall+0.65-screen_pcb_back);
            bezel_locator_lugs();
            // Spread the connector load across the back wall, below the PCB.
            translate([base_size.x/2-14,head_size.y-dock_wall,
                       screen_dock_z-7])
                cube([28,dock_wall-0.6,15]);
        }
        // Recess the cable exit so the screen has a flat rear print surface.
        rear_opening(base_size.x/2,rear_panel_y,rear_panel_z,rear_panel_size.x,
                     rear_panel_size.y,head_size.y-rear_panel_y+2*eps,1.6);
        for (port=rear_wire_ports)
            rear_opening(port[0],rear_panel_y-wall-1,rear_panel_z,
                         port[1],port[2],wall+1+eps,0.9);
        for (p=screen_hole_centers())
            translate([p.x,screen_pcb_back-eps,p.y]) rotate([-90,0,0])
                cylinder(d=screen_pilot_d,h=screen_pilot_depth+eps);
        screen_mount_slots();
    }
}

module screen_bezel() {
    difference() {
        hull() {
            monitor_profile(head_size.x-4,head_size.z-3,5,eps,head_size.z/2);
            monitor_profile(head_size.x-2,head_size.z-1.5,5,bezel_depth,head_size.z/2);
        }
        // Front chamfer leads into the straight 49 x 37 mm window.
        hull() {
            monitor_profile(screen_window.x+2*screen_chamfer,screen_window.y+2*screen_chamfer,
                            2.5,-eps,screen_center_z,screen_center_x);
            monitor_profile(screen_window.x,screen_window.y,2,screen_chamfer,screen_center_z,screen_center_x);
        }
        translate([screen_center_x-screen_window.x/2,screen_lip_t+eps,
                   screen_center_z-screen_window.y/2])
            rotate([90,0,0])
                rounded_prism(screen_window.x,screen_window.y,screen_lip_t+2*eps,2);
        // Recess for the glass on the back of the bezel.
        translate([base_size.x/2-(screen_glass.x+0.6)/2,bezel_depth+eps,
                   (head_size.z-screen_glass.y-0.6)/2])
            rotate([90,0,0])
                rounded_prism(screen_glass.x+0.6,screen_glass.y+0.6,
                              bezel_depth-screen_lip_t+eps,1);
        both_sides() for (z=bezel_locator_z)
            rear_opening(bezel_locator_x,bezel_depth-bezel_slot_size.z,z,
                         bezel_slot_size.x,bezel_slot_size.y,bezel_slot_size.z+eps,0.55);
    }
}

module screen_bezel_print_pose() {
    translate([0,0,bezel_depth]) rotate([-90,0,0]) screen_bezel();
}

module display_preview() {
    color("#132835")
        translate([base_size.x/2-screen_glass.x/2,screen_lip_t+eps,
                   (head_size.z-screen_glass.y)/2])
            cube([screen_glass.x,screen_face_to_pcb-eps,screen_glass.y]);
    color("#315B73") difference() {
        translate([base_size.x/2-screen_module.x/2,screen_pcb_front,
                   (head_size.z-screen_module.y)/2])
            cube([screen_module.x,screen_pcb_back-screen_pcb_front,screen_module.y]);
        for (p=screen_hole_centers())
            translate([p.x,screen_lip_t+screen_module.z+eps,p.y]) rotate([90,0,0])
                cylinder(d=screen_pcb_hole_d,h=screen_module.z+2*eps);
    }
    for (x=[screen_center_x-8,screen_center_x+8])
        color("#56D9F1") translate([x-2.3,screen_lip_t+eps/2,screen_center_z-4])
            rotate([90,0,0]) rounded_prism(4.6,8,0.01,2);
}

module s3_board_preview() {
    color("#2A887A") translate(s3_origin+[eps,0,eps])
        cube(s3_pcb-[eps,0,eps]);
    color("#306660")
        translate(s3_origin+[s3_pcb.x-7,(s3_pcb.y-s3_antenna_w)/2,s3_pcb.z])
            cube([6.98,s3_antenna_w,0.3]);
    for (side=[-1,1])
        color("#A4B1BA")
            translate([wall+eps,s3_usb_y(side)-s3_usb_shell_w/2,s3_origin.z+s3_pcb.z-eps])
                cube([6,s3_usb_shell_w,s3_usb_shell_h+eps]);
}

module hardware_envelopes() {
    s3_board_preview();
    amp_board_preview();
    usb_power_board_preview();
    color("#6F7175") speaker_envelope();
    color("#9B73B5") mic_envelope();
}

module usb_power_board_preview() {
    color("#396D9C")
        translate([usb_power_x-usb_power_pcb.x/2,usb_power_pcb_front,usb_power_board_z])
            cube(usb_power_pcb);
}

module amp_board_preview() {
    lower_hole_yz = amp_board_yz+[amp_hole_from_front_top.x,amp_lower_hole_from_bottom];
    // The two front holes are shown on the PCB. Only the upper hole has a boss behind it.
    color("#269481") difference() {
        translate([amp_seat_x-amp_pcb.z-eps,amp_board_yz.x,amp_board_yz.y+eps])
            cube([amp_pcb.z,amp_pcb.x,amp_pcb.y]);
        for (hole=[amp_hole_yz,lower_hole_yz])
            translate([amp_seat_x-amp_pcb.z-2*eps,hole.x,hole.y])
                rotate([0,90,0]) cylinder(d=3.2,h=amp_pcb.z+2*eps);
    }
}

module mic_envelope() {
    mic_axis() difference() {
        translate([0,0,wall]) cylinder(d=mic_d,h=mic_pcb_t);
        translate([0,0,wall-eps]) cylinder(d=mic_port_d,h=mic_pcb_t+2*eps);
    }
    mic_axis() translate([0,0,wall+mic_pcb_t-eps])
        cylinder(d=7,h=mic_depth-mic_pcb_t+eps);
}

module speaker_envelope() {
    difference() {
        translate(speaker_origin) cube(speaker_size);
        for (right=[false,true],rear=[false,true])
            let(p=speaker_ear_xy(right,rear)) {
                // Backside clearance is estimated from the photo and only affects this mock-up.
                translate([p.x-4.8,p.y-3.7,speaker_origin.z-eps])
                    cube([9.6,7.4,speaker_seat_z-speaker_origin.z+eps]);
                translate([p.x,p.y,speaker_seat_z-eps])
                    cylinder(d=speaker_hole_d,h=speaker_ear_setback+2*eps);
            }
    }
}

color_body="#DDD0BC";
color_monitor="#E5DAC8";
include <display_stand.scad>
include <keyboard.scad>

if (part=="assembled") {
    color(color_body) chassis();
    front_inserts();
    color(color_body) translate([0,0,base_size.z]) deck();
    translate([0,0,base_size.z+deck_t]) display_mount(true);
    keyboard_in_track();
}
if (part=="exploded") {
    color(color_body) chassis();
    front_inserts(13);
    hardware_envelopes();
    color(color_body) translate([0,0,base_size.z+15]) deck();
    translate([0,0,base_size.z+deck_t+27]) display_mount(true,1);
    translate([-18,-70,0]) keyboard();
}
if (part=="layout") {
    color(color_body) chassis();
    color(color_body) translate([base_size.x+10,0,0]) deck_print_pose();
    display_print_layout();
    translate([118,157,0]) keyboard();
    color(stand_color) translate([157,242,0]) stand_neck_print_pose();
    color("#A85A58") translate([15,-24,0]) lg_badge();
    color("#9C8E7D") translate([40,-24,0]) mic_grille();
}
if (part=="head") screen_head(true);
if (part=="screen-shell") monitor_shell();
if (part=="stand") color(stand_color) fixed_stand();
if (part=="stand-print") color(stand_color) stand_print_pose();
if (part=="stand-neck") color(stand_color) stand_neck_print_pose();
if (part=="standalone") standalone_display(standalone_keyboard_offset);
if (part=="stand-key") translate([0,0,key_head.z]) rotate([180,0,0]) stand_key();
if (part=="keyboard") keyboard();
if (part=="keyboard-fit") {
    color(color_body) chassis();
    keyboard_in_track(53);
}
if (part=="body") color(color_body) chassis();
if (part=="front-fitted") {
    color(color_body) chassis();
    front_inserts();
}
if (part=="lg-badge") color("#A85A58") lg_badge();
if (part=="mic-grille") color("#9C8E7D") mic_grille();
if (part=="s3-fit") {
    color(color_body) chassis();
    s3_board_preview();
}
if (part=="amp-fit") {
    color(color_body) chassis();
    amp_board_preview();
    usb_power_board_preview();
}
if (part=="lid") color(color_body) deck_print_pose();
if (part=="base-slide") {
    color(color_body) chassis();
    hardware_envelopes();
    color(color_monitor) translate([0,43,base_size.z]) deck();
}
if (part=="bezel") color(color_monitor) screen_bezel();
if (part=="bezel-print") color(color_monitor) screen_bezel_print_pose();
