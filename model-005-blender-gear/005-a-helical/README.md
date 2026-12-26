# 005-A · 料理机斜齿轮

**V0.1 · 外形和轴孔试配初稿**

![005-A 斜齿轮立体预览](preview/assembled.png)

[侧视预览](preview/side.png) · [零件尺寸图](drawings/assembled-dimensions.png) · [OpenSCAD 源文件](openscad/gear.scad)

| 项目 | V0.1 | 依据 |
| --- | --- | --- |
| 齿数 | 28 | 用户确认，含原件缺失的两齿 |
| 齿宽 | 15 mm | 用户测量 |
| 齿顶外径 | Ø40 mm | 用户指定的初稿数值 |
| 中心孔 | Ø15 mm 圆通孔 | 用户指定，原轴总成待拆量 |
| 螺旋角 | 15° | 依照片估计，旋向待对照 |
| 法向压力角 | 20° | 初稿采用的渐开线参数，原件待核对 |

源文件顶部可修改直径、齿数、齿宽、螺旋角和轴孔，`reverse_helix` 可切换旋向。当前只建模白色齿轮，金属轴和小齿轮用于后续试配。轴孔连接、齿根轮廓以及配对齿轮中心距待实测。打印件仅用于手动试配，带电运行需确认原件的啮合与强度要求。

## 试配打印

[内孔试配件 STL](print/M005-A-inner-bore-fit.stl) 用于手动试装金属轴。小圆孔 Ø10.6 mm，11 齿内斜齿深 8 mm。数字网格已核对，实物配合待验证。打印时小圆孔朝下。

[齿轮 STL](print/M005-A-V0.1-gear.stl) 已核对闭合网格、28 齿、齿顶外径、齿宽及通孔。下列文件使用 P2S、0.4 mm 喷嘴和 0.20 mm 层高，齿轮平放单盘。

| 耗材 | 已切片文件 | Bambu Studio 工程 | 预计时间 |
| --- | --- | --- | ---: |
| Generic PLA | [PLA 切片](print/M005-A-V0.1-PLA.gcode.3mf) | [PLA 工程](print/M005-A-V0.1-PLA.project.3mf) | 27 分 59 秒 |
| Generic PETG | [PETG 切片](print/M005-A-V0.1-PETG.gcode.3mf) | [PETG 工程](print/M005-A-V0.1-PETG.project.3mf) | 30 分 39 秒 |
