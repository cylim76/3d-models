# 3D Models

OpenSCAD + FreeCAD 参数化 3D 打印模型开发仓库。

面向 Windows、macOS、Linux 和 Codex Cloud 协同开发。所有尺寸默认以 mm 为单位。

## 模型项目（统一 model- 前缀）
- `model-esp32-c6-router/`：ESP32-C6 路由器保护外壳及交互预览
- `model-esp32-gateway/`：智能网关外壳原型
- `model-xiaozhi-robot/`：机器人外壳原型
- `model-pcb-brackets/`：电路板支架

## 公共资源
- `libraries/`：通用参数化组件
- `freecad/`：公共 FreeCAD 示例和脚本；具体模型工程归属各模型项目
- `tools/`：构建工具
- `.github/`：自动构建与预览发布

每个独立模型使用一个 `model-<name>/` 目录。源文件按需放在 `openscad/`、`freecad/`，其余目录如 `references/`、`preview/`、`tests/`、`output/` 按需创建。每个模型保留 README；多个零件和版本归属同一个项目。生成文件默认放项目根目录的 output/。

## 在线预览

[打开 3D 模型列表](https://cylim76.github.io/3d-models/)。目前可查看 ESP32-C6 Router 外壳、ESP32 网关外壳 Demo、小智机器人头部与机身。推送到 `main` 后，GitHub Actions 会重新渲染列表中的模型并发布。

## 变更记录

- 统一模型目录 model- 前缀，C6 项目更名为 ESP32-C6 Router，并统一 OpenSCAD 源文件目录。

- 在线预览加入 ESP32 网关和小智机器人模型。

## 工作流程
1. git pull，阅读 AGENTS.md 和项目 README。
2. 确认实际硬件尺寸与公差，修改源文件。
3. 使用 OpenSCAD F5 预览、F6 渲染，导出 STL；FreeCAD 可导出 STEP/STL。
4. 使用 Bambu Studio 切片，检查尺寸、壁厚、支撑和打印方向。
5. 打印试件并记录实测结果，提交源文件与说明。

示例尺寸仅用于演示，未经实物验证，不可直接当作最终设计。

当前仓库公开；不得提交公司内部资料、敏感照片或凭据。生成文件默认不提交。尚未授予第三方开源许可。
