// A separately printed, miniature full-size 104-key keyboard.
keyboard_size = [136,43];
keyboard_pitch = [5.6,5.6];
keyboard_margin = [3,3.8];
keyboard_legends = true;
keyboard_case_h = [3,5];
keyboard_case_gap = 0.45;
keyboard_track_z = 3.2;
keyboard_track_depth = 1.2;
keyboard_track_height = [1.45,2.4]; // Mouth, bottom of the dovetail.
keyboard_track_back = 4.4;
keyboard_tongue_length = 90;
keyboard_tongue_lead = 1.5;
keyboard_track_insert_depth = 2.9;
keyboard_track_insert_z = [1.05,
    keyboard_track_z+keyboard_track_height.y/2+keyboard_track_depth+0.7];
keyboard_tongue_pad_depth = 2.2;
keyboard_tongue_pad_z = [1.45,4.05];
keyboard_insert_gap = 0.18;
keyboard_insert_color = "#95AFA7";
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

// A trapezoidal section extruded across the front of the chassis.
module keyboard_track_section(x,span,y0,y1,h0,h1) {
    translate([x,0,keyboard_track_z]) rotate([90,0,90]) linear_extrude(height=span)
        polygon([[y0,-h0/2],[y1,-h1/2],[y1,h1/2],[y0,h0/2]]);
}

module keyboard_track(width=base_size.x) {
    keyboard_track_section(-eps,width+2*eps,-eps,keyboard_track_depth,
                           keyboard_track_height.x,keyboard_track_height.y);
}

module keyboard_track_backing() {
    top = keyboard_track_insert_z.y+keyboard_insert_gap-wall+0.7;
    intersection() {
        rounded_prism(base_size.x,base_size.y,top,5);
        translate([0,wall-eps,wall-eps])
            cube([base_size.x,keyboard_track_back-wall+eps,top-wall+eps]);
    }
}

// The outside of the insert tapers at 45 degrees. The shared dovetail is
// cut independently, with 0.7 mm of material over its deepest point.
module keyboard_track_outer(width, depth, front_top) {
    low = keyboard_track_insert_z.x;
    translate([-eps,0,0]) rotate([90,0,90])
        linear_extrude(height=width+2*eps)
            polygon([[-eps,low],[depth,low],
                     [depth,front_top-depth],[-eps,front_top+eps]]);
}

module keyboard_track_pocket(width) {
    low = keyboard_track_insert_z.x;
    back = keyboard_track_insert_depth;
    difference() {
        keyboard_track_outer(width,back+keyboard_insert_gap,
                             keyboard_track_insert_z.y+keyboard_insert_gap);
        // Floor-mounted stops set the front flush and leave room for glue.
        for (x=[width/4,3*width/4])
            translate([x-1.6,back,low-eps])
                cube([3.2,keyboard_insert_gap+2*eps,1.4+eps]);
    }
}

module keyboard_track_insert(width) {
    difference() {
        intersection() {
            children();
            keyboard_track_outer(width,keyboard_track_insert_depth,
                                 keyboard_track_insert_z.y);
        }
        keyboard_track(width);
    }
}

module keyboard_track_print_pose() {
    translate([0,-keyboard_track_insert_z.x,keyboard_track_insert_depth])
        rotate([-90,0,0]) children();
}

function keyboard_tongue_x() = (keyboard_size.x-keyboard_tongue_length)/2;
function keyboard_tongue_pad_back() = keyboard_size.y-keyboard_tongue_pad_depth;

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

module keyboard_tongue_insert() {
    face = keyboard_size.y+keyboard_case_gap;
    tip = face+keyboard_track_depth-0.2;
    x0 = keyboard_tongue_x();
    x1 = x0+keyboard_tongue_length;
    back = keyboard_tongue_pad_back();
    translate([x0,back,keyboard_tongue_pad_z.x])
        cube([keyboard_tongue_length,keyboard_size.y+0.27-back,
              keyboard_tongue_pad_z.y-keyboard_tongue_pad_z.x]);
    keyboard_track_section(x0,keyboard_tongue_length,keyboard_size.y-eps,face+eps,1.02,1.02);
    keyboard_track_section(x0+keyboard_tongue_lead,
                           keyboard_tongue_length-2*keyboard_tongue_lead,
                           face,tip,1.02,1.86);
    for (right=[false,true]) hull() {
        keyboard_track_section(right ? x1-eps : x0,eps,face,
                               tip-0.25,1.02,1.25);
        keyboard_track_section(right ? x1-keyboard_tongue_lead-eps : x0+keyboard_tongue_lead,
                               eps,face,tip,1.02,1.86);
    }
}

module keyboard_tongue_pocket() {
    x0 = keyboard_tongue_x();
    back = keyboard_tongue_pad_back();
    low = keyboard_tongue_pad_z.x;
    high = keyboard_tongue_pad_z.y;
    y_end = keyboard_size.y+keyboard_case_gap;
    difference() {
        translate([x0-keyboard_insert_gap,back-keyboard_insert_gap,low])
            cube([keyboard_tongue_length+2*keyboard_insert_gap,
                  y_end-back+keyboard_insert_gap,high-low+keyboard_insert_gap]);
        for (x=[x0+keyboard_tongue_length/4,x0+3*keyboard_tongue_length/4])
            translate([x-1.6,back-keyboard_insert_gap-eps,low+0.4])
                cube([3.2,keyboard_insert_gap+eps,high-low-0.8]);
    }
}

module keyboard_tongue_print_pose() {
    translate([-keyboard_tongue_x(),keyboard_tongue_pad_z.y,-keyboard_tongue_pad_back()])
        rotate([90,0,0]) keyboard_tongue_insert();
}

module keyboard_in_track(offset_x=0,center_x=base_size.x/2,front_y=0) {
    translate([center_x-keyboard_size.x/2+offset_x,
               front_y-keyboard_size.y-keyboard_case_gap,0]) keyboard(with_tongue=true);
}

module keyboard_case() {
    difference() {
        union() {
            color("#ADA394") rounded_prism(keyboard_size.x,keyboard_size.y,1.2,3.4);
            color(color_body) keyboard_tail_trim();
            color(color_body)
                intersection() {
                    translate([0,0,1.15]) rounded_prism(keyboard_size.x,keyboard_size.y,
                                                       keyboard_case_h.y,3.4);
                    rotate([90,0,90]) linear_extrude(height=keyboard_size.x)
                        polygon([[0,0],[keyboard_size.y,0],[keyboard_size.y,keyboard_case_h.y],
                                 [0,keyboard_case_h.x]]);
                }
        }
        keyboard_tongue_pocket();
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

module keyboard(with_tongue=false) {
    keyboard_case();
    if (with_tongue) color(keyboard_insert_color) keyboard_tongue_insert();
    for (row=[0:len(keyboard_rows)-1],i=[0:len(keyboard_rows[row])-1])
        let(keys=keyboard_rows[row], key=keys[i])
            keyboard_key(key_offset(keys,i),row,key.x,key.y,len(key)>2 ? key.z : 0);
    keyboard_key(0,5,1,"Esc",2);
    for (i=[0:11])
        keyboard_key(1.95+i+floor(i/4)*0.50,5,1,str("F",i+1),1);
    keyboard_navigation();
    keyboard_numpad();
}
