# 示例画廊与验证

本页说明如何运行交互式 `examples/fluent_gallery` 应用、执行仓库验证脚本 `scripts/verify.sh`、运行纯主题核心的形式化证明，以及理解仓库中的 CI 工作流。

## 交互式 Fluent 示例画廊

`examples/fluent_gallery/` 是纯 CleverLang 编写的桌面应用，不含 Rust 样板代码或手写 FFI 导出。`src/model/registry*.clvr` 共注册了 15 个导航分组下的 67 个页面：

- Overview、Basic input、Text、Collections、Navigation、Status and information、Dialogs and flyouts、Media, icons and paths、Layout、Styling and themes、Motion、Windows、Desktop integration、Accessibility，以及固定在底部的 Settings。

画廊窗口顶部使用 48px 自定义标题栏（`fluentTitleBarShell`），集成返回历史、侧栏折叠按钮和按页面标题与关键词即时过滤的搜索框。在 Settings 页面和外观控件中，可实时切换 Light、Dark、High Contrast 与 System 模式，在 6 项强调色（`System`、`Blue`、`Emerald`、`Crimson`、`Violet`、`Orange`）间切换，开关紧凑密度、RTL 布局、滚动条显示策略与动效设置，并通过 `Ctrl+=`、`Ctrl+-`、`Ctrl+0` 调整全局缩放。

在 `examples/fluent_gallery/` 目录下运行画廊：

```bash
cd examples/fluent_gallery

# 运行 stepFast == stepNaive 一致性与状态编解码往返测试
cuju test --parity

# 启动交互式桌面窗口（无头渲染可附加 --headless --frames 3 --perf-hud）
cuju dev

# 构建应用共享库（dist/libcuju_app.so）
cuju build
```

纯 Clever 画廊冒烟套件位于 `examples/fluent_gallery/src/smoke/gallery_smoke.clvr`。应用入口 `src/main.clvr` 不会导入它，因此正常构建不会编译冒烟测试。直接通过 `clever` 运行：

```bash
cd examples/fluent_gallery
clever run src/smoke/gallery_smoke.clvr gallerySmoke
```

## 验证脚本（`scripts/verify.sh`）

`scripts/verify.sh` 是仓库核心验证入口。不带参数执行会按顺序跑完全部核心步骤；传入步骤名可按需缩小范围；传入 `--list` 可列出所有步骤：

```bash
scripts/verify.sh --list
scripts/verify.sh prereqs fmt
scripts/verify.sh check
scripts/verify.sh smoke
```

### 核心步骤

| 步骤 | 检查内容 |
| --- | --- |
| `prereqs` | 校验必需命令行工具（`timeout`、`xargs`、`cmp`、`realpath`、`mktemp`、`python3`、`sed`、`grep`），核对 `./clever-toolchain` 与 `examples/fluent_gallery/clever-toolchain` 均锁定为 `0.3.0`，校验解析出的 `clever` 版本，并确认同级 `../cuju/clever.toml` 与 `../cuju-icons-fluent/clever.toml` 存在 |
| `fmt` | 对 `src`、`tests`、`examples` 下全部受跟踪 `.clvr` 文件执行 `clever fmt --check` |
| `check` | 对 `src`、`tests`、`examples/fluent_gallery/src` 下全部 `.clvr` 文件执行限流并行 `clever check` |
| `smoke` | 检查 `tests/*.clvr`（共 40 个文件）、其中每个非私有 `fun ...Smoke...(` 入口，以及无映射 `run` 条目的纯测试文件中的每个 `test "..."` 块是否均已登记在 `SMOKES` 表中，缺漏时直接报错退出（`tests/` 中共有 15 个 `test` 块：5 个在纯测试文件中单独登记，另 10 个位于已有映射 `run` 条目的 3 个混合文件中），随后运行全部 67 项冒烟条目（`tests/` 中 51 条 `run` 与 5 条 `test`，加 11 条 `src/` 聚合模块冒烟） |

出于 CI 内存与时长预算考量，`scripts/verify.sh` 的 `smoke` 步骤有意排除 `examples/fluent_gallery/src/smoke/gallery_smoke.clvr`，但 `fmt` 与 `check` 步骤仍覆盖全部画廊源码。

### 环境变量

| 变量 | 允许范围 / 类型 | 默认值 | 用途 |
| --- | --- | --- | --- |
| `CUJU_FLUENT_VERIFY_JOBS` | 整数 `1..64` | `min(nproc, 4)` | `clever check` 并行进程数 |
| `CUJU_FLUENT_SMOKE_JOBS` | 整数 `1..16` | `2` | 冒烟测试并行进程数 |
| `CUJU_FLUENT_SMOKE_TIMEOUT` | 整数 `1..86400`（秒） | `600` | 单项冒烟测试超时时间 |
| `CUJU_FLUENT_TIMEOUT_<STEP>` | 整数 `1..86400`（秒） | `600`（`fmt`）、`900`（`check`） | 单步命令超时时间（例如 `CUJU_FLUENT_TIMEOUT_CHECK`） |
| `CUJU_FLUENT_VERIFY_LOG_DIR` | 目录路径 | `TMPDIR` 下的临时目录（成功后自动清理） | 在该目录下新建 `verify-run.XXXXXX` 保存日志，不改写已有文件 |
| `CLEVER` | 命令名或可执行文件路径 | `PATH` 上的 `clever` | 指定 `clever` 可执行文件；若是工具链 shim 会自动解包并校验与 `clever-toolchain` 一致 |

