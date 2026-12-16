# 001-A · ESP32-C6 路由器外壳

**V0.7 · 移除天线端两侧方形挡块**

## 尺寸（mm）
| 项目 | 数值 |
|---|---|
| 名义内腔 Y × X × Z | 60.1 × 26 × 19 |
| 外形 Y × X × Z | 64.5 × 30.4 × 23.4 |
| 壁厚 / 底厚 / 盖厚 | 2.2 / 2 / 2.4 |
| PCB 宽 / 本体实测长 / 含天线名义长 | 25 / 51.8 / 59 |
| XY 间隙 | 左右各 0.5，USB 端 0.5，天线端 0.6 |
| PCB 上、下表面 Z | 13.5 / 11.5（底壳外底为 0） |
| 支撑与限位 | 底壳两根 Ø3 支撑和两根 3 × 6 椭圆支撑；上盖三根限位，保留 USB 端支撑与压板 |

局部定位框、卡扣、支撑柱、顶杆和凸字占据名义内腔空间。底壳前支撑位置为 [4.5,24]、[20.5,24]，以原 PCB 坐标为基准。后支撑的左右位置保持 X=4.5、20.5 mm。试装前核实 PCB 正反面的元件、针脚及焊点，确认天线区域不受压。

## 后支撑

V0.7 移除底壳后端两侧旧的方形软垫挡块，由椭圆支撑柱的台阶限制 PCB 后移。

- 长度从 USB 端内壁量起。将原圆柱中心基准移至 50.0 mm，往天线方向单侧拉长 3.0 mm。椭圆从 48.5 mm 延伸到 54.5 mm，几何中心在 51.5 mm。
- 承托面仍在 Z=11.5 mm。椭圆从 51.8 mm 起加高 1.6 mm 至 Z=13.1 mm，台阶面朝 USB，挡住板身后缘。51.8 mm 来自用户卡尺实测的板身长度。台阶取同一数值时，主板前缘须能到达 USB 内壁基准。旧版名义前间隙 0.5 mm 单独保留在壳体尺寸中。试装时确认 USB 端就位，并核对天线底面与台阶的净空。

## 其余设计

- 字标采用 2.5 mm 字号参数，版本及零件名为 2.2 mm。字形每侧外扩 0.04 mm，凸字高 0.4 mm。盖内字标移到天线端空白处，避开按键与 USB 端压板。切片试验采用 0.2 mm 喷嘴。

- 两侧各两个卡扣（Y=18、40 mm），卡舌厚 1.3 mm，保留原钩头咬合尺寸。侧面散热孔避开卡扣，每侧七个。扣合、开盖和耐久性待试装。

- 双 USB-C 外侧各有 13.2 × 7.4 mm 的局部沉口，深 0.6 mm。通孔保持 11.2 × 5.4 mm，孔口处名义剩余壁厚 1.6 mm。沉口宽高待常用线缆试插验证。
- 底壳 A、B 朝 USB 端各移 5 mm，中心 Y=24 mm。上盖 A 柱为 7.2 mm，B 位为跳线留空，C、D 为 4.6 mm。

- BOOT 和 RESET 弹片从 2.4 mm 厚的连接根部平滑渐薄，按键端保持 1.0 mm。两根顶杆各加长 1.0 mm。按现有开关高度估算，合盖可能预压约 0.7 mm；须实测开关高度，并确认合盖时两键都处于释放状态。
- 外侧竖棱 R2、底边 R1，盖子与主体同轮廓。
- 上盖及天线端矩阵 D2 圆孔，孔距 3.5；两侧各 7 个 Z 向 12×3 胶囊孔，避开卡扣位置。所有这些孔及双 USB-C 孔内外孔口为采样 R0.3 圆弧过渡。
- USB 开孔中心与 V0.1 一致，11.2×5.4 胶囊形；须核对插头外壳实际尺寸。侧孔辅助拆板时必须断电、开盖，使用绝缘塑料工具顶无元件 PCB 区域；不得撬针脚或天线。
- 隐藏卡扣配合盖内定位框；USB 端保留拆卸小凹口。
- BOOT、RESET 为盖子一体式平面悬臂，外部凸起为 0；内部顶杆预留 0.3mm 间隙。弹臂厚 1mm、长 12mm、槽宽 0.65mm，按键位置和行程来自 V0.1 估计，必须实测。
- 内部凸字 LUCAS DESIGN / M001-A V0.7 / BASE 或 LID，高 0.4 mm；可通过 label_enabled 关闭。
- 打印为底壳和一体上盖两个零件；PETG 建议先试打印卡扣与按键，检查回弹及装配、插头空间、悬空和层间强度。未验证，不得强压 PCB。圆角孔口为离散曲面，实际 R0.3 效果取决于喷嘴与层高。

## 下载打印文件（V0.7）

P2S 0.4 mm 喷嘴、0.20 mm 层高和纹理 PEI 板。底壳与上盖按现有任务配色排版。

| 耗材 | 已切片文件 | Bambu Studio 工程 |
| --- | --- | --- |
| Generic PLA | [PLA 切片](print/M001-A-V0.7-PLA.gcode.3mf) | [PLA 工程](print/M001-A-V0.7-PLA.project.3mf) |
| Generic PETG | [PETG 切片](print/M001-A-V0.7-PETG.gcode.3mf) | [PETG 工程](print/M001-A-V0.7-PETG.project.3mf) |

- **历史 V0.4 切片**：[P2S 0.4 mm 喷嘴 / PETG 切片 3MF](print/M001-A-V0.4-P2S-PETG.3mf)，0.16 mm 层高，纹理 PEI 板，预计 1 小时 8 分。已核对[凸字层走线](print/M001-A-V0.4-P2S-0.4-letter-toolpaths.png)。此切片对应旧版外壳。
- [通用 3MF：独立 BASE + LID 对象](print/M001-A-V0.7.3mf)用于自行配置切片。
- [全套 STL](print/M001-A-V0.7-layout.stl) · [仅底壳](print/M001-A-V0.7-base.stl) · [仅上盖](print/M001-A-V0.7-lid.stl)

可分别导入 Bambu Studio 切片；全套文件不包含单独按帽。组装图和爆炸图只供查看，不用于打印。实际 PCB 接触点及装配尚未验证。

## 工程尺寸图

- [装配尺寸图](drawings/assembled-dimensions.png)包含外廓和 USB-C 接口尺寸。
- [底壳尺寸图](drawings/detail-base-dimensions.png)包含后柱局部剖面。
- [上盖尺寸图](drawings/detail-lid-dimensions.png)包含盖厚、按键顶杆间距和卡扣间距。

## CAD 预览

![组装图](preview/assembled.png)

![爆炸图](preview/exploded.png)

![打印布局](preview/layout.png)

![底壳内部](preview/detail-base.png)

![上盖内侧](preview/detail-lid.png)

打开 openscad/esp32-c6-devkitc-1-case.scad，通过 part 选择 layout、assembled、exploded、base、lid。仓库根目录运行 python tools/render.py --design 001-A 更新真实预览与 STL；全量 python tools/render.py --site --force。

[设计登记](design.json) · [变更记录](CHANGELOG.md) · [在线三维预览](https://cylim76.github.io/3d-models/)
