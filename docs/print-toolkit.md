# 3DPrintToolkit 打印流程

使用 Python 3.10 或更新版本、Git、OpenSCAD 和支持 CLI 切片的 Bambu Studio。Windows 将 OpenSCAD 加入 PATH，或给 `generate` 和 `regenerate` 指定 `--openscad`。Linux 和 Codex Cloud 需要 Bambu Studio 能在当前环境运行，并能访问输入、输出和临时目录。

## 初始化与版本

在仓库根目录运行。Windows 可将 `python tools/print_job.py` 换成 `./scripts/print-job.ps1`。首次调用 `generate` 也会尝试初始化。

```sh
python tools/print_job.py init
python tools/print_job.py doctor --probe
python tools/print_job.py update
```

`init` 按显式参数、环境变量、本地配置、已锁定的托管副本、同级 `3DPrintToolkit/` 查找工具。找不到时通过 Git 把锁定提交获取到忽略的 `.printtoolkit/toolkit`，使用提交中的代码安装独立虚拟环境。只要本地副本包含锁定的 Git 对象，当前分支可独立开发。安装包和 Linux 安装脚本均从锁定的 Git 对象读取。

`tools/print-toolkit.lock.json` 记录仓库、Git 提交、Toolkit 和默认 Bambu Studio 版本及任务 schema。启动时检查提交、安装版本和 CLI 接口。需要升级时先核对 Toolkit 的接口和实际切片，更新锁文件，再执行 `update` 拉取该提交到托管副本。日常生成复用锁定版本。私有访问优先使用已连接仓库或本机 Git 凭证管理器。若环境提供 `PRINTTOOLKIT_READ_TOKEN`，脚本仅在获取锁定提交时把它用于该仓库的 HTTPS 请求。

Toolkit 会尝试自动查找 Bambu Studio 和官方配置。需要指定路径时，可用全局参数 `--toolkit`、`--studio`、`--profiles`（写在子命令前），或设置 `PRINTTOOLKIT_ROOT`、`PRINTTOOLKIT_STUDIO`、`PRINTTOOLKIT_PROFILES`。也可创建已被 Git 忽略的 `.printtoolkit.local.json`，按需保留以下字段。相对路径以仓库根为基准。

```json
{
  "toolkit": "../3DPrintToolkit",
  "studio": "../local-tools/BambuStudio.exe",
  "profiles": "../local-tools/resources/profiles/BBL"
}
```

## 设计、任务与变体

