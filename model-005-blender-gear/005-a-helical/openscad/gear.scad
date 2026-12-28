// 005-A 整轮手动试装件。毫米、角度。打印时小圆孔朝下。
gear_teeth = 28;
gear_tip_diameter = 40;
gear_root_diameter = 34;
gear_width = 15;
gear_tip_shift = 4;

shaft_bore_diameter = 10.6;
spline_depth = 9.5;
// 沿用 8 mm 试装版的入口齿槽相位。
spline_entry_phase = -28.1568;
spline_teeth = 11;
spline_tip_diameter = 14;
spline_root_diameter = 9;
spline_measured_span = 20;
spline_tip_shift = 8.6;
spline_radial_clearance = 0.18;

normal_pressure_angle = 20;
slice_spacing = 1 / 6;
eps = 0.02;
$fn = 144;

function polar(radius, angle) = radius * [cos(angle), sin(angle)];
function involute(angle) = tan(angle) * 180 / PI - angle;
function tooth_half_angle(radius, angle_step, pressure, base) =
    angle_step / 4 + involute(pressure)
    - involute(acos(min(1, base / radius)));

// 齿根圆和齿顶圆来自测量，齿廓依据渐开线近似。
function tooth_points(angle, step, tip, root, pressure, base, extra_root_width) =
    let(
        start = max(root, base),
        start_half = tooth_half_angle(start, step, pressure, base),
        tip_half = tooth_half_angle(tip, step, pressure, base),
        root_half = start_half + (start > root ? extra_root_width * step : 0),
        flank = [
            for (i = [0:10])
                let(radius = start + (tip - start) * i / 10)
                [radius, tooth_half_angle(radius, step, pressure, base)]
        ]
    )
    concat(
        start > root ? [polar(root, angle - root_half)] : [],
        [for (point = flank) polar(point[0], angle - point[1])],
        [for (i = [1:4]) polar(tip, angle + tip_half * (i / 2.5 - 1))],
        [for (i = [10:-1:0]) polar(flank[i][0], angle + flank[i][1])],
        start > root ? [polar(root, angle + root_half)] : [],
        [for (i = [1:4])
            polar(root, angle + root_half + (step - 2 * root_half) * i / 5)]
    );

module gear_profile(teeth, tip_diameter, root_diameter, tip_shift, span, root_widening) {
    tip = tip_diameter / 2;
    root = root_diameter / 2;
    angle_step = 360 / teeth;
    pitch_radius = tip - (tip - root) / 2.25;
    pitch_helix = atan(tip_shift * pitch_radius / (span * tip));
    pressure = atan(tan(normal_pressure_angle) / cos(pitch_helix));
    base = pitch_radius * cos(pressure);

    polygon([
        for (tooth = [0:teeth - 1])
            each tooth_points(tooth * angle_step, angle_step, tip, root,
                              pressure, base, root_widening)
    ]);
}

module full_fit_gear() {
    shoulder = gear_width - spline_depth;
    // 第一张侧照中，白轮外齿向右下倾，金属齿向右上倾。
    outer_twist = -360 * gear_tip_shift / (PI * gear_tip_diameter);
    spline_twist_per_mm = 360 * spline_tip_shift
                        / (PI * spline_tip_diameter * spline_measured_span);
    inner_twist = spline_twist_per_mm * (spline_depth + eps);
    spline_start_phase = spline_entry_phase + spline_twist_per_mm * spline_depth;

    assert(shoulder > 0 && gear_root_diameter > spline_tip_diameter + 0.9);
    difference() {
        linear_extrude(height = gear_width, twist = outer_twist,
                       slices = ceil(gear_width / slice_spacing), convexity = 12)
            gear_profile(gear_teeth, gear_tip_diameter, gear_root_diameter,
                         gear_tip_shift, gear_width, 0.07);
        translate([0, 0, -eps])
            cylinder(d = shaft_bore_diameter, h = shoulder + 2 * eps);
        translate([0, 0, shoulder])
            rotate([0, 0, spline_start_phase])
                linear_extrude(height = spline_depth + eps, twist = inner_twist,
                               slices = ceil(spline_depth / slice_spacing), convexity = 12)
                    offset(delta = spline_radial_clearance)
                        gear_profile(spline_teeth, spline_tip_diameter, spline_root_diameter,
                                     spline_tip_shift, spline_measured_span, 0.06);
        translate([0, 0, gear_width - 0.55])
            cylinder(d1 = spline_root_diameter, d2 = spline_tip_diameter + 0.9,
                     h = 0.55 + eps);
    }
}

full_fit_gear();
