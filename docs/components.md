# Components

All public controls in `cuju.fluent` are extension methods on `Ui`, re-exported from `src/lib.clvr`. Most interactive controls accept `width`, `minWidth`, `height` (where `0.0f32` selects automatic or density-driven sizing), `compact: Bool` for local density overrides, and `testId: String` (falling back to `id` in `PaintSink`). Wrapper and helper controls that delegate layout or node naming to Cuju primitives or parent containers omit `testId` and some sizing parameters, including `fluentTextArea`, `fluentTextAreaDoc`, `fluentGridView`, `fluentLazyList`, `fluentHierarchyList`, `fluentSettingsExpanderItem`, `fluentToolTipFor`, and `fluentToastHost`. Controls support RTL mirroring via Cuju's `withDirection`, keyboard focus visuals, and `A11y` semantic nodes.

## Primitives and icons

### `src/primitives/`

`src/primitives/` exposes `FluentButtonKind` (`Standard`, `Accent`, `Subtle`), re-exported through `inputs` and `cuju.fluent.*`. The remaining files in `src/primitives/` are internal helpers shared by control families (leaf caching, button and split chrome, popup positioning, text wrapping, and vector arcs).

### Re-exported icons (`cuju.icons.fluent`)

`src/lib.clvr` publicly re-exports `cuju.icons.fluent.*` (Microsoft Fluent UI System Icons 1.1.347):

- Types: `FluentSystemIcon`, `FluentSystemIconStyle`, `FluentIconMeta`, `DecodedIconLayer`.
- `Ui` methods: `fluentSystemIcon(id, icon, sizePixels = 0.0f32, colorRgba8 = null, accessibleName = "")` allocates layout space and draws the icon; `fluentSystemIconDrawAt(icon, bounds, colorRgba8 = null)` paints inside an existing `Rect`. When `colorRgba8` is `null`, icons inherit the active Fluent theme's `textPrimary` foreground color automatically.
- Catalog lookup: `fluentIconCatalogCount()`, `fluentIconCatalogMetaAt(index)`, `fluentIconCatalogAt(index)`, `fluentIconCatalogIndexOf(name)`, `fluentIconCatalogFind(name)`, `fluentIconCatalogSearch(...)`, plus generated icon accessors such as `fluentIconHome20Regular()` and `fluentIconSettings20Regular()`.

## Inputs

### Buttons (`src/inputs/buttons/`)

| Control | Key parameters and return type | Behavior |
| --- | --- | --- |
| `fluentButton` | `id`, `label`, `kind: FluentButtonKind? = null`, `enabled = true`, `loading = false`, `onClick: once() -> Unit` returning `Bool` | Standard, Accent, or Subtle WinUI 3 button with curved elevation border, loading spinner state, keyboard Enter/Space activation, and `A11yRole.Button` |
| `fluentToggleButton` | `id`, `label`, `checked: &mut Bool`, `kind`, `enabled`, `loading` returning `Bool` | Checkable button that toggles `checked` and switches to Accent/checked elevation styling when active |
| `fluentRepeatButton` | `id`, `label`, `delayMilliseconds = 400u32`, `intervalMilliseconds = 80u32`, `kind`, `enabled`, `loading`, `onFire: () -> Unit` returning `U32` | Fires `onFire` on initial press and repeats after the initial delay while held; returns the number of emitted ticks this frame |
| `fluentHyperlinkButton` | `id`, `label`, `enabled`, `loading`, `showUnderline = true`, `accessibleName = ""`, `onClick: once() -> Unit` returning `Bool` | Accent-colored inline link button with optional underline and hover state |
| `fluentDropDownButton` | `id`, `label`, `isOpen: &mut Bool`, `kind`, `enabled`, `loading` returning `Bool` | Button with trailing chevron that toggles `isOpen` and returns `true` when toggled |
| `fluentSplitButton` | `id`, `label`, `isOpen: &mut Bool`, `kind`, `enabled`, `loading`, `onPrimaryClick: once() -> Unit` returning `Bool` | Two-part button with independent primary action and drop-down chevron |
| `fluentToggleSplitButtonWithMenu` | `id`, `label`, `checked: Bool`, `hasMenu = true`, `enabled`, `loading`, `openMenu: once(&mut Ui).(Rect, &mut Bool) -> Unit` returning `FluentToggleSplitButtonResult` | Checkable split button core that delegates popup rendering to `openMenu` (supports `Alt+Down` and `F4` to open the menu); see `fluentToggleSplitButton` in Composites for the `fluentMenuFlyout` binding |

