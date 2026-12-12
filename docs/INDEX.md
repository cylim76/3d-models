# 模型库文档导航

从[当前状态](STATUS.md)确定设计与版本，再用[接手指南](HANDOVER.md)选择操作。几何尺寸、实测值和版本变更以每个设计自己的 README、design.json 和 CHANGELOG 为准。

| 想解决的问题 | 从哪里开始 |
|---|---|
| 哪个设计可以继续开发，哪些尺寸还没量？ | [模型登记表](../models.json) · [各设计硬件与待验证项](STATUS.md) |
| 修改现有型号还是新建分型？ | [开发规范](../AGENTS.md) · [架构与决策](DECISIONS.md) |
| 如何导出零件、生成预览、发布网页？ | [构建工具](../tools/README.md) · [在线模型库](../website/README.md) · [自动化](../.github/workflows/README.md) |
| 云端和本地为何使用不同的工具提交？ | [环境与版本策略](CLOUD_ENVIRONMENT.md) · [固定版本](../tools/print-toolkit.lock.json) |
| 如何换材料、选零件、分盘、重切？ | [打印任务与交接](print-toolkit.md) · [001-A 任务样例](../model-001-esp32-c6-router/001-a-standard/print/print-job.json) |
| 如何判断生成的文件仍然有效？ | [排查流程](TROUBLESHOOTING.md) · [增量验收](print-refresh-validation.md) |
| 为什么早期报告与现在不同？ | [工具链变更](../CHANGELOG.md) · [早期接入记录](print-toolkit-integration-report.md) |

设计的硬件信息保留在对应型号目录。通用切片实现、预设解析与引擎日志归工具库维护。这里记录输入、输出和复现步骤，公开材料仅包含可公开的设计资料。
