# 在线模型库
运行 `python tools/render.py --site` 按登记表生成网站清单、STL 和 PNG。接着运行 `python tools/color_preview.py` 导出 CAD 零件颜色、合并多色显示网格并压缩预览文件。网页优先使用 WebGL，必要时自动切换到 Canvas。GitHub Actions 会执行这些步骤，打印文件由独立流程导出。

所有登记视图自动应用结构配色。主件使用青蓝色，能识别的开孔与内腔切削面使用金黄色，装配中的其他零件保留 CAD 定义的颜色。新增模型或视图只需按原流程登记，配色随网页发布生成。
