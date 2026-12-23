"""Slice the one-piece speedometer with the native Bambu layer filament change."""
from argparse import ArgumentParser
import json
from pathlib import Path
import re
import shutil
from xml.etree import ElementTree as ET
from zipfile import ZIP_DEFLATED, ZipFile

from printtoolkit.common import write_json
from printtoolkit.job import filament_spec, load_job
from printtoolkit.profiles import resolve_profiles
from printtoolkit.studio import Slicer, find_studio

LAYER_CHANGE = "4.0"
COLORS = {"black": "#171B20", "red": "#DA2727"}
LAYER_CONFIG = "Metadata/custom_gcode_per_layer.xml"


def color_change():
    root = ET.Element("custom_gcodes_per_layer")
    plate = ET.SubElement(root, "plate")
    ET.SubElement(plate, "plate_info", id="1")
    ET.SubElement(plate, "layer", top_z=LAYER_CHANGE, type="2", extruder="2",
                  color=COLORS["red"], extra="", gcode="tool_change")
    ET.SubElement(plate, "mode", value="MultiAsSingle")
    return ET.tostring(root, encoding="utf-8", xml_declaration=True)


def verify(path, preset):
    with ZipFile(path) as archive:
        assert archive.testzip() is None
        settings = json.loads(archive.read("Metadata/project_settings.config"))
        assert settings["printer_model"] == "Bambu Lab P2S"
        assert settings["filament_colour"][:2] == list(COLORS.values())
        assert all(preset in name for name in settings["filament_settings_id"][:2])
        assert float(settings["layer_height"]) == 0.2
        plate = ET.fromstring(archive.read("Metadata/slice_info.config")).find("plate")
        assert len(plate.findall("object")) == 1
        used = {int(f.attrib["id"]) for f in plate.findall("filament")
                if float(f.attrib.get("used_g", "0")) > 0}
        assert used == {1, 2}, used
        code = archive.read("Metadata/plate_1.gcode").decode()
    top_z = None
    swaps = []
    for line in code.splitlines():
        if line.startswith("; Z_HEIGHT:"):
            top_z = float(line.split(":", 1)[1])
        elif top_z is not None and re.fullmatch(r"T1(?:\s*;.*)?", line.strip()):
            swaps.append(top_z)
    assert swaps == [float(LAYER_CHANGE)], swaps
    print(f"{path.name}: one assembled object; black → red at Z{LAYER_CHANGE} mm")


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("stl", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--material", choices=("PLA", "PETG"), required=True)
    parser.add_argument("--studio", required=True, type=Path)
    parser.add_argument("--profiles", required=True, type=Path)
    args = parser.parse_args()
    source = args.stl.resolve(strict=True)
    out = args.output.resolve()
    out.mkdir(parents=True, exist_ok=False)
    profile_path = args.profiles.resolve(strict=True)
    preset = "Generic " + args.material
    job_path = out / "job.json"
    write_json(job_path, {
        "schema_version": 1, "project": source.stem, "printer": "Bambu Lab P2S",
        "nozzle": 0.4, "layer_height": 0.2, "process": "standard", "print_sequence": "by_layer",
        "supply": "ams", "ams_slots": 4,
        "filaments": {key: {"preset": preset, "color": value} for key, value in COLORS.items()},
        "objects": [{"file": "speed-display.stl", "name": "speed-display", "filament": "black",
                     "orientation": "keep", "repair": False}],
    })
    shutil.copy2(source, out / "speed-display.stl")
    job = load_job(job_path)
    filaments = [
        filament_spec({"preset": preset, "color": color}, key)
        for key, color in COLORS.items()
    ]
    profiles = resolve_profiles(job, profile_path, filaments)
    engine = Slicer(find_studio(args.studio, profile_path), out / "engine", 240)
    args_seed = profiles.write(out / "profiles", "by_layer")
    assembly = out / "plates.json"
    write_json(assembly, {"plates": [{"plate_name": "Speedometer", "need_arrange": True,
        "objects": [{"path": str(out / "speed-display.stl"), "count": 1, "filaments": [1],
                     "pos_x": [0], "pos_y": [0], "pos_z": [0], "print_params": {}}],
        "plate_params": {"print_sequence": "by layer", "curr_bed_type": job.bed}}]})
    seed, _ = engine.invoke("base", *args_seed, "--curr-bed-type", job.bed, "--load-assemble-list",
                            str(assembly), "--arrange", "1", "--orient", "0", "--allow-rotations=0",
                            "--export-3mf", "base.3mf")
    stem = f"{source.stem}-{args.material}"
    project = out / f"{stem}.project.3mf"
    with ZipFile(seed / "base.3mf") as original, ZipFile(project, "w", ZIP_DEFLATED) as updated:
        for name in original.namelist():
            if name != LAYER_CONFIG:
                updated.writestr(name, original.read(name))
        updated.writestr(LAYER_CONFIG, color_change())
    sliced, _ = engine.invoke("slice", "--arrange", "0", "--orient", "0", "--slice", "0",
                              "--export-3mf", "slice.gcode.3mf", str(project))
    result = sliced / "slice.gcode.3mf"
    verify(result, preset)
    shutil.copy2(result, out / f"{stem}.gcode.3mf")


if __name__ == "__main__":
    main()
