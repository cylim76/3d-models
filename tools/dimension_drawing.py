"""Draw orthographic CAD projections with dimension and extension lines."""

import json
import math
import subprocess

from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageOps

INK = "#173048"
MUTED = "#41586c"
DETAIL = "#11646c"
PAPER = "#f7fafc"
SIZE = (1600, 1000)


def orthographic(mesh, camera, name, openscad, directory):
    scene = directory / "projection.scad"
    scene.write_text(f'import({json.dumps(mesh.as_posix())});\n', encoding="utf-8")
    output = directory / f"{name}.png"
    result = subprocess.run(
        [openscad, "--render", "--imgsize=960,720", "--viewall", "--autocenter",
         "--projection=ortho", "--colorscheme=Tomorrow", f"--camera={camera}",
         "-o", str(output), str(scene)],
        capture_output=True, text=True, encoding="utf-8", check=True,
    )
    if "ERROR:" in result.stderr:
        raise ValueError(result.stderr)
    with Image.open(output) as image:
        rgb = image.convert("RGB")
    return crop_to_shape(rgb, pale=True)


def crop_to_shape(rgb, pale=False):
    background = rgb.getpixel((0, 0))
    delta = ImageChops.difference(rgb, Image.new("RGB", rgb.size, background)).convert("L")
    outline = delta.point(lambda p: 255 if p > 8 else 0)
    box = outline.getbbox()
    if not box:
        raise ValueError("CAD 图像为空。")
    if pale:
        rgb = ImageOps.colorize(ImageOps.grayscale(rgb), "#9aafbd", "#eef5f8")
    rgb.putalpha(outline)
    return rgb.crop(box)


class Drawing:
    def __init__(self, font):
        self.image = Image.new("RGB", SIZE, PAPER)
        self.draw = ImageDraw.Draw(self.image)
        self.font = font

    def text(self, point, text, color=INK, size=22, anchor="lt"):
        font = ImageFont.truetype(self.font, size)
        self.draw.text(point, text, fill=color, font=font, anchor=anchor)

    @staticmethod
    def fit(bounds, area):
        x0, y0, x1, y1 = bounds
        left, top, right, bottom = area
        scale = min((right - left) / (x1 - x0), (bottom - top) / (y1 - y0))
        width, height = (x1 - x0) * scale, (y1 - y0) * scale
        left += (right - left - width) / 2
        top += (bottom - top - height) / 2

        def point(model_point):
            x, y = model_point
            return left + (x - x0) * scale, top + (y1 - y) * scale

        return point, (left, top, left + width, top + height)

    def projection(self, area, bounds, raster):
        point, box = self.fit(bounds, area)
        left, top, right, bottom = box
        if raster:
            image = raster.resize((round(right - left), round(bottom - top)), Image.Resampling.LANCZOS)
            self.image.paste(image, (round(left), round(top)), image)
        return point, box

    def dim(self, a, b, box, side, label, lane=0, color=INK):
        left, top, right, bottom = box
        gap = 34 + 68 * lane
        if side in {"above", "below"}:
            axis = top - gap if side == "above" else bottom + gap
            p, q = sorted(((a[0], axis), (b[0], axis)))
            text, anchor = ((p[0] + q[0]) / 2, axis - 5), "mb"
        else:
            axis = left - gap if side == "left" else right + gap
            p, q = sorted(((axis, a[1]), (axis, b[1])))
            text, anchor = (axis - 8, (p[1] + q[1]) / 2), "rm"
            if side == "right":
                text, anchor = (axis + 8, (p[1] + q[1]) / 2), "lm"
        self.draw.line([a, (a[0], axis) if side in {"above", "below"} else (axis, a[1])],
                       fill=color, width=1)
        self.draw.line([b, (b[0], axis) if side in {"above", "below"} else (axis, b[1])],
                       fill=color, width=1)
        self.draw.line([p, q], fill=color, width=2)
        distance = math.dist(p, q)
        if distance:
            ux, uy = (q[0] - p[0]) / distance, (q[1] - p[1]) / distance
            arrow = min(9, distance / 2)
            for (px, py), sign in ((p, 1), (q, -1)):
                head = (px + sign * ux * arrow, py + sign * uy * arrow)
                self.draw.polygon([(px, py), (head[0] - uy * 3, head[1] + ux * 3),
                                   (head[0] + uy * 3, head[1] - ux * 3)], fill=color)
        self.text(text, label, color=color, anchor=anchor)


