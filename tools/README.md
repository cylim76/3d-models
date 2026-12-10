# 工具
安装 Python 3 和 OpenSCAD；Linux 无显示使用 xvfb-run -a。
- python tools/validate.py
- python tools/render.py --design 001-A
- python tools/render.py --site
- python tools/build.py 001-A --view layout
- python tools/create_model.py --help
PNG 与 print/ 内 design.json 的 print_views 对应 STL 需入库；output 不提交。FreeCAD 自动渲染尚未接入。
- python tools/package_3mf.py --design 001-A：从最新独立零件 STL 生成通用 3MF，无需重新 CAD 渲染。
