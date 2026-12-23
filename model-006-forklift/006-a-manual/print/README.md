# 006-A V0.3 打印文件

P2S、0.4 mm 喷嘴、0.20 mm 层高、纹理 PEI。23 件，按颜色分盘。使用 3DPrintToolkit 0.3.0 和 Bambu Studio 02.09.02.65 完成切片和文件校验。

| 耗材 | 盘数 | 合计估时 | 合计用料 | 文件 |
| --- | --- | --- | --- | --- |
| Generic PLA | 3 | 3 小时 15 分 | 55.1 g | [可编辑工程](M006-A-V0.3-PLA.project.3mf) · [切片](M006-A-V0.3-PLA.gcode.3mf) |
| Generic PETG | 3 | 3 小时 32 分 | 54.7 g | [可编辑工程](M006-A-V0.3-PETG.project.3mf) · [切片](M006-A-V0.3-PETG.gcode.3mf) |

STL 可独立重切。可编辑 3MF 适合调整颜色和摆放。切片文件已按当前几何生成，打印前核对料槽和盘号。实物装配尚待验证。

## 一体双色速度表

上表包含 23 件主体和档把部件。速度表另印一件，共 24 件。黑色底板厚 3.8 mm，红字高 0.8 mm。P2S 0.4 mm 喷嘴、0.2 mm 层高的单盘工程在第 20 层（Z = 4.0 mm）从黑色耗材切换到红色耗材。发送前将两种颜色映射到 AMS 对应槽位。

| 耗材 | 可编辑工程 | 已切片文件 |
| --- | --- | --- |
| PLA | [工程](M006-A-V0.3-speed-display-PLA.project.3mf) | [切片](M006-A-V0.3-speed-display-PLA.gcode.3mf) |
| PETG | [工程](M006-A-V0.3-speed-display-PETG.project.3mf) | [切片](M006-A-V0.3-speed-display-PETG.gcode.3mf) |

[红字挤出走线](speed-toolpaths.png)。修改速度表几何后，可在仓库锁定的 3DPrintToolkit 0.3.0 Python 环境中运行 [双色切片脚本](slice-speed-display.py)，传入当前 STL、独立输出目录、耗材、Bambu Studio 和官方预设路径。
