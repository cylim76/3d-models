# 3DPrintToolkit 打印流程

使用 Python 3.10 或更新版本、Git、OpenSCAD 和支持 CLI 切片的 Bambu Studio。Windows 将 OpenSCAD 加入 PATH，或给 `generate` 和 `regenerate` 指定 `--openscad`。Linux 和 Codex Cloud 需要 Bambu Studio 能在当前环境运行，并能访问输入、输出和临时目录。

## 初始化与版本

在仓库根目录运行。Windows 可将 `python tools/print_job.py` 换成 `./scripts/print-job.ps1`。首次调用 `generate` 也会尝试初始化。

```sh
python tools/print_job.py init
python tools/print_job.py doctor --probe
python tools/print_job.py update
```

`init` 按显式参数、环境变量、本地配置、已锁定的托管副本、同级 `3DPrintToolkit/` 查找工具。找不到时通过 Git 克隆到忽略的 `.printtoolkit/toolkit`，使用提交中的代码安装独立虚拟环境。显式指定的副本需处于锁定提交。安装从 Git 对象读取，外部工作区可继续独立开发。

`tools/print-toolkit.lock.json` 记录仓库、Git 提交、版本及任务 schema。启动时检查提交、安装版本和 CLI 接口。需要升级时先核对 Toolkit 的接口和实际切片，更新锁文件，再执行 `update` 拉取该提交到托管副本。日常生成复用锁定版本。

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
3. 修改任务中的材料槽位、颜色、摆放方向或其他项。默认模板采用 P2S、0.4 mm、0.2 mm 标准工艺和白色 Generic PLA，001-A 的任务使用黑白 Generic PETG。选择 PLA、PLA Lite、PLA Basic、PETG、PETG HF 等材料时使用实际支持的预设名，并在报告中核对映射与校准提示。详细字段见 [Toolkit 任务规范](https://github.com/cylim76/3DPrintToolkit/blob/88d6362e06c0676100c895f6a44f8e98e92cbee3/docs/job-schema.md)。
4. 生成后核对两种 3MF 和报告，确认实际策略、颜色槽位、碰撞验证、用料、时间及警告。做实体打印前在 Bambu Studio 核对设备、喷嘴、任务和耗材。

```sh
python tools/print_job.py generate 001-A
python tools/print_job.py generate 001-A --material "Generic PLA" --color base=gray --color lid=white
python tools/print_job.py generate 001-A --select lid
python tools/print_job.py generate 001-A --compare
python tools/print_job.py check 001-A
python tools/print_job.py regenerate 001-A
```

`--plan` 可指定另一份原生 JSON 任务。替换指定耗材时，脚本清除旧耗材专属的覆盖参数，保持模型和工艺，同时使用命名槽位。多色 AMS 的 `auto` 优先尝试逐件，Toolkit 根据碰撞检查和引擎结果调整排列、顺序及分盘。需要允许回退逐层时，显式设置 `optimization.allow_layer_fallback`。用 `--compare` 请求生成并统计替代策略。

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

`integration.json` 记录源文件和任务配置指纹、产物 SHA-256、工具版本及运行状态。`check` 报告所有历史运行，省略设计号时扫描全库。历史产物与当前源文件或配置不符、产物缺失或内容变更时显示 `stale`，命令返回非零。已有切片可使用 Bambu Studio 编辑工程，或测试命令行重切。

```sh
python tools/print_job.py reslice "<project.3mf路径>" -o "<新的重切目录>"
```

Bambu Studio 探针未通过时，Toolkit 保存 `result/job.json`、独立模型和待切片报告。Toolkit 本身不可用时，记录 `pending_slice`，保留 `input/` 和 `handoff.md`。将对应任务目录和相对引用的模型一起复制到可切片的电脑，从其 Toolkit 环境运行下列命令。使用 `--prepare` 可主动生成移交包。确实启动引擎后若任务报错，保留失败状态和日志，处理问题后重新生成。

```sh
python -m printtoolkit run job.json -o sliced-output
```

`sliced_verified` 表示通过实际切片引擎和文件校验。实体试装、打印与 MakerWorld 接收状态另行记录。
