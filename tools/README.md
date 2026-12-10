# 工具
安装 Python 3 和 OpenSCAD；Linux 无显示使用 xvfb-run -a。
- python tools/validate.py
- python tools/render.py --design 001-A
- python tools/render.py --site
- python tools/build.py 001-A --view layout
- python tools/create_model.py --help
PNG 与 print/ 内 design.json 的 print_views 对应 STL 需入库；output 不提交。FreeCAD 自动渲染尚未接入。
- python tools/package_3mf.py --design 001-A：从最新独立零件 STL 生成通用 3MF，无需重新 CAD 渲染。
- `build_bambu_project.py` 用真实 Bambu Studio CLI 和官方预设切片生成 P2S PETG 工程；独立 Actions 手动运行。工程尚需 MakerWorld 接受验证及实际试印，默认通用 3MF 自动流程保持不变。
