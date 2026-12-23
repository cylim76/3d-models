# 003-A · 小智机器人外壳

**V0.21 · 显示器定位孔与功放止转**

显示器采用独立薄后壳与圆角前框，从固定仰角的弯颈支架上可拆下。正视机箱，左侧为凸起的 LG 圆章，右侧为麦克风孔。喇叭朝向顶盖前部格栅，与 S3 错层叠放。

机箱主体合盖尺寸为 100 × 72 × 30 mm，含 2.4 mm 厚顶盖。前面的两块圆件采用浅球面，LG 圆章和麦克风孔罩的球面中心基准分别高出前壁 0.65 mm 和 0.40 mm。屏壳主体为 90 × 14 × 60 mm（宽 × 深 × 高）。横放屏幕模组宽 78 mm、高 49 mm、厚 5 mm，可视区宽 49 mm、高 37 mm。原顶部排针位于右侧，插线、亮屏区与前后壳贴合仍待实测。

## 固定仰角支架

支柱和圆角底座分件打印，从上方把支柱的宽斜插脚插入底座后粘接。插脚下端为 22 × 11 mm，上端为 30 × 16.1 mm，插座底部留约 1.25 mm 实体。侧面和底部留约 0.18 mm 粘接间隙，由支柱肩部确定坐高。屏幕固定后仰 8°。屏幕后壳用两个钥匙孔挂在支架短柱上，向下滑入后由顶部小舌定位。拆卸时轻抬小舌再沿键槽向上滑。

两枚独立打印的小定位键从支架平底插入，再与机箱顶盖的定位孔配合。V0.21 将两处每个孔的长宽各缩小 0.6 mm。底座两个键头槽为 11.2 × 7.8 mm，深 2.4 mm。机箱盖两个定位通孔为 9.0 × 6.0 mm。孔中心、深度和两枚定位键均沿用原尺寸，左右中心距为 38 mm。底座与 11.4 × 8.0 mm 键头有 0.2 mm 标称过盈，盖孔与 9.0 × 6.0 mm 插舌外廓等大，实际松紧待试装。 [底座尺寸图](drawings/detail-stand-dimensions.png) · [机箱盖尺寸图](drawings/detail-lid-dimensions.png)

屏幕及挂扣整体抬高 10 mm，弯颈中段开 16 × 26 mm（宽 × 高）的前后贯通长圆孔，孔下缘距支架底面 11.5 mm。屏幕线束从后壳下方台阶引出，穿过弯颈后接到机箱背面。两端接头的最大外轮廓、出线转弯和拆屏时的余线待实测。

支架底座前沿局部加厚到 6.4 mm，与机箱前壁共用同一圆槽截面。独立摆放时，将两枚定位键留在机箱上，再将同一把键盘从支架侧面滑入。底座与键盘共用桌面支撑，从支架后缘到键盘前缘约 68 mm。用 `part="standalone"` 查看名义装配，配合松紧和实物抗倾倒效果待验证。 [独立显示器与键盘](preview/detail-standalone.png)

薄后壳背面朝下，底座后沿贴板并让圆槽朝上，支柱宽插脚朝下，前框外观面朝上。用 `part="stand-print"` 导出立放底座，`part="stand"` 查看组装姿态。切片时检查支柱穿线孔顶部、挂柱下方以及前框背面贴屏沉台所需的局部支撑。用 `part="bezel-print"` 导出朝向已摆好的前框。

## 喇叭承托

以前部出声孔为正面。69 × 30 × 16 mm 喇叭平放，四孔为 63.5 × 24 mm、Ø4 mm。左前、右前两处斜撑托块连在前内壁，左后托块连在左内壁，右后孔预留为空。三个座留 Ø2.6 mm 上下贯通的自攻试装孔，可从托块下方顶出孔内残留的热熔胶。安装耳背面至发声面的高度暂按 2.5 mm，螺丝头、耳后缺口和耳座的贴合需核验。喇叭发声面距盖内侧 1.6 mm。

## S3 固定与拆装

