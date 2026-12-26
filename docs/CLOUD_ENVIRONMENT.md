# 云端与本地使用方式

| 工作位置 | 运行入口 | 版本依据 |
|---|---|---|
| 普通检出、Windows、仓库 CI | `python tools/print_job.py` 或 [PowerShell](../scripts/print-job.ps1) | [仓库锁文件](../tools/print-toolkit.lock.json) |
| 已提供 `cad-print` 的专用云端 | 按环境启动说明激活后运行 `cad-print doctor` | 环境在同步后选取的工具提交。用 `integration.json` 核对本次实际版本。 |

`cad-print` 是可选的环境命令。单独克隆模型库不会生成它。常规仓库接入使用[初始化脚本](../scripts/setup-codex-cloud.sh)和[配置指南](print-toolkit.md)。没有外部工具权限时仍可检查登记表和导出 CAD。

## 开始工作

1. 检查分支、当前提交和未提交文件。仅在可安全快进时同步，保留专题分支及本地修改。不同设备通过已推送提交接续。
2. 在仓库根目录执行 `python3 tools/validate.py`。普通几何任务需要 Python 3 和 OpenSCAD。无桌面渲染使用 `xvfb-run -a python3 tools/render.py --design 002-A`，该命令会更新对应的预览文件。Linux x86_64 可运行 `bash scripts/setup-cad-renderer.sh /tmp/cad-renderer`，再把 `/tmp/cad-renderer/bin` 加入 PATH。GitHub Actions 通过这个入口用 OpenSCAD 2026.11 RC1 的 Manifold 后端渲染 004-A、005-B、006-A、007-A 并导出 003-A 的机箱盖。003-A 的机箱盖在系统 OpenSCAD 2021.01 下会导出退化三角面，其余常规 STL 仍由系统 OpenSCAD 导出。
3. 使用同一入口执行 `doctor`、`check` 和 `regenerate`。首次准备或引擎变化时运行 `doctor --probe` 实际试切。只读文档核对无需重切。FreeCAD 的自动渲染尚未接入该流程。

## 更新、复现与交接

- 工具发生变化时，记录模型提交、工具提交、引擎版本、任务参数和结果状态。排查差异时先固定这五项。重新构建仓库环境的步骤见[打印流程](print-toolkit.md)。
- 环境快照不保证携带其他任务的未提交文件或缓存。软件安装及启动规则变化后，由所有者审核环境配置并发布，再开独立任务验证恢复。
- 网页预览和 Bambu 输出有不同的[工作流](../.github/workflows/README.md)。推送到主分支可能触发 Pages 构建。软件测试不代表工作流已经完成。
- 本地编辑选 `.project.3mf`，逐盘核对已切片档案选 `.gcode.3mf`。将报告与对应档案一起交接，禁止自动连接设备、发起打印或上传模型。
