# 模型库工具链变更

这里只列影响多个设计的行为。具体尺寸与试装记录见 [001-A](model-001-esp32-c6-router/001-a-standard/CHANGELOG.md)、[002-A](model-002-esp32-gateway/002-a-standard/CHANGELOG.md)、[003-A](model-003-xiaozhi-robot/003-a-standard/CHANGELOG.md) 和 [004-A](model-004-rk3566-gateball/004-a-standard/CHANGELOG.md)。

| 记录 | 行为变化 |
|---|---|
| 2026-12-24 | 以独立设计为单位复用视图、配色和打印结果，每类保留最近三个有效输入版本。下载包仍保留 7 天。 |
| 2026-12-16 | GitHub Actions 为 004-A 的密集散热孔和网页配色网格使用固定版本的 OpenSCAD Manifold，保留其余设计的既有打印 STL 导出路径。 |
| 2026-12-16 | 锁定 3DPrintToolkit 0.3.0，标准单一预设任务默认输出独立的 PLA、PETG 切片。状态与缓存按材料跟踪。 |
| 2026-12-14 | 尺寸图统一移至各设计的 `drawings/`。装配和登记的独立零件自动出图，其他零件可单独指定；图纸在网页上关联到对应视图。 |
| `d23d060` | 从 Git 对象读取固定版本，允许同级工具仓库保留自己的工作分支。 |
| `2bf567c` | 引入打印依赖跟踪、批量检查、增量重切及云端初始化。 |
| `3a4e89b` | 由设计任务调用外部工具导出项目、切片与运行报告。 |
| `603b109` | 网页结构配色覆盖各登记视图。 |
| `d050bcd` | 从独立零件打包多对象通用 3MF。 |

查阅[任务接续](docs/HANDOVER.md)和[验收范围](docs/print-refresh-validation.md)了解实际使用方式。
