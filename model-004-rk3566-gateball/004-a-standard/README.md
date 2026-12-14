# 004-A · rk3566-gateball 标准设计

**V0.3 · 外壳试装初稿 · 未实物验证**

依据 DC-A566B-V02 规格说明书第 9、10 页。裸 PCB 为 120 × 90 × 1.6 mm，四个 Ø3.8 mm 安装孔的中心距为 100 × 61 mm。底壳固定柱从板下留 5 mm，采用 Ø2.7 mm 的 M3 塑料试装底孔。上盖用四个定位片对位，暂按插合设计，无机械锁扣。板上 8 mm 元件包络以上另留 3.5 mm，盖上开通风槽供试装评估。

接口侧按图纸位置开双 USB、TF、HDMI、音频、网口和 DC 电源孔。开孔宽度、垂直位置、板边伸出、插头进深以及盖子的配合都要用实物复核。四周的内部排针留在壳内。若加装散热片或风扇，按实测高度调整上方空间。

## 右侧扩展仓

按规格图俯视，沿 PCB 的 +X 边加宽。新增隔筋与原主板腔之间留出原有右侧 4 mm 间隙。侧仓净宽 35 mm、底到盖内面 18.1 mm。预留 25 × 59 × 16 mm 的 ESP32 空间，长边沿仓摆放，靠主接口端；另一端留约 31 mm 长的空区供 RXB6 试摆。隔筋留有 22 mm 宽的落地走线口。底边沿用原位置，小插座及插好后的线束尺寸待测。

侧仓当前为通用空仓。ESP32 和 RXB6 的固定方式、USB 是否外露及天线出线位置，待实物装配后确定。带针脚的模块装入前要留底部避让。

## 接口开孔实测

[查看接口开孔测量图](references/port-measurements-v0.2.png)。图中的 V0.2 数值也适用于 V0.3 的主接口侧。PCB 元件朝上且接口正对观察者时，从双 USB 一侧的裸板边向左量 X，以 PCB 上表面为 Z = 0。

## 43 英寸显示屏参考

[正背面布局图](references/gateball-43-layout.png)按显示模组规格更新。外形 973.8 × 567 × 40 mm，可视区 944.3 × 532.4 mm，分辨率 1920 × 1080，亮度 2000 cd/m²，接口为 51 针 LVDS。外层铁箱开框和后腔深度待确认模组固定方式、后部凸出件和接线净空。

## 工程尺寸图

- [装配尺寸图](drawings/assembled-dimensions.png)标外廓及扩展仓净宽。
- [底壳尺寸图](drawings/base-dimensions.png)标固定柱孔距、后部扩展仓和固定柱剖面。
- [上盖尺寸图](drawings/lid-dimensions.png)标盖板与定位片尺寸。

## CAD 预览

[在线三维预览](https://cylim76.github.io/3d-models/) · [OpenSCAD 源文件](openscad/enclosure.scad)

![合盖](preview/assembled.png)

[爆炸](preview/exploded.png) · [打印平铺](preview/layout.png) · [底壳](preview/base.png) · [上盖](preview/lid.png)

从仓库根目录运行 `python tools/render.py --design 004-A`。底壳底面和上盖外表面朝打印平台。先用试件验证固定柱底孔、盖子配合和接口插拔。

[底壳 STL](print/M004-A-V0.3-base.stl) · [上盖 STL](print/M004-A-V0.3-lid.stl) · [设计登记](design.json) · [变更记录](CHANGELOG.md)
