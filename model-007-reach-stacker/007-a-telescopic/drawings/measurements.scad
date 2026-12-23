include <../openscad/reach-stacker.scad>

if ($preview_dimensions) {
    if (part=="assembled") {
        echo(["preview-mm","轴距",axles[0].x-axles[1].x]);
        echo(["preview-mm","伸缩行程",index_pitch*(index_count-1)]);
        echo(["preview-line","front",str(axles[0].x-axles[1].x," 轴距"),
             [axles[1].x,axles[1].y],[axles[0].x,axles[0].y],"below",0]);
        echo(["preview-note","默认收臂，吊臂仰角 13°，吊具扣住集装箱。"]);
    }
    if (part=="front_wheel" || part=="rear_wheel" || part=="front_hub" || part=="rear_hub") {
        echo(["preview-mm","轴孔直径",axle_bore]);
        echo(["preview-line","top",str("Ø",axle_bore," 轴孔"),
             [-axle_bore/2,0],[axle_bore/2,0],"above",0]);
    }
    if (part=="boom" || part=="extension") {
        echo(["preview-mm","横轴孔直径",hinge_bore]);
        echo(["preview-mm","定位孔直径",index_bore]);
    }
    if (part=="extension") {
        first=index_position-beam_start;
        last=first-index_pitch*(index_count-1);
        echo(["preview-line","front",str(first-last," 首末定位孔距"),
             [last,beam_height/2],[first,beam_height/2],"above",0]);
    }
    if (part=="spreader" || part=="container_shell") {
        echo(["preview-mm","前后扣头间距",2*catch_x]);
        echo(["preview-mm","横向扣头间距",2*catch_y]);
        echo(["preview-line","top",str(2*catch_y," 扣头中心距"),
             [catch_x,-catch_y],[catch_x,catch_y],"right",0]);
        echo(["preview-note",str("箱体先垂直套入扣头，再横移 ",catch_shift," mm，插销止退。")]);
    }
    if (part=="container_shell")
        echo(["preview-mm","箱顶厚度",roof_thickness]);
    if (part=="wordmark")
        echo(["preview-mm","字标厚度",0.8]);
    if (part=="door_left" || part=="door_right") {
        echo(["preview-mm","活动转轴孔",door_bearing]);
        echo(["preview-note","每扇门上下各用一颗 M2.6×8 自攻螺丝。门孔留作转动配合。"]);
    }
    if (part=="container_panel")
        echo(["preview-note","先粘贴白色字标，再把侧板从下方滑入箱体导轨。"]);
}
