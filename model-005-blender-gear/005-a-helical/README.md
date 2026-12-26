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

### 整轮试装 · 9.5 mm 内斜齿深度

[整轮 STL](print/M005-A-full-gear-fit.stl) · [PETG 已切片 3MF](print/M005-A-full-gear-fit-PETG.gcode.3mf) · [Bambu Studio 工程](print/M005-A-full-gear-fit-PETG.project.3mf) · [试装版源码](tests/full-gear-fit.scad) · [预览图](tests/full-gear-fit.png)

外齿 28 齿，齿顶 Ø40 mm、齿根 Ø34 mm、齿宽 15 mm。中心为 Ø10.6 mm 小圆孔和深 9.5 mm、11 齿的内斜齿孔，从小圆孔端到台阶为 5.5 mm。齿廓为实测数据下的渐开线近似，实物待核对。仅用于装轴和断电手转检查。

P2S、0.4 mm 喷嘴、0.16 mm 层高、Generic PETG，5 道壁、40% 陀螺填充、无支撑。小圆孔朝下，内齿入口朝上。Bambu Studio 02.09.02.65 估算约 1 小时 6 分钟、13.5 克。闭合网格、主要尺寸及切片齿槽已抽检。

### 内孔试配件和 V0.1 初稿

[内孔试配件 STL](print/M005-A-inner-bore-fit.stl) 用于手动试装金属轴。小圆孔 Ø10.6 mm，11 齿内斜齿深 8 mm。数字网格已核对，实物配合待验证。打印时小圆孔朝下。

[齿轮 STL](print/M005-A-V0.1-gear.stl) 已核对闭合网格、28 齿、齿顶外径、齿宽及通孔。下列文件使用 P2S、0.4 mm 喷嘴和 0.20 mm 层高，齿轮平放单盘。

| 耗材 | 已切片文件 | Bambu Studio 工程 | 预计时间 |
| --- | --- | --- | ---: |
| Generic PLA | [PLA 切片](print/M005-A-V0.1-PLA.gcode.3mf) | [PLA 工程](print/M005-A-V0.1-PLA.project.3mf) | 27 分 59 秒 |
| Generic PETG | [PETG 切片](print/M005-A-V0.1-PETG.gcode.3mf) | [PETG 工程](print/M005-A-V0.1-PETG.project.3mf) | 30 分 39 秒 |