S3 PCB 按用户卡尺尺寸建模，长 57.2 mm、宽 28.1 mm、板厚 1.7 mm，USB-C 端的板边和插座面齐平并靠机箱左内壁定位。底壳有两根 Ø4 mm 承托圆柱，柱中心暂按距左内壁 20 mm、间距 12 mm，沿板宽居中。Ø4 mm 为试装选择。

天线端两个镜像包角沿板侧边和端边各伸 4 mm。低台与两根圆柱齐平，距内底 1.5 mm。外侧挡边厚 1.5 mm、高出低台 2 mm，外拐角试用 R0.7 mm，侧向和端部单边间隙均暂定 0.3 mm。18 mm 宽的天线按居中示意，两个端挡之间留 20.1 mm，实物天线偏置待核对。

左壁两个开口各为 10.2 × 4.4 mm，按金属壳外缘总跨距 20.99 mm、单口壳宽 8.9 mm、壳高 3.2 mm 和对称排列试留。外侧采用 001-A 的局部沉口形式，从 2.4 mm 的侧壁外表面挖深 1.4 mm，沉口底部保留 1.0 mm。两孔中心距 12.09 mm，共用一个底部 25.29 × 7.4 mm 的沉口。外缘一圈做 R0.5 mm 圆角，外口最大 26.29 × 8.4 mm。两口的实物中心和插头插入深度待核对。

PCB 后侧长边到 PH 插座共用托台前缘的名义平面间隙为 13.5 mm，包角最大伸到距托台前缘 11.7 mm 处。胶点与线束贴后壁布置。左后喇叭托块的下端给 USB-C 与拆板路径让位。先拔线并取下喇叭。CAD 包络核查采用抬板 2.25 mm、向机箱内平移 11 mm、再抬出，主板可越过端挡并避开左侧喇叭托座。喇叭在位时与 S3 的提起路径有重叠。实物装配时要检查胶堆、接头、走线和开口配合。[S3 装机预览](preview/detail-s3-fit.png) · [S3 安装尺寸](drawings/detail-s3-fit-dimensions.png)

## 右侧功放固定

功放 PCB 竖装在机箱右侧偏后，板尺寸 18 × 18 mm，厚度暂按 1.6 mm，元件面朝机箱内部。后边与 USB-C 托台前缘相距 10.5 mm，按 14 mm 深的 USB-C 转接板占位计算，安装两块板后相距 2.5 mm。右内壁的螺丝柱外径 Ø7 mm、伸出 6 mm，中心为 Ø2.7 mm、深 4.5 mm 的 M3 自攻盲孔。柱底 45° 斜坡覆盖下半宽，纵向从右内壁延伸到柱头端面。

两块挡块顶住 PCB 前后两条竖边靠下的位置，分别限制绕螺丝的两个旋转方向。挡块各为 4 × 1.6 × 5.5 mm，距板边各留 0.2 mm 试装间隙，顶部带 0.4 mm 导入斜面。PCB 在标称位置下方留 3 mm 净空，安装高度由螺丝孔确定。后挡块到 USB-C 转接板前边的名义前后净距为 0.7 mm。试装时核对功放板元件、接头和线束外廓。

在 OpenSCAD 中选 `part="amp-fit"` 检查两块 PCB 占位。功放板只用前侧上孔固定，`amp_hole_from_front_top` 的两个数分别是孔心距 PCB 前边和上边的尺寸，暂取 `[3,3]` mm。扣合前需要核对实物孔位、接头外形和出线方向。 [功放装机预览](preview/detail-amplifier.png) · [右侧内壁测量图](drawings/right-wall-amplifier.png)

V0.18 的螺丝柱曾用 P2S、0.4 mm 喷嘴、0.16 mm 层高和通用 PETG 局部切片。45° 坡面逐层自撑，自动支撑的接触面集中在横向盲孔上部。实际成形待试打。

## 后插滑盖

