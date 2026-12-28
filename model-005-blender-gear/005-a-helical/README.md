# 005-A · 料理机斜齿轮

**V0.2 · 9.5 mm 内斜齿整轮试装**

![005-A 整轮试装预览](preview/assembled.png)

[网页版模型库](https://cylim76.github.io/3d-models/) · [侧视预览](preview/side.png) · [零件尺寸图](drawings/assembled-dimensions.png) · [OpenSCAD 源文件](openscad/gear.scad)

| 项目 | V0.2 |
| --- | ---: |
| 外齿 | 28 齿 |
| 齿顶外径 | Ø40 mm，按试装尺寸 |
| 齿根直径 | Ø34 mm |
| 齿宽 | 15 mm |
| 小圆孔 | Ø10.6 mm |
| 小圆孔端面至台阶 | 5.5 mm |
| 内斜齿 | 11 齿，深 9.5 mm |

外齿轮廓与内斜齿槽按原件测量和试装参数建模，齿廓采用渐开线近似。仅用于装轴和断电手转检查，实物配合与带载强度待验证。

## 打印文件

[整轮 STL](print/M005-A-V0.2-gear.stl)。小圆孔朝下，内齿入口朝上。P2S、0.4 mm 喷嘴、0.16 mm 层高，5 道壁、40% 陀螺填充、无支撑。

| 耗材 | 已切片文件 | Bambu Studio 工程 | 预计时间及用料 |
| --- | --- | --- | --- |
| Generic PLA | [PLA 切片](print/M005-A-V0.2-PLA.gcode.3mf) | [PLA 工程](print/M005-A-V0.2-PLA.project.3mf) | 1 小时 5 分 25 秒、13.6 克 |
| Generic PETG | [PETG 切片](print/M005-A-V0.2-PETG.gcode.3mf) | [PETG 工程](print/M005-A-V0.2-PETG.project.3mf) | 1 小时 6 分 14 秒、13.5 克 |

[独立内孔试配件 STL](print/M005-A-inner-bore-fit.stl) 为先前的短样件，内斜齿深 8 mm。适用于单独检查金属轴与内齿槽的配合。
