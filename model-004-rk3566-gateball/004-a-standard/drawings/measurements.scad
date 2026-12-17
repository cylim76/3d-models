include <../openscad/enclosure.scad>

if ($preview_dimensions && part=="assembled") {
    echo(["preview-mm","名义合盖高度",lid_z]);
    echo(["preview-mm","扩展仓净宽",bay_w]);
    echo(["preview-mm","滑轨单侧间隙",slide_gap]);
    echo(["preview-line","top",str(round((cover_front_y-cover_back_y)*100)/100," 滑盖长"),
          [cavity_max.x-slide_gap,cover_back_y],[cavity_max.x-slide_gap,cover_front_y],"right",0]);
    echo(["preview-line","top",str(bay_w," 侧仓净宽"),
          [bay_x,cavity_max.y],[bay_x+bay_w,cavity_max.y],"above",0]);
    echo(["preview-note","上盖从背面接口窗同侧滑入，向主接口方向推至止挡。"]);
}

if ($preview_dimensions && part=="base") {
    width_pitch=pcb_holes[1].x-pcb_holes[0].x;
    length_pitch=pcb_holes[2].y-pcb_holes[0].y;
    echo(["preview-mm","主板四个固定柱中心距",[width_pitch,length_pitch]]);
    echo(["preview-mm","固定柱试装底孔径",pilot_d]);
    echo(["preview-mm","板下固定柱高度",standoff_h]);
    echo(["preview-mm","扩展仓净宽",bay_w]);
    echo(["preview-mm","隔筋过线口宽",wire_gap[1]-wire_gap[0]]);
    rear_x_min=pcb_size.x-rear_row_inset-rear_row_width-rear_window_clearance;
    rear_x_max=pcb_size.x-rear_side_insert_inset+rear_window_clearance;
    rear_z_min=pcb_top-rear_window_clearance;
    rear_height=rear_connector_height+2*rear_window_clearance;
    echo(["preview-mm","背面接口共用窗口",[rear_x_max-rear_x_min,rear_height]]);
    echo(["preview-mm","右侧长圆孔",side_slot_size]);
    echo(["preview-line","front",str(rear_x_max-rear_x_min," 背面窗口"),
          [rear_x_min,rear_z_min],[rear_x_max,rear_z_min],"above",0]);
    echo(["preview-line","top",str(width_pitch," 柱距"),pcb_holes[2],pcb_holes[3],"above",0]);
    echo(["preview-line","top",str(length_pitch," 柱距"),pcb_holes[0],pcb_holes[2],"left",1]);
    echo(["preview-line","top",str(bay_w," 侧仓"),[bay_x,cavity_max.y],[bay_x+bay_w,cavity_max.y],"above",0]);
    boss_top=floor_t+standoff_h;
    left=(boss_d-pilot_d)/2;
    right=(boss_d+pilot_d)/2;
    echo(["preview-profile","固定柱中心剖面",[[0,0],[boss_d,0],[boss_d,boss_top],[right,boss_top],
          [right,floor_t],[left,floor_t],[left,boss_top],[0,boss_top]]]);
    echo(["preview-line","profile",str(pilot_d," 底孔"),[left,boss_top],[right,boss_top],"below",0]);
    echo(["preview-line","profile",str(standoff_h," 柱高"),[boss_d,floor_t],[boss_d,boss_top],"right",0]);
    echo(["preview-note",str("侧孔自背面 PCB 边起 ",side_slot_back_inset,
          " mm，三处天线孔径 ",antenna_hole_d," mm。柱底孔用于 M3 塑料自攻试装。")]);
}

if ($preview_dimensions && part=="lid") {
    echo(["preview-mm","盖板厚度",lid_t]);
    echo(["preview-mm","滑榫单侧外伸",slide_depth]);
    echo(["preview-mm","后缘指扣深度",slide_grip_depth]);
    edge=5;
    ramp=lid_t-slide_land-slide_depth;
    echo(["preview-profile","滑榫端面局部",[[0,0],[edge,0],[edge,ramp],
          [edge+slide_depth,lid_t-slide_land],[edge+slide_depth,lid_t],[0,lid_t]]]);
    echo(["preview-line","profile",str(slide_depth," 榫宽"),[edge,ramp],
          [edge+slide_depth,lid_t-slide_land],"above",0]);
    echo(["preview-note","上盖外表面朝下平放打印；两侧 45° 斜面沿导轨滑入。"]);
}

if ($preview_dimensions && (part=="base" || part=="lid")) {
    echo(["preview-mm",str("通风长圆孔（两列各 ",vent_rows," 条）"),vent_size]);
    echo(["preview-mm","通风孔中心距",vent_pitch]);
    echo(["preview-line","top",str(vent_size.x," 通风孔长"),
          [vent_columns[0]-vent_size.x/2,vent_first_y],
          [vent_columns[0]+vent_size.x/2,vent_first_y],"below",1]);
}
