# cuju-fluent

`cuju-fluent` (CleverLang package `cuju.fluent`) is a Fluent Design 2 and WinUI 3 design system and widget library for [Cuju](https://github.com/eimsound/cuju), written in CleverLang. It adds Fluent theming, elevation, typography, icons, inputs, navigation shells, feedback banners, overlays, virtualized collections, and date, time, and color pickers on top of Cuju's headless `Ui` runtime.

## Architecture and package boundary

`cuju.fluent` follows a strict unidirectional dependency rule defined in `clever.toml` and `src/lib.clvr`.

```mermaid
flowchart LR
  APP["Application (for example examples/fluent_gallery)"]
  FLUENT["cuju.fluent (cuju-fluent)"]
  ICONS["cuju.icons.fluent (cuju-icons-fluent)"]
  CUJU["cuju (headless Ui, layout, GPU and PaintSink)"]

  APP --> FLUENT
  APP --> CUJU
  FLUENT --> CUJU
  FLUENT --> ICONS
  ICONS --> CUJU
```

- **Unidirectional dependency.** `cuju.fluent` declares `[deps]` on `cuju` (`../cuju`) and `cuju.icons.fluent` (`../cuju-icons-fluent`). `cuju` has no dependency on `cuju.fluent`, and `cuju.fluent` talks to `cuju` only through public contracts.
- **Zero-capability library.** No file under `src/` requests `Io`, filesystem, network, or process capabilities. Controls accept `&mut Ui` or `&Ui` and pure data values, while host applications own effect queues and entry points.
- **SlotTable theme registry.** Theme settings and scoped overrides persist in Cuju's `SlotKind.DesignToken` slots through `designSlotId`, `putDesignTokenBytes`, `withDesignTokenBytes`, `withDesignTokenSlotBytes`, and `peekDesignTokenBytes`. Design-token slots hook into Cuju's epoch tracking, so `ui.memo`, leaf caches, and `uiStepFast == uiStepNaive` parity stay consistent across frames.
- **Dual-backend rendering.** Every control paints to both `GpuScene` (native Vulkan and Wayland or headless GPU) and `PaintSink`. Paint scopes balance every `BeginNode` with `EndNode` and every `PushClip` with `PopClip`. Controls also support RTL layout mirroring and emit `A11y` node metadata.
- **Verified zero-dependency theming math.** `src/theming/pure.clvr` has zero external imports and zero runtime trap sites under `@noabort`. Its 23 machine-checked `law` proofs cover ARGB and RGBA8 channel conversion, 7-shade accent derivation, typography, elevation, motion, material metrics, and wire-flag codecs.

## Module map

`src/lib.clvr` re-exports 9 submodules alongside `cuju.icons.fluent.*`. Internal dependencies under `src/` are strictly lower-triangular. `theming` imports nothing from `self`, and `primitives` imports only `theming`. Control families import `theming`, `primitives`, and their own internal helpers, while `composites` combines `inputs` with `overlays`.

| Module | Source directory | Responsibility |
| --- | --- | --- |
| Theming | `src/theming/` | Theme modes, 63 semantic `FluentColors` tokens, 7-shade `AccentPalette`, typography, elevation, motion, materials, `fluentSurface`, `fluentCard`, chrome helpers, and SlotTable theme registry |
| Primitives | `src/primitives/` | `FluentButtonKind` (`Standard`, `Accent`, `Subtle`) plus internal leaf caching, button and split chrome, popup host, text wrapping, and vector arc helpers |
| Icons | `cuju.icons.fluent` (re-exported) | Microsoft Fluent UI System Icons (`FluentSystemIcon`, `FluentSystemIconStyle`), `fluentSystemIcon`, `fluentSystemIconDrawAt`, and catalog lookup and search |
| Inputs | `src/inputs/` (`buttons/`, `selection/`, `text/`) | Buttons, checkboxes, toggle switches, radio groups, sliders, single-line and multi-line text inputs, combo boxes, number boxes, and auto-suggest |
| Navigation | `src/navigation/` (`tabs/`, `pager/`, `containers/`) | `NavigationView`, tab strips and keyed draggable tabs, breadcrumb bars, segmented controls, title bars, pagers, person pictures, expanders, settings cards, and split views |
| Feedback | `src/feedback/` | `FluentSeverity`, info bars, badges, tags, progress bars and rings, inline toasts, `FluentToasts` queue with `fluentToastHost`, and hover tooltips |
| Overlays | `src/overlays/` | Flyouts, menu flyouts, context menus, menu bars, command bars, teaching tips, and modal `ContentDialog` with IME keyboard guard |
| Collections | `src/collections/` | Virtualized `ListView`, `TreeView`, `TableView`, `GridView`, `LazyList`, `HierarchyList`, `AnnotatedScrollBar`, and `SemanticZoom` |
| Pickers | `src/pickers/` | `FluentDate`, `FluentTime`, `CalendarView`, `CalendarDatePicker`, `DatePicker`, `TimePicker`, and HSV/RGB/Hex `ColorPicker` |
| Composites | `src/composites/` | `fluentToggleSplitButton`, which combines the toggle-split input control with `fluentMenuFlyout` |

## Documentation index

| Guide | What it covers |
| --- | --- |
| [Quickstart](quickstart.md) | Prerequisites, sibling checkout layout, installing Clever 0.3.0, wiring `cuju.fluent` into a Cuju app, and running your first check and gallery build |
| [Theming and tokens](theming-and-tokens.md) | Light, Dark, and High Contrast (Aquatic) palettes, accent derivation, typography, elevation, motion, materials, surfaces, and SlotTable theme scoping |
| [Components](components.md) | Source-verified reference of public types, controls, options, keyboard navigation, accessibility semantics, and CleverLang examples across every module |
| [Gallery and verification](gallery-and-verification.md) | Running the 67-page `examples/fluent_gallery` app, `scripts/verify.sh` steps and environment variables, formal proofs, CI workflows, and troubleshooting |