### Selection and range (`src/inputs/selection/`)

| Control | Key parameters and return type | Behavior |
| --- | --- | --- |
| `fluentCheckBox` | `id`, `label`, `checked: &mut Bool`, `enabled = true` returning `Bool` | Two-state checkbox with animated check mark, keyboard toggle, and `A11y` checked state |
| `fluentTriStateCheckBox` | `id`, `label`, `state: &mut FluentCheckState`, `enabled = true` returning `Bool` | Cycles `FluentCheckState` (`Unchecked`, `Checked`, `Indeterminate`); helpers `fluentCheckStateToCheckState` and `fluentCheckStateFromCheckState` convert to Cuju's `CheckState` |
| `fluentToggleSwitch` | `id`, `label`, `checked: &mut Bool`, `onText = "On"`, `offText = "Off"`, `enabled = true` returning `Bool` | Pill toggle switch with knob transitions and state label |
| `fluentRadioButton` | `id`, `label`, `selected: Bool`, `enabled = true`, `onSelect: once() -> Unit` returning `Bool` | Standalone radio item emitting `onSelect` when activated |
| `fluentRadioGroup` | `id`, `label`, `options: &Buf<FluentRadioOption>`, `selectedIndex: &mut U32?`, `horizontal = false`, `enabled = true` returning `Bool` | Grouped radio options (`null` when unselected) with roving arrow-key navigation and disabled option skipping (`FluentRadioOption(label, enabled = true)`) |
| `fluentSlider` | `id`, `value: &mut F32`, `minValue = 0.0f32`, `maxValue = 100.0f32`, `step = 1.0f32`, `vertical = false`, `reversed = false`, `tickFrequency = 0.0f32`, `tickPlacement: FluentTickPlacement? = null`, `label = ""` returning `Bool` | Pointer-draggable and keyboard-steppable range slider supporting `FluentTickPlacement` (`Inline`, `Before`, `After`, `Outside`) |

### Text and forms (`src/inputs/text/`)

| Control | Key parameters and return type | Behavior |
| --- | --- | --- |
| `fluentTextBlock` | `id`, `text`, `ramp: FluentTypeRamp? = null`, `muted = false`, `wrap = false` | Non-interactive themed text using `FluentTypeRamp` (defaults to `Body`) and `textPrimary` or `textSecondary` when `muted` is `true` |
| `fluentTextBox` | `id`, `text: &mut String`, `placeholder = ""`, `enabled = true`, `readOnly = false`, `invalid = false` returning `Bool` | Single-line input with WinUI 3 bottom focus underline, validation error styling when `invalid` is `true`, and Cuju IME composition support |
| `fluentPasswordBox` | `id`, `password: &mut String`, `placeholder = ""`, `revealToggle = true`, `enabled = true` returning `Bool` | Masked password input with an optional reveal button that toggles plaintext visibility and persists until toggled again |
| `fluentNumberBox` | `id`, `value: &mut F32`, `minValue = -1000000.0f32`, `maxValue = 1000000.0f32`, `step = 1.0f32`, `enabled = true` returning `Bool` | Numeric text field with increment and decrement spin buttons, range clamping, and keyboard stepping |
| `fluentAutoSuggestBox` | `id`, `query: &mut String`, `suggestions: &Buf<String>`, `selectedIndex: &mut I32`, `placeholder = ""`, `enabled = true` returning `Bool` | Text input paired with a suggestion popup overlay and keyboard list selection |
| `fluentComboBox` | `id`, `items: &Buf<String>`, `selectedIndex: &mut I32`, `placeholder = ""`, `enabled = true` returning `Bool` | Dropdown selector with scrollable popup list, keyboard open and arrow navigation, and light-dismiss |
| `fluentTextArea` / `fluentTextAreaDoc` | `id`, `text: &mut String` (or `document: &mut TextDocument`), `width = 320.0f32`, `height = 0.0f32`, `wrap = true`, `readOnly = false`, `enabled = true`, `placeholder = ""`, `header = ""`, `styleOverride: TextAreaStyle? = null` | Multi-line scrollable editor backed by `fluentTextAreaStyle` (`fluentTextArea` returns `Bool`; `fluentTextAreaDoc` returns `TextAreaResult`) |

