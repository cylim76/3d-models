// 005-B · 齿轮相关塑料圆盘，实测初稿。尺寸单位 mm。
// 从凸台面看，C 位于原点，+X 朝右，+Y 远离小凸耳。
// z = 0 对应底板背面的平面，底板正面 z = plate_thickness。
disc_diameter = 92;
plate_thickness = 4.2;
center_hole_diameter = 12.5;

a_center = [0, 17.75];
a_outer_diameter = 29;
a_bore_diameter = 21.8;
a_height = 6.9;
a_recess_diameter = 13.5;
a_recess_depth = 1.5;
// A 环壁靠 C 的缺口，俯视时两侧终点的横向净距。
a_notch_outer_width = 9.9;
a_notch_inner_width = 2.73;

b_center = [22.63, 2.30];
b_outer_diameter = 26.5;
b_bore_diameter = 19;
b_height = 6.1;
b_recess_diameter = 11;
b_recess_depth = 1;

front_rim_outer_diameter = 85;
front_rim_inner_diameter = 78.5;
front_rim_height = 3;
// 左侧下沿以 C 孔圆心为 0，向上为正。缺口净宽按竖向量。
front_left_notch_lower_y = 3.5;
front_left_notch_width = 7.6;
front_lower_right_notch_width = 8.4;
// 右下缺口靠凸耳一端的断面中心，相对 C 圆心的横向坐标。
front_lower_right_face_x = 23.6;

rear_rim_width = 2.5;
rear_rim_height = 2.5;
ear_width = 6.1;
ear_extension = 4.8;
ear_thickness = 3.7;
// 凸耳圆角按照片暂估，底面与底板背面平齐。
ear_corner_radius = 1.25;
// 只修圆朝正面的外侧顶边，直壁、内孔与孔底仍按实测。
face_edge_radius = 0.5;

part = "model"; // [model,back,bed]

/* [Hidden] */
$fn = 192;
eps = 0.02;
radius = disc_diameter / 2;
rear_inner_diameter = disc_diameter - 2 * rear_rim_width;
front_inner_radius = front_rim_inner_diameter / 2;
front_outer_radius = front_rim_outer_diameter / 2;
notch_half_width = front_lower_right_notch_width / 2;
// 在缺口局部坐标里，左断面切线坐标为 -notch_half_width。
right_face_along_radius =
    (sqrt(front_inner_radius * front_inner_radius - notch_half_width * notch_half_width) +
     sqrt(front_outer_radius * front_outer_radius - notch_half_width * notch_half_width)) / 2;
right_face_radius = norm([right_face_along_radius, notch_half_width]);
right_face_angle = -acos(front_lower_right_face_x / right_face_radius);
front_lower_right_notch_angle =
    right_face_angle + atan2(notch_half_width, right_face_along_radius);
right_face_center = [front_lower_right_face_x,
                     right_face_radius * sin(right_face_angle)];

module cylinder_at(center, z, diameter, height) {
    translate([center.x, center.y, z])
        cylinder(d = diameter, h = height);
}

module rounded_top_at(center, z, diameter, height, corner) {
    r = diameter / 2;
    translate([center.x, center.y, z])
        rotate_extrude()
            polygon(concat(
                [[0, 0], [r, 0], [r, height - corner - eps / 2]],
                [for (angle = [7.5 : 15 : 82.5])
                    [r - corner + corner * cos(angle),
                     height - corner + corner * sin(angle)]],
                [[r - corner, height], [0, height]]
            ));
}

module ear() {
    tip_y = -radius - ear_extension;
    root_length = 2;
    linear_extrude(height = ear_thickness)
        offset(r = ear_corner_radius)
            translate([-ear_width / 2 + ear_corner_radius,
                       tip_y + ear_corner_radius])
                square([ear_width - 2 * ear_corner_radius,
                        ear_extension + root_length - 2 * ear_corner_radius]);
}

module rim(z, outer_diameter, inner_diameter, height, corner = 0) {
    difference() {
        if (corner > 0)
            rounded_top_at([0, 0], z, outer_diameter, height, corner);
        else
            cylinder_at([0, 0], z, outer_diameter, height);
        cylinder_at([0, 0], z - eps, inner_diameter, height + 2 * eps);
    }
}

