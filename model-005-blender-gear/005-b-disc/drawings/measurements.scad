include <../openscad/disc.scad>

if ($preview_dimensions) {
    echo(["preview-mm", "底板厚度", plate_thickness]);
    echo(["preview-mm", "正面外顶边圆角 R", face_edge_radius]);
    echo(["preview-mm", "C 孔径", center_hole_diameter]);
    echo(["preview-mm", "A 缺口外口、内口", [a_notch_outer_width, a_notch_inner_width]]);
    echo(["preview-mm", "A 中心距", a_center.y]);
    echo(["preview-mm", "B 中心相对 C", b_center]);
    echo(["preview-mm", "左缺口下沿离中心水平线", front_left_notch_lower_y]);
    echo(["preview-mm", "右下缺口左断面横向偏移", front_lower_right_face_x]);
    echo(["preview-line","top","Ø92 圆盘外径",[-radius,0],[radius,0],"above",0]);
    echo(["preview-line","top","17.75 C–A",[0,0],a_center,"left",0]);
    echo(["preview-line","top","23.6 右下断面 X",[0,right_face_center.y],right_face_center,"above",1]);
    echo(["preview-note","凸耳朝下。正面缺口开到盘面。A 开口外宽 9.9、内宽 2.73。背圈高 2.5。"]);
}
