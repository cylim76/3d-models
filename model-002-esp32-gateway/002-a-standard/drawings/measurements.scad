include <../openscad/enclosure.scad>

if ($preview_dimensions) {
    inner_length=length-2*wall;
    inner_width=width-2*wall;
    echo(["preview-mm","内腔长 × 宽 × 深",[inner_length,inner_width,height-wall]]);
    echo(["preview-mm","侧壁与底板厚度",wall]);
    echo(["preview-mm","外角半径",radius]);
    echo(["preview-line","top",str(inner_length," 内长"),
          [wall,width/2],[length-wall,width/2],"above",0]);
    echo(["preview-profile","底盒中部纵剖面",[[0,0],[length,0],[length,height],[length-wall,height],
          [length-wall,wall],[wall,wall],[wall,height],[0,height]]]);
    echo(["preview-line","profile",str(wall," 底厚"),[length,0],[length,wall],"right",0]);
    echo(["preview-note","开口底盒 Demo，仅标当前单件和内腔尺寸；硬件与上盖待设计。"]);
}