盖子从后向前插入。底壳两侧内壁有凹槽，盖底两侧有对应的凸轨，槽的配合面暂留 0.25 mm 打印间隙。轨头有导入面，到前端限位时外沿齐平，后部随盖封住两处导轨入口。导轨挡住向上的拉力，盖子从后方沿轨抽出。机箱保留出声孔、拾音孔和各接口开孔。

## 可拆 LG 圆章与麦克风孔罩

打印时两个圆件都球面朝上，LG 圆章平底贴板，麦克风孔罩以背面的平整外圈贴板。从机箱正面压入圆形沉槽，LG 圆章沉槽深 0.8 mm，孔罩沉槽深 0.38 mm。每个圆件由三个带导入斜面的微凸筋摩擦固定。圆周的标称单边间隙为 0.12 mm，微凸筋伸出 0.15 mm，可从圆槽左边的小缺口用塑料拨片取下。松紧需试打验证。 [装配预览](preview/detail-mic-front.png) · [爆炸图](preview/exploded.png)

左边为 Ø16.2 mm LG 圆章，L、G 的刻线宽从 1.2 mm 收细到 1.05 mm，圆点仍为 Ø1.65 mm。刻底跟随球面，沿打印轴方向的阴刻深度为 0.4 mm。 [LG 圆章尺寸图](drawings/detail-lg-badge-dimensions.png)

右边为 Ø17 mm 麦克风孔罩。中心距外壳右边 13.5 mm、距外底面 15.3 mm，中心孔 Ø2 mm，三圈孔沿用原来的 6 个 Ø1.2 mm 和 28 个 Ø1.5 mm，共 35 个垂直通孔。整个透孔面沿打印轴等厚 0.68 mm，背面跟随正面 0.10 mm 弓高的浅球面，原有 Ø6 mm 局部沉位取消。底壳在孔罩后开一个对边 14.3 mm 的通口。Ø14 mm 麦克风板继续由原导向座固定，板厚暂按 1.6 mm，夹槽宽 1.9 mm。 [麦克风孔罩尺寸图](drawings/detail-mic-grille-dimensions.png)

## 横屏前框与固定柱

屏幕 PCB 从前方放到后壳的四根固定柱上，螺丝从 PCB 正面穿过 Ø2 mm 固定孔，拧入后壳，再压入前框。屏幕面到 PCB 正面为 4 mm，孔距为 72.4 × 41.2 mm。柱径 4.5 mm，塑料自攻底孔暂用 Ø1.45 mm，螺丝头净高及咬合待试装。后壳的四处短凸起压入前框背面的浅槽，宽度方向标称轻压配合量 0.05 mm，实际松紧待试装。可视窗口为 49 × 37 mm，贴屏边厚 1 mm，前缘 0.45 mm 倒角，前框总深度 3 mm。亮屏区和孔阵列暂按 PCB 中心对称。

## 微缩键盘

键盘主体宽 136 mm、深 43 mm，含后侧凸榫最深约 46.52 mm。采用传统 104 键布局，数字区带双宽 0 键、双高加号和双高回车键。键帽和底座作为一件打印，图中的配色用于预览。默认带浮雕字标，用 0.4 mm 喷嘴打印前可在切片预览检查小字，也可将 `keyboard_legends` 设为 `false` 导出纯键帽。独立 OpenSCAD 输出选择 `part="keyboard"`。

后缘中间的 90 mm 滑榫改为火柴头截面。圆头 Ø2.6 mm，榫颈高 1.1 mm，按槽口平面到圆头的直段量约 0.60 mm。圆头底部保留约 0.85 mm 宽的浅平面，两端各有约 1.5 mm 长的导入段，端头由 Ø2.2 mm 逐渐过渡到 Ø2.6 mm。

机箱与独立支架共用 Ø2.4 mm 圆槽，槽口高度 1.4 mm，槽颈长 0.8 mm，槽总深约 2.97 mm，轴心距桌面仍为 3.2 mm。圆槽和榫头的 0.20 mm 直径过盈依据用户实物打印经验选用。CAD 以两圆心对齐检查，接合区存在预期的名义交叠，实物松紧待试打。机箱前壁内侧加厚，键盘保留一体打印。 [键盘截面](drawings/detail-keyboard-dimensions.png) · [机箱圆槽](drawings/detail-body-dimensions.png) · [底座圆槽](drawings/detail-stand-dimensions.png)

