# Codex 开发规范

## 新会话与交接

- 先查分支与未提交改动，再读 [README](README.md)、[状态](docs/STATUS.md)、[接手指南](docs/HANDOVER.md) 和 [索引](docs/INDEX.md)。按下文核对目标设计的登记表、源码和版本记录。文档与实物不一致时先记录差异，实测数据须有来源。
- 版本入口见[环境说明](docs/CLOUD_ENVIRONMENT.md)。专用云端要求使用 `cad-print` 时，用它替换下文的 `python tools/print_job.py`，参数保持一致。不要将两种入口的旧记录混作本轮结果。
- 重要阶段更新状态、待验证项和下一步。几何与装配结论写入对应设计，跨设计工具行为记入根 CHANGELOG。影响后续选择的取舍写入 [DECISIONS](docs/DECISIONS.md)，可复现故障写入[排查指南](docs/TROUBLESHOOTING.md)，环境和接口变动同步对应指南及链接。
- 只更新涉及的文档。记录运行平台、实际验证范围及未完成项，不得只改日期或照搬聊天。保留历史结论的适用版本，过期内容标清替代方案。本仓库的常规开发任务通过验证后，默认推送工作分支并合入 main。用户当次要求仅讨论、仅本地或暂不合并时按当次要求执行。先核对远端，遇到分叉或冲突保留现场，禁止强推。禁止向公开仓库复制私有工具源码、内部日志或凭据。

## 定位与独立设计
- 首先阅读 models.json、目标系列 model.json、目标设计 design.json、README 和 CHANGELOG。
- 根目录模型系列使用 model-NNN-name，三位永久编号；独立设计使用 NNN-a-name（登记 ID NNN-A），所有分型平级并留在 main。按登记表分配下一未使用 ID；停用或删除后不得复用。改名不改 ID。零件不另编号。
- 普通改进仅更新当前设计的 V主.次 版本（V0.x 未验证；V1.0 需实际打印/装配验证），旧过程由 Git 保留。若旧设计仍有独立用途，保留原目录，另建新设计；不把 Releases 当作独立设计存储的替代。
- 派生或融合：新建独立设计目录，不修改来源设计，derived_from 数组记录每个来源的 id、version、commit、components（可跨系列）；如需提取公共组件，避免影响已验证设计。每个设计独立可构建，公共库不兼容变更保留旧实现。
- 同步维护 models.json、model.json、design.json 及 README、CHANGELOG；不虚构已完成设计或打印结果。新设计更新登记表 next ID。
## 工程约定
- 默认 mm、角度为度，英文参数、中文说明；OpenSCAD 参数化、模块化，FreeCAD 保留可编辑 FCStd 和脚本。
- 设计目录内 openscad/、freecad/、references/、preview/、drawings/、tests/、output/ 按需创建；同系列 common/，跨系列 libraries/openscad/ 和 libraries/freecad/。未知实际尺寸标记待测；检查孔位、间隙、线缆、材料、方向和安全。
- 临时输出 STL/STEP/3MF 保存在独立设计 output/，不入库；最新可打印 STL 单独放 print/ 并提交，命名 MNNN-A-V1.2-base.stl 等。未授权不打印或额外部署；不要提交公司内部资料、凭据或敏感照片。承重及安全关键设计须额外工程验证。
## 预览和测试
- 设计有几何修改时更新版本、CHANGELOG 和对应 PNG；真实 CAD 渲染图片提交 Git。运行 python tools/render.py --design NNN-A；登记 design.json 的 views。网页按登记表自动生成清单。
- preview/assembled.png：组装外观（单件为其整体外观）；多零件且已有装配定义的设计须提供 exploded.png（爆炸）、layout.png（平铺打印）；未实现的装配/布局注明缺失，不伪造图片。interior.png、front.png、rear.png、left.png、right.png、top.png、bottom.png、section.png、detail-*.png、section-*.png 按需扩展。
- PNG 默认 1200×900、统一背景和等轴测视角；正交视图固定方向。覆盖当前预览，Git 保留历史；实物照片放 tests/photos/，带设计版本；参考图放 references/。
- 普通立体预览存放在 `preview/`，对应的同名 `-dimensions.png` 存放在 `drawings/`。尺寸图左侧用立体图，右侧用带尺寸线的正交视图，按需增加局部剖面。装配图标整体外廓和接口、安装或配合尺寸。每种独立加工或打印的零件各出一张图，同款重复件共用图纸。装配视图和登记的独立打印零件自动出图，其余已建模零件通过 `design.json` 的 `dimension_views` 登记，网页从对应视图打开尺寸图。单件设计出一张零件图。
- 先运行 `tools/render.py`，再运行 `python tools/preview_dimensions.py --design NNN-A`。主尺寸由 STL 外廓自动计算，细节尺寸及尺寸线端点来自 CAD 参数。图纸和标注文件独立于 CAD 预览缓存。
- README 使用相对链接展示真实 PNG。新增视图在 design.json 登记，修改目录必须检查所有相对路径、构建及网页发布。
- 运行渲染及非空网格检查；未运行须如实说明，切片成功不等于实物验证。FreeCAD 渲染须按环境配置；不能以 OpenSCAD 示意图代替。

