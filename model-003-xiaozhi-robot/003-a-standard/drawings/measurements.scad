include <../openscad/retro-desktop.scad>

if ($preview_dimensions && part=="assembled") {
    echo(["preview-mm","机箱主体宽 × 深 × 高",[base_size.x,base_size.y,base_size.z+deck_t]]);
    echo(["preview-mm","显示器可视开窗",screen_window]);
    echo(["preview-line","top",str(base_size.x," 机箱主体宽"),
          [0,base_size.y],[base_size.x,base_size.y],"above",0]);
    echo(["preview-note",str("显示器名义仰角 ",screen_tilt,"°；支柱与底座分件粘接，底座燕尾槽为一体。")]);
}

if ($preview_dimensions && part=="body") {
    echo(["preview-mm","机箱主体壁厚",wall]);
    echo(["preview-mm","麦克风中心孔径",mic_port_d]);
    echo(["preview-mm","麦克风内沉位直径",mic_relief_d]);
    echo(["preview-mm","沉位最薄壁厚",mic_face_t]);
    echo(["preview-mm","喇叭托块试装底孔径",speaker_pilot_d]);
    echo(["preview-mm","燕尾槽嵌条止口深度",keyboard_track_insert_depth]);
    echo(["preview-mm","槽顶斜面角度",45]);
    echo(["preview-capsule","front",mic_xz[0],mic_xz[1],mic_port_d,mic_port_d]);
    echo(["preview-line","front",str(mic_xz[1]," 麦孔中心高"),
          [mic_xz[0],0],mic_xz,"left",0]);
    echo(["preview-note",str("前麦孔 Ø",mic_port_d,"；内沉位 Ø",mic_relief_d,
          "，局部壁厚 ",mic_face_t,"；喇叭托块底孔 Ø",speaker_pilot_d,"，均为试装设计值。")]);
}

