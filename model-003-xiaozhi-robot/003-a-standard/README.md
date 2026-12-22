# 003-A · 小智机器人外壳

**V0.18 · 右侧竖装功放固定**

显示器采用独立薄后壳与圆角前框，从固定仰角的弯颈支架上可拆下。正视机箱，左侧为凸起的 LG 圆章，右侧为麦克风孔。喇叭朝向顶盖前部格栅，与 S3 错层叠放。

机箱主体合盖尺寸为 100 × 72 × 30 mm，含 2.4 mm 厚顶盖。前壁 LG 圆章与麦克风凸缘均凸出 0.4 mm，机箱最大深度为 72.4 mm。LG 圆章直径约 16 mm，L、G 的阴刻线宽为 1.2 mm，圆点直径为 1.65 mm。三处均阴刻 0.4 mm 深，刻底与前壁齐平。屏壳主体为 90 × 14 × 60 mm（宽 × 深 × 高）。横放屏幕模组宽 78 mm、高 49 mm、厚 5 mm，可视区宽 49 mm、高 37 mm。原顶部排针位于右侧，插线、亮屏区与前后壳贴合仍待实测。

## 固定仰角支架

支柱和圆角底座分件打印，从上方把支柱的宽斜插脚插入底座后粘接。插脚下端为 22 × 11 mm，上端为 30 × 16.1 mm，插座底部留约 1.25 mm 实体。侧面和底部留约 0.18 mm 粘接间隙，由支柱肩部确定坐高。屏幕固定后仰 8°。屏幕后壳用两个钥匙孔挂在支架短柱上，向下滑入后由顶部小舌定位。拆卸时轻抬小舌再沿键槽向上滑。

两枚独立打印的小定位键从支架平底插入，卡在机箱顶盖的定位孔里。屏幕及挂扣整体抬高 10 mm，弯颈中段开 16 × 26 mm（宽 × 高）的前后贯通长圆孔，孔下缘距支架底面 11.5 mm。屏幕线束从后壳下方台阶引出，穿过弯颈后接到机箱背面。两端接头的最大外轮廓、出线转弯和拆屏时的余线待实测。

支架底座前沿局部加厚到 6.4 mm，直接做出与机箱同截面的 1.2 mm 深燕尾槽。独立摆放时，将两枚定位键留在机箱上，再将同一把键盘从支架侧面滑入。底座与键盘共用桌面支撑，从支架后缘到键盘前缘约 68 mm。用 `part="standalone"` 查看装配，配合松紧和实物抗倾倒效果待验证。[独立显示器与键盘](preview/detail-standalone.png)

薄后壳背面朝下，底座后沿贴板并让燕尾槽朝上，支柱宽插脚朝下，前框外观面朝上。用 `part="stand-print"` 导出立放底座，`part="stand"` 查看组装姿态。切片时检查支柱穿线孔顶部、挂柱下方以及前框背面贴屏沉台所需的局部支撑。用 `part="bezel-print"` 导出朝向已摆好的前框。

## 喇叭承托

以前部出声孔为正面。69 × 30 × 16 mm 喇叭平放，四孔为 63.5 × 24 mm、Ø4 mm。左前、右前两处斜撑托块连在前内壁，左后托块连在左内壁，右后孔预留为空。三个座留 Ø2.6 mm 上下贯通的自攻试装孔，可从托块下方顶出孔内残留的热熔胶。安装耳背面至发声面的高度暂按 2.5 mm，螺丝头、耳后缺口和耳座的贴合需核验。喇叭发声面距盖内侧 1.6 mm。

## S3 固定与拆装

S3 PCB 按用户卡尺尺寸建模，长 57.2 mm、宽 28.1 mm、板厚 1.7 mm，USB-C 端的板边和插座面齐平并靠机箱左内壁定位。底壳有两根 Ø4 mm 承托圆柱，柱中心暂按距左内壁 20 mm、间距 12 mm，沿板宽居中。Ø4 mm 为试装选择。

天线端两个镜像包角沿板侧边和端边各伸 4 mm。低台与两根圆柱齐平，距内底 1.5 mm。外侧挡边厚 1.5 mm、高出低台 2 mm，外拐角试用 R0.7 mm，侧向和端部单边间隙均暂定 0.3 mm。18 mm 宽的天线按居中示意，两个端挡之间留 20.1 mm，实物天线偏置待核对。

左壁两个开口各为 10.2 × 4.4 mm，按金属壳外缘总跨距 20.99 mm、单口壳宽 8.9 mm、壳高 3.2 mm 和对称排列试留。外侧采用 001-A 的局部沉口形式，从 2.4 mm 的侧壁外表面挖深 1.4 mm，沉口底部保留 1.0 mm。两孔中心距 12.09 mm，共用一个底部 25.29 × 7.4 mm 的沉口。外缘一圈做 R0.5 mm 圆角，外口最大 26.29 × 8.4 mm。两口的实物中心和插头插入深度待核对。

