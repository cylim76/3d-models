# 3D Models 模型库

OpenSCAD + FreeCAD 参数化 3D 打印模型，面向 Windows、macOS、Linux 和 Codex Cloud。单位 mm。

| 模型系列 | 独立设计 | 状态 |
|---|---|---|
| [001 · ESP32-C6 路由器外壳](model-001-esp32-c6-router/README.md) | [001-A](model-001-esp32-c6-router/001-a-standard/README.md) | 试装设计，尚未确认打印验证 |
| [002 · 智能网关外壳](model-002-esp32-gateway/README.md) | [002-A](model-002-esp32-gateway/002-a-standard/README.md) | 仅开口底盒示例，硬件尺寸待测 |
| [003 · 小智机器人外壳](model-003-xiaozhi-robot/README.md) | [003-A](model-003-xiaozhi-robot/003-a-standard/README.md) | V0.2 复古电脑造型，CRT 风格后仰显示器与收腰托架 |
| [004 · rk3566-gateball](model-004-rk3566-gateball/README.md) | [004-A](model-004-rk3566-gateball/004-a-standard/README.md) | V0.3 右侧扩展仓试装版 |

[在线 3D 模型库](https://cylim76.github.io/3d-models/) · [模型登记表](models.json) · [Codex 规范](AGENTS.md)

## 管理方式
- model-NNN-name 是永久模型系列，NNN-a-name 是可独立开发、可共存的设计。普通改进升级 V主.次，独立用途不同的设计另建分型并留在 main，Git 保存过程历史。
- models.json → model.json → design.json。派生或融合记录多个来源的 ID、版本、提交和组件，来源保持不变；编号永不复用。
- 每个设计保存源文件、README、CHANGELOG、真实 CAD 预览图及 print/ 中当前可打印 STL（试装状态需注明）；参考资料、实物照片与生成文件按需分目录。

## 常用命令
- `python tools/validate.py`：检查模型登记及路径。
- `python tools/render.py --design 001-A`：更新真实 CAD PNG。
- `python tools/render.py --site`：构建网站及 PNG、STL（Linux 无显示时使用 xvfb-run）。
- `python tools/build.py 001-A --view layout`：导出设计中登记的 STL 视图；layout 为打印平铺。
- 使用 Bambu Studio 切片并记录实际打印结果，验证后再标记完成。

## 公共资源
libraries/openscad、libraries/freecad：共用组件；tools/：构建与检查；website/：全库在线预览；.github/：自动发布。
当前仓库公开，不得提交公司内部资料、敏感照片或凭据。尚未授予第三方开源许可。
