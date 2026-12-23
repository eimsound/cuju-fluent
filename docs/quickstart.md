# Quickstart

This guide walks through setting up the pinned CleverLang toolchain, laying out the sibling Cuju packages, adding `cuju.fluent` to an application, and running the interactive gallery and verification script.

## Prerequisites

1. **Sibling repository layout.** `clever.toml` resolves `cuju` and `cuju.icons.fluent` as relative sibling paths (`../cuju` and `../cuju-icons-fluent`). Clone all three repositories under one parent directory and enter `cuju-fluent/`:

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

2. **CleverLang 0.4.2.** Both `clever-toolchain` and `examples/fluent_gallery/clever-toolchain` pin `0.4.2`. On Linux `x86_64` or `arm64`, install the checksum-verified release archive from the `cuju-fluent` repository root (`workspace/cuju-fluent`):

    ```bash
    bin_dir=$(./scripts/install-clever.sh)
    export PATH="$bin_dir:$PATH"
    clever --version
    ```

    `scripts/install-clever.sh` unpacks into `${XDG_CACHE_HOME:-$HOME/.cache}/cuju-fluent/clever` by default (pass an optional destination path as the first argument) and modifies no shell profile.

3. **Standard CLI tools for verification.** `scripts/verify.sh` requires GNU `timeout`, `xargs`, `cmp`, `realpath`, `mktemp`, `sed`, `grep`, and `python3`.

4. **Optional tools.**
    - The `cuju` CLI (from the sibling `cuju` repository) builds and runs desktop apps such as `examples/fluent_gallery` (`cuju dev`, `cuju test --parity`, `cuju build`).
    - `uv` builds this bilingual documentation site locally via `bash scripts/build-docs.sh`.

## Add `cuju.fluent` to a Cuju app

Declare `cuju` and `"cuju.fluent"` under `[deps]` in your application's `clever.toml` (adjust the relative paths to match your workspace):

```toml
[package]
name = "my_fluent_app"

[deps]
cuju = { path = "../cuju" }
"cuju.fluent" = { path = "../cuju-fluent" }
```

Because `cuju.fluent` publicly re-exports `cuju.icons.fluent.*` from `src/lib.clvr`, importing `cuju.fluent.*` brings in Fluent themes, controls, and Fluent UI System Icons in one import.

## Minimal CleverLang view

Inside `src/main.clvr`, import `cuju.*` and `cuju.fluent.*`, apply a `FluentThemeConfig` with `setFluentTheme`, and compose controls inside `impl Ui`:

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

Typecheck your app with the pinned `clever` binary:

```bash
clever check src/main.clvr
```

## Run the interactive gallery

`examples/fluent_gallery/` is a pure-Clever Cuju application with 67 interactive pages across 15 navigation groups. Run it with the `cuju` CLI:

```bash
cd examples/fluent_gallery
cuju test --parity
cuju dev
```

To build a standalone shared library (`dist/libcuju_app.so`), run `cuju build` in `examples/fluent_gallery/`. To run the pure-Clever gallery smoke suite without the desktop runner:

```bash
cd examples/fluent_gallery
clever run src/smoke/gallery_smoke.clvr gallerySmoke
```

## Run repository verification

From the `cuju-fluent` repository root, run individual steps or the full verification gate:

```bash
# Fast prerequisite and formatting check
scripts/verify.sh prereqs fmt

# Full gate: prereqs, fmt, check, and all 67 smoke entries
CUJU_FLUENT_VERIFY_JOBS=2 scripts/verify.sh
```

See [Gallery and verification](gallery-and-verification.md) for all step names, environment variables, and formal proof commands.
