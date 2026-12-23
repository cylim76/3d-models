include <../openscad/retro-desktop.scad>

module keyboard_slot_dimensions(upper,back,title) {
    h=keyboard_track_neck_h/2;
    section=keyboard_track_section();
    echo(["preview-mm","圆槽直径",keyboard_track_d]);
    echo(["preview-mm","槽颈长度 × 槽口高度",[keyboard_track_neck_length,keyboard_track_neck_h]]);
    echo(["preview-mm","圆槽总深度",keyboard_track_depth]);
    echo(["preview-profile",title,
          concat([[0,0],[back,0],[back,upper],[0,upper]],
                 [for (i=[len(section)-1:-1:0]) [max(0,section[i].x),keyboard_track_z+section[i].y]])]);
    echo(["preview-line","profile",str(keyboard_track_neck_h," 槽口"),
          [0,keyboard_track_z-h],[0,keyboard_track_z+h],"left",0]);
    echo(["preview-line","profile",str("Ø",keyboard_track_d),
          [keyboard_track_center,keyboard_track_z-keyboard_track_d/2],
          [keyboard_track_center,keyboard_track_z+keyboard_track_d/2],"right",0]);
    echo(["preview-line","profile",str(keyboard_track_neck_length," 槽颈"),
          [0,keyboard_track_z-h],[keyboard_track_neck_length,keyboard_track_z-h],"below",0]);
}

if ($preview_dimensions && part=="assembled") {
    echo(["preview-mm","机箱主体宽 × 深 × 高",[base_size.x,base_size.y,base_size.z+deck_t]]);
    echo(["preview-mm","显示器可视开窗",screen_window]);
    echo(["preview-line","top",str(base_size.x," 机箱主体宽"),
          [0,base_size.y],[base_size.x,base_size.y],"above",0]);
    echo(["preview-note",str("显示器名义仰角 ",screen_tilt,"°；支柱与底座分件粘接，底座燕尾槽为一体。")]);
}

if ($preview_dimensions && part=="body") {
    echo(["preview-mm","机箱主体壁厚",wall]);
    echo(["preview-mm","LG 与麦克风沉槽深度",[front_insert_depth,mic_socket_depth]]);
    echo(["preview-mm","LG 与麦克风沉槽直径",
          [lg_badge_d+2*front_insert_clearance,2*(mic_grille_r+front_insert_clearance)]]);
    echo(["preview-mm","麦克风罩后方八角通口对边",2*mic_opening_r]);
    echo(["preview-mm","喇叭托块试装底孔径",speaker_pilot_d]);
    echo(["preview-mm","PH2.0 共用托台深度",socket_seat_depth]);
    echo(["preview-mm","PH2.0 6 针背板开孔",[rear_sockets[0][3],rear_sockets[0][4]]]);
    echo(["preview-mm","PH2.0 4 针背板开孔",[rear_sockets[1][3],rear_sockets[1][4]]]);
    echo(["preview-mm","PH2.0 2 针背板开孔",[rear_sockets[2][3],rear_sockets[2][4]]]);
    echo(["preview-mm","USB-C 电源背板开孔",usb_power_opening]);
    echo(["preview-mm","S3 USB-C 外侧沉口余厚",s3_usb_recess_wall]);
    echo(["preview-mm","S3 USB-C 沉口外缘圆角",s3_usb_recess_rim_r]);
    echo(["preview-mm","USB-C 电源托台深度",usb_power_tray_depth]);
    rear_inner_y=base_size.y-wall;
    echo(["preview-line","top",str(socket_seat_depth," PH2.0"),
          [rear_sockets[0][0],rear_inner_y-socket_seat_depth],
          [rear_sockets[0][0],rear_inner_y],"left",1]);
    echo(["preview-line","top",str(usb_power_tray_depth," USB-C 托台"),
          [usb_power_x,rear_inner_y-usb_power_tray_depth],[usb_power_x,rear_inner_y],"right",0]);
    echo(["preview-mm","圆槽中心距外底面",keyboard_track_z]);
    keyboard_slot_dimensions(keyboard_track_back_height,keyboard_track_back,"机箱前壁圆槽截面");
    echo(["preview-line","front",str(mic_xz[1]," 孔罩中心高"),
          [mic_xz[0],0],mic_xz,"left",0]);
    echo(["preview-note",str("背板 PH2.0 4 针开孔 ",rear_sockets[1][3]," × ",rear_sockets[1][4],
          " mm。前壁内侧加厚托住圆槽。")]);
}

if ($preview_dimensions && part=="lg-badge") {
    echo(["preview-mm","圆章底部标称直径",lg_badge_d]);
    echo(["preview-mm","阴刻线宽",lg_stroke]);
    echo(["preview-mm","阴刻深度",lg_engrave_depth]);
    echo(["preview-mm","球面中心相对机箱正面凸出",lg_crown]);
    echo(["preview-line","top",str("Ø",lg_badge_d," 圆章"),
          [-lg_badge_d/2,0],[lg_badge_d/2,0],"above",0]);
    echo(["preview-note",str("平底贴板。中心凸出 ",lg_crown," mm，沿弧面阴刻深 ",lg_engrave_depth," mm。")]);
}

