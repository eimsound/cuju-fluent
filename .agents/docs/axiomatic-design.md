# `cuju.fluent` Axiomatic Design Baseline

This document records the L1–L2 MIT Axiomatic Design baseline for `cuju-fluent`: hard constraints (Cs), L1–L2 functional requirements (FRs) and design parameters (DPs), lower-triangular dependency matrices, explicit cross-package contracts with `cuju`, known P1 backlog items, and code review gate rules.

## 1. Hard Constraints (Cs)

| ID | Constraint | Verification / Enforcement |
|---|---|---|
| **C1** | **Unidirectional dependency on `cuju`**: `cuju.fluent` depends on `cuju` and `cuju.icons.fluent`; `cuju` has zero knowledge of or dependency on `cuju.fluent`. All cross-package interactions use `cuju`'s public contracts (never private slot salts or internal fields). | `clever.toml`, `rg` boundary checks |
| **C2** | **Verified zero-dependency pure theming core**: `src/theming/pure.clvr` has zero external dependencies (`0` trap sites, `0` C heap allocations) and discharges all 23 machine-checked `law`s for ARGB/RGBA8 conversions, accent derivation, typography/elevation/motion/material metrics, and wire-flag codecs. | `clever prove src/theming/pure.clvr`, `clever checks src/theming/pure.clvr --input` |
| **C3** | **Dual presentation & `stepFast == stepNaive` parity**: Every Fluent control paints cleanly on both `GpuScene` (native GPU) and `PaintSink` (Web/DOM, with balanced `BeginNode`/`EndNode` and `PushClip`/`PopClip`), preserves RTL mirroring and `A11y` semantics, and matches `uiStepFast == uiStepNaive` across Light, Dark, and High Contrast modes. | Module smokes (`tokensSmoke`, `chromeSmoke`, `navigationSmoke`, `overlaysSmoke`, `collectionsSmoke`, `scrollbarIntegrationSmoke`, etc.) and `tests/*_smoke.clvr` |
| **C4** | **Source-compatible public facade**: `src/lib.clvr` (`cuju.fluent.*`) exposes the cohesive public surface for downstream applications (`examples/fluent_gallery/`, `../fluent-combo/`) while keeping internal helpers `internal` or `private`. | `clever check src/lib.clvr`, `clever check examples/fluent_gallery/src/main.clvr`, `clever check ../fluent-combo/src/main.clvr` |

## 2. L1 Architecture (Package-Level FR–DP Mapping)

`src/lib.clvr` exports 9 cohesive submodules alongside `cuju.icons.fluent.*`. At L1, controls are grouped into 6 ordered architectural layers (at most 7 top-level FRs):

| FR | Functional Requirement | DP | Design Parameter (Owner Module / Path) |
|---|---|---|---|
| **FR1** | Define Fluent 2 design tokens, verified pure color/metric math, theme registry, surface/scrollbar/chrome SSOT, and shared layout types (`FluentOrientation`, `FluentLayoutProps`) | **DP1** | `src/theming/` (`pure`, `colors`, `palettes`, `theme`, `theme_registry`, `chrome`, `surface`, `surface_frame`, `layout_props`, `recipes`, `foreground`, `salts`, `a11y_action`) |
| **FR2** | Provide reusable low-level Fluent painting & interaction primitives shared across control families (leaf caching, button/split/subtle chrome, popup host, text wrapping, vector arcs) | **DP2** | `src/primitives/` |
| **FR3** | Implement Fluent input controls: buttons, selection/range controls, and single/multi-line text & form controls | **DP3** | `src/inputs/` (`shared/`, `buttons/`, `selection/`, `text/`) |
| **FR4** | Implement Fluent navigation shells, tab views, pagers, and layout/disclosure containers | **DP4** | `src/navigation/` (`shared/`, `tabs/`, `pager/`, `containers/`, top-level navigation controls) |
| **FR5** | Implement Fluent feedback, overlays/menus/dialogs, virtualized collections, and date/time/color pickers as independent control families | **DP5** | `src/feedback/`, `src/overlays/`, `src/collections/`, `src/pickers/` |
| **FR6** | Compose multi-family Fluent controls that combine inputs with overlays without coupling lower families | **DP6** | `src/composites/` (`toggle_split_button.clvr`) |

### L1 Dependency Matrix (Strictly Lower-Triangular, Decoupled — All `src/` Files)

Row depends on Column (`X` = primary diagonal DP, `x` = allowed one-way downward dependency, `.` = no dependency; applies to **all** files under `src/`, both production modules and remaining intra-module smokes):

