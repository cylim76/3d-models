# 接手一次模型修改

1. 检查 `git status -sb` 和当前提交。读[开发规范](../AGENTS.md)、[项目首页](../README.md)、[状态](STATUS.md)和[索引](INDEX.md)。用永久 ID 沿 `models.json → model.json → design.json` 找到目标，再读该设计的 README、CHANGELOG 和关联源文件。
2. 先确认用途、实测基准与受影响的视图。几何改动应同步版本、变更记录及真实 CAD 预览。只改说明时检查登记与相对链接即可。
3. 选择[云端或仓库入口](CLOUD_ENVIRONMENT.md)，检查本次任务选项与运行记录。保留用户已有修改，禁止用清空目录或强制同步解决冲突。

## 示例：只把 001-A 改为 PLA

在已激活专用环境的模型库根目录运行。先看状态，确认用户要求出片后再执行后两行。`check` 在没有当前有效结果时可能返回非零状态。

```sh
cad-print check 001-A --material "Generic PLA"
cad-print regenerate 001-A --material "Generic PLA" --summary /tmp/001-pla.json
cad-print check 001-A --material "Generic PLA"
```

换用普通仓库时，将三行中的 `cad-print` 一并换成 `python3 tools/print_job.py`。命令行覆盖只影响这组任务；希望长期保留的变体见[打印流程](print-toolkit.md)。每轮使用新的摘要文件名。核对 `results[].run` 下的 `integration.json` 与 `result/report.json`，不要从历史目录按文件名任选一个 3MF。

## 示例：改动 003-A 支架

先看[支架与键盘的装配说明](../model-003-xiaozhi-robot/003-a-standard/README.md)和[版本记录](../model-003-xiaozhi-robot/003-a-standard/CHANGELOG.md)。V0.8 已抬高屏幕 10 mm。遇到“加高”需求时先明确新目标相对哪个版本，核对机箱安装、独立摆放与拆卸路径。装配预览不能直接充当独立零件。

## 交付前

- 报告修改范围、版本、实际执行的检查、跳过项和未验证的实体风险。按[排查流程](TROUBLESHOOTING.md)区分当前、历史和待切片状态。
- 可编辑项目、切片文件和打印报告分别交付。涉及实物的操作由用户在本地确认机器、喷嘴、料槽、平台及摆放。
- 记录下一步和缺失的测量数据。按[项目规范](../AGENTS.md)执行本仓库的默认推送和合并流程，提交前检查差异及公开可见性。
