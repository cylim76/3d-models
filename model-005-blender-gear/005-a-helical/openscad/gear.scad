// 005-A. Dimensions are in mm and angles are in degrees.
tooth_count = 28;
outside_diameter = 40;
face_width = 15;
bore_diameter = 15; // Trial round bore. The actual shaft interface is unmeasured.
helix_angle = 15; // Trial pitch-cylinder helix angle, measured from the axis.
reverse_helix = false;
normal_pressure_angle = 20;

/* [Hidden] */
pitch_angle = 360 / tooth_count;
normal_module = outside_diameter / (tooth_count / cos(helix_angle) + 2);
pitch_radius = normal_module * tooth_count / (2 * cos(helix_angle));
tip_radius = outside_diameter / 2;
root_radius = pitch_radius - 1.25 * normal_module;
pressure_angle = atan(tan(normal_pressure_angle) / cos(helix_angle));
base_radius = pitch_radius * cos(pressure_angle);
flank_start = max(root_radius, base_radius);
end_twist = (reverse_helix ? 1 : -1) * 180 / PI
          * face_width * tan(helix_angle) / pitch_radius;
flank_segments = 8;

function involute(angle) = tan(angle) * 180 / PI - angle;
function tooth_half_angle(radius) = pitch_angle / 4 + involute(pressure_angle)
    - involute(acos(min(1, base_radius / radius)));
function polar(radius, angle) = radius * [cos(angle), sin(angle)];

// The short root transition blends into the working involute via a draft approximation.
flank_half = tooth_half_angle(flank_start);
root_half = flank_half + (root_radius < base_radius ? 0.07 * pitch_angle : 0);
tip_half = tooth_half_angle(tip_radius);
flank_points = [for (i = [0:flank_segments])
    let(radius = flank_start + (tip_radius - flank_start) * i / flank_segments)
    [radius, tooth_half_angle(radius)]];

assert(tooth_count >= 8 && tooth_count == floor(tooth_count));
assert(helix_angle >= 0 && helix_angle < 45 && face_width > 0);
assert(bore_diameter > 0 && bore_diameter < 2 * root_radius);
assert(tip_half > 0 && 2 * root_half < pitch_angle);

// Each tooth is traversed counterclockwise, followed by the root arc to the next tooth.
function tooth_outline(angle) = concat(
    root_radius < base_radius ? [polar(root_radius, angle - root_half)] : [],
    [for (point = flank_points) polar(point[0], angle - point[1])],
    [for (step = [1:3]) polar(tip_radius, angle + tip_half * (step / 2 - 1))],
    [for (i = [flank_segments:-1:0])
        let(point = flank_points[i]) polar(point[0], angle + point[1])],
    root_radius < base_radius ? [polar(root_radius, angle + root_half)] : [],
    [for (step = [1:3])
        polar(root_radius, angle + root_half + (pitch_angle - 2 * root_half) * step / 4)]
);

module gear() {
    difference() {
        linear_extrude(height = face_width, twist = end_twist, slices = 24, convexity = 10)
            polygon([for (tooth = [0:tooth_count-1]) each tooth_outline(tooth * pitch_angle)]);
        translate([0, 0, -0.05])
            cylinder(d = bore_diameter, h = face_width + 0.1, $fn = 128);
    }
}

color("#f0e5c8") gear();