def compose(mesh, iso_image, bounds, features, title, font, openscad, directory, output):
    sheet = Drawing(font)
    layout = sheet.draw
    sheet.text((40, 34), title, size=36)
    sheet.text((1555, 43), "单位 mm", MUTED, anchor="rt")
    layout.line((40, 96, 1560, 96), fill="#bfd0db", width=1)
    with Image.open(iso_image) as render:
        iso = crop_to_shape(render.convert("RGB"))
    with_detail = bool(features["profile"]) or any(item[0] == "side" for item in features["lines"])
    divider = 515 if with_detail else 672
    layout.line((divider, 120, divider, 928), fill="#bfd0db", width=1)
    sheet.text((40, 120), "立体图", size=25)
    iso.thumbnail((divider - 74, 670), Image.Resampling.LANCZOS)
    sheet.image.paste(iso, ((divider - iso.width) // 2, 500 - iso.height // 2), iso)

    (xmin, ymin, zmin), (xmax, ymax, zmax) = bounds
    top = orthographic(mesh, "0,0,0,0,0,0,200", "top", openscad, directory)
    front = orthographic(mesh, "0,0,0,90,0,0,200", "front", openscad, directory)
    if with_detail:
        top_area = (695, 207, 1100, 809)
        front_area = (1210, 190, 1450, 387)
        sheet.text((555, 122), "俯视图 · X / Y", size=24)
        sheet.text((1170, 122), "正视图 · X / Z", size=24)
    else:
        # Match the X scale between the stacked front and top projections.
        scale = min(530 / (xmax - xmin), 205 / (zmax - zmin), 405 / (ymax - ymin))
        half_x = scale * (xmax - xmin) / 2
        middle = 1130
        front_area = (middle - half_x, 160, middle + half_x, 365)
        top_area = (middle - half_x, 474, middle + half_x, 879)
        sheet.text((725, 122), "正视图 · X / Z", size=24)
        sheet.text((725, 436), "俯视图 · X / Y", size=24)
    point_top, box_top = sheet.projection(top_area, (xmin, ymin, xmax, ymax), top)
    point_front, box_front = sheet.projection(front_area, (xmin, zmin, xmax, zmax), front)

    def size(a, b):
        return f"{round(b-a, 2):g}"

    sheet.dim(point_top((xmin, ymin)), point_top((xmax, ymin)), box_top, "below", size(xmin, xmax))
    sheet.dim(point_top((xmin, ymin)), point_top((xmin, ymax)), box_top, "left", size(ymin, ymax))
    sheet.dim(point_front((xmax, zmin)), point_front((xmax, zmax)), box_front, "right", size(zmin, zmax))
    placements = {"top": (point_top, box_top), "front": (point_front, box_front)}
    if with_detail:
        extra_area = (1207, 543, 1441, 840)
        layout.line((1170, 477, 1556, 477), fill="#bfd0db", width=1)
        if features["profile"]:
            name, vertices = features["profile"]
            x, y = zip(*vertices)
            sheet.text((1170, 500), name, size=24)
            points, box = sheet.projection(extra_area, (min(x), min(y), max(x), max(y)), None)
            layout.polygon([points(v) for v in vertices], fill="#b6d2dc", outline=DETAIL, width=2)
            placements["profile"] = (points, box)
        else:
            side = orthographic(mesh, "0,0,0,90,0,90,200", "side", openscad, directory)
            sheet.text((1170, 500), "侧视图 · Y / Z", size=24)
            placements["side"] = sheet.projection(extra_area, (ymin, zmin, ymax, zmax), side)
    for cx, cy, width, length in features["ellipses"]:
        a = point_top((cx - width / 2, cy + length / 2))
        b = point_top((cx + width / 2, cy - length / 2))
        layout.ellipse((*a, *b), outline=DETAIL, width=2)
    for projection, cx, cy, width, height in features["capsules"]:
        point, _ = placements[projection]
        a = point((cx - width / 2, cy + height / 2))
        b = point((cx + width / 2, cy - height / 2))
        radius = min(b[0] - a[0], b[1] - a[1]) / 2
        layout.rounded_rectangle((*a, *b), radius=radius, outline=DETAIL, width=2)
    for projection, label, p, q, side, lane in features["lines"]:
        point, box = placements[projection]
        sheet.dim(point(p), point(q), box, side, label, lane, DETAIL)
    if features["note"]:
        sheet.text((555 if with_detail else 725, 927), features["note"], MUTED, size=20)
    sheet.image.save(output, format="PNG", optimize=True)
