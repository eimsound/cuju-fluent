# 快速上手

本页介绍如何安装固定版本的 CleverLang 工具链、组织同级 Cuju 仓库目录、在应用中引入 `cuju.fluent`，以及运行交互式示例画廊和验证脚本。

## 前置条件

1. **同级仓库布局。** `clever.toml` 按相对路径引用 `../cuju` 与 `../cuju-icons-fluent`。请将三个仓库克隆到同一父目录下并进入 `cuju-fluent/`：

    ```text
    workspace/
      cuju/
      cuju-fluent/
      cuju-icons-fluent/
    ```

    ```bash
    mkdir -p workspace
    cd workspace
    git clone https://github.com/eimsound/cuju.git
    git clone https://github.com/eimsound/cuju-icons-fluent.git
    git clone https://github.com/eimsound/cuju-fluent.git
    cd cuju-fluent
    ```

2. **CleverLang 0.3.0。** 根目录 `clever-toolchain` 与 `examples/fluent_gallery/clever-toolchain` 均锁定为 `0.3.0`。在 Linux `x86_64` 或 `arm64` 上，在 `cuju-fluent` 仓库根目录（`workspace/cuju-fluent`）运行 `./scripts/install-clever.sh` 下载并校验 SHA-256 固定的发行包：

    ```bash
    bin_dir=$(./scripts/install-clever.sh)
    export PATH="$bin_dir:$PATH"
    clever --version
    ```

    `scripts/install-clever.sh` 默认解压到 `${XDG_CACHE_HOME:-$HOME/.cache}/cuju-fluent/clever`（可通过第一个参数指定目标目录），不会修改 shell 配置文件。

3. **验证所需的基础命令行工具。** `scripts/verify.sh` 需要 GNU `timeout`、`xargs`、`cmp`、`realpath`、`mktemp`、`sed`、`grep` 和 `python3`。

4. **可选工具。**
    - `cuju` CLI（位于同级 `cuju` 仓库）：用于构建和运行桌面应用，例如 `examples/fluent_gallery`（`cuju dev`、`cuju test --parity`、`cuju build`）。
    - `uv`：用于在本地执行 `bash scripts/build-docs.sh` 构建中英双语文档站。

## 在 Cuju 应用中引入 `cuju.fluent`

在应用的 `clever.toml` 中将 `cuju` 和 `"cuju.fluent"` 加入 `[deps]`（按实际工作区调整相对路径）：

```toml
[package]
name = "my_fluent_app"

[deps]
cuju = { path = "../cuju" }
"cuju.fluent" = { path = "../cuju-fluent" }
```

`cuju.fluent` 的 `src/lib.clvr` 已公开再导出 `cuju.icons.fluent.*`，因此导入 `cuju.fluent.*` 即可同时使用 Fluent 主题、全部控件和 Fluent UI System Icons。

## 最小 CleverLang 视图示例

在 `src/main.clvr` 中导入 `cuju.*` 与 `cuju.fluent.*`，在 `impl Ui` 中调用 `setFluentTheme` 应用 `FluentThemeConfig` 并组合控件：

```clever
package my_fluent_app

import cuju.*
import cuju.fluent.*

data AppModel(
  val count: U32,
  val isDark: Bool,
  val isRtl: Bool
)

fun appInit(): AppModel = AppModel(0u32, false, false)

impl Ui {
  fun appView(&mut this, model: &mut AppModel) {
    var dark = model.isDark
    var count = model.count
    setFluentTheme(
      FluentThemeConfig(
        mode = if (dark) { FluentThemeMode.Dark } else { FluentThemeMode.Light },
        useCustomAccent = true,
        customAccentRgba8 = FLUENT_DEFAULT_ACCENT_RGBA8,
        material = FluentMaterialKind.Mica,
        compactDensity = false
      )
    )
    withDirection(model.isRtl) {
      fluentSurface(
        "root",
        variant = FluentSurfaceKind.Base,
        padding = 16.0f32,
        gap = 12.0f32
      ) {
        fluentTextBlock("heading", "Hello Fluent 2", FluentTypeRamp.Title)
        fluentTextBlock("status", "Clicks: ${count}", FluentTypeRamp.Body, muted = true)
        val toggled = fluentToggleSwitch("theme", "Dark theme", dark)
        val clicked = fluentButton("inc", "Increment", kind = FluentButtonKind.Accent) {
          count = count +% 1u32
        }
        if (toggled || clicked) {
          markChanged()
        }
      }
    }
    model = AppModel(count, dark, model.isRtl)
  }
}
```

使用固定版本的 `clever` 检查类型：

```bash
clever check src/main.clvr
```

## 运行交互式示例画廊

`examples/fluent_gallery/` 是纯 CleverLang 编写的 Cuju 示例应用，包含 15 个导航分组下的 67 个交互页面。通过 `cuju` CLI 运行：

```bash
cd examples/fluent_gallery
cuju test --parity
cuju dev
```

如需构建共享库产物（`dist/libcuju_app.so`），在 `examples/fluent_gallery/` 下执行 `cuju build`。如需脱离桌面宿主直接运行纯 Clever 画廊冒烟测试：

```bash
cd examples/fluent_gallery
clever run src/smoke/gallery_smoke.clvr gallerySmoke
```

## 运行仓库验证

在 `cuju-fluent` 仓库根目录按步骤或全量运行验证脚本：

```bash
# 快速检查前置条件与代码格式
scripts/verify.sh prereqs fmt

# 完整门禁：prereqs、fmt、check 与全部 67 项冒烟测试
CUJU_FLUENT_VERIFY_JOBS=2 scripts/verify.sh
```

完整步骤名称、环境变量与形式化证明命令见[示例画廊与验证](gallery-and-verification.md)。