## Navigation and containers

### Navigation shells and selectors (`src/navigation/`)

- **`fluentNavigationView`** takes `items: &Buf<FluentNavItem>`, `selectedIndex: &mut U32`, `paneOpen: &mut Bool`, `paneMode: FluentNavPaneMode? = null` (`Left`, `LeftCompact`, `Top`), `hideInlineToggle = false`, and a content callback. Build items with `fluentNavItem`, `fluentNavHeader`, and `fluentNavFooterItem`. For custom shell layouts (such as `examples/fluent_gallery`), `fluentNavPaneExpandedWidth`, `fluentNavPaneWidth`, and `fluentNavSidePane` (which returns `U32?` on item activation) expose the standalone side pane.
- **`fluentTitleBar`** (`title`, `subtitle`, `showBack`, `isMaximized: Bool? = null`, `onBack`) and **`fluentTitleBarShell`** (`title`, `canGoBack`, `appIcon`, `isMaximized: Bool? = null`, `onBack`, `onTogglePane`, custom content slot) draw a custom window title bar with caption controls wired to Cuju's `WindowActionKind`.
- **`fluentBreadcrumbBar`** (`items: &Buf<String>`, `clickedIndex: &mut I32`) renders clickable path segments with overflow clipping.
- **`fluentSegmented`** (`labels: &Buf<String>`, `selectedIndex: &mut U32`) and **`fluentSelectorBar`** / **`fluentSelectorBarItems`** (`FluentSelectorBarItem`) provide horizontal option strips with an active indicator pill and roving arrow-key navigation.
- **`fluentPersonPicture`** (`displayName`, `initials`, `size = 48.0f32`, `showRing`, `ringColor`, `backgroundColor`, `presence: FluentPresenceKind? = null`, `badgeCount = 0u32`) renders a circular avatar with extracted initials (`fluentPersonExtractInitials`), deterministic color (`fluentPersonAvatarColor`), and `FluentPresenceKind` badge (`None`, `Available`, `Away`, `Busy`, `Offline`).

### Tabs (`src/navigation/tabs/`)

- **`fluentTabView`** (`tabs: &Buf<String>`, `activeIndex: &mut U32`, `onCloseIndex: &mut I32`, `closable = false`, `content`) provides an index-based tab strip and content container.
- **`fluentKeyedTabView`** and **`fluentKeyedTabViewPanel`** (`items: &Buf<FluentKeyedTabItem>`, `selectedKey: String`, `tabWidth = 160.0f32`, `showAddButton = true`, `canReorder = true`, `canTearOut = false`, `tearOutThreshold = 40.0f32`) support stable string-keyed tabs, drag reordering, optional tear-out detection, keyboard tab switching, and return `FluentKeyedTabViewResult`.

### Pagers (`src/navigation/pager/`)

- **`fluentPipsPager`** (`pageCount`, `selectedIndex`, `maxVisiblePips = 5u32`, `orientation: FluentOrientation? = null`, `previousButtonVisibility`, `nextButtonVisibility` using `FluentPipsPagerButtonVisibility`: `Collapsed`, `Visible`, `VisibleOnPointerOver`) returns the next selected page index (`U32`).
- **`fluentPagerControl`** (`pageCount`, `selectedPageIndex`, `displayMode: FluentPagerControlDisplayMode? = null` (`Auto`, `ButtonPanel`, `ComboBox`, `NumberBox`), button visibility options via `FluentPagerControlButtonVisibility` (`Visible`, `HiddenOnEdge`, `Hidden`), `prefixText = "Page"`, `suffixText = ""`) returns the selected page index (`U32`).

