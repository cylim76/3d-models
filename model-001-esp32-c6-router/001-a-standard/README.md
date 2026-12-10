# 001-A · ESP32-C6 路由器外壳

**V0.1（首次登记，未声明打印验证）** · 试装设计，尚未确认打印验证

板宽 25 mm，板身长 52 mm，含天线长 59 mm。双 USB-C 位于短边，中心距 PCB 左边分别为 5 mm 和 20 mm。最长针脚下预留 1.5 mm。BOOT 和 RESET 按帽从盖子内侧装入。按键中心由照片估计，按键帽顶部暂按高出 PCB 2.5 mm，打印前建议实测并调整。USB 插头外壳、压板和天线支撑也需试装。侧边 GPIO 无外部开口。

在 OpenSCAD 打开 `openscad/esp32-c6-devkitc-1-case.scad`。调整 `part` 可以切换各零件、打印布局或装配视图。按默认布局摆放底壳、盖子和按帽，配合间隙请按材料及打印机实测调整。


## 变更记录
- 项目更名为 ESP32-C6 Router，采用 model- 前缀和 openscad/ 源文件目录；几何设计未改动。
- 加入按实测尺寸制作的可编辑外壳、活动按帽和交互预览。

## CAD 预览

### 组装图
![组装图](preview/assembled.png)

### 爆炸图
![爆炸图](preview/exploded.png)

### 打印布局
![打印布局](preview/layout.png)

图片由真实 CAD 渲染生成；未生成时不得用示意图替代。仓库根目录运行 `python tools/render.py --design 001-A` 更新预览。

[设计登记](design.json) · [变更记录](CHANGELOG.md) · [在线三维预览](https://cylim76.github.io/3d-models/)
