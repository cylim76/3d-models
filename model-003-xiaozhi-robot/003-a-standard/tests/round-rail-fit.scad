// Short prints of the actual keyboard rail and chassis groove.
include <../openscad/retro-desktop.scad>

part = "round-rail-fit";
coupon = "tongue"; // [tongue,slot]
coupon_length = 24;

if (coupon == "tongue") {
    left = keyboard_tongue_x();
    back = keyboard_size.y-5;
    translate([-left,-back,0])
        intersection() {
            keyboard_case();
            translate([left,back,-eps]) cube([coupon_length,9,8]);
        }
}

if (coupon == "slot") {
    left = 30;
    translate([-left,0,0])
        intersection() {
            chassis();
            translate([left,-eps,-eps]) cube([coupon_length,9,7]);
        }
}