if ($preview_dimensions && part=="s3-fit") {
    x=s3_origin.x;
    y=s3_origin.y;
    width=s3_pcb.y;
    length=s3_pcb.x;
    echo(["preview-mm","S3 PCB 长 × 宽 × 厚",s3_pcb]);
    echo(["preview-mm","承托柱中心距",s3_post_pitch]);
    echo(["preview-mm","天线端侧挡标称净宽",width+2*s3_edge_gap]);
    echo(["preview-line","top",str(length," PCB 长"),[x,y+width],[x+length,y+width],"above",0]);
    echo(["preview-line","top",str(width," PCB 宽"),[x+length,y],[x+length,y+width],"right",0]);
    echo(["preview-note",str("USB-C 端板边靠左内壁，低台高 ",s3_seat_h,"，端挡高出低台 ",
          s3_corner_rise," mm。柱中心距左内壁 ",s3_post_x,"，两柱间距 ",s3_post_pitch," mm。")]);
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

if ($preview_dimensions && (part=="stand" || part=="stand-print")) {
    echo(["preview-mm","支架底座宽 × 深",[stand_foot.x,stand_foot.y]]);
    echo(["preview-mm","底座前沿高度",stand_front_height]);
    echo(["preview-mm","支柱插座位置距底面",stand_joint_floor]);
    echo(["preview-mm","一体燕尾槽深度",keyboard_track_depth]);
    echo(["preview-mm","燕尾槽口 × 槽底宽",keyboard_track_height]);
    if (part=="stand-print") {
        h=stand_foot.y;
        echo(["preview-line","top",str(keyboard_track_height.x," 槽口"),
              [0,keyboard_track_z-keyboard_track_height.x/2],
              [0,keyboard_track_z+keyboard_track_height.x/2],"right",0]);
        echo(["preview-line","front",str(keyboard_track_depth," 槽深"),
              [0,h-keyboard_track_depth],[0,h],"right",0]);
    }
    echo(["preview-note","底座后沿贴板、槽口朝上，中央斜插座用于粘接独立支柱。"]);
}

if ($preview_dimensions && part=="stand-neck") {
    cable_height=stand_cable_d+stand_rise;
    cable_center=stand_cable_lower_z+stand_rise/2-stand_joint_floor-stand_joint_gap;
    echo(["preview-mm","穿线孔宽 × 高",[stand_cable_d,cable_height]]);
    echo(["preview-mm","插脚宽 × 深",stand_joint_sizes[0]]);
    echo(["preview-mm","插脚有效高度",stand_foot.z-stand_joint_floor-stand_joint_gap]);
    echo(["preview-capsule","front",0,cable_center,stand_cable_d,cable_height]);
    echo(["preview-line","front",str(stand_cable_d," 穿线宽"),
          [-stand_cable_d/2,cable_center],[stand_cable_d/2,cable_center],"above",0]);
    echo(["preview-line","front",str(cable_height," 孔高"),[0,cable_center-cable_height/2],
          [0,cable_center+cable_height/2],"left",0]);
    echo(["preview-note","插脚朝下打印。穿线孔和屏幕挂扣沿用 V0.8，线束仍待实测。"]);
}

if ($preview_dimensions && part=="stand-key") {
    echo(["preview-mm","键头宽 × 深 × 厚",key_head]);
    echo(["preview-mm","插舌宽 × 深 × 高",dock_pin]);
    echo(["preview-line","top",str(dock_pin.x," 插舌宽"),
          [-dock_pin.x/2,0],[dock_pin.x/2,0],"above",0]);
    echo(["preview-note","同一种定位键，装配使用 2 件。"]);
}

if ($preview_dimensions && part=="keyboard") {
    tongue_x=keyboard_tongue_x()-keyboard_insert_gap;
    pocket_width=keyboard_tongue_length+2*keyboard_insert_gap;
    echo(["preview-mm","键盘主体宽 × 深",keyboard_size]);
    echo(["preview-mm","后沿嵌条凹位宽度",pocket_width]);
    echo(["preview-line","top",str(pocket_width," 榫条凹位"),
          [tongue_x,keyboard_size.y],[tongue_x+pocket_width,keyboard_size.y],"above",0]);
    echo(["preview-note","键帽和底座一体打印，独立燕尾榫贴合后沿台阶及深度止挡。"]);
}

if ($preview_dimensions && part=="keyboard-tongue") {
    echo(["preview-mm","燕尾榫长度",keyboard_tongue_length]);
    echo(["preview-mm","嵌入键盘深度",keyboard_tongue_pad_depth]);
    echo(["preview-mm","燕尾头截面高度",1.86]);
    echo(["preview-line","top",str(keyboard_tongue_length," 榫长"),
          [0,0],[keyboard_tongue_length,0],"below",0]);
    echo(["preview-note","宽粘接面朝下，凸榫朝上；配合截面沿用 V0.8。"]);
}

if ($preview_dimensions && part=="chassis-track") {
    low=keyboard_track_insert_z.x;
    front_top=keyboard_track_insert_z.y;
    depth=keyboard_track_insert_depth;
    mouth=keyboard_track_height.x/2;
    root=keyboard_track_height.y/2;
    center=keyboard_track_z;
    echo(["preview-mm","对应外壳宽度",base_size.x]);
    echo(["preview-mm","燕尾槽深度",keyboard_track_depth]);
    echo(["preview-mm","燕尾槽口 × 槽底宽",keyboard_track_height]);
    echo(["preview-mm","接合斜面角度",45]);
    echo(["preview-profile","嵌条截面 · 装配姿态",
          [[0,low],[depth,low],[depth,front_top-depth],[0,front_top],
           [0,center+mouth],[keyboard_track_depth,center+root],
           [keyboard_track_depth,center-root],[0,center-mouth]]]);
    echo(["preview-line","profile",str(keyboard_track_height.x," 槽口"),
          [0,center-mouth],[0,center+mouth],"left",0]);
    echo(["preview-line","profile",str(depth," 粘接深度"),[0,low],[depth,low],"below",0]);
    echo(["preview-note","外侧斜面 45°，槽口朝上打印。燕尾配合与一体支架底座相同。"]);
}