### Containers (`src/navigation/containers/`)

| Control | Key parameters | Behavior |
| --- | --- | --- |
| `fluentExpander` | `id`, `header`, `expanded: &mut Bool`, `subtitle = ""`, `content` | Collapsible card with rotating chevron and disclosed content region |
| `fluentSettingsCard` | `id`, `title`, `description = ""`, `icon: FluentSystemIcon? = null`, `trailingWidth = 0.0f32`, `trailing` | Single-row desktop settings row that stacks cleanly on narrow viewports |
| `fluentSettingsExpander` / `fluentSettingsExpanderWithHeader` | `id`, `title`, `description = ""`, `icon: FluentSystemIcon? = null`, `initialExpanded = false`, `hasControlledExpanded = false`, `expanded = false`, `enabled = true`, required `headerRight` (`fluentSettingsExpanderWithHeader` only), `body` returning `Bool` | Expandable settings group supporting controlled or uncontrolled expansion; callers without a header action slot use `fluentSettingsExpander`, while `fluentSettingsExpanderWithHeader` requires `headerRight` for the trailing header action slot |
| `fluentSettingsExpanderItem` | `id`, `title`, `description = ""`, `showTopDivider = true`, `trailing` | Child settings row stacked inside `fluentSettingsExpander` with an optional 1px top divider and trailing control slot |
| `fluentCollapsiblePane` | `id`, `isOpen: &mut Bool`, `mode: FluentPaneDisplayMode`, `placeEnd = false`, `dimContent = true`, `paneWidth = 320.0f32`, `compactWidth = 48.0f32`, `pane`, `content` | Split pane supporting `FluentPaneDisplayMode` (`Overlay`, `Inline`, `CompactOverlay`, `CompactInline`) |
| `fluentSplitPanel` | `id`, `orientation: FluentOrientation? = null`, `initialRatio = 0.5f32`, `minFirst = 48.0f32`, `minSecond = 48.0f32`, `dividerSize = 8.0f32`, `ratio: F32? = null`, `first`, `second` | Resizable two-pane container; pass `ratio = Some(...)` for controlled sizing or `null` for uncontrolled pointer drag persistence |
| `fluentSplitView` | `id`, `paneWidthPixels: &mut F32`, `minPanePixels = 120.0f32`, `maxPanePixels = 320.0f32`, `pane`, `content` | Pixel-width resizable side pane with main content area |
| `fluentSeparator` | `id`, `vertical = false`, `width = 0.0f32`, `height = 0.0f32` | 1px divider line painted with `dividerStrokeDefault` (defaults to 1px in all themes, including High Contrast, unless `width` or `height` is overridden) |

## Feedback (`src/feedback/`)

Severity-colored feedback controls share `FluentSeverity` (`Informational`, `Success`, `Warning`, `Error`) and helpers `fluentSeverityAccentColor`, `fluentSeverityBackgroundColor`, and `fluentSeverityIcon`.

