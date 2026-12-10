# 自动化
默认标准模式；CI 使用 CAD 内容指纹缓存 PNG/STL，首次、缓存缺失或公共输入变化时重新渲染。手动 full_rebuild=true 强制全量。CI 将 PNG 及 print_views 对应版本化 STL 提交仓库，删除同设计被替代的打印文件；组装、爆炸图不入 print/。未完成 CI 不宣称成功。
package_3mf.py 在 STL 构建后生成登记的通用 3MF，更新网页目录及 print/；不生成切片设置。
