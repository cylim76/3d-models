# 3D Models 模型库

OpenSCAD + FreeCAD 参数化 3D 打印模型，面向 Windows、macOS、Linux 和 Codex Cloud。单位 mm。

[设计进度与实测清单](docs/STATUS.md) · [接手任务](docs/HANDOVER.md) · [文档索引](docs/INDEX.md) · [工具链变更](CHANGELOG.md)

| 模型系列 | 独立设计 | 状态 |
|---|---|---|
| [001 · ESP32-C6 路由器外壳](model-001-esp32-c6-router/README.md) | [001-A](model-001-esp32-c6-router/001-a-standard/README.md) | V0.7 移除天线端两侧方形挡块 |
| [002 · 智能网关外壳](model-002-esp32-gateway/README.md) | [002-A](model-002-esp32-gateway/002-a-standard/README.md) | V0.1 开口底盒示例，硬件尺寸待测 |
| [003 · 小智机器人外壳](model-003-xiaozhi-robot/README.md) | [003-A](model-003-xiaozhi-robot/003-a-standard/README.md) | V0.21 显示器定位孔与功放止转 |
| [004 · rk3566-gateball](model-004-rk3566-gateball/README.md) | [004-A](model-004-rk3566-gateball/004-a-standard/README.md) | V0.7 ESP32 托柱自攻盲孔 |
| [005 · 料理机齿轮](model-005-blender-gear/README.md) | [005-A](model-005-blender-gear/005-a-helical/README.md) | V0.2 · 28 齿整轮试装，内斜齿深 9.5 mm |
| [005 · 塑料齿轮座圆盘](model-005-blender-gear/README.md) | [005-B](model-005-blender-gear/005-b-disc/README.md) | V0.1 · Ø92 圆盘，PETG 试装 |
| [006 · 手动叉车](model-006-forklift/README.md) | [006-A](model-006-forklift/006-a-manual/README.md) | V0.3 · 8 档升降、门架倾斜和四轮转动；试装待测 |
| [007 · 集装箱正面吊](model-007-reach-stacker/README.md) | [007-A](model-007-reach-stacker/007-a-telescopic/README.md) | V0.3 · 可俯仰伸缩臂、六轮和独立吊具；试装待测 |

[在线 3D 模型库](https://cylim76.github.io/3d-models/) · [模型登记表](models.json) · [Codex 规范](AGENTS.md)

## 管理方式
- model-NNN-name 是永久模型系列，NNN-a-name 是可独立开发、可共存的设计。普通改进升级 V主.次，独立用途不同的设计另建分型并留在 main，Git 保存过程历史。
- models.json → model.json → design.json。派生或融合记录多个来源的 ID、版本、提交和组件，来源保持不变；编号永不复用。
- 每个设计保存源文件、README、CHANGELOG、真实 CAD 预览图及 print/ 中当前可打印 STL（试装状态需注明）；参考资料、实物照片与生成文件按需分目录。

## 常用命令
- `python tools/validate.py`：检查模型登记及路径。
- `python tools/render.py --design 001-A`：更新真实 CAD PNG。
- `python tools/preview_dimensions.py --design 001-A`：用已渲染的 CAD 和 STL 生成 `drawings/` 下的装配及零件尺寸图。
- `python tools/render.py --site`：构建网站及 PNG、STL（Linux 无显示时使用 xvfb-run）。
- `python tools/build.py 001-A --view layout`：导出设计中登记的 STL 视图；layout 为打印平铺。

## 生成 Bambu Studio 打印文件

以下示例采用仓库固定版本。在提供 `cad-print` 的专用云端，请先读[环境与版本说明](docs/CLOUD_ENVIRONMENT.md)，同一任务始终使用同一入口。

```sh
python tools/print_job.py init
python tools/print_job.py doctor --probe
python tools/print_job.py regenerate 001-A
```

默认使用 P2S、0.4 mm 喷嘴和 0.2 mm 标准层高。标准任务共用当前 CAD 的独立 STL，通过锁定版本的 [3DPrintToolkit](https://github.com/cylim76/3DPrintToolkit) 分别生成 Generic PLA 和 Generic PETG 的可编辑工程、切片与报告。输出位于设计的 `output/print-toolkit/`，缺少切片环境时保存待切片任务。需要单一预设时用 `--material`，品牌专用及混合材料任务按原配置运行。

Windows 可使用 `./scripts/print-job.ps1 regenerate 001-A`。新模型用 `plan` 建立任务，`regenerate --all` 批量更新，`check` 查询当前一致性，`pending` 查看待完成任务。依赖一致时复用 STL 和切片。Linux/Codex Cloud 可用 `bash scripts/setup-codex-cloud.sh` 初始化。详见 [配置和接续打印](docs/print-toolkit.md) 和 [集成测试报告](docs/print-toolkit-integration-report.md)。

## 公共资源
libraries/openscad、libraries/freecad：共用组件；tools/：构建与检查；website/：全库在线预览；.github/：自动发布。
当前仓库公开，不得提交公司内部资料、敏感照片或凭据。尚未授予第三方开源许可。
