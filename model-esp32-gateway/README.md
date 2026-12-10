# ESP32 网关外壳
状态：示例原型，尚未测量硬件。openscad/enclosure.scad 当前只生成开口底盒。
待确认：开发板及模块尺寸、孔距、USB-C 开孔、红外方向、RTC、温湿度和光照传感器、布线空间、上盖固定形式。
clearance 为预留参数，当前底盒尚未使用；装配公差须实测。
OpenSCAD Customizer 参数文件：openscad/parameters.json。
命令（从仓库根目录执行）：openscad -o model-esp32-gateway/output/enclosure.stl -p model-esp32-gateway/openscad/parameters.json -P Demo model-esp32-gateway/openscad/enclosure.scad
