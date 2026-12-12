# 增量打印刷新验收

2026-12-13（UTC+8）在 Windows 和 GitHub 托管的 Ubuntu 24.04 上验收。模型库使用锁定的 Toolkit 0.2.0 提交 `466cbc28a99f28549b98ec098c93ad591b547669`，实际引擎为官方 Bambu Studio 02.09.02.65。所有验证止于软件导出、切片和文件检查。

## Windows

使用 OpenSCAD 2021.01 在现有模型的测试副本执行 `tests/print_refresh_acceptance.py`。

| 场景 | 实际结果 |
| --- | --- |
| 批量生成 | 001-A 和 004-A 各导出两件独立 STL、Bambu 项目 3MF、已切片 3MF 及统计报告 |
| 重复运行 | 两套任务均跳过，继续使用各自原运行记录 |
| 修改 CAD | 测试副本的 001-A 壁厚从 2.20 改为 2.25 mm，只刷新 001-A；004-A 沿用原产物 |
| 变化的 STL | 临时改变待验收副本的 001-A 发布 STL 内容后，现有产物标为 `stale`；恢复原字节后重新识别为当前有效 |
| 只改色 | 001-A 上盖切至 `#3380DD`，复用两份 STL，实际生成新切片，报告包含新颜色 |
| 切片失败 | 无效的工艺返回 `failed`，当次无已切片 3MF，历史成功文件可查 |
| 缺引擎及续跑 | 001-A 写出 `pending_slice` 和完整任务；用可用引擎续跑后恢复为 `sliced_verified` |
| 强制重切 | 相同任务明确要求强制重切后生成独立的新运行 |

两套未登记独立可打印零件的设计 002-A、003-A 显示 `not_configured`。验收前后核对了 001-A 原始参数化源文件和打印任务字节，两者一致。

颜色验收也发现外部 Toolkit 工作区推进到后续文档提交时，旧加载逻辑会把它判为不可用。加载器现直接验证并读取已锁定的 Git 对象。修正后从原 CAD 验收状态继续完成改色、失败、待切片、续跑和强制重切。

## GitHub Actions

- Toolkit 私有仓库在无显示会话的 Ubuntu x86-64 上完成 A–L 共 12 项真实切片测试。 [Toolkit Linux 验收](https://github.com/cylim76/3DPrintToolkit/actions/runs/49014713209)
- 主分支自动触发模型库刷新。Codex Cloud 初始化脚本在该 Ubuntu 运行器上完成 OpenSCAD 和官方 Studio 探针，001-A、004-A 都生成了项目 3MF 和含 G-code 的切片 3MF。 [自动刷新](https://github.com/cylim76/3d-models/actions/runs/49016327939)
- 手动触发全库增量刷新，两个任务恢复至相同的运行记录，均标记 `skipped`。 [手动增量验证](https://github.com/cylim76/3d-models/actions/runs/49016523798)
- 在新 Ubuntu 运行器上跳过安装切片器，强制准备 001-A。已核对本轮待切片任务及旧版 0.4 已切片 3MF，旧文件归为历史，本轮产物没有 G-code。 [待切片验证](https://github.com/cylim76/3d-models/actions/runs/49016746081)

Codex Cloud 的初始化脚本已随仓库交付。云端实切记录来自上述 GitHub 托管 Ubuntu 运行器。
