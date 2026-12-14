// 001-A V0.6. mm; X width, Y USB -> antenna, Z height.
use <../../../libraries/openscad/rounded_shell.scad>
use <../../../libraries/openscad/ventilation_grid.scad>
use <../../../libraries/openscad/snap_fit.scad>
use <../../../libraries/openscad/cantilever_button.scad>
use <../../../libraries/openscad/model_label.scad>
part="layout"; // [layout,assembled,exploded,base,lid]
$preview_dimensions=false;
board_w=25; board_l=52; total_l=59; board_t=2;
below_pcb_center=9; above_pcb_center=7;
usb_x=[5,20]; usb_open_w=11.2; usb_z_bottom=-0.6; usb_z_top=4.8;
usb_recess_w=13.2; usb_recess_h=7.4; usb_recess_depth=0.6; usb_recess_r=0.8;
button_xy=[[7.8,13],[18,13]]; switch_top=[2.5,2.5]; switch_gap=0.3;
wall=2.2; floor_t=2; lid_t=2.4; side_gap=0.5; front_gap=0.5; rear_gap=0.6;
pin_clearance=1.5; top_clearance=1.5; lid_gap=0.25; lip_h=1.2; lip_t=1.1;
outer_r=2; bottom_r=1; edge_r=0.3;
// Candidate PCB keepout coordinates: verify both faces before insertion.
base_support_xy=[[4.5,24],[20.5,24]];
rear_support_x=[4.5,20.5];
// Measured from the USB inner wall. Extend only towards the antenna.
rear_support_anchor=50; rear_support_extension=3;
rear_support_step=51.8; rear_support_step_h=1.6;
lid_support_xy=[[4.5,29],[20.5,29],[4.5,50.4],[20.5,50.4]];
// Trial rear stops contact only the last 1.6 mm on each side of the bare PCB.
rear_stop_contact_w=1.6; rear_stop_depth=3.2;
rear_pad_t=0.5; rear_stop_gap=0.1; // Extra clearance ahead of the unloaded pad.
support_d=3; upper_gap=0.3; supports_enabled=true;
// Lid post height reductions for A, B, C, D. B is omitted for the jumper.
lid_post_trim=[0,undef,2.6,2.6];
snap_ys=[18,40]; snap_t=1.3; snap_w=5; snap_h=5.4; snap_hook=0.6;
slot_ys=[6,12,24,30,35,48,54]; slot_h=12; slot_w=3; slot_z=10.5;
button_arm=12; button_width=5; button_gap=0.65; button_flex=1; button_stem_d=3; button_stem_extension=1;
label_enabled=true; brand="LUCAS DESIGN"; model_version="M001-A V0.6";
eps=0.02; $fn=36;
x0=-side_gap-wall; y0=-front_gap-wall; ow=board_w+2*(side_gap+wall); ol=total_l+front_gap+rear_gap+2*wall;
pcb_mid=floor_t+pin_clearance+below_pcb_center; pcb_bottom=pcb_mid-board_t/2; pcb_top=pcb_mid+board_t/2;
rear_stop_y=board_l+rear_pad_t+rear_stop_gap;
rim_z=pcb_mid+above_pcb_center+top_clearance;
lip_w=ow-2*(wall+lid_gap); lip_l=ol-2*(wall+lid_gap);
assert(abs(ow-2*wall-26)<0.001 && abs(ol-2*wall-60.1)<0.001 && abs(rim_z-floor_t-19)<0.001);
assert(usb_recess_depth>0 && usb_recess_depth<wall && usb_recess_w<usb_x[1]-usb_x[0]);
assert(outer_r>=bottom_r && wall>edge_r*2 && lid_t>2*edge_r);
assert(slot_z-slot_h/2-edge_r>floor_t && slot_z+slot_h/2+edge_r<rim_z-lip_h);
assert(snap_h<rim_z-pcb_top && snap_hook>lid_gap && snap_hook-lid_gap<0.7);
for(y=slot_ys, snap_y=snap_ys) assert(abs(y-snap_y)>(slot_w+snap_w)/2+edge_r);
for(p=concat(base_support_xy,lid_support_xy)) assert(p[1]+support_d/2<board_l && p[0]>support_d/2 && p[0]<board_w-support_d/2);
assert(rear_support_extension>0 && rear_support_step_h>0 && rear_support_step_h<board_t);
assert(rear_support_step>rear_support_anchor-support_d/2 &&
       rear_support_step<rear_support_anchor+support_d/2+rear_support_extension);
assert(rear_stop_contact_w>0 && 2*rear_stop_contact_w<board_w);
assert(rear_pad_t>0 && rear_stop_gap>=0 && rear_stop_y+rear_stop_depth<total_l+rear_gap);

module rear_board_stops() {
    for (x=[-side_gap-eps,board_w-rear_stop_contact_w])
        translate([x,rear_stop_y,floor_t-eps])
            cube([side_gap+rear_stop_contact_w+eps,rear_stop_depth,
                  pcb_top-floor_t-0.15+eps]);
}

module rear_pcb_support(x) {
    center_from_usb=rear_support_anchor+rear_support_extension/2;
    length=support_d+rear_support_extension;
    seat_h=pcb_bottom-floor_t+eps;
    cut_end=rear_support_step-center_from_usb;
    translate([x,center_from_usb-front_gap,floor_t-eps]) difference() {
        scale([1,length/support_d,1])
            cylinder(d=support_d,h=seat_h+rear_support_step_h);
        translate([-support_d,-length,seat_h])
            cube([2*support_d,length+cut_end,rear_support_step_h+eps]);
    }
}

