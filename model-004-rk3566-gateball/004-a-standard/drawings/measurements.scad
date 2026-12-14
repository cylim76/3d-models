include <../openscad/enclosure.scad>

if ($preview_dimensions && part=="assembled") {
    echo(["preview-mm","名义合盖高度",rim_z+lid_t]);
    echo(["preview-mm","扩展仓净宽",bay_w]);
    echo(["preview-line","top",str(bay_w," 侧仓净宽"),
          [bay_x,cavity_max.y],[bay_x+bay_w,cavity_max.y],"above",0]);
    echo(["preview-note",str("整机 Z 外廓含 0.1 mm 预览分缝；名义合盖高度 ",rim_z+lid_t,
          " mm。接口开口尺寸待实物复核。")]);
}

if ($preview_dimensions && part=="base") {
    width_pitch=pcb_holes[1].x-pcb_holes[0].x;
    length_pitch=pcb_holes[2].y-pcb_holes[0].y;
    echo(["preview-mm","主板四个固定柱中心距",[width_pitch,length_pitch]]);
    echo(["preview-mm","固定柱试装底孔径",pilot_d]);
    echo(["preview-mm","板下固定柱高度",standoff_h]);
    echo(["preview-mm","扩展仓净宽",bay_w]);
    echo(["preview-mm","隔筋过线口宽",wire_gap[1]-wire_gap[0]]);
    echo(["preview-line","top",str(width_pitch," 柱距"),pcb_holes[2],pcb_holes[3],"above",0]);
    echo(["preview-line","top",str(length_pitch," 柱距"),pcb_holes[0],pcb_holes[2],"left",1]);
    echo(["preview-line","top",str(bay_w," 侧仓"),[bay_x,cavity_max.y],[bay_x+bay_w,cavity_max.y],"above",0]);
    boss_top=floor_t+standoff_h;
    left=(boss_d-pilot_d)/2;
    right=(boss_d+pilot_d)/2;
    echo(["preview-profile","固定柱中心剖面",[[0,0],[boss_d,0],[boss_d,boss_top],[right,boss_top],
          [right,floor_t],[left,floor_t],[left,boss_top],[0,boss_top]]]);
    echo(["preview-line","profile",str(pilot_d," 底孔"),[left,boss_top],[right,boss_top],"above",0]);
    echo(["preview-line","profile",str(standoff_h," 柱高"),[boss_d,floor_t],[boss_d,boss_top],"right",0]);
    echo(["preview-note","柱底孔用于 M3 塑料自攻试装，接口及螺丝配合待实测。"]);
}

if ($preview_dimensions && part=="lid") {
    echo(["preview-mm","盖板厚度",lid_t]);
    echo(["preview-mm","定位片伸出高度",lip_h]);
    echo(["preview-mm","定位片厚度",lip_t]);
    echo(["preview-line","front",str(lid_t," 盖板"),[outer_min.x,0],[outer_min.x,lid_t],"left",0]);
    tab_x=cavity_max.x-lip_gap;
    echo(["preview-line","front",str(lip_h),[tab_x,lid_t],[tab_x,lid_t+lip_h],"right",1]);
    echo(["preview-note",str("上盖外表面朝下；定位片伸出盖板 ",lip_h," mm。")]);
}