`scripts/verify.sh` 启动时会清除 `CLEVER_TOOLCHAIN`、`CLEVER_TOOLCHAIN_VERSION` 与 `CLEVER_STD`，确保始终以 `./clever-toolchain` 锁定的版本为准。

## 形式化证明与运行时检查

`src/theming/pure.clvr` 带有 `@noabort` 约束与 23 条机器证明的 `law`。在 Clever 0.3.0 下，可使用以下命令核验零陷阱点、查看原生信任报告、运行全部证明并执行发布门禁：

```bash
clever checks src/theming/pure.clvr --input
clever trust src/theming/pure.clvr
clever prove src/theming/pure.clvr -o /tmp/pure.proofs.json
clever gate src/theming/pure.clvr --wasm-route direct --allow wasm-imports,wasm-unreachable -o /tmp/pure.gate.json
```

在 Clever 0.3.0 中，`--wasm-route direct` 会产出宿主运行时导入，并在 `isValidFluentConfigMode`、`normalizeFluentConfigMode` 与 `pureThemeSmoke` 中留下未被判定为死代码的三条 `unreachable` 指令，因此 `clever gate` 需要指定 `--allow wasm-imports,wasm-unreachable`（输出 `gate: pass-relaxed`，同时保持 `noabort`、`prove`、`axioms`、`c-traps`、`c-heap`、`unsafe`、`sorry` 与 `axiom` 严格检查）。

## CI 工作流

仓库包含两条 GitHub Actions 工作流：

- **`.github/workflows/ci.yml`** 在推送到 `main`、Pull Request 以及 `workflow_dispatch` 时运行于 `ubuntu-24.04`。它同时检出 `cuju-fluent` 及同级依赖 `cuju` 与 `cuju-icons-fluent`，使用 `scripts/install-clever.sh` 安装 SHA-256 固定的 Clever 工具链，设置 `CUJU_FLUENT_VERIFY_JOBS=2` 和 `CUJU_FLUENT_SMOKE_JOBS=2`，并依次运行 `prereqs`、`fmt`、`check` 与 `smoke`。
- **`.github/workflows/docs.yml`** 在 `docs/**`、`scripts/build-docs.sh` 或 `.github/workflows/docs.yml` 变更以及 `workflow_dispatch` 时触发。Pull Request 仅运行只读权限的 `build` 任务，安装 `uv` 并执行 `bash scripts/build-docs.sh`；推送到 `main` 或手动触发时运行 `deploy` 任务，构建双语文档并将 `site/` 部署到 GitHub Pages。

## 本地构建文档站

安装 `uv` 后，可在任意工作目录按路径调用 `scripts/build-docs.sh`。在仓库根目录执行：

```bash
bash scripts/build-docs.sh
```

如果在 `docs/` 目录下执行，则改用 `bash ../scripts/build-docs.sh`。

脚本按 `docs/pyproject.toml`（`zensical==0.1.6`）、`docs/zensical.toml` 与 `docs/zensical.zh.toml` 以 `--clean --strict` 参数分别构建英文站至 `site/` 与简体中文站至 `site/zh/`。

## 故障排查

- **缺少同级包清单。** 报错 `verify: missing sibling package manifest '../cuju/clever.toml'` 表示 `cuju` 或 `cuju-icons-fluent` 未放在 `cuju-fluent` 同级目录。请将三个仓库并排置于同一父目录。
- **工具链版本不匹配。** 报错 `clever-toolchain pins 0.3.0` 表示当前 `PATH` 中的 `clever` 不是 `0.3.0`。运行 `scripts/install-clever.sh` 安装固定版本，或通过 `CLEVER=/path/to/clever-0.3.0/bin/clever` 显式指定。
- **内存占用偏高或运行缓慢。** 可通过 `CUJU_FLUENT_VERIFY_JOBS=2` 与 `CUJU_FLUENT_SMOKE_JOBS=1` 降低并发度。不要对大型 UI 或画廊文件执行 `clever run ... --target c`，也不要对传递导入大量 `law` 的文件运行未加 `--law "<test name>"` 限定的 `clever test`。
- **未登记的冒烟测试。** 新增 `tests/*_smoke.clvr` 文件或 `fun ...Smoke...(` 入口后，必须同步登记到 `scripts/verify.sh` 的 `SMOKES` 数组中，否则 `smoke` 步骤会按 fail-closed 策略报错退出。