PCB 后侧长边到 PH 插座共用托台前缘的名义平面间隙为 13.5 mm，包角最大伸到距托台前缘 11.7 mm 处。胶点与线束贴后壁布置。左后喇叭托块的下端给 USB-C 与拆板路径让位。先拔线并取下喇叭。CAD 包络核查采用抬板 2.25 mm、向机箱内平移 11 mm、再抬出，主板可越过端挡并避开左侧喇叭托座。喇叭在位时与 S3 的提起路径有重叠。实物装配时要检查胶堆、接头、走线和开口配合。[S3 装机预览](preview/detail-s3-fit.png) · [S3 安装尺寸](drawings/detail-s3-fit-dimensions.png)

## 右侧功放固定

功放 PCB 竖装在机箱右侧偏后，下缘高出内底 3 mm。板尺寸 18 × 18 mm，厚度暂按 1.6 mm，元件面朝机箱内部。后边与 USB-C 托台前缘相距 10.5 mm，按 14 mm 深的 USB-C 转接板占位计算，安装两块板后相距 2.5 mm。右内壁的螺丝柱外径 Ø7 mm、伸出 6 mm，中心为 Ø2.7 mm、深 4.5 mm 的 M3 自攻盲孔。柱底 45° 斜坡覆盖下半宽，纵向从右内壁延伸到柱头端面。PCB 前下方的 4 × 4 × 3 mm 限位块确定装板高度。

在 OpenSCAD 中选 `part="amp-fit"` 检查两块 PCB 占位。功放板只用前侧上孔固定，`amp_hole_from_front_top` 的两个数分别是孔心距 PCB 前边和上边的尺寸，暂取 `[3,3]` mm。扣合前需要核对实物孔位、接头外形和出线方向。 [功放装机预览](preview/detail-amplifier.png) · [右侧内壁测量图](drawings/right-wall-amplifier.png)

用 P2S、0.4 mm 喷嘴、0.16 mm 层高和通用 PETG 对右壁局部切片。45° 坡面逐层自撑，自动支撑的接触面集中在横向盲孔上部。实际成形待试打。

## 后插滑盖

盖子从后向前插入。底壳两侧内壁有凹槽，盖底两侧有对应的凸轨，槽的配合面暂留 0.25 mm 打印间隙。轨头有导入面，到前端限位时外沿齐平，后部随盖封住两处导轨入口。导轨挡住向上的拉力，盖子从后方沿轨抽出。机箱保留出声孔、拾音孔和各接口开孔。

## 前置麦克风

正视机箱，拾音孔中心距外壳右边 13.5 mm、距外底面 15.3 mm。麦克风和 LG 圆章沿用 V0.13 的安装高度。中心为 Ø2 mm 通孔，外围分三圈排布 34 个通孔。内圈 6 个 Ø1.2 mm，中圈和外圈分别为 12 个和 16 个 Ø1.5 mm，孔间最窄余料约 0.62 mm。前壁内侧 Ø6 mm 的圆形沉位只覆盖中心孔与内圈，局部保留 0.6 mm 壁厚。外侧加一圈外径 Ø17 mm、高出前壁 0.4 mm 的圆角凸缘。Ø14 mm 麦克风板从上方插入两侧导向座，由底托定位。板厚暂按 1.6 mm，夹槽宽 1.9 mm。P2S 0.4 mm 喷嘴、PETG、0.16 mm 层高及 Arachne 试切保留了各孔中心的通路和内圈六处连筋的挤出线。小孔成型及拾音效果待实物检查。

## 横屏前框与固定柱

屏幕 PCB 从前方放到后壳的四根固定柱上，螺丝从 PCB 正面穿过 Ø2 mm 固定孔，拧入后壳，再压入前框。屏幕面到 PCB 正面为 4 mm，孔距为 72.4 × 41.2 mm。柱径 4.5 mm，塑料自攻底孔暂用 Ø1.45 mm，螺丝头净高及咬合待试装。后壳的四处短凸起压入前框背面的浅槽，宽度方向标称轻压配合量 0.05 mm，实际松紧待试装。可视窗口为 49 × 37 mm，贴屏边厚 1 mm，前缘 0.45 mm 倒角，前框总深度 3 mm。亮屏区和孔阵列暂按 PCB 中心对称。

## 微缩键盘

