# 在线模型库
运行 `python tools/render.py --site`，按模型登记表生成网站清单、STL 和 PNG。再运行 `python tools/color_preview.py`，让交互预览使用 OpenSCAD 的零件颜色。GitHub Actions 会执行这两步，打印文件仍由独立的导出流程生成。
