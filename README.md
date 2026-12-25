# `cuju.fluent`

Independent Fluent Design 2 / WinUI 3 design system package for [Cuju](../cuju), written 100% in CleverLang.

## Documentation

- Online site: [https://eimsound.github.io/cuju-fluent/](https://eimsound.github.io/cuju-fluent/)
- Source docs: [English](./docs/index.md), [简体中文](./docs/zh/index.md)
- Local build: requires `uv` on `PATH`. Run [scripts/build-docs.sh](./scripts/build-docs.sh) (`bash scripts/build-docs.sh`) to generate the bilingual static site into `site/` and `site/zh/`.

## Architecture (ADR-011)

- **Strict unidirectional boundary**: `cuju.fluent` depends on `cuju`, while `cuju` has zero knowledge of or dependency on `cuju.fluent`.
- **Encapsulated public facade**: `src/lib.clvr` re-exports the 9 cohesive submodules (`theming`, `primitives`, `inputs`, `navigation`, `feedback`, `overlays`, `collections`, `pickers`, `composites`) alongside `cuju.icons.fluent.*` (`cuju-icons-fluent`), while internal helpers and constants are encapsulated with `internal` / `private` visibility. See [.agents/docs/axiomatic-design.md](./.agents/docs/axiomatic-design.md) for the L1–L2 module boundaries and dependency matrices.
- **SlotTable-backed theme registry**: Fluent theme configuration is persisted and scoped through `cuju`'s strict `SlotKind.DesignToken` design-system seam (`designSlotId`, `putDesignTokenBytes`, `withDesignTokenBytes`, zero-copy `withDesignTokenSlotBytes`, `peekDesignTokenBytes`, and `SystemEnv`), keeping `ui.memo`, `stepFast == stepNaive` parity, and leaf caches coherent across frames.
- **Dual-backend rendering**: Every control paints cleanly on both `GpuScene` (Vulkan/Wayland & headless) and `PaintSink` (`BeginNode`/`EndNode` + `PushClip`/`PopClip` balanced), with full RTL mirroring and accessibility (`A11y`) semantics.
- **Verified pure core**: `src/theming/pure.clvr` has zero external dependencies so ARGB/RGBA8 channel conversions, 7-shade accent derivation, typography/elevation/motion/material metrics, and wire-flag codecs carry machine-checked `law`s and `@noabort` guarantees (`0` trap sites, `0` C heap allocations).

## Usage

Add `cuju` and `cuju.fluent` to your app's `clever.toml`:

```toml
[package]
name = "my_fluent_app"

[deps]
cuju = { path = "../cuju" }
"cuju.fluent" = { path = "../cuju-fluent" }
```

Import both packages in `src/main.clvr` and apply a Fluent theme inside `impl Ui { fun appView(...) }`:

```clever
package my_fluent_app

import cuju.*
import cuju.fluent.*

impl Ui {
  fun appView(&mut this, m: &mut AppModel) {
    setFluentTheme(
      FluentThemeConfig(
        mode = FluentThemeMode.Dark,
        useCustomAccent = true,
        customAccentRgba8 = 0x0078_d4ffu32,
        material = FluentMaterialKind.Mica,
        compactDensity = false
      )
    )
    withDirection(m.isRtl) {
      fluentTextBlock("hdr", "Hello Fluent 2", FluentTypeRamp.Title)
      val _ = fluentButton("go", "Continue", kind = FluentButtonKind.Accent) {
        // handle click
      }
    }
  }
}
```

## Interactive Fluent 2 Gallery (`examples/fluent_gallery/`)

An independent pure-Clever gallery app (zero Rust boilerplate, no `Cargo.toml`, no hand-written FFI exports) lives in `examples/fluent_gallery/`. It showcases every module across 67 interactive pages with live Light / Dark / High Contrast, Accent preset, Compact density, and RTL switching.

Run with the `cuju` CLI from `examples/fluent_gallery/`:

```sh
cd examples/fluent_gallery

# Run parity & state roundtrip verification (`stepFast == stepNaive` + save/load)
cuju test --parity

# Launch live interactive desktop window (or pass `--headless --frames 3 --perf-hud`)
cuju dev

# Build shared library (`dist/libcuju_app.so`)
cuju build
```

You can also run the pure-Clever gallery smoke directly. It has its own entry file, which the app entry `src/main.clvr` never imports, so app builds do not compile the smoke suite:

```sh
cd examples/fluent_gallery
clever run src/smoke/gallery_smoke.clvr gallerySmoke
```

## Complete Control & Module Catalog

One control per file: `fluentSplitButton` lives in `src/inputs/buttons/split_button.clvr`, and so on. Directories with submodules carry a facade named after them (`inputs/inputs.clvr`). File size and placement rules are in Cuju's `ARCHITECTURE.md` §1.1.

| Module | Source | Public API & Controls |
|---|---|---|
| **Theming** | `src/theming/` | `FluentThemeMode`, `FluentThemeConfig`, `FluentTheme`, `FluentColors` (Light / Dark / High Contrast Aquatic), `AccentPalette` + `deriveAccentPalette`, `FluentTypeRamp`, `FluentElevation`, `FluentMotionCurve`, `FluentMaterialKind` (Solid / Mica / MicaAlt / Acrylic / Smoke), `FluentSurfaceKind`, `FluentOrientation`, `fluentSurface`, `fluentCard`, `argbToRgba8`, `rgba8ToArgb`, `withAlphaRgba8`, `setFluentTheme`, `withFluentTheme`, `withFluentMode`, `withFluentAccent`, `withFluentColors`, `readFluentTheme`, `readFluentColors`, `fluentTypeStyle`, `fluentElevation`, `fluentMaterial` |
| **Primitives** | `src/primitives/` | `FluentButtonKind` (`Standard`, `Accent`, `Subtle`) and shared internal leaf-caching, button/split/subtle chrome, popup-host, text-wrap, and vector-arc primitives |
| **Icons** | `cuju.icons.fluent` (re-exported) | Microsoft Fluent UI System Icons (`FluentSystemIcon`, `FluentSystemIconStyle`), `fluentSystemIcon`, `fluentSystemIconDraw`, `fluentSystemIconDrawAt`, `fluentSystemIconPaintAt`, `fluentSystemIconWithMirroredRtl`, catalog lookup & search |
| **Inputs (Buttons)** | `src/inputs/buttons/` | `fluentButton`, `fluentToggleButton`, `fluentRepeatButton`, `fluentHyperlinkButton`, `fluentDropDownButton`, `fluentSplitButton`, `fluentToggleSplitButtonWithMenu` |
| **Inputs (Selection)** | `src/inputs/selection/` | `FluentCheckState`, `fluentCheckBox`, `fluentTriStateCheckBox`, `fluentToggleSwitch`, `fluentRadioButton`, `fluentRadioGroup` (`selectedIndex: &mut U32?`), `fluentSlider` |
| **Inputs (Text & Forms)** | `src/inputs/text/` | `fluentTextBlock`, `fluentTextBox`, `fluentPasswordBox`, `fluentNumberBox`, `fluentAutoSuggestBox`, `fluentComboBox`, `fluentTextArea`, `fluentTextAreaDoc` |
| **Navigation & Containers** | `src/navigation/` (`shared/`, `tabs/`, `pager/`, `containers/`) | `FluentNavPaneMode`, `FluentNavItem`, `fluentNavigationView`, `fluentTabView`, `fluentKeyedTabView`, `fluentKeyedTabViewPanel`, `fluentBreadcrumbBar`, `fluentSegmented`, `fluentSelectorBar`, `fluentTitleBar`, `fluentTitleBarShell`, `fluentPipsPager`, `fluentPagerControl`, `fluentPersonPicture`, `fluentExpander`, `fluentSettingsCard`, `fluentSettingsExpander`, `fluentSettingsExpanderWithHeader`, `fluentSplitPanel`, `fluentSplitView`, `fluentSeparator` |
| **Feedback** | `src/feedback/` | `FluentSeverity` (`Informational`, `Success`, `Warning`, `Error`), `fluentInfoBar`, `fluentInfoBarWithAction`, `fluentInfoBadge`, `fluentTag`, `fluentProgressBar` (`severity: FluentSeverity? = null`), `fluentProgressRing`, `fluentToast`, `FluentToasts` (`pressedIds: Buf<U32>`), `fluentToastHost`, `fluentToolTip`, `fluentToolTipFor` |
| **Overlays & Menus** | `src/overlays/` | `FluentMenuItem`, `FluentCommandItem`, `FluentDialogResult`, `fluentFlyout`, `fluentMenuFlyout`, `fluentContextMenu`, `fluentMenuBar`, `fluentCommandBar`, `fluentCommandBarFlyout`, `fluentTeachingTip`, `fluentContentDialog` |
| **Collections** | `src/collections/` | `TreeNode`, `TableColumn`, `TableModel`, `fluentListView` (virtualized, single/multi/extended selection), `fluentTreeView` (hierarchical expand/collapse, `selectedId: &mut U64?`), `fluentTableView` (sortable and resizable columns, single/multi selection, row invocation, virtualized rows), `fluentGridView`, `fluentLazyList`, `fluentHierarchyList`, `fluentAnnotatedScrollBar`, `fluentSemanticZoom`, `fluentSemanticZoomWithGroups` |
| **Pickers** | `src/pickers/` | `FluentDate`, `FluentTime`, `fluentCalendarView`, `fluentCalendarDatePicker` (`value: FluentDate? = null` -> `FluentDate?`), `fluentDatePicker`, `fluentTimePicker`, `fluentColorPicker` |
| **Composites** | `src/composites/` | `fluentToggleSplitButton` (composing `inputs` toggle-split core with `overlays` menu flyout) |

## Verification

```sh
# Format, typecheck, and verify 0 runtime trap sites across library & gallery
fdfind -e clvr . src tests examples -X clever fmt --check
fdfind -e clvr . src tests -j 4 -x clever check
clever check examples/fluent_gallery/src/main.clvr
clever check examples/fluent_gallery/src/smoke/gallery_smoke.clvr
clever checks src/theming/pure.clvr --input

# Formal proofs & release gate on verified pure core
clever prove src/theming/pure.clvr -o /tmp/pure.proofs.json
clever gate src/theming/pure.clvr --wasm-route direct --allow wasm-imports,wasm-unreachable -o /tmp/pure.gate.json
```
