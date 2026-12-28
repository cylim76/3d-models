include <../openscad/gear.scad>

if ($preview_dimensions) {
    shoulder = gear_width - spline_depth;
    small_r = shaft_bore_diameter / 2;
    spline_r = spline_tip_diameter / 2 + spline_radial_clearance;
    outer_r = gear_tip_diameter / 2;

    echo(["preview-mm", "齿顶外径", gear_tip_diameter]);
    echo(["preview-mm", "齿根直径", gear_root_diameter]);
    echo(["preview-mm", "齿宽", gear_width]);
    echo(["preview-mm", "小圆孔直径", shaft_bore_diameter]);
    echo(["preview-mm", "内斜齿深度", spline_depth]);
    echo(["preview-mm", "小圆孔段", shoulder]);
    echo(["preview-profile", "轴孔包络剖面", [[small_r, 0], [outer_r, 0],
          [outer_r, gear_width], [spline_r, gear_width], [spline_r, shoulder],
          [small_r, shoulder]]]);
    echo(["preview-line", "profile", str(spline_depth, " 内齿深"),
          [spline_r, shoulder], [spline_r, gear_width], "left", 0]);
    echo(["preview-line", "profile", str(shoulder, " 圆孔段"),
          [small_r, 0], [small_r, shoulder], "left", 0]);
    echo(["preview-note", str("外齿 ", gear_teeth, " 齿，内斜齿 ", spline_teeth,
          " 齿，小圆孔 Ø", shaft_bore_diameter, " mm。齿廓为近似值。")]);
}