- **`fluentInfoBar`** and **`fluentInfoBarWithAction`** (`title`, `isOpen: &mut Bool`, `message = ""`, `severity`, `closable = true`, plus `actionText` and `onAction`) render dismissible inline status banners.
- **`fluentInfoBadge`** (`value = 0i32`, `severity`, `isDot = false`) draws a compact numeric or dot status badge.
- **`fluentTag`** (`label`, `closed: &mut Bool`, `accent = false`, `closable = false`) renders a pill tag with optional close button.
- **`fluentProgressBar`** (`progress = 0.0f32`, `indeterminate = false`, `severity: FluentSeverity? = null`, `label = ""`) and **`fluentProgressRing`** (`progress = 0.0f32`, `sizePixels = 0.0f32`, `indeterminate = false`, `label = ""`) display determinate or animated indeterminate progress (`severity = null` uses Accent fill; `Some(FluentSeverity.*)` uses the corresponding status color).
- **`fluentToast`** displays a single inline toast controlled by `visible: &mut Bool`. For managed notification queues, store `FluentToasts` (created with `fluentToastsNew()`, buffering pending action presses in `pressedIds: Buf<U32>`), push notifications with `toasts.show(...)` or `toasts.showWithAction(...)`, consume button presses with `toasts.takeAction(id)`, clear with `toasts.dismissAll()`, and render the overlay stack with **`fluentToastHost`** (`maxVisible = 4u32`, `width = 340.0f32`, `margin = 20.0f32`, `topInset = 0.0f32`).
- **`fluentToolTip`** renders a positioned tooltip relative to an explicit anchor rect; **`fluentToolTipFor`** (`anchorId: U64`, `text`, `side: OverlaySide? = null`, `openDelayMilliseconds = 500u32`) tracks hover and focus delay automatically, supports warm-up across adjacent tooltips, and dismisses on `Escape`.

## Overlays and menus (`src/overlays/`)

Overlays paint through Cuju's overlay layer (`beginOverlay` / `endOverlay`), handle light-dismiss and `Escape` closing, and isolate keyboard focus while open.

- **Menu items (`FluentMenuItem`, `FluentMenuItemKind`).** Construct items with `fluentMenuItem`, `fluentMenuCheckItem`, `fluentMenuRadioItem`, `fluentMenuHeader`, `fluentMenuSeparator`, and `fluentMenuAddSubmenu`. Map a `clickedIndex` back to its string ID with `fluentMenuClickedId(items, clickedIndex)`.
- **Command items (`FluentCommandItem`, `FluentCommandKind`).** Construct toolbar actions with `fluentCommandItem`, `fluentCommandToggle`, and `fluentCommandSeparator`.
- **`fluentFlyout`** (`anchorBounds`, `isOpen: &mut Bool`, `placement: OverlaySide? = null`, `lightDismiss = true`, `content`) anchors arbitrary content to a target rect.
- **`fluentMenuFlyout`** (`anchorBounds`, `items`, `isOpen: &mut Bool`, `clickedIndex: &mut I32`) renders a keyboard-navigable menu with submenus, check/radio indicators, and shortcut labels.
- **`fluentContextMenu`** (`x`, `y`, `items`, `isOpen: &mut Bool`, `clickedIndex: &mut I32`) opens a menu at caller-controlled coordinates and open state. **`fluentContextMenuFor`** (`targetId: U64`, `items`, `clickedIndex: &mut I32`) handles secondary click and keyboard context requests (`Shift+F10` and `KEY_CONTEXT_MENU`) on `targetId` automatically.
- **`fluentMenuBar`** (`titles`, `menus`, `openMenuIndex: &mut I32`, `clickedMenuIndex: &mut I32`, `clickedItemIndex: &mut I32`) renders a horizontal menu strip with hover switching and arrow-key navigation across top-level menus.
- **`fluentCommandBar`** (`items`, `clickedIndex: &mut I32`, `maxPrimary = 4u32`) moves excess primary commands and secondary commands into an overflow menu automatically. **`fluentCommandBarFlyout`** and **`fluentCommandBarFlyoutFor`** anchor floating command strips to a rect or widget ID.
- **`fluentTeachingTip`** (`title`, `anchorBounds`, `isOpen: &mut Bool`, `actionClicked: &mut Bool`, `subtitle = ""`, `actionLabel = ""`, `closeLabel = "Close"`, `lightDismiss = true`) wraps long text and keeps its card inside narrow viewports.
- **`fluentContentDialog`** (`title`, `isOpen: &mut Bool`, `result: &mut FluentDialogResult`, `primaryText = ""`, `secondaryText = ""`, `closeText = "Close"`, `primaryEnabled = true`, `defaultButton: FluentDialogResult? = null`, `body`) presents a centered modal dialog over a smoke scrim. It traps focus, invokes `defaultButton` on `Enter`, closes with `FluentDialogResult.Close` on `Escape`, and guards `Enter`/`Escape` while an IME preedit session is active inside a dialog text editor.