module rim_notch(angle, width) {
    inner_radius = front_rim_inner_diameter / 2;
    outer_radius = front_rim_outer_diameter / 2;
    rotate([0, 0, angle])
        translate([inner_radius - 1, -width / 2, plate_thickness - 2 * eps])
            cube([outer_radius - inner_radius + 2, width, front_rim_height + 3 * eps]);
}

module front_rim() {
    difference() {
        rim(plate_thickness - eps, front_rim_outer_diameter, front_rim_inner_diameter,
            front_rim_height + eps, face_edge_radius);
        // 左缺口两端按水平断面处理，仅切掉加强筋。
        translate([-front_rim_outer_diameter / 2 - eps, front_left_notch_lower_y,
                   plate_thickness - 2 * eps])
            cube([front_rim_outer_diameter / 2 + eps, front_left_notch_width,
                  front_rim_height + 3 * eps]);
        rim_notch(front_lower_right_notch_angle, front_lower_right_notch_width);
    }
}

module a_notch() {
    outer_x = a_notch_outer_width / 2;
    inner_x = a_notch_inner_width / 2;
    outer_y = a_center.y - sqrt((a_outer_diameter / 2) * (a_outer_diameter / 2) - outer_x * outer_x);
    inner_y = a_center.y - sqrt((a_bore_diameter / 2) * (a_bore_diameter / 2) - inner_x * inner_x);
    slope = (inner_x - outer_x) / (inner_y - outer_y);
    extra_y = 0.5;
    start_x = outer_x - slope * extra_y;
    stop_x = inner_x + slope * extra_y;
    polygon([[-start_x, outer_y - extra_y], [start_x, outer_y - extra_y],
             [stop_x, inner_y + extra_y], [-stop_x, inner_y + extra_y]]);
}

module front_seats() {
    difference() {
        union() {
            rounded_top_at(a_center, plate_thickness - eps, a_outer_diameter,
                           a_height + eps, face_edge_radius);
            rounded_top_at(b_center, plate_thickness - eps, b_outer_diameter,
                           b_height + eps, face_edge_radius);
        }
        translate([0, 0, plate_thickness - 2 * eps])
            linear_extrude(height = max(a_height, b_height) + 3 * eps)
                union() {
                    translate(a_center) circle(d = a_bore_diameter);
                    translate(b_center) circle(d = b_bore_diameter);
                    a_notch();
                }
    }
}

module disc() {
    difference() {
        union() {
            rounded_top_at([0, 0], 0, disc_diameter, plate_thickness, face_edge_radius);
            rim(-rear_rim_height, disc_diameter, rear_inner_diameter, rear_rim_height + eps);
            front_rim();
            ear();
            front_seats();
        }
        cylinder_at(a_center, plate_thickness - a_recess_depth, a_recess_diameter, a_recess_depth + eps);
        cylinder_at(b_center, plate_thickness - b_recess_depth, b_recess_diameter, b_recess_depth + eps);
        cylinder_at([0, 0], -rear_rim_height - eps, center_hole_diameter,
                    rear_rim_height + plate_thickness + max(a_height, b_height) + 2 * eps);
    }
}

assert(plate_thickness > max(a_recess_depth, b_recess_depth), "小孔需保留底壁");
assert(rear_inner_diameter > 0, "背面凸边宽度无效");
assert(front_rim_inner_diameter < front_rim_outer_diameter &&
       front_rim_outer_diameter <= disc_diameter, "正面凸边尺寸无效");
assert(face_edge_radius > 0 &&
       face_edge_radius < min(plate_thickness, front_rim_height, a_height, b_height,
                             (front_rim_outer_diameter - front_rim_inner_diameter) / 2,
                             (a_outer_diameter - a_bore_diameter) / 2,
                             (b_outer_diameter - b_bore_diameter) / 2),
       "正面圆角超出可用边缘");
assert(ear_width > 2 * ear_corner_radius, "凸耳圆角过大");
assert(notch_half_width > 0 && notch_half_width < front_inner_radius &&
       front_lower_right_face_x > 0 && front_lower_right_face_x < right_face_radius,
       "右下缺口尺寸无效");

translate([0, 0, part == "bed" ? rear_rim_height : 0])
    rotate([0, part == "back" ? 180 : 0, 0])
        color("#996C65") disc();
