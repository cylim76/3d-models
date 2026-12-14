include <../openscad/esp32-c6-devkitc-1-case.scad>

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