## Collections (`src/collections/`)

| Control | Key types and parameters | Behavior |
| --- | --- | --- |
| `fluentListView` | `items: &Buf<String>`, `selection: &mut SelectionModel`, `rowHeight = 36.0f32`, `viewportHeight = 200.0f32`, `multiSelect = false` returning `Bool` | Virtualized string list with single, multi, and extended selection, keyboard arrow navigation, and type-ahead search |
| `fluentTreeView` | `nodes: &Buf<TreeNode>` (`treeNode(id, label, parentIndex = null, depth = 0u32, hasChildren = false)`), `expandedIds: &mut Buf<U64>`, `selectedId: &mut U64?` returning `Bool` | Hierarchical expand and collapse tree (`null` when unselected) with keyboard navigation |
| `fluentTableView` | `columns: &Buf<TableColumn>` (`tableColumn`), `rows: &Buf<Buf<String>>`, `model: &mut TableModel` (`tableModelNew()`, `tableClearSelection`), `multiSelect = false`, `sortRows = true`, `rowsVersion: U64? = null` returning `Bool` | Virtualized table under a sticky header: clickable sortable headers (including numeric parsing), draggable column resize handles, horizontal and vertical scrolling, `Shift`/`Ctrl`/`Ctrl+A` multi-selection, and `Enter` or double-click row invocation reported in `model.invokedRow` |
| `fluentGridView` | `itemCount`, `viewportWidth`, `viewportHeight`, `selection: &mut SelectionModel`, `itemWidth = 160.0f32`, `itemHeight = 120.0f32`, `spacing = 8.0f32`, `itemBuilder` | Virtualized multi-column tile grid built on `fluentGridViewStyle` |
| `fluentLazyList` | `itemCount`, `viewportWidth`, `viewportHeight`, `state: &mut LazyListState`, `gap = 0.0f32`, `overscanPixels = 120.0f32`, `itemBuilder` | Variable-height virtualized list styled with `fluentLazyListStyle` |
| `fluentHierarchyList` | `nodes: &mut Buf<TreeNodeSpec>`, `viewportWidth`, `viewportHeight`, `state: &mut HierarchyListState`, `rowBuilder` | Custom-row virtualized hierarchy list styled with `fluentHierarchyListStyle` |
| `fluentAnnotatedScrollBar` | `labels: &Buf<FluentAnnotatedScrollBarLabel>`, `scrollOffset`, `maxOffset`, `viewportHeight` returning `FluentAnnotatedScrollBarResult` | Section-labeled vertical scrollbar with pointer scrubbing and detail callout |
| `fluentSemanticZoom` | `id`, `isZoomedIn: Bool`, `showToggleButton = true`, `zoomedInBody`, `zoomedOutBody` returning `FluentSemanticZoomResult` | Switches between custom zoomed-in and zoomed-out views with a floating toggle button and keyboard or `Ctrl+Wheel` zoom shortcuts |
| `fluentSemanticZoomWithGroups` | `id`, `groups: &Buf<FluentSemanticZoomGroup>`, `isZoomedIn: Bool`, `activeGroupIndex = -1i32`, `tileColumns = 3u32`, `tileHeight = 72.0f32`, `zoomedInBody` returning `FluentSemanticZoomResult` | Combines a custom zoomed-in view with the built-in zoomed-out group tile grid (`fluentSemanticZoomGroupTiles`, `fluentSemanticZoomGroupHeader`); clicking a tile zooms back in and reports the selected group |

## Pickers (`src/pickers/`)

