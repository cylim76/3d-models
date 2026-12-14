# 002-A · 智能网关外壳

**V0.1（首次登记，未声明打印验证）** · 仅开口底盒示例，硬件尺寸待测

状态：示例原型，尚未测量硬件。openscad/enclosure.scad 当前只生成开口底盒。
待确认：开发板及模块尺寸、孔距、USB-C 开孔、红外方向、RTC、温湿度和光照传感器、布线空间、上盖固定形式。
clearance 为预留参数，当前底盒尚未使用；装配公差须实测。
OpenSCAD Customizer 参数文件：openscad/parameters.json。

## 工程尺寸图

[开口底盒零件图](drawings/assembled-dimensions.png)标出外廓、内腔和底板剖面，使用 Demo 参数。上盖和硬件安装结构仍待设计。

## CAD 预览

### 底盒外观（单件）
![底盒外观（单件）](preview/assembled.png)

图片由真实 CAD 渲染生成；未生成时不得用示意图替代。仓库根目录运行 `python tools/render.py --design 002-A` 更新预览。

[设计登记](design.json) · [变更记录](CHANGELOG.md) · [在线三维预览](https://cylim76.github.io/3d-models/)
