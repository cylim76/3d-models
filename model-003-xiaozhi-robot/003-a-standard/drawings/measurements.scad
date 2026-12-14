include <../openscad/retro-desktop.scad>

if ($preview_dimensions && part=="assembled") {
    echo(["preview-mm","机箱主体宽 × 深 × 高",[base_size.x,base_size.y,base_size.z+deck_t]]);
    echo(["preview-mm","显示器可视开窗",screen_window]);
    echo(["preview-line","top",str(base_size.x," 机箱主体宽"),
          [0,base_size.y],[base_size.x,base_size.y],"above",0]);
    echo(["preview-note",str("合盖整机含微缩键盘，显示器名义仰角 ",screen_tilt,"°。")]);
}

if ($preview_dimensions && part=="body") {
    echo(["preview-mm","机箱主体壁厚",wall]);
    echo(["preview-mm","麦克风中心孔径",mic_port_d]);
    echo(["preview-mm","麦克风内沉位直径",mic_relief_d]);
    echo(["preview-mm","沉位最薄壁厚",mic_face_t]);
    echo(["preview-mm","喇叭托块试装底孔径",speaker_pilot_d]);
    echo(["preview-capsule","front",mic_xz[0],mic_xz[1],mic_port_d,mic_port_d]);
    echo(["preview-line","front",str(mic_xz[1]," 麦孔中心高"),
          [mic_xz[0],0],mic_xz,"left",0]);
    echo(["preview-note",str("前麦孔 Ø",mic_port_d,"；内沉位 Ø",mic_relief_d,
          "，局部壁厚 ",mic_face_t,"；喇叭托块底孔 Ø",speaker_pilot_d,"，均为试装设计值。")]);
}

if ($preview_dimensions && part=="lid") {
    pin_pitch=pin_x()[1]-pin_x()[0];
    echo(["preview-mm","盖板厚度",deck_t]);
    echo(["preview-mm","两定位孔中心距",pin_pitch]);
    echo(["preview-mm","滑轨单侧预留间隙",rail_gap]);
    echo(["preview-line","top",str(pin_pitch," 定位孔中心距"),
          [pin_x()[0],base_size.y-neck_y],[pin_x()[1],base_size.y-neck_y],"above",0]);
    echo(["preview-line","front",str(deck_t," 盖板"),[0,0],[0,deck_t],"left",0]);
    echo(["preview-note",str("上盖按打印姿态展示，外表面朝下；单侧滑轨标称配合间隙 ",rail_gap," mm。")]);
}

if ($preview_dimensions && part=="screen-shell") {
    centers=screen_hole_centers();
    echo(["preview-mm","屏幕固定柱中心距",screen_mount_pitch]);
    echo(["preview-mm","固定柱外径",screen_boss_d]);
    echo(["preview-mm","自攻试装底孔径",screen_pilot_d]);
    echo(["preview-line","front",str(screen_mount_pitch.x," 固定柱横距"),centers[1],centers[3],"above",0]);
    echo(["preview-line","front",str(screen_mount_pitch.y," 纵距"),centers[0],centers[1],"left",0]);
    echo(["preview-note",str("四根固定柱外径 Ø",screen_boss_d,"，试装底孔 Ø",screen_pilot_d,
          "；接线口及螺丝配合待实测。")]);
}

if ($preview_dimensions && part=="bezel") {
    left=screen_center_x-screen_window.x/2;
    right=screen_center_x+screen_window.x/2;
    bottom=screen_center_z-screen_window.y/2;
    top=screen_center_z+screen_window.y/2;
    echo(["preview-mm","可视开窗宽 × 高",screen_window]);
    echo(["preview-mm","前框总深",bezel_depth]);
    echo(["preview-mm","贴屏边厚度",screen_lip_t]);
    echo(["preview-line","front",str(screen_window.x," 开窗宽"),[left,top],[right,top],"above",0]);
    echo(["preview-line","front",str(screen_window.y," 窗高"),[left,bottom],[left,top],"left",0]);
    echo(["preview-note",str("贴屏边厚 ",screen_lip_t," mm，前缘倒角 ",screen_chamfer," mm。")]);
}

if ($preview_dimensions && part=="stand") {
    cable_height=stand_cable_d+stand_rise;
    cable_center=stand_cable_lower_z+stand_rise/2;
    echo(["preview-mm","穿线孔宽 × 高",[stand_cable_d,cable_height]]);
    echo(["preview-mm","支架底座宽 × 深",[stand_foot.x,stand_foot.y]]);
    echo(["preview-mm","底座前沿高度",stand_front_height]);
    echo(["preview-capsule","front",0,cable_center,stand_cable_d,cable_height]);
    echo(["preview-line","front",str(stand_cable_d," 穿线宽"),
          [-stand_cable_d/2,cable_center],[stand_cable_d/2,cable_center],"above",0]);
    echo(["preview-line","front",str(cable_height," 孔高"),[0,cable_center-cable_height/2],
          [0,cable_center+cable_height/2],"left",0]);
    echo(["preview-note","穿线长圆孔为模型名义尺寸，接头外廓及线束转弯仍待实测。"]);
}

if ($preview_dimensions && part=="stand-key") {
    echo(["preview-mm","键头宽 × 深 × 厚",key_head]);
    echo(["preview-mm","插舌宽 × 深 × 高",dock_pin]);
    echo(["preview-line","top",str(dock_pin.x," 插舌宽"),
          [-dock_pin.x/2,0],[dock_pin.x/2,0],"above",0]);
    echo(["preview-note","同一种定位键，装配使用 2 件。"]);
}

if ($preview_dimensions && part=="keyboard") {
    tongue_x=(keyboard_size.x-keyboard_tongue_length)/2;
    echo(["preview-mm","键盘主体宽 × 深",keyboard_size]);
    echo(["preview-mm","燕尾凸榫长度",keyboard_tongue_length]);
    echo(["preview-line","top",str(keyboard_tongue_length," 燕尾凸榫"),
          [tongue_x,keyboard_size.y],[tongue_x+keyboard_tongue_length,keyboard_size.y],"above",0]);
    echo(["preview-note","键帽、底座和侧滑凸榫为一个建模件。"]);
}
