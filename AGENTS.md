# Codex 开发规范

## 定位与独立设计
- 首先阅读 models.json、目标系列 model.json、目标设计 design.json、README 和 CHANGELOG。
- 根目录模型系列使用 model-NNN-name，三位永久编号；独立设计使用 NNN-a-name（登记 ID NNN-A），所有分型平级并留在 main。按登记表分配下一未使用 ID；停用或删除后不得复用。改名不改 ID。零件不另编号。
- 普通改进仅更新当前设计的 V主.次 版本（V0.x 未验证；V1.0 需实际打印/装配验证），旧过程由 Git 保留。若旧设计仍有独立用途，保留原目录，另建新设计；不把 Releases 当作独立设计存储的替代。
- 派生或融合：新建独立设计目录，不修改来源设计，derived_from 数组记录每个来源的 id、version、commit、components（可跨系列）；如需提取公共组件，避免影响已验证设计。每个设计独立可构建，公共库不兼容变更保留旧实现。
- 同步维护 models.json、model.json、design.json 及 README、CHANGELOG；不虚构已完成设计或打印结果。新设计更新登记表 next ID。
## 工程约定
- 默认 mm、角度为度，英文参数、中文说明；OpenSCAD 参数化、模块化，FreeCAD 保留可编辑 FCStd 和脚本。
- 设计目录内 openscad/、freecad/、references/、preview/、tests/、output/ 按需创建；同系列 common/，跨系列 libraries/openscad/ 和 libraries/freecad/。未知实际尺寸标记待测；检查孔位、间隙、线缆、材料、方向和安全。
- 临时输出 STL/STEP/3MF 保存在独立设计 output/，不入库；最新可打印 STL 单独放 print/ 并提交，命名 MNNN-A-V1.2-base.stl 等。未授权不打印或额外部署；不要提交公司内部资料、凭据或敏感照片。承重及安全关键设计须额外工程验证。
## 预览和测试
- 设计有几何修改时更新版本、CHANGELOG 和对应 PNG；真实 CAD 渲染图片提交 Git。运行 python tools/render.py --design NNN-A；登记 design.json 的 views。网页按登记表自动生成清单。
- preview/assembled.png：组装外观（单件为其整体外观）；多零件且已有装配定义的设计须提供 exploded.png（爆炸）、layout.png（平铺打印）；未实现的装配/布局注明缺失，不伪造图片。interior.png、front.png、rear.png、left.png、right.png、top.png、bottom.png、section.png、dimensions.png、detail-*.png、section-*.png 按需扩展。
- PNG 默认 1200×900、统一背景和等轴测视角；正交视图固定方向。覆盖当前预览，Git 保留历史；实物照片放 tests/photos/，带设计版本；参考图放 references/。
- README 使用相对链接展示真实 PNG。新增视图在 design.json 登记，修改目录必须检查所有相对路径、构建及网页发布。
- 运行渲染及非空网格检查；未运行须如实说明，切片成功不等于实物验证。FreeCAD 渲染须按环境配置；不能以 OpenSCAD 示意图代替。

## 开发验证模式（默认：标准模式）
- 普通修改默认标准模式，无需重复提醒。快速模式、全量模式仅在用户明确要求时使用。
- 文档、名称、纯注释等不改变几何的修改，只检查相关登记和链接，不强制重新渲染或升级设计版本。
- 快速模式：针对实际改动做必要渲染、非空网格及相关安全检查，更新受影响预览和版本记录。
- 标准模式：检查受影响设计的全部登记视图，生成 PNG 和非空 STL；核查改动相关的尺寸、边界、装配间隙、孔位及干涉；按需检查关联设计，不重复测试无关模型。
- 全量模式：检查所有模型、登记及公共组件；使用 python tools/render.py --site --force 强制渲染。
- 未运行的检查如实报告，不能用非空网格检查代替尺寸、装配或实际打印验证。
- 已授权的推送任务完成所选模式检查后提交，报告修改范围、版本、测试结果和提交号；普通开发不阻塞等待网页发布，未完成的 CI 不宣称通过。
- 自动构建复用未变化的 CAD 输入缓存；公共库变更保守扩大影响范围，缓存不存在或失效则重新构建。

## 打印文件管理
- design.json 的 print_views 列出明确可打印的登记视图 ID，通常为 layout（全套）、base（底壳）、lid（上盖）。单零件可只登记该零件。未验证的试装文件须标注状态；概念实体、组装展示和爆炸图不作为打印文件。
- 渲染成功后，将最新登记的可打印 STL 复制到 print/，版本或登记变化时删除该目录中被替代的同设计生成 STL；Git 历史保留旧版本。各独立设计共存。README 及网页给出下载入口。
- 每次授权推送由本地或 CI 生成真实 STL，与 PNG 一同提交；失败不覆盖为假数据，未完成应报告。默认标准模式不变。
- 对登记 print_3mf_parts 的设计，从独立零件 STL 自动生成 MNNN-A-Vx.y.3mf（通用模型，独立对象，毫米，平铺）；禁止把 layout、组装或爆炸视图作为单独部件。PETG/PLA 默认共用通用 3MF，不写入未经验证的切片参数。打印机/耗材专用项目在实际切片和试印验证后另存，不自动覆盖。CI 在 STL 更新后同步生成并提交通用 3MF。局部打印需在切片软件核对对象列表及预览。
