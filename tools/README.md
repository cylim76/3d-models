# 工具
安装 Python 3 和 OpenSCAD；Linux 无显示使用 xvfb-run -a。
- python tools/validate.py
- python tools/render.py --design 001-A
- python tools/render.py --site
- python tools/build.py 001-A --view layout
- python tools/create_model.py --help
PNG 与 print/ 内 design.json 的 print_views 对应 STL 需入库；output 不提交。FreeCAD 自动渲染尚未接入。

## 尺寸预览

完成 `render.py` 后运行 `python tools/preview_dimensions.py --design 001-A`。装配图默认生成在设计的 `drawings/assembled-dimensions.png`。`print_3mf_parts` 和 `print_views` 登记的独立零件自动生成同名加 `-dimensions` 的尺寸图，例如 `drawings/detail-base-dimensions.png`。其他零件可用 `dimension_views` 指定。装配图侧重外廓、接口与配合，零件图侧重加工尺寸和剖面。GitHub Pages 工作流自动执行 `--site`，按视图将尺寸图和摘要加入清单。

尺寸图为 1600×1000。左侧复用立体预览，右侧真实正交投影自动标注 X、Y、Z 外廓尺寸。额外视图可用 `$preview_dimensions` 输出 `preview-mm` 摘要、`preview-line` 尺寸线、`preview-profile` 局部剖面和 `preview-capsule` 槽形孔轮廓。001-A 的 `drawings/measurements.scad` 可作为例子。尺寸线记录包含投影、文字、两个端点、标注侧和避让层。俯视端点使用 X/Y，正视端点使用 X/Z，侧视端点使用 Y/Z。尺寸图需要 OpenSCAD、Pillow 和系统中文字体，无显示的 Linux 使用 `xvfb-run -a`。可用 `CAD_DIMENSION_FONT` 指定字体。
- python tools/package_3mf.py --design 001-A：从最新独立零件 STL 生成通用 3MF，无需重新 CAD 渲染。
- `python tools/print_job.py --help` 显示 Toolkit 初始化、任务生成、失效检查和重切入口。配置要求见 [打印流程](../docs/print-toolkit.md)。
- `build_bambu_project.py` 是既有手动 P2S PETG Actions 的入口。日常设计切片使用 `print_job.py`。