| FR \ DP | DP1 (`theming`) | DP2 (`primitives`) | DP3 (`inputs`) | DP4 (`navigation`) | DP5 (`feedback` / `overlays` / `collections` / `pickers`) | DP6 (`composites`) |
|---|:---:|:---:|:---:|:---:|:---:|:---:|
| **FR1** `theming` | **X** | . | . | . | . | . |
| **FR2** `primitives` | x | **X** | . | . | . | . |
| **FR3** `inputs` | x | x | **X** | . | . | . |
| **FR4** `navigation` | x | x | . | **X** | . | . |
| **FR5** `feedback`, `overlays`, `collections`, `pickers` | x | x | . | . | **X** | . |
| **FR6** `composites` | . | . | x | . | x (`overlays`) | **X** |

Key L1 decoupling invariants:
- `src/theming/` has **zero** `self.*` imports; `src/theming/pure.clvr` has **zero** external imports.
- `src/primitives/` imports only `self.theming.*`.
- All files under `src/` in `inputs`, `navigation`, `feedback`, `overlays`, `collections`, and `pickers` import only `self.theming.*`, `self.primitives.*`, and their own internal `shared/` module (with family root facades and root smokes additionally allowed to import downward into their own submodules per L2), with **zero** cross-family coupling and **zero** cycles. Multi-family integration smokes live under `tests/`.
- `src/composites/` is the sole layer that composes `self.inputs.*` + `self.overlays.*` (e.g., `fluentToggleSplitButton`).
- `flScrollbarStyle(theme, modeOverride = null)` in `src/theming/chrome.clvr` is the **Single Source of Truth** for Fluent scrollbars across `cuju-fluent` controls — navigation, collections (`LazyList`, `HierarchyList`, `GridView`, `ListView`, `TreeView`, `TableView`), and text inputs (`TextArea`, `ComboBox`) — resolving `trackColor = colors.solidBackgroundBase` in High Contrast mode (the built-in HC Aquatic palette shares `FLUENT_HC_WINDOW` for `solidBackgroundBase` and `flyoutBackground`, while custom HC color overrides via `withFluentColors` are respected; Gallery's `galleryScrollbar` remains tracked in P1 Backlog item 5).
- `FluentOrientation` lives in `src/theming/layout_props.clvr` (re-exported via `cuju.fluent.*`), eliminating lateral `pager -> containers` coupling.
- Downstream gallery boundary (`examples/fluent_gallery/src/`): strictly acyclic (`self.model` has **zero** `self.*` imports; `pages/`, `components/`, `shell/`, and `smoke/` depend strictly one-way on `self.model.*`, with **zero** `model -> pages` imports and **zero** cycles).

## 3. L2 Architecture (`src/navigation/` & `src/inputs/` Internal FR–DP Mapping)

### 3.1 `src/navigation/` (FR4 Decomposition)

| L2 FR | Functional Requirement | L2 DP | Module (`src/navigation/<mod>`) |
|---|---|---|---|
| **FR4.1** | Shared navigation chrome helpers (clipped text, count/u32 formatting, indexed IDs, subtle/card fills, group node scope, roving arrow keys) | **DP4.1** | `src/navigation/shared/` (`chrome.clvr`) |
| **FR4.2** | Tab strips and keyed drag/reorder/tear-out tab views | **DP4.2** | `src/navigation/tabs/` |
| **FR4.3** | Sliding pip indicators and numbered/combo pager controls | **DP4.3** | `src/navigation/pager/` |
| **FR4.4** | Disclosure and split containers (`Expander`, `SettingsCard`, `SettingsExpander`, `SplitPanel`, `SplitView`, `CollapsiblePane`, `Separator`) | **DP4.4** | `src/navigation/containers/` |
| **FR4.5** | Top-level navigation shells & facade (`NavigationView`, `BreadcrumbBar`, `Segmented`, `SelectorBar`, `TitleBar`, `PersonPicture`, `navigation.clvr`) | **DP4.5** | `src/navigation/` |

### L2 `src/navigation/` Dependency Matrix (Strictly Lower-Triangular)

| L2 FR \ DP | `shared` | `tabs` | `pager` | `containers` | `navigation` (root facade) |
|---|:---:|:---:|:---:|:---:|:---:|
| **FR4.1** `shared` | **X** | . | . | . | . |
| **FR4.2** `tabs` | x | **X** | . | . | . |
| **FR4.3** `pager` | x | . | **X** | . | . |
| **FR4.4** `containers` | x | . | . | **X** | . |
| **FR4.5** `navigation` | x | x | x | x | **X** |

Key `navigation` L2 invariants:
- **Zero reverse imports**: `src/navigation/tabs/`, `src/navigation/pager/`, and `src/navigation/containers/` contain **zero** `import self.navigation.*` imports; they import `self.navigation.shared.*` only.
- **Zero lateral coupling**: `src/navigation/pager/` has **zero** imports of `self.navigation.containers.*` (`FluentOrientation` lives in `src/theming/layout_props.clvr`).
- `src/navigation/navigation.clvr` cleanly re-exports `shared`, `tabs`, `pager`, and `containers`.

### 3.2 `src/inputs/` (FR3 Decomposition)

Mirrors the exact same lower-triangular `shared/` pattern:
- `src/inputs/shared/` (`encoding.clvr`, `glyphs.clvr`, `smoke_support.clvr`) depends only on `theming` / `primitives`.
- `src/inputs/buttons/`, `src/inputs/selection/`, `src/inputs/text/` depend downward on `self.inputs.shared.*` (plus `theming` / `primitives`), never on `self.inputs.*`.
- `src/inputs/inputs.clvr` re-exports `buttons`, `selection`, `text`, and `FluentButtonKind`.

## 4. Explicit Cross-Package Contracts with `cuju`

1. **Design-Token Registry (`src/theming/theme_registry.clvr`)**:
   - All persistent and scoped Fluent theme/color payloads use `cuju`'s strict `SlotKind.DesignToken` contract:
     - Pure zero-copy reads (`&Ui`): `ui.withDesignTokenSlotBytes(namespaceTag, slotKey, reader)` and `ui.peekDesignTokenBytes(namespaceTag, slotKey)`.
     - Explicit mutators (`&mut Ui`): `ui.putDesignTokenBytes(...)` and `ui.withDesignTokenBytes(...)`.
   - Never bypass `SlotKind.DesignToken` with raw `ui.withSlotBytes` / `ui.peekSlotBytes` on design-token slots.
   - `uiFluentTheme`, `uiFluentThemeConfig`, `fluentColors`, `fluentTypeStyle`, `fluentElevation`, and `fluentMaterial` are pure `&Ui` reads that never mutate `clearColor`, `SystemEnv`, or `envEpoch`.

2. **Native & GPU IME Composition & Dialog IME Guard (`src/inputs/text/field_paint.clvr`, `src/inputs/text/text_field.clvr`, `src/overlays/ime_guard.clvr`, `src/overlays/content_dialog.clvr`)**:
   - `cuju` owns the canonical cross-frame IME composition state for single-line text fields via `ui.syncNativeTextComposing(nodeId, focused)`, `ui.isNativeTextComposing(nodeId)`, `ui.syncImePreedit(nodeId, active)`, `ui.imePreedit(nodeId)`, and `ui.isImeActive()`. `src/inputs/text/text_field.clvr` and `src/inputs/text/field_paint.clvr` use these public contracts exclusively so `cuju-fluent` **never** mirrors `cuju`'s private slot salts or reads `ui.st.*`.
   - Because arbitrary dialog child editors (`fluentTextArea`, GPU `cuju.textField`, custom editors) do not write `cuju`'s single-line native composing slot, `ContentDialog` owns an explicit Command/Query IME guard in `src/overlays/ime_guard.clvr` backed by a per-dialog node-mixed runtime slot (`widgetIdMixTag(dialogId, "cuju.fluent.dialog.ime")`):
     - Commands (`&mut Ui`): `ovSyncDialogImeGuard` updates the dialog's tracked composing widget ID on preedit start/end/focus-change and renews TTL across intermediate frames via `ui.touchSlotIfPresent`; `ovClearDialogImeGuard` clears the dialog's IME slot on close (and only clears `syncNativeTextComposing(tracked, false)` if `tracked` itself had `ui.isNativeTextComposing(tracked) == true`, never touching arbitrary non-composing widgets like buttons).
     - Query (`&Ui`): `ovImeOwnsKeys(ui: &Ui, dialogId: U64 = 0u64): Bool` is a 100% pure read checking `ui.input.hasImePreedit`, `ui.isNativeTextComposing(focused)`, and the dialog's tracked composing widget ID.

3. **Namespaced Global & Runtime Slots (`src/theming/theme_registry.clvr`, `src/feedback/tool_tip_hover.clvr`, `src/overlays/ime_guard.clvr`)**:
   - `SlotKind.DesignToken` slots (exempt from the 64-frame TTL sweep) **must** use `designSlotId("cuju.fluent", "<token.key>")` via `withDesignTokenSlotBytes` / `peekDesignTokenBytes` / `putDesignTokenBytes` / `withDesignTokenBytes`.
   - Mutable TTL-evicted `SlotKind.Bytes` runtime state slots **must** live in a separate runtime namespace derived via `widgetIdMixTag` — never bare un-namespaced integers and never colliding with `designSlotId`:
     - Process/UI-wide tooltip warm-up state: `widgetIdMixTag(widgetIdMixTag(0u64, "cuju.fluent.runtime"), "tooltip.warm")`, read purely by `tipLatest(&Ui)` and renewed explicitly by `fluentToolTipFor(&mut Ui)` via `ui.touchSlotIfPresent` while inside the active warm-up window.
     - Per-dialog IME guard state: `widgetIdMixTag(dialogId, "cuju.fluent.dialog.ime")`.

4. **Canonical Protocol & Key Constants**:
   - All key and modifier codes (`KEY_F4`, `KEY_F10`, `KEY_CONTEXT_MENU`, `KEY_ESCAPE`, `KEY_ENTER`, `MOD_*`, etc.) come from `cuju`'s canonical `src/core/protocol/keys.clvr` SSOT — never duplicated constants or bare numeric literals.
   - All window management actions (`WindowActionKind.Close`, `Minimize`, `Maximize`, `Restore`, `BeginDrag`, `SetFullscreen`, etc.) come from `cuju`'s canonical `src/core/protocol/platform.clvr` SSOT — never mirrored enums or bare action codes.

5. **Focus-Scope & Input-Consumption Public APIs**:
   - Reordering focusable controls within a region uses `cuju`'s public `beginFocusScope()` + `reorderFocusScope(scope, orderedIds)` API (`cuju/src/core/ui/focus_query.clvr`) — never mutating `Ui.focusOrder` directly.
   - Scroll consumption queries use `ui.scrollConsumed()` rather than reading `ui.st.scrollConsumed` directly.

6. **Pure Read Paths & Explicit Option Types (No Magic Sentinels)**:
   - Read/query predicates (`tipLatest`, `tipLoad`, `tipOtherOpen`, `tipHasEscapeKey`, `tipIsDismissed`, `ovImeOwnsKeys`) take `&Ui` and **must never** call `ui.touchSlot`, `ui.markKeyConsumed`, or write slots. Side effects live explicitly in event-handling callers.
   - Use `T?` (or explicit collections) instead of magic sentinels at API boundaries:
     - `fluentSurface`: `radius: F32? = null`, `backgroundOverride: U32? = null`, `borderOverride: U32? = null` (`Some(0u32)` is unambiguously transparent override vs `null` default).
     - `fluentSplitPanel`: `ratio: F32? = null` (explicit controlled split ratio without callers touching `FL_SALT_SPLIT_RATIO`; `null` preserves uncontrolled interactive persistence); `fluentSplitView` delegates directly to controlled `fluentSplitPanel`.
     - `fluentTitleBar` / `fluentTitleBarShell`: `isMaximized: Bool? = null` (`Some(flag)` syncs controlled host window state; `null` uses internal slot persistence).
     - `fluentNavSidePane`: returns `U32?` (`Some(index)` on pointer/keyboard/A11y item activation — including re-activating an already-selected item — or `null`, eliminating white-box `headlessClickable` slot reads in callers).
     - `fluentCalendarDatePicker`: `value: FluentDate? = null` returning `FluentDate?` (`null` represents unselected placeholder state without magic zero-date sentinels).
     - `fluentRadioGroup`: `selectedIndex: &mut U32?` (`null` = unselected, `Some(index)` = selected, replacing out-of-bounds `INDEX_NONE` / `U32.MAX` sentinels).
     - `fluentTreeView`: `selectedId: &mut U64?` (`null` = unselected, `Some(id)` = selected, allowing `id == 0u64` unambiguously).
     - `fluentProgressBar`: `severity: FluentSeverity? = null` (`null` = Accent fill, `Some(FluentSeverity.*)` = severity status color, replacing bare `severityCode: U32 = 0u32`).
     - `FluentToasts`: `pressedIds: Buf<U32> = Buf<U32>()` (multi-press buffer replacing single `pressedId: U32 = 0u32` sentinel so `id == 0u32` and multiple same-frame action presses never collide or overwrite).
     - `tipAnchorAt`: `U64?` (`Some(0u64)` for `(0.0, 0.0)` vs `null` absent).
     - `colNumericValue`: `F64?` (replacing `-Infinity` `0xfff0_0000_0000_0000u64` sentinel).
     - `TreeNode.parentIndex` / `treeNode`: `U32? = null` (replacing bare `0xffff_ffffu32`).
     - `TableModel`: `selectedRow: U32? = null`, `activeRow: U32? = null`, `anchorRow: U32? = null`, `invokedRow: U32? = null` (unifying former `-1i32` and `INDEX_NONE` sentinels).

## 5. Known P1 Backlog (Intentionally Out of P0 Scope)

The following items are tracked for follow-up waves so this baseline reflects repository reality accurately:
1. ~~**Co-located multi-family `*_smoke.clvr` files in `src/`**~~ (**Resolved**): All cross-family integration smokes (`tests/overlays_{covered,dialog_size,focus,modal,nesting,sibling}_smoke.clvr`, `tests/{toast_page,tool_tip}_smoke.clvr`, `tests/slider_progress_geometry_smoke.clvr`, `tests/table_view_smoke.clvr`, `tests/collapsible_pane_smoke.clvr`, `tests/tab_keys_smoke.clvr`) have been relocated out of `src/` into `tests/`, and `src/inputs/text/{smoke,interaction_smoke}.clvr` now use `flInpSmokeButton` from `src/inputs/shared/smoke_support.clvr`. **100% of files under `src/`** (production and remaining intra-module smokes alike) now strictly satisfy the L1 and L2 lower-triangular matrices with **zero** cycles and **zero** cross-family or upper-triangular imports.
2. **Decentralizing `src/theming/salts.clvr`**: `salts.clvr` currently centralizes 72 per-control node-mixed salts inside `theming`, creating edit fan-in when adding slots to leaf controls. Migrating to per-module namespaced salt derivation (preserving automated collision checks) is tracked as P1.
3. **Deduplicating control-local mini-inputs (`color_hex_field.clvr`, `pager_combo.clvr`)**: `src/pickers/color_hex_field.clvr` and `src/navigation/pager/pager_combo.clvr` duplicate subsets of text-field/popup chrome rather than sharing lightweight primitives.
4. **Remaining low-risk sentinel APIs**: Legacy signed-index outputs such as `FluentToggleSplitButtonResult.selectedIndex: I32`, `fluentTabView` `closeIndex: &mut I32`, `KtvOutcome` indices, `FluentLayoutProps` `0.0f32` auto-dimension convention, and internal tooltip timestamps/empty-id sentinels (`TipLatest(0u64, 0u64)` / `lastMilliseconds == 0u64` in `tool_tip_hover.clvr`) can be migrated to `Option` incrementally.
5. **Public `fluentScrollbarStyle` helper for downstream apps**: `examples/fluent_gallery/src/components/page_layout.clvr` currently defines `galleryScrollbar`; exposing a public `fluentScrollbarStyle` wrapper over `flScrollbarStyle` will allow gallery and downstream apps to share the exact same SSOT.

## 6. Code Review Gate Rules

Flag a change as **blocking** if it introduces any of the following:
1. **Upper-triangular or lateral dependency**: Any import under `src/` (production or test) violating the L1 or L2 lower-triangular matrices (e.g., `src/navigation/{tabs,pager,containers}/` importing `self.navigation.*`, `pager/` importing `containers/`, `inputs/{buttons,selection,text}/` importing sibling input submodules, `theming/` importing any `self.*`, or `inputs/`/`navigation/`/`feedback/`/`overlays/`/`collections/`/`pickers/` importing sibling or upper control families).
2. **Cross-package white-box access**: Mirroring `cuju` internal slot salts, bypassing `withDesignTokenSlotBytes`/`peekDesignTokenBytes` on design tokens, duplicating `cuju` keycode literals, or reading/mutating internal `Ui` fields directly.
3. **Duplicated styling SSOT**: Copy-pasting `ScrollbarStyle`, surface resolution, or palette/token calculations instead of parameterizing the canonical `src/theming/` helper.
4. **Hidden side effects in read paths or magic sentinels**: Any `&Ui` / predicate / query function calling `touchSlot`, `markKeyConsumed`, or writing slots, or any new `-1` / `0` / `0xffff_ffff` / `-Infinity` magic sentinel where `T?` or an `enum` applies.
5. **Over-abstraction (Information Axiom violation)**: Adding unnecessary trait indirection, event buses, or wrapper layers just to chase a strict diagonal matrix when a clean one-way downward dependency suffices.