## 开发验证模式（默认：标准模式）
- 普通修改默认标准模式，无需重复提醒。快速模式、全量模式仅在用户明确要求时使用。
- 文档、名称、纯注释等不改变几何的修改，只检查相关登记和链接，不强制重新渲染或升级设计版本。
- 快速模式：针对实际改动做必要渲染、非空网格及相关安全检查，更新受影响预览和版本记录。
- 标准模式：检查受影响设计的全部登记视图，生成 PNG 和非空 STL；核查改动相关的尺寸、边界、装配间隙、孔位及干涉；按需检查关联设计，不重复测试无关模型。
- 全量模式：检查所有模型、登记及公共组件；使用 python tools/render.py --site --force 强制渲染。
- 未运行的检查如实报告，不能用非空网格检查代替尺寸、装配或实际打印验证。
- 完成所选模式检查后提交，报告修改范围、版本、测试结果和提交号；普通开发不阻塞等待网页发布，未完成的 CI 不宣称通过。
- 自动构建复用未变化的 CAD 输入缓存；公共库变更保守扩大影响范围，缓存不存在或失效则重新构建。修改缓存逻辑后运行 `python3 tests/test_design_cache.py`，按[自动化说明](.github/workflows/README.md)检查设计隔离、失败保护及保留范围。

## 打印文件管理
- design.json 的 print_views 列出明确可打印的登记视图 ID，通常为 layout（全套）、base（底壳）、lid（上盖）。单零件可只登记该零件。未验证的试装文件须标注状态；概念实体、组装展示和爆炸图不作为打印文件。
- 渲染成功后，将最新登记的可打印 STL 复制到 print/，版本或登记变化时删除该目录中被替代的同设计生成 STL；Git 历史保留旧版本。各独立设计共存。README 及网页给出下载入口。
- 几何改动推送时由本地或 CI 生成真实 STL，与 PNG 一同提交；失败不覆盖为假数据，未完成应报告。默认标准模式不变。
- 对登记 print_3mf_parts 的设计，从独立零件 STL 自动生成 MNNN-A-Vx.y.3mf（通用模型，独立对象，毫米，平铺）。PETG/PLA 可共用通用几何。CI 在 STL 更新后同步生成并提交通用 3MF。

## 新设计和修改后的切片

- `3d-models` 管理参数化源文件、结构、装配、公差、版本、独立 STL 和打印成果。外部 `3DPrintToolkit` 负责打印机、耗材、工艺、排版、多色和逐件策略、分盘、碰撞检查、Bambu Studio 切片与统计。两个仓库独立，复用 Toolkit CLI。
- 用户要求新建或修改可打印模型时，完成尺寸和装配检查后，为每个独立零件登记 `print_views` 或 `print_3mf_parts`。使用 `python tools/print_job.py plan NNN-A` 建立 `print/print-job.json`，按用途和用户指定更新耗材、颜色与方向。默认执行 `python tools/print_job.py regenerate NNN-A`，从更新后的设计导出独立 STL 并切片。只讨论设计、明确要求暂不生成或仅调整文档时，跳过切片。
- 默认 Bambu Lab P2S、0.4 mm 喷嘴、0.2 mm 层高、标准工艺、`auto` 策略。标准任务默认独立生成 Generic PLA 和 Generic PETG 两套，沿用登记的颜色、数量、方向及工艺。混合材料、品牌专用或显式指定 `--material` 的任务按其配置运行。更换材料后核对报告中的实际预设和参数。
- 对使用 AMS 的多色独立零件，优先尝试逐件打印并安排同色连续，缩减换色和冲刷。保留碰撞检查，按引擎结果重排或分盘。只有任务显式允许时才回退逐层。从实际报告确认策略、分盘、告警、耗材和时间。
- 源文件及依赖、STL、数量与方向、材料、颜色、机器、喷嘴、工艺、顺序和两种工具版本均纳入依赖检查。运行 `python tools/print_job.py check NNN-A` 检查计划，再运行 `regenerate NNN-A`。量产结果以当前任务状态为准。依赖一致且有已验证产物时跳过切片；纯工艺或配色变化复用已核对的 STL。更新设计版本、说明及 CHANGELOG，核对本次报告。
- `regenerate --all` 扫描所有已登记打印任务，`regenerate --stale-only` 只重做已有失效任务，`regenerate NNN-A --force` 强制重切。`check` 省略编号时检查全库，`pending` 查询待完成任务。未登记独立零件或任务的概念设计保留 `not_configured`。
- 每次打印任务有独立的 `output/print-toolkit/` 子目录，保存 STL、任务、日志和报告。`*.project.3mf` 用于 Bambu Studio 编辑和重切，`*.gcode.3mf` 是已切片文件，通用几何 3MF 只用于模型交换。记录切片和实物验证状态。需要分发专用文件时按用户授权另行保存或发布。
- 首次运行按 `tools/print-toolkit.lock.json` 查找或初始化 Toolkit。Codex Cloud 使用 `bash scripts/setup-codex-cloud.sh`，能安装系统包的新环境追加首位参数 `--system-deps`。优先在环境中连接两个仓库，凭证限于平台连接或 Secret。缺 Toolkit 或可运行的 Bambu Studio 时交付 STL、任务及 `pending_slice` 记录。引擎实际任务报错时保留 `failed` 和日志。上次成功结果标为失效或历史版本，当前状态由本次记录决定。
- GitHub Actions 在可信分支的设计、STL 或配置变更后自动运行，也接受手动批量任务。使用本次 `print-refresh.json` 判断输出是否为当前有效版本。自动流程以工作流产物和依赖缓存保存文件。
- 切片和校验只生成文件。禁止自动启动打印机、绕过碰撞检查、编造统计、未授权发布 MakerWorld 或修改 Toolkit。出现通用工具缺陷时记录复现方式。保留现有设计和发布链接。环境配置与命令见 [打印流程](docs/print-toolkit.md)。
