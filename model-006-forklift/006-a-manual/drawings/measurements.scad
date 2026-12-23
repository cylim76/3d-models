include <../openscad/forklift.scad>

if ($preview_dimensions) {
    if (part=="assembled") {
        echo(["preview-mm", "轴距", axles[0].x-axles[1].x]);
        echo(["preview-mm", "升降总行程", (index_count-1)*index_pitch]);
        echo(["preview-line", "front", str(axles[0].x-axles[1].x, " 轴距"),
              [axles[1].x,axles[1].y], [axles[0].x,axles[0].y], "below", 0]);
        echo(["preview-note", "中位门架装配。八档升降，档距 6 mm；前后倾角各约 7°。"]);
    }
    if (part=="front_wheel" || part=="rear_wheel" || part=="front_hub" || part=="rear_hub") {
        echo(["preview-mm", "轴孔直径", wheel_bore]);
        echo(["preview-line", "top", str("Ø",wheel_bore," 轴孔"),
              [-wheel_bore/2,0],[wheel_bore/2,0],"above",0]);
    }
    if (part=="mast") {
        span=(index_count-1)*index_pitch;
        first=carriage_bottom+pin_axis_z;
        echo(["preview-mm", "定位孔间距", index_pitch]);
        echo(["preview-mm", "转轴孔直径", pivot_bore]);
        echo(["preview-line","top",str(span," 首末定位孔距"),[-first-span,0],[-first,0],"above",0]);
    }
    if (part=="fork_carriage") {
        echo(["preview-mm", "两叉中心间距", 2*fork_y]);
        echo(["preview-mm", "尖端厚度", fork_tip_thickness]);
        echo(["preview-line","top",str(2*fork_y," 货叉中心距"),[-fork_top,-fork_y],
              [-fork_top,fork_y],"right",0]);
        echo(["preview-note","货叉实物顶面平整，底面最后 10 mm 以圆弧收薄。图中为打印摆位。"]);
    }
    if (part=="lift_pin") {
        echo(["preview-mm","销轴直径",pin_d]);
        echo(["preview-line","front",str("Ø",pin_d," 销杆"),[-pin_d/2,9],[pin_d/2,9],"above",0]);
    }
    if (part=="mast_cap" || part=="overhead_guard" ||
        part=="side_fender_left" || part=="side_fender_right")
        echo(["preview-note",str("压紧筋总过盈 ",press_interference," mm，试装前以打印实测为准。")]);
    if (part=="speed_display")
        echo(["preview-note","黑色底板厚 3.8 mm，红色字高 0.8 mm。第 20 层开始换红料。"]);
    if (part=="control_console") {
        echo(["preview-mm","档把孔距",control_pitch]);
        echo(["preview-line","top",str(3*control_pitch," 首末档把中心距"),
            [-1.5*control_pitch,0],[1.5*control_pitch,0],"above",0]);
    }
    if (part=="control_lever")
        echo(["preview-mm","露出底座的档把高度",lever_height]);
}
