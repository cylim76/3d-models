// A separately printed, miniature full-size 104-key keyboard.
keyboard_size = [136,43];
keyboard_pitch = [5.6,5.6];
keyboard_margin = [3,3.8];
keyboard_legends = true;
keyboard_case_h = [3,5];
keyboard_case_gap = 0.45;
keyboard_track_z = 3.2;
keyboard_head_d = 2.6;
keyboard_neck_h = 1.1;
keyboard_head_land = 0.85; // Width of the shallow flat along the underside.
keyboard_track_d = 2.4; // Intentional interference for the fit trial.
keyboard_track_neck_h = 1.4;
keyboard_track_neck_length = 0.8; // Front face to the end of the straight throat.
keyboard_track_center = keyboard_track_neck_length
                        +sqrt(pow(keyboard_track_d/2,2)-pow(keyboard_track_neck_h/2,2));
keyboard_track_depth = keyboard_track_center+keyboard_track_d/2;
keyboard_neck_length_at_face = keyboard_track_center
                               -sqrt(pow(keyboard_head_d/2,2)-pow(keyboard_neck_h/2,2));
keyboard_track_back = 4.8;
keyboard_track_back_height = keyboard_track_z+keyboard_track_d/2+0.95;
keyboard_tongue_length = 90;
keyboard_tongue_lead = 1.5;
keyboard_tongue_root_depth = 2.2;
keyboard_tongue_root_z = [1.45,4.05];
keyboard_nav_column = 15.55;
keyboard_numpad_column = 19.10;
keyboard_rows = [
    [[1.25,"Ctrl",1],[1.25,"Win",1],[1.25,"Alt",1],[6.25,""],[1.25,"Alt",1],
     [1.25,"Win",1],[1.25,"Menu",1],[1.25,"Ctrl",1]],
    concat([[2.25,"Shift",1]], letter_keys(["Z","X","C","V","B","N","M",",",".","/"]),
           [[2.75,"Shift",1]]),
    concat([[1.75,"Caps",1]], letter_keys(["A","S","D","F","G","H","J","K","L",";","'"]),
           [[2.25,"Enter",1]]),
    concat([[1.5,"Tab",1]], letter_keys(["Q","W","E","R","T","Y","U","I","O","P","[","]"]),
           [[1.5,"\\",1]]),
    concat(letter_keys(["~","1","2","3","4","5","6","7","8","9","0","-","="]),[[2,"Bksp",1]])
];

function letter_keys(labels) = [for (label=labels) [1,label]];
function key_offset(row,i) = i==0 ? 0 : key_offset(row,i-1)+row[i-1].x;
function keyboard_deck_z(y) =
    keyboard_case_h.x+(keyboard_case_h.y-keyboard_case_h.x)*y/keyboard_size.y;

function keyboard_round_profile(diameter,neck_height,neck_start,center,land=0) =
    let(r=diameter/2, h=neck_height/2, a=asin(h/r), bottom=-sqrt(r*r-land*land/4))
        concat([[neck_start,-h]],
               [for (i=[0:96]) let(t=180+a+(360-2*a)*i/96)
                    [center+r*cos(t),max(bottom,r*sin(t))]],
               [[neck_start,h]]);

function keyboard_track_section() = keyboard_round_profile(
    keyboard_track_d,keyboard_track_neck_h,-eps,keyboard_track_center);

module keyboard_rail_extrude(x,span) {
    translate([x,0,keyboard_track_z]) rotate([90,0,90])
        linear_extrude(height=span) children();
}

module keyboard_track(width=base_size.x) {
    keyboard_rail_extrude(-eps,width+2*eps) polygon(keyboard_track_section());
}

module keyboard_track_backing() {
    top = keyboard_track_back_height;
    intersection() {
        rounded_prism(base_size.x,base_size.y,top,5);
        translate([0,wall-eps,wall-eps])
            cube([base_size.x,keyboard_track_back-wall+eps,top-wall+eps]);
    }
}

function keyboard_tongue_x() = (keyboard_size.x-keyboard_tongue_length)/2;
function keyboard_tongue_tip() = keyboard_size.y+keyboard_case_gap
                               +keyboard_track_center+keyboard_head_d/2;

module keyboard_tail_trim() {
    edge_y = keyboard_size.y;
    // The low rear edge tapers into the existing shell at both ends.
    hull() {
        centered_slot(keyboard_size.x/2,edge_y-0.9,keyboard_track_z-0.65,
                      keyboard_size.x-6,1.65,1.3,0.72);
        centered_slot(keyboard_size.x/2,edge_y-0.1,keyboard_track_z-0.5,
                      keyboard_size.x-9,0.8,1.0,0.35);
    }
}

module keyboard_head(x,span,center,diameter) {
    r = diameter/2;
    chord = min(keyboard_head_land,diameter/2);
    bottom = -sqrt(r*r-chord*chord/4);
    keyboard_rail_extrude(x,span)
        translate([center,0])
            intersection() {
                circle(d=diameter,$fn=96);
                translate([-r-eps,bottom]) square([diameter+2*eps,diameter]);
            }
}

