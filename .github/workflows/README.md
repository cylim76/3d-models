# 自动化
默认标准模式；CI 使用 CAD 内容指纹缓存 PNG/STL，首次、缓存缺失或公共输入变化时重新渲染。手动 full_rebuild=true 强制全量。CI 将 PNG 及 print_views 对应版本化 STL 提交仓库，删除同设计被替代的打印文件；组装、爆炸图不入 print/。未完成 CI 不宣称成功。
package_3mf.py 在 STL 构建后生成登记的通用 3MF，更新网页目录及 print/；不生成切片设置。

**Refresh Bambu print files** 监听主分支的 CAD、STL、打印任务和工具锁文件，使用内容哈希决定受影响的打印任务。手动运行可指定设计及增量、失效、强制、检查或待切片模式。构建任务对仓库只读，通过 Actions 产物提供文件与 `print-refresh.json`，通过缓存传递上一轮依赖和输出。此前的 **Generate Bambu P2S print profile** 保留专用 001-A 历史流程。

读取私有 Toolkit 使用限于该仓库的只读部署密钥 `PRINTTOOLKIT_DEPLOY_KEY`。密钥由 GitHub Actions Secret 管理。缺少访问或切片器时可交付待切片任务。 [工作流触发说明](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/trigger-a-workflow)

## 按设计复用缓存

每个登记的独立设计（例如 `003-A`）分别管理三类缓存。主分支在每类中保留最近写入的三个不同输入版本。命中同一版本时不重复保存。缓存可被 GitHub 提前回收，重要成果仍需单独留档。

| 类别 | 复用内容 | 主要失效条件 |
|---|---|---|
| views | 各视图的 PNG、STL、尺寸图及通用 3MF | CAD、视图、渲染器、尺寸标注或打包依赖变化。相同视图仍通过内部指纹复用 |
| colors | 网页颜色、预览网格及压缩资源 | CAD、颜色算法、预览压缩逻辑或渲染器变化 |
| print | 当前各材料及各打印方案的已验证输入、工程、切片和报告 | 任务、实际依赖、已发布 STL、工具锁或切片引擎变化。只改工艺时可复用已核对的 STL |

[本地 Action](../actions/design-cache/action.yml) 用 Node 24 和锁定的官方 `@actions/cache` 读写快照。[缓存脚本](../../tools/design_cache.py) 对下载内容逐文件核对 SHA-256。缺失或不一致时重新生成。旧全库缓存仅在对应类别冷启动时尝试恢复，不再新写或主动删除。未启用切片器、准备交接、生成失败或配色降级的结果不替换已验证缓存。手动 `full_rebuild` 仍可强制重做预览，`force` 可强制重切。

[清理脚本](../../tools/prune_design_cache.py) 由独立任务运行，仅处理本仓库 main 上符合 `design-v1-Linux-` 格式的本类键。完成分页后按创建时间及 ID 排序，同一输入的重复写入只保留最新一份。按数字 ID 删除，跳过其他分支、旧全库键和无关缓存。脚本默认只列清单。临时下载包独立保留 7 天，不占用上述三个版本名额。

离线检查使用 `python3 tests/test_design_cache.py -v` 和 `python3 tools/validate.py`。在已安装渲染器的环境用 `python3 tools/design_cache.py plan --scope preview` 查看预览计划，打印任务用 `--scope print`。CI 日志中的 `matched` 表示找到输入键，校验失败会输出 `Cache ignored`，以最终的 `BUILD`、`CACHE HIT` 和 `print-refresh.json` 为准。
