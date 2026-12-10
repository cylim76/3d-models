# 004-A · rk3566-gateball 标准设计

**V0.2 · 外壳试装初稿 · 未实物验证**

依据 DC-A566B-V02 规格说明书第 9、10 页。裸 PCB 为 120 × 90 × 1.6 mm，四个 Ø3.8 mm 安装孔的中心距为 100 × 61 mm。底壳固定柱从板下留 5 mm，采用 Ø2.7 mm 的 M3 塑料试装底孔。上盖用四个定位片对位，暂按插合设计，无机械锁扣。板上 8 mm 元件包络以上另留 3.5 mm，盖上开通风槽供试装评估。

接口侧按图纸位置开双 USB、TF、HDMI、音频、网口和 DC 电源孔。开孔宽度、垂直位置、板边伸出、插头进深以及盖子的配合都要用实物复核。四周的内部排针留在壳内。若加装散热片或风扇，按实测高度调整上方空间。

## CAD 预览

[在线三维预览](https://cylim76.github.io/3d-models/) · [OpenSCAD 源文件](openscad/enclosure.scad)

![合盖](preview/assembled.png)

[爆炸](preview/exploded.png) · [打印平铺](preview/layout.png) · [底壳](preview/base.png) · [上盖](preview/lid.png)

从仓库根目录运行 `python tools/render.py --design 004-A`。底壳底面和上盖外表面朝打印平台。先用试件验证固定柱底孔、盖子配合和接口插拔。

[底壳 STL](print/M004-A-V0.2-base.stl) · [上盖 STL](print/M004-A-V0.2-lid.stl) · [设计登记](design.json) · [变更记录](CHANGELOG.md)
