# 自动化
默认标准模式；CI 使用 CAD 内容指纹缓存 PNG/STL，首次、缓存缺失或公共输入变化时重新渲染。手动 full_rebuild=true 强制全量。CI 将 PNG 及 print_views 对应版本化 STL 提交仓库，删除同设计被替代的打印文件；组装、爆炸图不入 print/。未完成 CI 不宣称成功。
package_3mf.py 在 STL 构建后生成登记的通用 3MF，更新网页目录及 print/；不生成切片设置。

**Refresh Bambu print files** 监听主分支的 CAD、STL、打印任务和工具锁文件，使用内容哈希决定受影响的打印任务。手动运行可指定设计及增量、失效、强制、检查或待切片模式。运行只读，通过 Actions 产物提供文件与 `print-refresh.json`，通过缓存传递上一轮依赖和输出。此前的 **Generate Bambu P2S print profile** 保留专用 001-A 历史流程。

读取私有 Toolkit 使用限于该仓库的只读部署密钥 `PRINTTOOLKIT_DEPLOY_KEY`。密钥由 GitHub Actions Secret 管理。缺少访问或切片器时可交付待切片任务。 [工作流触发说明](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/trigger-a-workflow)
