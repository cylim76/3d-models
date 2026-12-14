# 模型库工具链变更

这里只列影响多个设计的行为。具体尺寸与试装记录见 [001-A](model-001-esp32-c6-router/001-a-standard/CHANGELOG.md)、[002-A](model-002-esp32-gateway/002-a-standard/CHANGELOG.md)、[003-A](model-003-xiaozhi-robot/003-a-standard/CHANGELOG.md) 和 [004-A](model-004-rk3566-gateball/004-a-standard/CHANGELOG.md)。

| 记录 | 行为变化 |
|---|---|
| 2026-12-14 | 尺寸图统一移至各设计的 `drawings/`。装配图和独立零件图按视图发布，001-A 提供装配、底壳和上盖三张示例。 |
| `d23d060` | 从 Git 对象读取固定版本，允许同级工具仓库保留自己的工作分支。 |
| `2bf567c` | 引入打印依赖跟踪、批量检查、增量重切及云端初始化。 |
| `3a4e89b` | 由设计任务调用外部工具导出项目、切片与运行报告。 |
| `603b109` | 网页结构配色覆盖各登记视图。 |
| `d050bcd` | 从独立零件打包多对象通用 3MF。 |

查阅[任务接续](docs/HANDOVER.md)和[验收范围](docs/print-refresh-validation.md)了解实际使用方式。
