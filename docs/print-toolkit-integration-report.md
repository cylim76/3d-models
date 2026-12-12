# 3DPrintToolkit 集成测试报告

测试于 2026-12-13（北京时间）在 Codex Cloud Linux 上完成。模型选用当时 GitHub main 上的 001-A V0.4。CAD 使用 OpenSCAD 2021.01，切片使用 Bambu Studio 02.09.02.65 AppImage 及其附带的 BBL 预设，通过本地容器运行。Toolkit 使用 0.1.0，提交 `88d6362e06c0676100c895f6a44f8e98e92cbee3`。

## 验收结果

| 项目 | 实测结果 |
| --- | --- |
| 1. 工具查找和初始化 | 识别同级 Toolkit，自动安装锁定版。验证显式参数、环境变量与本地配置的优先级，以及拒绝错误路径。另从 GitHub 克隆托管副本并完成 `update`。 |
| 2. 读取打印配置 | `generate 001-A` 自动读取设计内的任务。另在 004-A 验证创建默认任务和保护已有配置。 |
| 3. 独立 STL | 用当前 OpenSCAD 源码分别导出底壳和上盖。Toolkit `inspect` 读取两个网格，均无网格提示。 |
| 4. P2S 配置 | 工程内确认 Bambu Lab P2S、0.4 mm 喷嘴、0.2 mm 层高和纹理 PEI 板，使用官方 Generic PETG 预设。 |
| 5. 独立颜色 | 工程的耗材槽位 1 为底壳黑色 `#171717`，槽位 2 为上盖白色 `#FFFFFF`。另外验证了可移交任务中的 Generic PLA 和灰色覆盖。 |
| 6. 多色逐件 | 自动策略最终得到 `by_object`，同盘先底壳后上盖。报告中的 G-code 首次出现对象顺序与计划一致。 |
| 7. 排列与碰撞检查 | 通过 P2S 预设净空排版，底壳与上盖的放置坐标分别约为 (6.1, 6.1) mm 和 (119.2, 6.1) mm。实际切片报告无碰撞警告。 |
| 8. 真实切片 | 官方引擎通过 `doctor --probe`，随后完成实际两件任务。 |
| 9. 可编辑工程 | 生成 `M001-A.project.3mf`，通过 Toolkit `validate`。 |
| 10. 已切片 3MF | 生成 `M001-A.gcode.3mf`，通过 Toolkit `validate --sliced`，包含第 1 盘实际 G-code。 |
| 11. 报告 | 生成 `report.json`、`report.md`、文件指纹和日志，运行状态为 `sliced_verified`。 |
| 12. 重开和重切 | Bambu Studio CLI 读取可编辑工程并重新切片，生成 `reslice.gcode.3mf`。Toolkit 核对喷嘴、工艺、材料、盘与顺序一致。 |
| 13. 几何变更和重建 | 在隔离工作区临时将底壳侧孔从 3.0 mm 加宽至 3.1 mm。旧任务被标记为 `stale`，重建产生不同 SHA-256 的底壳 STL 并再次通过真实切片。恢复源文件后，原任务重新匹配，改宽版变为 `stale`。 |
| 14. 缺少工具或引擎 | 分别指向不存在的 Toolkit 和 Bambu Studio，均得到 `pending_slice` 和可移交任务。用 Toolkit `inspect` 验证两份 JSON 及 STL，两个待切片目录均无 3MF。从缺 Toolkit 的移交包完成单件灰色 PLA 的真实切片。 |

## 001-A V0.4 引擎统计

| 指标 | 结果 |
| --- | --- |
| 盘数与策略 | 1 盘，黑色底壳 → 白色上盖，逐件 |
| 预计打印时间 | 3,827.8 秒，约 1 小时 4 分钟，含准备时间 |
| 预计换色 | 1 次 |
| 预计总用料 | 17.49 g，含 0.81 g 冲刷 |
| 支撑用料 | 0 g |

## 复现命令

```sh
python tools/validate.py
python tools/print_job.py init
python tools/print_job.py doctor --probe
python tools/print_job.py generate 001-A
python tools/print_job.py check 001-A
python tools/print_job.py reslice "<工程3MF路径>" -o "<新的重切目录>"
```

原始测试文件保存在隔离工作区内 001-A 的 `output/print-toolkit/20261212T184313Z-izt46q6q/`。依赖位置及其他平台的命令见 [打印流程](print-toolkit.md)。

此次验收覆盖 Linux 真正切片及 CLI 重开。Windows PowerShell 实机、Bambu Studio 图形界面和实体试印仍待验证。本次引擎导出的已切片文件未提供 `printer_model_id` 元数据。Bambu Handy 和 MakerWorld 的账号侧接收需另行验证。