module base() {
    difference() {
        union() {
            translate([x0,y0,0]) rounded_shell(ow,ol,rim_z,wall,floor_t,outer_r,bottom_r);
            translate([board_w/2-2.5,-front_gap-eps,floor_t-eps]) cube([5,front_gap+2.5,pcb_bottom-floor_t+eps]);
            if(supports_enabled) {
                for(p=base_support_xy) translate([p[0],p[1],floor_t-eps]) union() {
                    cylinder(d=support_d,h=pcb_bottom-floor_t+eps);
                    cylinder(d1=support_d+1,d2=support_d,h=0.6);
                }
                for(x=rear_support_x) rear_pcb_support(x);
            }
            rear_board_stops();
            if(label_enabled) translate([board_w/2,39,floor_t]) model_label(brand,model_version,"BASE",2.5,0.4,2.2,0.04);
        }
        for(cx=usb_x)
            translate([cx,y0,pcb_top+(usb_z_bottom+usb_z_top)/2])
                rotate([-90,0,0]) {
                    rounded_through_hole(usb_open_w,usb_z_top-usb_z_bottom,wall,edge_r);
                    translate([-usb_recess_w/2,-usb_recess_h/2,-eps])
                        rounded_prism(usb_recess_w,usb_recess_h,
                                      usb_recess_depth+eps,usb_recess_r);
                }
        for(y=slot_ys) for(x=[x0,board_w+side_gap]) translate([x,y,slot_z]) rotate([0,90,0])
            rounded_through_hole(slot_h,slot_w,wall,edge_r);
        translate([board_w/2,total_l+rear_gap,10.5]) rotate([-90,0,0])
            ventilation_grid(5,3,3.5,2,wall,[19,12],3,edge_r);
        // internal catch pockets; no exterior openings
        for(snap_y=snap_ys) {
            translate([-side_gap,snap_y,rim_z-snap_h-0.2]) mirror([1,0,0]) snap_recess(snap_w+0.6,0.7,2.9);
            translate([board_w+side_gap,snap_y,rim_z-snap_h-0.2]) snap_recess(snap_w+0.6,0.7,2.9);
        }
        // Tool notch on USB edge between ports; avoid the PCB contact block.
        translate([board_w/2-1.5,y0-eps,rim_z-0.8]) cube([3,wall+eps,0.82]);
    }
}
module rim_lip() {
    difference() {
        translate([x0+wall+lid_gap,y0+wall+lid_gap,lid_t-eps]) difference() {
            rounded_prism(lip_w,lip_l,lip_h+eps,0.5);
            translate([lip_t,lip_t,-eps]) rounded_prism(lip_w-2*lip_t,lip_l-2*lip_t,lip_h+3*eps,0);
        }
        for(snap_y=snap_ys, x=[-side_gap+lid_gap-0.1,board_w+side_gap-lid_gap-2]) translate([x,snap_y-(snap_w+2)/2,lid_t-eps*2]) cube([2.3,snap_w+2,lip_h+eps*4]);
    }
}
module lid() {
    union() {
        difference() {
            union() {
                translate([x0,y0,0]) rounded_prism(ow,ol,lid_t,outer_r);
                rim_lip();
                // USB-end restraint, as on V0.1.
                translate([board_w/2-1.1,0.2,lid_t-eps]) cube([2.2,1.5,rim_z-pcb_top-0.35+eps]);
                if(supports_enabled) for(i=[0:len(lid_support_xy)-1])
                    if(!is_undef(lid_post_trim[i])) {
                        p=lid_support_xy[i];
                        height=rim_z-pcb_top-upper_gap-lid_post_trim[i];
                        assert(height>0);
                        translate([p[0],p[1],lid_t-eps])
                            cylinder(d=support_d,h=height+eps);
                    }
                for(snap_y=snap_ys) {
                    translate([-side_gap+lid_gap,snap_y,lid_t]) mirror([1,0,0]) snap_tab(snap_w,snap_t,snap_h,snap_hook);
                    translate([board_w+side_gap-lid_gap,snap_y,lid_t]) snap_tab(snap_w,snap_t,snap_h,snap_hook);
                }
                if(label_enabled) translate([board_w/2,56.5,lid_t])
                    scale([0.9,1,1]) model_label(brand,model_version,"LID",2.5,0.4,2.2,0.04);
            }
            translate([board_w/2,40.5,0]) ventilation_grid(5,5,3.5,2,lid_t,[19,19],6,edge_r);
            for(p=button_xy) translate([p[0],p[1],0]) cantilever_cut(button_arm,button_width,button_gap,lid_t,button_flex,
                               taper_start=button_stem_d/2);
        }
        for(i=[0:1]) translate([button_xy[i][0],button_xy[i][1],0])
            cantilever_stem(button_flex,rim_z+lid_t-pcb_top-switch_top[i]-switch_gap+button_stem_extension,button_stem_d);
    }
}
module assembled_lid(extra=0) {translate([0,0,rim_z+lid_t+extra]) mirror([0,0,1]) lid();}
if($preview_dimensions && part=="base") {
    echo(["preview-mm","柱基准距 USB 端内壁",rear_support_anchor]);
    echo(["preview-mm","后柱椭圆宽 × 长",[support_d,support_d+rear_support_extension]]);
    echo(["preview-mm","台阶距 USB 端内壁",rear_support_step]);
    echo(["preview-mm","台阶加高",rear_support_step_h]);
}
if(part=="base") base();
if(part=="lid") lid();
if(part=="layout") {base();translate([ow+6,0,0]) lid();}
if(part=="assembled") {base();color("silver") assembled_lid();}
if(part=="exploded") {base();color("silver") assembled_lid(16);}
