include <../openscad/gear.scad>

if ($preview_dimensions) {
    echo(["preview-mm", "齿顶外径（暂定）", outside_diameter]);
    echo(["preview-mm", "齿宽", face_width]);
    echo(["preview-mm", "中心圆孔（暂定）", bore_diameter]);
    echo(["preview-line", "top", str("Ø", bore_diameter, " 暂定轴孔"),
          [-bore_diameter/2, 0], [bore_diameter/2, 0], "above", 0]);
    echo(["preview-note", str(tooth_count, " 齿，螺旋角暂按 ", helix_angle,
          "°，齿形和中心轴连接待实测。")]);
}