module keyboard_tongue() {
    center = keyboard_size.y+keyboard_case_gap+keyboard_track_center;
    x0 = keyboard_tongue_x();
    x1 = x0+keyboard_tongue_length;
    back = keyboard_size.y-keyboard_tongue_root_depth;
    translate([x0,back,keyboard_tongue_root_z.x])
        cube([keyboard_tongue_length,keyboard_size.y+0.27-back,
              keyboard_tongue_root_z.y-keyboard_tongue_root_z.x]);
    keyboard_rail_extrude(x0,keyboard_tongue_length)
        translate([keyboard_size.y-eps,-keyboard_neck_h/2])
            square([center-keyboard_size.y+eps,keyboard_neck_h]);
    keyboard_head(x0+keyboard_tongue_lead-eps,
                  keyboard_tongue_length-2*keyboard_tongue_lead+2*eps,
                  center,keyboard_head_d);
    for (right=[false,true]) hull() {
        keyboard_head(right ? x1-eps : x0,eps,center,keyboard_head_d-0.4);
        keyboard_head(right ? x1-keyboard_tongue_lead-eps : x0+keyboard_tongue_lead,
                      eps,center,keyboard_head_d);
    }
}

module keyboard_in_track(offset_x=0,center_x=base_size.x/2,front_y=0) {
    translate([center_x-keyboard_size.x/2+offset_x,
               front_y-keyboard_size.y-keyboard_case_gap,0]) keyboard();
}

module keyboard_case() {
    color("#ADA394") rounded_prism(keyboard_size.x,keyboard_size.y,1.2,3.4);
    color(color_body) {
        keyboard_tail_trim();
        keyboard_tongue();
        intersection() {
            translate([0,0,1.15]) rounded_prism(keyboard_size.x,keyboard_size.y,
                                               keyboard_case_h.y,3.4);
            rotate([90,0,90]) linear_extrude(height=keyboard_size.x)
                polygon([[0,0],[keyboard_size.y,0],[keyboard_size.y,keyboard_case_h.y],
                         [0,keyboard_case_h.x]]);
        }
    }
}

module cap_outline(w,d,c) {
    polygon([[c,0],[w-c,0],[w,c],[w,d-c],[w-c,d],[c,d],[0,d-c],[0,c]]);
}

module keyboard_arrow(angle) {
    rotate([0,0,angle])
        polygon([[0,0.9],[-0.78,0.05],[-0.25,0.05],[-0.25,-0.76],
                 [0.25,-0.76],[0.25,0.05],[0.78,0.05]]);
}

module keyboard_key(column,row,units,label,tone=0,row_units=1) {
    w = units*keyboard_pitch.x-0.45;
    d = row_units*keyboard_pitch.y-0.66;
    y = keyboard_margin.y+row*keyboard_pitch.y+(row==5 ? 1.4 : 0);
    z = keyboard_deck_z(y)-0.32;
    h = 2.35+0.10*row;
    cap_colors = ["#E9E1D2","#AAA398","#A7503C"];
    translate([keyboard_margin.x+column*keyboard_pitch.x,y,z]) {
        color(cap_colors[tone]) hull() {
            linear_extrude(height=0.04) cap_outline(w,d,0.43);
            translate([0.48,0.48,h-0.04]) linear_extrude(height=0.04)
                cap_outline(w-0.96,d-0.96,0.34);
        }
        if (keyboard_legends && label!="")
            color(tone==2 ? "#F7EFE7" : "#4B443C")
                translate([w/2,d/2,h-eps]) linear_extrude(height=0.23)
                    if (label=="UP" || label=="DOWN" || label=="LEFT" || label=="RIGHT")
                        keyboard_arrow(label=="UP" ? 0 : label=="LEFT" ? 90 :
                                       label=="DOWN" ? 180 : 270);
                    else
                        text(label,size=len(label)<=2 ? 1.82 : 1.20,
                             font="Liberation Sans:style=Bold",halign="center",valign="center",$fn=16);
    }
}

module keyboard_navigation() {
    for (row=[0:2],i=[0:2])
        let(labels=[["Del","End","PgDn"],["Ins","Home","PgUp"],["Prt","Scr","Pause"]])
            keyboard_key(keyboard_nav_column+i,[3,4,5][row],1,labels[row][i],1);
    keyboard_key(keyboard_nav_column+1,1,1,"UP",1);
    for (i=[0:2])
        keyboard_key(keyboard_nav_column+i,0,1,["LEFT","DOWN","RIGHT"][i],1);
}

module keyboard_numpad() {
    for (row=[1:4],i=[0:2])
        let(labels=[["1","2","3"],["4","5","6"],["7","8","9"],["Num","/","*"]])
            keyboard_key(keyboard_numpad_column+i,row,1,labels[row-1][i],row==4 ? 1 : 0);
    keyboard_key(keyboard_numpad_column+3,4,1,"-",1);
    keyboard_key(keyboard_numpad_column+3,2,1,"+",1,2);
    keyboard_key(keyboard_numpad_column+3,0,1,"Enter",1,2);
    keyboard_key(keyboard_numpad_column,0,2,"0");
    keyboard_key(keyboard_numpad_column+2,0,1,".");

    // The indicator bank sits above the keypad in line with the function row.
    y = keyboard_margin.y+5*keyboard_pitch.y+3.5;
    for (i=[0:2])
        color(i==0 ? "#547C62" : "#777166")
            translate([keyboard_margin.x+(keyboard_numpad_column+0.75+i)*keyboard_pitch.x,
                       y,keyboard_deck_z(y)-0.14])
                rounded_prism(1.85,0.90,0.40,0.30);
}

module keyboard() {
    keyboard_case();
    for (row=[0:len(keyboard_rows)-1],i=[0:len(keyboard_rows[row])-1])
        let(keys=keyboard_rows[row], key=keys[i])
            keyboard_key(key_offset(keys,i),row,key.x,key.y,len(key)>2 ? key.z : 0);
    keyboard_key(0,5,1,"Esc",2);
    for (i=[0:11])
        keyboard_key(1.95+i+floor(i/4)*0.50,5,1,str("F",i+1),1);
    keyboard_navigation();
    keyboard_numpad();
}
