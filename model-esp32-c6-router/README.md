# ESP32-C6 Router（ESP32-C6-DevKitC-1 外壳试装版）

板宽 25 mm，板身长 52 mm，含天线长 59 mm。双 USB-C 位于短边，中心距 PCB 左边分别为 5 mm 和 20 mm。最长针脚下预留 1.5 mm。BOOT 和 RESET 按帽从盖子内侧装入。按键中心由照片估计，按键帽顶部暂按高出 PCB 2.5 mm，打印前建议实测并调整。USB 插头外壳、压板和天线支撑也需试装。侧边 GPIO 无外部开口。

在 OpenSCAD 打开 `openscad/esp32-c6-devkitc-1-case.scad`。调整 `part` 可以切换各零件、打印布局或装配视图。按默认布局摆放底壳、盖子和按帽，配合间隙请按材料及打印机实测调整。

在仓库根目录运行 `./model-esp32-c6-router/render-preview.sh`，生成 `model-esp32-c6-router/output/pages/`。GitHub Pages 使用 Actions 发布，推送到 main 后自动重建。部署完成后访问 [3D 预览](https://cylim76.github.io/3d-models/)，通过 revision.txt 查看已部署的提交。

## 变更记录
- 项目更名为 ESP32-C6 Router，采用 model- 前缀和 openscad/ 源文件目录；几何设计未改动。
- 加入按实测尺寸制作的可编辑外壳、活动按帽和交互预览。