## 24 mm 试配件

每份切片包含一件圆头榫和一件圆槽，均截取自 V0.20 实际结构。试件沿用 Ø2.6 mm 圆头和 Ø2.4 mm 圆槽，榫件保留一端导入段。P2S 使用 0.4 mm 喷嘴、0.16 mm 层高。取下支撑后，从带导入段的一端沿槽长滑入。短件用于判断松紧，90 mm 全长的滑入阻力还要实物确认。

| 耗材 | 单盘切片 | Bambu Studio 工程 | 预计时间 |
| --- | --- | --- | ---: |
| PLA | [PLA 切片](print/round-rail-fit/M003-A-V0.20-round-rail-fit-PLA.gcode.3mf) | [PLA 工程](print/round-rail-fit/M003-A-V0.20-round-rail-fit-PLA.project.3mf) | 15 分钟 |
| PETG | [PETG 切片](print/round-rail-fit/M003-A-V0.20-round-rail-fit-PETG.gcode.3mf) | [PETG 工程](print/round-rail-fit/M003-A-V0.20-round-rail-fit-PETG.project.3mf) | 17 分钟 |

[圆头榫 STL](print/round-rail-fit/M003-A-V0.20-round-rail-fit-tongue.stl) · [圆槽 STL](print/round-rail-fit/M003-A-V0.20-round-rail-fit-slot.stl) · [OpenSCAD 试件源码](tests/round-rail-fit.scad)

## 整套打印

全套包含 10 种零件、共 11 件，其中支架定位键两枚。P2S 使用 0.4 mm 喷嘴、0.16 mm 层高和纹理 PEI 板。

[机箱盖 STL](print/M003-A-V0.21-lid.stl) · [底座 STL](print/M003-A-V0.21-stand.stl) · [全套任务](print/print-job.json)

| 内容 | PLA | PETG |
| --- | --- | --- |
| 全套 11 件，两盘 | [切片](print/M003-A-V0.21-all-parts-PLA.gcode.3mf) · [工程](print/M003-A-V0.21-all-parts-PLA.project.3mf) · 5 小时 47 分 | [切片](print/M003-A-V0.21-all-parts-PETG.gcode.3mf) · [工程](print/M003-A-V0.21-all-parts-PETG.project.3mf) · 6 小时 03 分 |
| 机箱四件单盘 | [切片](print/M003-A-V0.21-chassis-PLA.gcode.3mf) · [工程](print/M003-A-V0.21-chassis-PLA.project.3mf) · 2 小时 37 分 | [切片](print/M003-A-V0.21-chassis-PETG.gcode.3mf) · [工程](print/M003-A-V0.21-chassis-PETG.project.3mf) · 2 小时 38 分 |
| 底座立放，单盘自动支撑 | [切片](print/M003-A-V0.21-stand-upright-PLA.gcode.3mf) · [工程](print/M003-A-V0.21-stand-upright-PLA.project.3mf) · 32 分钟 | [切片](print/M003-A-V0.21-stand-upright-PETG.gcode.3mf) · [工程](print/M003-A-V0.21-stand-upright-PETG.project.3mf) · 41 分钟 |

机箱四件单盘包含底壳、上盖、麦克风网罩和 LG 圆章。 [机箱四件任务](print/print-job-chassis.json)