键盘主体宽 136 mm、深 43 mm，含后侧凸榫最深约 44.5 mm。采用传统 104 键布局，数字区带双宽 0 键、双高加号和双高回车键。键帽和底座作为一件打印，图中的配色用于预览。默认带浮雕字标，用 0.4 mm 喷嘴打印前可在切片预览检查小字，也可将 `keyboard_legends` 设为 `false` 导出纯键帽。独立 OpenSCAD 输出选择 `part="keyboard"`。

后缘两端保留收窄横边，中间的 90 mm 燕尾榫与键盘底壳一体打印，位置及咬合截面沿用 V0.13。键盘平放，切片在后沿榫头下方生成可拆支撑。机箱燕尾槽切在底壳前壁上，与底壳一体打印，槽背连接内侧加强台。同一个键盘可侧滑进机箱或显示器支架底座。两处槽深均为 1.2 mm，槽口 1.45 mm、槽底宽 2.4 mm，槽中心距桌面 3.2 mm，实物松紧待验证。

## 整套打印

全套包含 8 种零件、共 9 件，其中支架定位键两枚。两种材料都使用 P2S、0.4 mm 喷嘴、0.16 mm 层高和纹理 PEI 板。Generic PLA 首层喷嘴和热床分别为 220 ℃、55 ℃，Generic PETG 为 255 ℃、70 ℃。

V0.18 底壳新增右侧功放螺丝柱、45° 加强斜坡和底部高度限位块。 [V0.18 底壳 STL](print/M003-A-V0.18-body.stl) · [全套任务](print/print-job.json) · [立放底座任务](print/print-job-stand-upright.json)

| 内容 | PLA | PETG |
| --- | --- | --- |
| 全套 9 件，两盘 | [切片](print/M003-A-V0.18-all-parts-PLA.gcode.3mf) · [工程](print/M003-A-V0.18-all-parts-PLA.project.3mf) · 5 小时 46 分 | [切片](print/M003-A-V0.18-all-parts-PETG.gcode.3mf) · [工程](print/M003-A-V0.18-all-parts-PETG.project.3mf) · 6 小时 04 分 |
| 机箱底壳，1 件，自动支撑 | [切片](print/M003-A-V0.18-body-PLA.gcode.3mf) · [工程](print/M003-A-V0.18-body-PLA.project.3mf) · 1 小时 46 分 | [切片](print/M003-A-V0.18-body-PETG.gcode.3mf) · [工程](print/M003-A-V0.18-body-PETG.project.3mf) · 1 小时 46 分 |
| 支架底座，1 件立放，无支撑，5 mm 外侧裙边 | [切片](print/M003-A-V0.18-stand-upright-PLA.gcode.3mf) · [工程](print/M003-A-V0.18-stand-upright-PLA.project.3mf) · 31 分钟 | [切片](print/M003-A-V0.18-stand-upright-PETG.gcode.3mf) · [工程](print/M003-A-V0.18-stand-upright-PETG.project.3mf) · 40 分钟 |
| 其余 7 件，含键盘和两枚定位键 | [切片](print/M003-A-V0.18-remaining-PLA.gcode.3mf) · [工程](print/M003-A-V0.18-remaining-PLA.project.3mf) · 3 小时 46 分 | [切片](print/M003-A-V0.18-remaining-PETG.gcode.3mf) · [工程](print/M003-A-V0.18-remaining-PETG.project.3mf) · 4 小时 02 分 |

Bambu Studio 估算全套两盘用量及时间为 PLA 约 5 小时 46 分、136 g，PETG 约 6 小时 04 分、135 g。分三盘打印时，PLA 约 6 小时 02 分，PETG 约 6 小时 29 分。 [V0.17 和 V0.16 打印文件归档](https://github.com/cylim76/3d-models/tree/566727de35177b163586d881bbd67ec9ce6d0efb/model-003-xiaozhi-robot/003-a-standard/print)

手机可下载标为「切片」的 `.gcode.3mf`，通过手机转接 U 盘复制，再插入 P2S，从机身屏幕选 USB 文件和对应耗材。分成底座、底壳、其余零件三个单盘文件时，可以逐盘启动。Bambu Handy 的「重打」使用自己的打印历史，GitHub 文件需通过 U 盘或 Studio 导入。 [P2S 的 USB 文件入口](https://github.com/bambulab/BambuStudio/issues/8803)

机箱底壳底面贴板。若要增加燕尾槽上侧斜面的支撑，打开对应材料的底壳工程，用 Bambu Studio 的「支撑绘制」补画后重新切片。键盘平放，燕尾榫下方有可拆支撑。底座无支撑版的桥接面、定位键槽和机箱拆支撑后的键盘滑入待实物核对。 [两盘排布](preview/print-plates.png) · [CAD 零件平铺图](preview/layout.png)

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
