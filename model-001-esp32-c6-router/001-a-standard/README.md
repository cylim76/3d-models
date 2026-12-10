# 001-A · ESP32-C6 路由器外壳

**V0.2 · 开发试装版，尚未验证实物**

## 尺寸（mm）
| 项目 | 数值 |
|---|---|
| 名义内腔 Y × X × Z | 60.1 × 26 × 19 |
| 外形 Y × X × Z | 64.5 × 30.4 × 23.4 |
| 壁厚 / 底厚 / 盖厚 | 2.2 / 2 / 2.4 |
| PCB 宽 / 本体长 / 含天线长 | 25 / 52 / 59 |
| XY 间隙 | 左右各 0.5，USB 端 0.5，天线端 0.6 |
| PCB 上、下表面 Z | 13.5 / 11.5（底壳外底为 0） |
| 支撑与限位 | 4 组候选 D3，顶端距 PCB 0.3；保留 USB 端支撑与压板 |

局部定位框、卡扣、支撑柱、顶杆和凸字占据名义内腔空间。天线端原方柱已删除。候选支撑位置为 [4.5,29]、[20.5,29]、[4.5,50.4]、[20.5,50.4]，**必须核实 PCB 正反面元件、针脚和焊点位置后才可插入开发板**；必要时关闭 supports_enabled 或调整坐标。天线区域不能受压。

## V0.2 设计
- 外侧竖棱 R2、底边 R1，盖子与主体同轮廓。
- 上盖及天线端矩阵 D2 圆孔，孔距 3.5；两侧各 8 个 Z 向 12×3 胶囊孔，中间留出卡扣位置。所有这些孔及双 USB-C 孔内外孔口为采样 R0.3 圆弧过渡。
- USB 开孔中心与 V0.1 一致，11.2×5.4 胶囊形；须核对插头外壳实际尺寸。侧孔辅助拆板时必须断电、开盖，使用绝缘塑料工具顶无元件 PCB 区域；不得撬针脚或天线。
- 左右各一隐藏卡扣，盖内定位框；USB 端拆卸小凹口。
- BOOT、RESET 为盖子一体式平面悬臂，外部凸起为 0；内部顶杆预留 0.3mm 间隙。弹臂厚 1mm、长 12mm、槽宽 0.65mm，按键位置和行程来自 V0.1 估计，必须实测。
- 内部凸字 LUCAS DESIGN / M001-A V0.2 / BASE 或 LID，高 0.35mm；可通过 label_enabled 关闭。
- 打印为底壳和一体上盖两个零件；PETG 建议先试打印卡扣与按键，检查回弹及装配、插头空间、悬空和层间强度。未验证，不得强压 PCB。圆角孔口为离散曲面，实际 R0.3 效果取决于喷嘴与层高。

## 下载打印文件（试装版）
- [通用 3MF：独立 BASE + LID 对象](print/M001-A-V0.2.3mf)；导入后选择 P2S、喷嘴、热床及 PLA/PETG 配置。不含切片参数。
- [全套：底壳＋上盖](print/M001-A-V0.2-layout.stl)
- [仅底壳](print/M001-A-V0.2-base.stl)
- [仅上盖](print/M001-A-V0.2-lid.stl)

可分别导入 Bambu Studio 切片；全套文件不包含单独按帽。组装图和爆炸图只供查看，不用于打印。实际 PCB 接触点及装配尚未验证。

## CAD 预览
![组装图](preview/assembled.png)

![爆炸图](preview/exploded.png)

![打印布局](preview/layout.png)

![底壳内部](preview/detail-base.png)

![上盖内侧](preview/detail-lid.png)

打开 openscad/esp32-c6-devkitc-1-case.scad，通过 part 选择 layout、assembled、exploded、base、lid。仓库根目录运行 python tools/render.py --design 001-A 更新真实预览与 STL；全量 python tools/render.py --site --force。

[设计登记](design.json) · [变更记录](CHANGELOG.md) · [在线三维预览](https://cylim76.github.io/3d-models/)