机箱底壳底面贴板，键盘圆头下方使用可拆支撑。底座后沿贴板、前沿圆槽朝上，立放版使用 5 mm 外侧裙边和普通自动支撑。 [两盘排布](preview/print-plates.png) · [CAD 零件平铺图](preview/layout.png) · [V0.20 打印文件归档](https://github.com/cylim76/3d-models/tree/3abb84e7d878d782aec3964540ad4b795d997c4e/model-003-xiaozhi-robot/003-a-standard/print)

## 背面接线

显示器背面下方做内凹台阶，台阶面与屏幕平行。6 芯信号线过线孔暂定 10 × 4.5 mm，2 芯电源线暂定 5 × 4.5 mm，接头留在外面，裸线束从台阶穿进去。机箱背板的 6 针、4 针、2 针 PH2.0 开孔分别为 14 × 5 mm、10 × 5 mm、6 × 5 mm，圆角均为 R0.7 mm。新增 4 针开孔居中，两侧各留 1.5 mm 实体。4 针接头座的试装包络为 11.2 × 6.2 mm，接头实物待量。

三个插座共用从后内壁向内伸 6 mm 的底托，整排两端有全深侧导轨。各口仍有向内伸 1 mm 的上压边和内端两侧各 1 mm 的限位肩。3 mm 宽的扎带孔贯通共用底托，前后各留 1.5 mm。装好后可以在接头座上点热熔胶。独立 USB-C 给机箱供电。

正对机箱背面，各孔边缘以下表为准。横向从机箱左侧最外面量，竖向从机箱外底面量，单位为 mm。

| 后板开孔 | 左缘至右缘 | 下缘至上缘 |
| --- | ---: | ---: |
| USB-C 电源 | 12–22 | 8–12 |
| PH2.0 2 针 | 40–46 | 9.8–14.8 |
| PH2.0 4 针 | 47.5–57.5 | 9.8–14.8 |
| PH2.0 6 针 | 59–73 | 9.8–14.8 |

## USB-C 供电

机箱后板的 USB-C 开口为 10 × 4 mm，圆角 R1.25 mm。内侧托台从后内壁向内伸 6 mm，与 PH2.0 托台内端齐平。边轨沿托台缩短，3 mm 宽扎带孔居中，前后各留 1.5 mm。电源转接板仍按 15 × 14 mm 预留，若从后内壁算起，板尾比托台多出 8 mm。USB-C 面朝外，转接板悬出的部分和固定点待实物试装。转接板从 VBUS 和 GND 向 S3 的 5V/VIN 与 GND 供电，先核对该开发板的 5V 输入定义。使用带独立 CC1/CC2 下拉的 5V 受电板。若开发板无电源隔离，外部 5V 和开发板自带 USB 供电不要同时接。

## 工程尺寸图

- [整机装配图](drawings/assembled-dimensions.png)
- [机箱底壳](drawings/detail-body-dimensions.png) · [机箱上盖](drawings/detail-lid-dimensions.png) · [S3 装机](drawings/detail-s3-fit-dimensions.png)
- [功放装机尺寸图](drawings/detail-amplifier-dimensions.png) · [右侧内壁测量图](drawings/right-wall-amplifier.png)
- [显示器后壳](drawings/detail-screen-shell-dimensions.png) · [屏幕前框](drawings/detail-bezel-dimensions.png)
- [支架底座](drawings/detail-stand-dimensions.png) · [独立支柱](drawings/detail-stand-neck-dimensions.png) · [支架定位键](drawings/detail-stand-key-dimensions.png)（同款两件）
- [微缩键盘](drawings/detail-keyboard-dimensions.png)

## CAD 预览

![合盖](preview/assembled.png)

[键盘特写](preview/detail-keyboard.png) · [键盘侧滑连接](preview/detail-keyboard-fit.png) · [爆炸图](preview/exploded.png) · [弯颈与穿线孔](preview/detail-stand-neck.png) · [零件平铺](preview/layout.png) · [显示器壳](preview/detail-head.png) · [机箱底壳](preview/detail-body.png) · [机箱半开与喇叭叠放](preview/detail-base-slide.png) · [机箱正面](preview/detail-mic-front.png) · [前框定位凹槽](preview/detail-bezel.png) · [后壳固定柱](preview/detail-screen-shell.png) · [背面接线](preview/detail-rear.png) · [机箱插座固定结构](preview/detail-rear-base.png)

[OpenSCAD 模型](openscad/retro-desktop.scad) · [设计登记](design.json) · [变更记录](CHANGELOG.md)