if ($preview_dimensions && part=="mic-grille") {
    diameter=2*mic_grille_r;
    installed_height=mic_face_t+mic_dome_rise-mic_socket_depth;
    echo(["preview-mm","孔罩标称直径",diameter]);
    echo(["preview-mm","透孔面等厚",mic_face_t]);
    echo(["preview-mm","球面弓高",mic_dome_rise]);
    echo(["preview-mm","球面中心相对机箱正面凸出",installed_height]);
    echo(["preview-mm","中心孔径",mic_port_d]);
    echo(["preview-mm","环形孔的孔径",[mic_hole_rings[0][1],mic_hole_rings[1][1]]]);
    echo(["preview-line","top",str("Ø",diameter," 孔罩"),
          [-diameter/2,0],[diameter/2,0],"above",0]);
    echo(["preview-capsule","top",0,0,mic_port_d,mic_port_d]);
    echo(["preview-line","top",str("Ø",mic_port_d," 中心孔"),
          [0,-mic_port_d/2],[0,mic_port_d/2],"right",0]);
    echo(["preview-note",str("外圈平放。共 35 孔，透孔区等厚 ",mic_face_t," mm，球面弓高 ",mic_dome_rise," mm。")]);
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

if ($preview_dimensions && part=="amp-fit") {
    front=amp_pcb.x;
    top=amp_pcb.y;
    hole=[front-amp_hole_from_front_top.x,top-amp_hole_from_front_top.y];
    tray_gap=amp_usb_board_gap+usb_power_pcb.y-usb_power_tray_depth;
    echo(["preview-mm","功放板占位",amp_pcb]);
    echo(["preview-mm","上孔距前边 × 上边（暂定）",amp_hole_from_front_top]);
    echo(["preview-mm","至 USB-C 转接板",amp_usb_board_gap]);
    echo(["preview-mm","至 USB-C 塑料托台",tray_gap]);
    echo(["preview-mm","止转挡块与板边标称间隙",amp_edge_gap]);
    echo(["preview-mm","挡块高度（距内底）",amp_edge_stop.z]);
    echo(["preview-mm","功放板下缘距内底",amp_floor_gap]);
    echo(["preview-mm","右壁螺丝柱外径 × 长度",[amp_boss_d,amp_boss_reach]]);
    echo(["preview-mm","自攻盲孔直径 × 深度",[amp_pilot_d,amp_pilot_depth]]);
    echo(["preview-profile","功放板上孔",[[0,0],[front,0],[front,top],[0,top]]]);
    echo(["preview-capsule","profile",hole.x,hole.y,3.2,3.2]);
    echo(["preview-line","profile",str(amp_hole_from_front_top.x," 到前边"),
          hole,[front,hole.y],"above",0]);
    echo(["preview-line","profile",str(amp_hole_from_front_top.y," 到上边"),
          hole,[hole.x,top],"right",0]);
    echo(["preview-note",str("前后挡块各留 ",amp_edge_gap," mm 止转间隙，板下净空 ",
          amp_floor_gap," mm。功放上孔尺寸待实测。")]);
}

if ($preview_dimensions && part=="lid") {
    pin_pitch=pin_x()[1]-pin_x()[0];
    echo(["preview-mm","盖板厚度",deck_t]);
    echo(["preview-mm","两定位孔中心距",pin_pitch]);
    echo(["preview-mm","盖板定位孔 长 × 宽",lid_key_hole_size]);
    echo(["preview-mm","滑轨单侧预留间隙",rail_gap]);
    echo(["preview-line","top",str(pin_pitch," 定位孔中心距"),
          [pin_x()[0],base_size.y-neck_y],[pin_x()[1],base_size.y-neck_y],"above",0]);
    echo(["preview-line","front",str(deck_t," 盖板"),[0,0],[0,deck_t],"left",0]);
    echo(["preview-note",str("上盖外表面朝下。两定位孔均为 ",lid_key_hole_size.x," × ",lid_key_hole_size.y," mm。")]);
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
    echo(["preview-mm","底座底面键头槽 长 × 宽",stand_key_pocket_size]);
    keyboard_slot_dimensions(stand_front_height,keyboard_track_depth+1.1,"底座前沿圆槽截面");
    echo(["preview-note",str("底面键头槽 ",stand_key_pocket_size.x," × ",stand_key_pocket_size.y,
          " mm。底座后沿贴板，前沿圆槽朝上。")]);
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
    tongue_x=keyboard_tongue_x();
    tip=keyboard_tongue_tip();
    center=keyboard_case_gap+keyboard_track_center;
    r=keyboard_head_d/2;
    echo(["preview-mm","键盘主体宽 × 深",keyboard_size]);
    echo(["preview-mm","圆头滑榫长度",keyboard_tongue_length]);
    echo(["preview-mm","圆头直径",keyboard_head_d]);
    echo(["preview-mm","榫颈高度",keyboard_neck_h]);
    echo(["preview-mm","槽内直颈长",keyboard_neck_length_at_face]);
    echo(["preview-mm","圆头底部平面宽",keyboard_head_land]);
    echo(["preview-profile","圆头滑榫截面",
          keyboard_round_profile(keyboard_head_d,keyboard_neck_h,0,center,keyboard_head_land)]);
    echo(["preview-line","profile",str("Ø",keyboard_head_d),
          [center,-r],[center,r],"right",0]);
    echo(["preview-line","profile",str(keyboard_neck_h," 榫颈"),
          [0,-keyboard_neck_h/2],[0,keyboard_neck_h/2],"left",0]);
    echo(["preview-line","profile",str(round(keyboard_neck_length_at_face*100)/100," 槽内直颈"),
          [keyboard_case_gap,keyboard_neck_h/2],[keyboard_case_gap+keyboard_neck_length_at_face,keyboard_neck_h/2],"above",0]);
    echo(["preview-line","top",str(keyboard_tongue_length," 一体榫长"),
          [tongue_x,tip],[tongue_x+keyboard_tongue_length,tip],"above",0]);
    echo(["preview-note","圆头底部保留 0.85 mm 宽平面，左右两端带导入段。"]);
}