- **Date math and pickers.** `FluentDate` comes with `fluentIsLeapYear`, `fluentDaysInMonth`, `fluentDateDayOfWeek`, `fluentDateNormalize`, `fluentDateCompare`, `fluentDateClamp`, `fluentDateToSerial`, `fluentDateFromSerial`, `fluentDateAddDays`, `fluentDateFormat`, and `fluentDateFormatIso`.
    - **`fluentCalendarView`** (`selected: FluentDate`, `today = null`, `minDate = null`, `maxDate = null`, `inFlyout = false`) renders an interactive Month, Year, and Decade (`FluentCalendarMode`) calendar and returns the updated `FluentDate`.
    - **`fluentCalendarDatePicker`** (`value: FluentDate? = null`, `header = ""`, `placeholder = "Pick a date"`, `isoFormat = false`, `today = null`, `minDate = null`, `maxDate = null`) opens `fluentCalendarView` inside a flyout and returns `FluentDate?` (`null` displays `placeholder`).
    - **`fluentDatePicker`** (`value: FluentDate`, `header = ""`, `minYear = 1900i32`, `maxYear = 2100i32`) uses three-column flyout selectors for month, day, and year.
- **Time math and picker.** `FluentTime` comes with `fluentTimeNormalize`, `fluentTimeHour12`, `fluentTimeIsPm`, `fluentTimeFrom12h`, and `fluentTimeFormat`. **`fluentTimePicker`** (`value: FluentTime`, `header = ""`, `use24HourClock = false`, `minuteIncrement = 1i32`) opens column selectors for hour, minute, and AM/PM.
- **Color math and picker.** `FluentHsv`, `fluentHsvToRgba8`, `fluentRgba8ToHsv`, `fluentRgba8ToHex`, and `fluentHexToRgba8` back **`fluentColorPicker`** (`rgba8: U32`, `isAlphaEnabled = true`, `showHex = true`, `showChannels = true`, `showSwatches = true`), which returns the selected `U32` RGBA8 color.

## Composites (`src/composites/`)

- **`fluentToggleSplitButton`** (`id`, `label`, `checked: Bool`, `items: &Buf<FluentMenuItem>`, `enabled = true`, `loading = false`) composes `fluentToggleSplitButtonWithMenu` from `src/inputs/` with `fluentMenuFlyout` from `src/overlays/`. It returns `FluentToggleSplitButtonResult(checked, toggled, isOpen, selectedIndex, selectedItemId)` while keeping `src/inputs/` decoupled from `src/overlays/`.

## Combined usage example

```clever
impl Ui {
  fun componentsDemo(
    &mut this,
    name: &mut String,
    infoOpen: &mut Bool,
    dialogOpen: &mut Bool,
    dialogResult: &mut FluentDialogResult,
    date: &mut FluentDate?,
    tableModel: &mut TableModel,
    toasts: &mut FluentToasts
  ) {
    val nameEdited =
      fluentTextBox("user.name", name, placeholder = "Enter display name", width = 260.0f32)

    fluentInfoBar(
      "banner",
      "Ready",
      infoOpen,
      message = "All validation checks passed.",
      severity = FluentSeverity.Success
    )

    val openedDialog = fluentButton("open.dialog", "Confirm action", kind = FluentButtonKind.Accent) {
      dialogOpen = true
    }

    fluentContentDialog(
      "confirm",
      "Apply changes?",
      dialogOpen,
      dialogResult,
      primaryText = "Apply",
      closeText = "Cancel",
      defaultButton = FluentDialogResult.Primary
    ) {
      fluentTextBlock("confirm.body", "This updates the current workspace settings.")
    }

    date = fluentCalendarDatePicker(
      "due.date",
      date,
      header = "Due date",
      isoFormat = true
    )

    var columns = Buf<TableColumn>()
    columns.push(tableColumn("name", "Package", widthPixels = 160.0f32))
    columns.push(tableColumn("files", "Files", widthPixels = 80.0f32, numeric = true))
    var rows = Buf<Buf<String>>()
    var row0 = Buf<String>()
    row0.push("theming")
    row0.push("17")
    rows.push(row0)
    val tableChanged = fluentTableView("pkg.table", columns, rows, tableModel, multiSelect = true)

    fluentToastHost("toasts", toasts)
    if (nameEdited || openedDialog || tableChanged) {
      markChanged()
    }
  }
}
```
