include <../openscad/esp32-c6-devkitc-1-case.scad>

if($preview_dimensions && part=="assembled") {
    port_center_z=pcb_top+(usb_z_bottom+usb_z_top)/2;
    port_height=usb_z_top-usb_z_bottom;
    port_pitch=usb_x[1]-usb_x[0];
    echo(["preview-mm","USB-C 通孔宽 × 高",[usb_open_w,port_height]]);
    echo(["preview-mm","两 USB-C 中心距",port_pitch]);
    echo(["preview-mm","接口中心距底面",port_center_z]);
    for(cx=usb_x)
        echo(["preview-capsule","front",cx,port_center_z,usb_open_w,port_height]);
    echo(["preview-line","front",str(port_pitch," 接口中心距"),
          [usb_x[0],port_center_z],[usb_x[1],port_center_z],"above",0]);
    echo(["preview-line","front",str(port_center_z),[usb_x[0],0],
          [usb_x[0],port_center_z],"left",0]);
    echo(["preview-note",str("双 USB-C 通孔 ",usb_open_w," × ",port_height,
          " mm，首个孔中心距左外壁 ",usb_x[0]-x0," mm")]);
}

if($preview_dimensions && part=="base") {
    anchor_y=rear_support_anchor-front_gap;
    step_y=rear_support_step-front_gap;
    center_y=anchor_y+rear_support_extension/2;
    echo(["preview-note",str(rear_support_anchor," 基准和 ",rear_support_step," 台阶均从 USB 端内壁起量")]);
    for(x=rear_support_x)
        echo(["preview-ellipse",x,center_y,support_d,support_d+rear_support_extension]);
    echo(["preview-line","top",str(rear_support_anchor," 基准"),[rear_support_x[0],-front_gap],[rear_support_x[0],anchor_y],"left",1]);
    echo(["preview-line","top",str("台阶 ",rear_support_step),[rear_support_x[1],-front_gap],[rear_support_x[1],step_y],"right",0]);
    echo(["preview-line","top",str(support_d),[rear_support_x[0]-support_d/2,center_y],
          [rear_support_x[0]+support_d/2,center_y],"above",0]);
    a=rear_support_anchor-support_d/2;
    b=rear_support_anchor+support_d/2+rear_support_extension;
    z=pcb_bottom+rear_support_step_h;
    echo(["preview-profile","后柱中心剖面",[[a,floor_t],[b,floor_t],[b,z],
          [rear_support_step,z],[rear_support_step,pcb_bottom],[a,pcb_bottom]]]);
    echo(["preview-line","profile",str(b-a),[a,floor_t],[b,floor_t],"below",0]);
    echo(["preview-line","profile",str(rear_support_step_h),[rear_support_step,pcb_bottom],[rear_support_step,z],"right",0]);
}

if($preview_dimensions && part=="lid") {
    button_pitch=button_xy[1][0]-button_xy[0][0];
    snap_pitch=snap_ys[1]-snap_ys[0];
    snap_x=board_w+side_gap-lid_gap;
    echo(["preview-mm","盖板厚度",lid_t]);
    echo(["preview-mm","BOOT 与 RESET 顶杆中心距",button_pitch]);
    echo(["preview-mm","同侧卡扣中心距",snap_pitch]);
    echo(["preview-line","front",str(lid_t," 盖板"),[x0,0],[x0,lid_t],"left",0]);
    echo(["preview-line","top",str(button_pitch," 顶杆中心距"),
          button_xy[0],button_xy[1],"above",0]);
    echo(["preview-line","top",str(snap_pitch," 卡扣中心距"),
          [snap_x,snap_ys[0]],[snap_x,snap_ys[1]],"right",0]);
}
