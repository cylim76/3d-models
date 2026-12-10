# OpenSCAD 公共组件
原有 rounded_box、screw_mount、ventilation 保持兼容。
V1 新模块：
- rounded_shell.scad：匹配圆角外轮廓和底部圆角；
- ventilation_grid.scad：规则矩阵、圆角区域、胶囊孔、双面圆弧孔口；
- snap_fit.scad：弹性卡扣及内凹槽；
- cantilever_button.scad：平面弹性按键开槽和顶杆；
- model_label.scad：参数化凸字。
模块参数以毫米计。新模型必须按实物校验接触位置、装配间隙、弹性及打印可行性；不允许将未验证试装标为完成。已验证设计依赖的接口不兼容时应新增版本而非覆盖。
