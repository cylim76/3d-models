# 3D Models

OpenSCAD + FreeCAD 参数化 3D 打印模型开发仓库。

面向 Windows、macOS、Linux 和 Codex Cloud 协同开发。所有尺寸默认以 mm 为单位。

## 项目
- `libraries/`：通用参数化组件
- `esp32-gateway/`：网关外壳原型
- `esp32-c6-case/`：ESP32-C6-DevKitC-1 外壳试装版和交互预览
- `xiaozhi-robot/`：机器人外壳原型
- `pcb-brackets/`：电路板支架
- `freecad/`：工程文件与 Python 脚本
- `tools/`：构建工具

## 在线预览

[打开 3D 模型列表](https://cylim76.github.io/3d-models/)。目前可查看 ESP32-C6 外壳、ESP32 网关外壳 Demo、小智机器人头部与机身。推送到 `main` 后，GitHub Actions 会重新渲染列表中的模型并发布。

## 变更记录

- 在线预览加入 ESP32 网关和小智机器人模型。

## 工作流程
1. git pull，阅读 AGENTS.md 和项目 README。
2. 确认实际硬件尺寸与公差，修改源文件。
3. 使用 OpenSCAD F5 预览、F6 渲染，导出 STL；FreeCAD 可导出 STEP/STL。
4. 使用 Bambu Studio 切片，检查尺寸、壁厚、支撑和打印方向。
5. 打印试件并记录实测结果，提交源文件与说明。

示例尺寸仅用于演示，未经实物验证，不可直接当作最终设计。

当前仓库公开；不得提交公司内部资料、敏感照片或凭据。生成文件默认不提交。尚未授予第三方开源许可。