1. 在 `design.json` 的 `views` 登记每个可打印零件，并通过 `print_views` 或 `print_3mf_parts` 指定。已登记的 OpenSCAD 视图使用现有构建逻辑导出。装配、布局和爆炸视图只用于查看。
2. 用 `python tools/print_job.py plan NNN-A` 写入 `print/print-job.json`。暂未配置任务的设计也可使用 `generate` 自动创建本次运行的默认任务。每个对象引用形如 `models/base.stl` 的临时输入，对应登记的独立视图 ID。
3. 修改任务中的材料槽位、颜色、摆放方向或其他项。默认模板采用 P2S、0.4 mm、0.2 mm 标准工艺和白色。若所有命名槽位使用同一种 Generic PLA 或 Generic PETG，默认分别生成两套，保留配色、方向、数量及工艺。其他预设或混合材料任务按原配置处理。`--material` 可显式只出一种预设。详细字段见 [Toolkit 任务规范](https://github.com/cylim76/3DPrintToolkit/blob/main/docs/job-schema.md)。
4. 生成后核对两种 3MF 和报告，确认实际策略、颜色槽位、碰撞验证、用料、时间及警告。做实体打印前在 Bambu Studio 核对设备、喷嘴、任务和耗材。

```sh
python tools/print_job.py generate 001-A
python tools/print_job.py generate 001-A --material "Generic PLA" --color base=gray --color lid=white
python tools/print_job.py generate 001-A --select lid
python tools/print_job.py generate 001-A --compare
python tools/print_job.py check 001-A
python tools/print_job.py regenerate 001-A
```

`--plan` 可指定仓库内的另一份原生 JSON 任务。把持久变体放在设计内的 `print/print-job-*.json`，批量操作会访问这些任务。`--select` 默认只在主任务中选择零件，也可和 `--plan` 同用。默认 `models/<视图 ID>.stl` 从登记的 CAD 导出，并跟踪同零件在 `print/` 中的发布版本。要使用现有 STL，可在任务中用相对路径引用当前设计内的文件。

替换指定耗材时，脚本清除旧耗材专属的覆盖参数，保持模型和工艺，同时使用命名槽位。多色 AMS 的 `auto` 优先尝试逐件，Toolkit 根据碰撞检查和引擎结果调整排列、顺序及分盘。需要允许回退逐层时，显式设置 `optimization.allow_layer_fallback`。用 `--compare` 请求生成并统计替代策略。

## 产物、重切与移交

每次运行有自己的目录，旧产物可追溯。仓库现有 `print/` 下载和网页仍由既有 CAD 构建流程维护。

```text
<设计目录>/output/print-toolkit/<本次运行>/
  input/job.json
  input/models/*.stl
  integration.json
  render.log
  doctor.log
  toolkit.log
  result/*.project.3mf
  result/*.gcode.3mf
  result/report.json
  result/report.md
```

`integration.json` 记录引用的 CAD 文件、参数及库文件、发布或直接引用的 STL、完整有效任务、两类工具版本、输入和产物 SHA-256。CAD 源文本按 LF 计算依赖哈希，便于跨平台核对。重复运行以最新适用版本为准。只有颜色或工艺发生变化时复用原 STL；原 STL 内容哈希和 CAD 依赖均匹配时才复用。

| 操作 | 命令 |
| --- | --- |
| 更新指定设计 | `python tools/print_job.py regenerate 001-A` |
| 批量遍历 | `python tools/print_job.py regenerate --all` |
| 只刷新已有失效任务 | `python tools/print_job.py regenerate --stale-only` |
| 强制重切 | `python tools/print_job.py regenerate 001-A --force` |
| 检查当前一致性 | `python tools/print_job.py check` |
| 查询未完成任务 | `python tools/print_job.py pending` |

`--summary 状态.json` 在 `results[].material` 标明耗材。标准任务的两种材料各有指纹、执行记录和产物，复用同一套已核对的 STL。依赖变化、产物缺失或哈希不符显示 `stale`；本轮引擎失败显示 `failed`。历史成功档案在 `previous_verified` 中追溯，其 `status` 标明历史或失效。没有登记独立打印几何的设计显示 `not_configured`。

```sh
python tools/print_job.py reslice "<project.3mf路径>" -o "<新的重切目录>"
```

Bambu Studio 探针未通过时，Toolkit 保存 `result/job.json`、独立模型和待切片报告。Toolkit 本身不可用时仍保留 `input/`，并用 `handoff.json` 记录任务入口、零件选择和比较选项。将任务目录和引用的模型一起复制到可切片的电脑，从其 Toolkit 环境运行下列命令。使用 `--prepare` 可主动生成移交包。恢复引擎后也可在原仓库再次运行 `regenerate`，复用已导出的 STL。

```sh
python -m printtoolkit run job.json -o sliced-output
```

`sliced_verified` 表示通过实际切片引擎和文件校验。实体试装、打印与 MakerWorld 接收状态另行记录。

## Codex Cloud 与 Actions

为 Codex Cloud 环境连接本模型库和私有 Toolkit 库。在环境准备阶段运行 `bash scripts/setup-codex-cloud.sh`，新 Ubuntu 环境可加 `--system-deps`。已安装依赖时使用默认参数，按锁文件准备虚拟环境及正式 AppImage。用 `--prepare-only` 配置只运行 OpenSCAD 和任务准备的环境。 `.printtoolkit/cloud-setup.json` 记录准备状态，后续任务复用本地已初始化的工具。 [Codex Cloud 环境设置](https://learn.chatgpt.com/docs/environments/cloud-environments)

**Refresh Bambu print files** 支持主分支自动刷新和手动分批。它从 Actions 缓存读取已验证产物和状态，跳过已一致的任务。用工作流当次的 `print-refresh.json` 选择有效产物或待切片包。模型库的 `PRINTTOOLKIT_DEPLOY_KEY` Secret 仅用于读取 Toolkit，构建任务仅有 `contents: read`，独立的缓存清理任务另有 `actions: write`，详见[自动化说明](../.github/workflows/README.md)。所有切片产物由 Actions 归档，主分支的生成结果无需由工作流再提交。 [GitHub 工作流触发文档](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/trigger-a-workflow)

Windows 和 GitHub 托管 Ubuntu 的实际结果见 [增量打印刷新验收](print-refresh-validation.md)。
