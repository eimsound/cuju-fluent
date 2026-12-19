# Third-Party Notices

`cuju-fluent`'s own code is licensed under the MIT License ([`LICENSE`](LICENSE)). This file lists
the material in, or built into, `cuju-fluent` that is not `cuju-fluent`'s own, under the license
that material carries. Nothing here relicenses third-party material under the MIT License.

This file is an inventory maintained by the project maintainers. It is not legal advice. Where
upstream revision provenance was not recorded at the time of authoring, the entry says so instead
of guessing.

There are two ways `cuju-fluent` is distributed, and they carry different material:

- **Source** (this repository). Sections 1 and 2 apply.
- **Binaries / compiled applications** (applications compiled from `cuju-fluent`, `examples/fluent_gallery`,
  and sibling Clever packages). These also compile in code from dependencies and the CleverLang
  standard library/runtime. Section 3 lists them and how to gather their notices.

## 1. Third-party material in this repository

### 1.1 Code and gallery samples ported or adapted from Fuju (Apache License 2.0)

A cross-language provenance audit of all tracked files in `cuju-fluent` (`src/`, `tests/`,
`examples/fluent_gallery/`, `.agents/docs/`, `README.md`) against Fuju (<https://github.com/eimsound/Fuju>,
checked at commit `98ecbcf`; Fuju's `NOTICE` reads "Fuju / Copyright 2026 Tryanks") identified 81
files total — 3 library files in `src/` and 78 gallery files in `examples/fluent_gallery/src/` —
containing Clever
functions, sample prose, descriptions, keywords, datasets, or sample-generation logic ported or
adapted from Fuju's C# sources. The upstream Fuju revision they were originally taken from was not
recorded; all comparisons below were observed against Fuju commit `98ecbcf`.

These ported/adapted portions are modified Apache-2.0 material
([`LICENSES/Apache-2.0.txt`](LICENSES/Apache-2.0.txt); Fuju's `NOTICE` is reproduced in
[`NOTICE`](NOTICE)) and remain under Apache-2.0. Each file below carries an
`SPDX-License-Identifier: MIT AND Apache-2.0` header with a `SOURCE NOTICE` naming its Apache-2.0
portions; the remaining `cuju-fluent`-written code in each file is offered under the MIT License.

#### Library modules (`src/`, 3 files)

| File | Ported / adapted portions | Upstream in Fuju (observed at `98ecbcf`) |
|---|---|---|
| `src/theming/chrome.clvr` | Circular/pill elevation guard (`fluentIsCircularShape`: `topLeft + bottomLeft >= height - 1 && topRight + bottomRight >= height - 1`), inside-border background deflation (`fluentPaintDeflatedFill`), and curved split-stroke border planning & single-quad same-color fast path (`fluentPlanBorder`, `fluentPaintInsideBorder`, `fluentPaintOuterBorder`, `fluentPaintElevationSurfaceEdges`, `fluentPaintElevationSurface`) | `StylePainter` (`IsCircularShape`, `DeflateInsideBorder`, `SplitStroke`, `PaintDecoration`, `PaintBackground`, `PaintBorder`) in `src/Fuju/Styling/StylePainter.cs` |
| `src/navigation/nav_pill.clvr` | Stretch-then-shrink navigation selection pill motion (`NAV_PILL_LEAD_MS = 167`, `NAV_PILL_TRAIL_MS = 333`, `navPillEvalLead` `cubicBezier(0,0,0,1)`, `navPillEvalTrail` `cubicBezier(0.25,0,0,1)`), motion state fields in `NavPillState`, scroll-adjusted live range (`navPillEvalLiveRange`), and mid-flight retargeting / crossing-separator viewport clamping / `< 0.5px` snap threshold / lead-trail direction swap (`navPillDeparture`, `navPillDepart`, `navStepPill`) | `NavigationViewNode` (`LeadingMotion`, `TrailingMotion`, `SyncPillAfterLayout`, `TryGetLivePillRange`, `DrawPill`) in `src/Fuju.Fluent/Controls/NavigationView.cs` |
| `src/navigation/person_picture.clvr` | Display-name initials extractor (`fluentPersonExtractInitials`: trim whitespace, scan forward to first whitespace, scan backward from end for last word, emit up to two uppercased initials) | `PersonPictureNode.ExtractInitials` in `src/Fuju.Fluent/Controls/PersonPicture.cs` |

#### Interactive Fluent 2 Gallery (`examples/fluent_gallery/src/`, 78 files)

| File | Ported / adapted portions | Upstream in Fuju (observed at `98ecbcf`) |
|---|---|---|
| `examples/fluent_gallery/src/model/groups.clvr` | 15-group navigation taxonomy order (`GalleryGroup`, omitting Fuju's `Async` group) and group display titles (`galleryGroupTitle`) | `PageGroup` (16 groups including `Async`), `Groups.Title` in `samples/Gallery/Gallery/Infrastructure/Pages.cs` |
| `examples/fluent_gallery/src/model/media_list_state.clvr` | 15-node default outline hierarchy (`mlDefaultHierarchyNodes`) | `ListPage.Outline` in `samples/Gallery/Gallery/Pages/Collections/ListPage.cs` |
| `examples/fluent_gallery/src/model/registry_controls.clvr` | Page titles, descriptions, and search keywords for Overview, Basic input, Text, Collections, Navigation, Status, and Overlays | `[GalleryPage]` metadata in `samples/Gallery/Gallery/Pages/{Overview,BasicInput,Text,Collections,Navigation,Status,Overlays}/*.cs` |
| `examples/fluent_gallery/src/model/registry_surfaces.clvr` | Page titles, descriptions, and search keywords for Media, Layout, Styling, and Motion | `[GalleryPage]` metadata in `samples/Gallery/Gallery/Pages/{Media,Layout,Styling,Motion}/*.cs` |
| `examples/fluent_gallery/src/model/registry_platform.clvr` | Page titles, descriptions, and search keywords for Windows, Desktop, Accessibility, and Settings | `[GalleryPage]` metadata in `samples/Gallery/Gallery/Pages/{Windows,Desktop,Accessibility,Settings}/*.cs` |
| `examples/fluent_gallery/src/model/state.clvr` | Initial gallery sample strings (`textReadOnly`, `homeLastCommand`, `menuLastCommand`) and default expanded tree state (`galleryDefaultTreeExpanded`) | `TextFieldPage.cs`, `HomePage.cs`, `MenusPage.cs`, `TreeViewPage.cs` in `samples/Gallery/Gallery/Pages/` |
| `examples/fluent_gallery/src/model/text_advanced_state.clvr` | Sample documents, prose, and token-streaming helpers (`taLogSample`, `taLargeTemplate`, `taRevealBaseText`, `taRevealUnitsText`, `taRevealStyledText`, `taStreamInitDoc`, `taStreamReply`, `taStreamWordCount`, `taStreamAppendToken`, initial `textAreaBoundNotes`/`textAreaSharedDocument`/`emojiFieldText`) | `TextAreaPage.cs`, `EmojiPage.cs`, `StreamingTextPage.cs`, `RevealPage.cs` in `samples/Gallery/Gallery/Pages/Text/` |
| `examples/fluent_gallery/src/model/desktop_state.clvr` | Default task cards (`daDefaultTasks`), initial drop/source status strings, and initial sample notes | `DragDropPage.cs`, `FilePickersPage.cs` in `samples/Gallery/Gallery/Pages/Desktop/` |
| `examples/fluent_gallery/src/pages/home.clvr` | Overview showcase sections, sample control labels, flavour/track option lists, expander prose, and status strings | `HomePage` in `samples/Gallery/Gallery/Pages/Overview/HomePage.cs` |
| `examples/fluent_gallery/src/pages/settings.clvr` | Settings section headings, option labels, and descriptions (`Appearance`, `Behaviour`, theme/accent/direction/motion/scrollbar options, reset and quit actions) | `SettingsPage` in `samples/Gallery/Gallery/Pages/Settings/SettingsPage.cs` |
| `examples/fluent_gallery/src/pages/accessibility/basics.clvr` | Accessibility demo card titles, descriptions, screen-reader notes, live-region copy, order summary sample text, and rating/hidden-decoration examples | `AccessibilityPage` in `samples/Gallery/Gallery/Pages/Accessibility/AccessibilityPage.cs` |
| `examples/fluent_gallery/src/pages/accessibility/keyboard.clvr` | Focus-visual, custom focusable node, Tab-order, shortcut (`Ctrl+B`/`F5`), and key-log card titles, descriptions, and labels | `KeyboardPage` in `samples/Gallery/Gallery/Pages/Accessibility/KeyboardPage.cs` |
| `examples/fluent_gallery/src/pages/accessibility/keyboard_scope.clvr` | Focus-scope card description, button labels, and test IDs | `KeyboardPage` (`Scope`) in `samples/Gallery/Gallery/Pages/Accessibility/KeyboardPage.cs` |
| `examples/fluent_gallery/src/pages/accessibility/pointer.clvr` | Cursor catalogue, drag/scroll/double-click/context-menu/pointer-events card titles, descriptions, prompts, and status labels | `PointerPage` in `samples/Gallery/Gallery/Pages/Accessibility/PointerPage.cs` |
| `examples/fluent_gallery/src/pages/accessibility/semantic_tree.clvr` | Semantic tree inspector card labels, filter placeholder, descriptions, and test IDs | `SemanticTreePage` in `samples/Gallery/Gallery/Pages/Accessibility/SemanticTreePage.cs` |
| `examples/fluent_gallery/src/pages/basic_input/buttons.clvr` | Button showcase card titles, descriptions, and sample button/menu labels | `ButtonsPage` in `samples/Gallery/Gallery/Pages/BasicInput/ButtonsPage.cs` (and split-button paste label from `HomePage.cs`) |
| `examples/fluent_gallery/src/pages/basic_input/check_box.clvr` | Two-state, three-state, indeterminate parent/children, and disabled check-box card titles, descriptions, and labels | `CheckBoxPage` in `samples/Gallery/Gallery/Pages/BasicInput/CheckBoxPage.cs` |
| `examples/fluent_gallery/src/pages/basic_input/radio.clvr` | Radio-group card titles, descriptions, option sets, and test IDs | `RadioPage` in `samples/Gallery/Gallery/Pages/BasicInput/RadioPage.cs` |
| `examples/fluent_gallery/src/pages/basic_input/slider.clvr` | Slider card titles, descriptions, tick-mark notes, and labels | `SliderPage` in `samples/Gallery/Gallery/Pages/BasicInput/SliderPage.cs` |
| `examples/fluent_gallery/src/pages/basic_input/toggle_switch.clvr` | Toggle-switch card titles, descriptions, Wi-Fi and dark-preview labels, and disabled examples | `ToggleSwitchPage` in `samples/Gallery/Gallery/Pages/BasicInput/ToggleSwitchPage.cs` |
| `examples/fluent_gallery/src/pages/collections/annotated_scroll_bar.clvr` | Alphabetical contacts and milestone sections card titles, descriptions, section labels, and contact sample data | `AnnotatedScrollBarPage` in `samples/Gallery/Gallery/Pages/Collections/AnnotatedScrollBarPage.cs` |
| `examples/fluent_gallery/src/pages/collections/list_changes.clvr` | Prepend/remove-while-scrolled and 1,000,000 fixed-height rows card titles, descriptions, and button/row labels | `ListPage` (`Messages`, `FixedRows`) in `samples/Gallery/Gallery/Pages/Collections/ListPage.cs` |
| `examples/fluent_gallery/src/pages/collections/list_hierarchy.clvr` | Outline hierarchy sample items and card labels | `ListPage` (`Outline`) in `samples/Gallery/Gallery/Pages/Collections/ListPage.cs` |
| `examples/fluent_gallery/src/pages/collections/list_lazy.clvr` | 100,000-item variable-height list card title, description, and item copy | `ListPage` (`HundredThousand`) in `samples/Gallery/Gallery/Pages/Collections/ListPage.cs` |
| `examples/fluent_gallery/src/pages/collections/list_view.clvr` | Track and artist sample dataset, selection/invocation card title, descriptions, and action labels | `ListViewPage` (`SelectionAndInvoke`) in `samples/Gallery/Gallery/Pages/Collections/ListViewPage.cs` |
| `examples/fluent_gallery/src/pages/collections/list_view_reorder.clvr` | Release-checklist sample dataset, reorder card title, and labels | `ListViewPage` (`ReorderableQueue`) in `samples/Gallery/Gallery/Pages/Collections/ListViewPage.cs` |
| `examples/fluent_gallery/src/pages/collections/semantic_zoom.clvr` | Grouped town directory dataset, card title, and zoom-navigation description | `SemanticZoomPage` in `samples/Gallery/Gallery/Pages/Collections/SemanticZoomPage.cs` |
| `examples/fluent_gallery/src/pages/collections/table_view.clvr` | 12-customer and 12-city sample tables (`tcCustomerName`, `tcCityName`), deterministic order generator (`TcOrder`, `tcOrders`, `tcDate`), card titles/descriptions, column headers, and status strings | `TableViewPage` (`Order`, `Orders`, `SortedTable`, `WideTable`, `ApplicationSort`) in `samples/Gallery/Gallery/Pages/Collections/TableViewPage.cs` |
| `examples/fluent_gallery/src/pages/collections/tree_view.clvr` | Folder tree sample structure, static/bound/async-load card titles, descriptions, and status strings | `TreeViewPage` in `samples/Gallery/Gallery/Pages/Collections/TreeViewPage.cs` |
| `examples/fluent_gallery/src/pages/desktop/drag_drop.clvr` | Drop-target and drag-source card copy, sample link (`Fluent UI System Icons`), and drag status strings | `DragDropPage` in `samples/Gallery/Gallery/Pages/Desktop/DragDropPage.cs` |
| `examples/fluent_gallery/src/pages/desktop/file_pickers.clvr` | File-picker card titles/descriptions, dialog/button labels, and test IDs | `FilePickersPage` in `samples/Gallery/Gallery/Pages/Desktop/FilePickersPage.cs` |
| `examples/fluent_gallery/src/pages/layout/absolute.clvr` | Absolute-coordinates, z-order bring-to-front button labels, and edge-pinning card titles | `AbsolutePage` in `samples/Gallery/Gallery/Pages/Layout/AbsolutePage.cs` |
| `examples/fluent_gallery/src/pages/layout/direction.clvr` | Side-by-side LTR/RTL and paragraph-direction card titles, descriptions, and multilingual text samples | `DirectionPage` in `samples/Gallery/Gallery/Pages/Layout/DirectionPage.cs` |
| `examples/fluent_gallery/src/pages/layout/grid.clvr` | Grid tracks, form, size limits, and per-axis gaps card titles, descriptions, and labels | `GridPage` in `samples/Gallery/Gallery/Pages/Layout/GridPage.cs` |
| `examples/fluent_gallery/src/pages/layout/relative_panel.clvr` | Anchored toolbar and sibling-relationships card titles, descriptions, and labels | `RelativePanelPage` in `samples/Gallery/Gallery/Pages/Layout/RelativePanelPage.cs` |
| `examples/fluent_gallery/src/pages/layout/scroll_view.clvr` | Vertical, both-axes, nested, programmatic-scroll, events, and zoom card titles, descriptions, and labels | `ScrollViewPage` in `samples/Gallery/Gallery/Pages/Layout/ScrollViewPage.cs` |
| `examples/fluent_gallery/src/pages/layout/sizing.clvr` | Min/max limits, fixed-size, and aspect-ratio card titles, descriptions, and wrapping sample sentence | `SizingPage` in `samples/Gallery/Gallery/Pages/Layout/SizingPage.cs` |
| `examples/fluent_gallery/src/pages/layout/stacks.clvr` | Row/Column, alignment, justification, grow, and Stack card titles, descriptions, and labels | `StacksPage` in `samples/Gallery/Gallery/Pages/Layout/StacksPage.cs` |
| `examples/fluent_gallery/src/pages/layout/viewbox.clvr` | Stretch modes, stretch directions, and interactive scaling card titles and descriptions | `ViewboxPage` in `samples/Gallery/Gallery/Pages/Layout/ViewboxPage.cs` |
| `examples/fluent_gallery/src/pages/layout/wrap.clvr` | Wrapping tags, justified lines, and line-gap card titles, descriptions, and sample tag list | `WrapPage` in `samples/Gallery/Gallery/Pages/Layout/WrapPage.cs` |
| `examples/fluent_gallery/src/pages/media/icons.clvr` | Icon browser, sizes/styles, colours, and RTL-mirroring card titles, descriptions, and sample labels | `IconsPage` in `samples/Gallery/Gallery/Pages/Media/IconsPage.cs` |
| `examples/fluent_gallery/src/pages/media/paths.clvr` | Heart and pointer SVG path data (`pathsHeart`: `"M12 21.35..."`, `pathsPointer`: `"M2 8h9l-4-4..."`), `pathsCommandsCard` `Lines`/`Quadratic`/`Arcs` path coordinates, and `pathsFillRulesCard` concentric circle geometry (radii 22 and 12 in a 48×48 box scaled to 64×64) | `PathsPage` (`Parsed`, `Built`, `FillRules`, `Mirrored`) in `samples/Gallery/Gallery/Pages/Media/PathsPage.cs` |
| `examples/fluent_gallery/src/pages/media/paths_chart.clvr` | 17-point chart series formula (`PATHS_CHART_POINTS = 17`, `pathsChartValue`: `0.5 + 0.35 * sin((i + phase) * 0.6) + 0.1 * cos(i * 1.7)`), grid labels (`100 - line * 25`), area fill (`41/255` ≈ `0.16` alpha), 2 px stroke, every-4th-point 3.5 px dots, and `0..10` step `0.1` phase slider (`pathsChartPoints`, `pathsChartArea`, `pathsChartCanvas`, `pathsChartLabels`, `pathsChartCard`) | `PathsPage.Chart` (`ValueAt`, `Draw`, `Build`) in `samples/Gallery/Gallery/Pages/Media/PathsPage.cs` |
| `examples/fluent_gallery/src/pages/motion/animated.clvr` | Animated colour, size/corner-radii, and sequence card titles, descriptions, and labels | `AnimatedPage` in `samples/Gallery/Gallery/Pages/Motion/AnimatedPage.cs` |
| `examples/fluent_gallery/src/pages/motion/enter_exit.clvr` | Show/hide, list stagger, dynamic steps, and per-property timing card titles, descriptions, and labels | `EnterExitPage` in `samples/Gallery/Gallery/Pages/Motion/EnterExitPage.cs` |
| `examples/fluent_gallery/src/pages/motion/transitions.clvr` | Duration tokens, easings/springs, and opacity/scale/colour card titles, descriptions, and curve labels | `TransitionsPage` in `samples/Gallery/Gallery/Pages/Motion/TransitionsPage.cs` |
| `examples/fluent_gallery/src/pages/navigation/context_menus.clvr` | Context-menu card titles, descriptions, menu items, and status labels | `MenusPage` (`ContextArea`) in `samples/Gallery/Gallery/Pages/Navigation/MenusPage.cs` |
| `examples/fluent_gallery/src/pages/navigation/expander.clvr` | Own-state, bound-state accordion, and nested-expander card titles, descriptions, and sample copy | `ExpanderPage` in `samples/Gallery/Gallery/Pages/Navigation/ExpanderPage.cs` |
| `examples/fluent_gallery/src/pages/navigation/menus.clvr` | Button-menu and check/radio-items-under-headers card titles, descriptions, menu items, and status labels | `MenusPage` (`ButtonMenu`, `ViewMenu`) in `samples/Gallery/Gallery/Pages/Navigation/MenusPage.cs` |
| `examples/fluent_gallery/src/pages/navigation/pager_control.clvr` | Display-modes and button-visibility card titles, descriptions, and labels | `PagerControlPage` in `samples/Gallery/Gallery/Pages/Navigation/PagerControlPage.cs` |
| `examples/fluent_gallery/src/pages/navigation/selector_bar.clvr` | Switching-views and icons/disabled-state card titles, descriptions, and item labels | `SelectorBarPage` in `samples/Gallery/Gallery/Pages/Navigation/SelectorBarPage.cs` |
| `examples/fluent_gallery/src/pages/navigation/separator.clvr` | Horizontal and vertical separator card titles, sample account/diagnostics copy, and labels | `SeparatorPage` in `samples/Gallery/Gallery/Pages/Navigation/SeparatorPage.cs` |
| `examples/fluent_gallery/src/pages/navigation/split_panel.clvr` | Horizontal, vertical, and bound-position split-panel card titles, descriptions, and pane copy | `SplitPanelPage` in `samples/Gallery/Gallery/Pages/Navigation/SplitPanelPage.cs` |
| `examples/fluent_gallery/src/pages/navigation/split_view.clvr` | Interactive split-view card title, descriptions, mode/placement labels, and pane text | `SplitViewPage` in `samples/Gallery/Gallery/Pages/Navigation/SplitViewPage.cs` |
| `examples/fluent_gallery/src/pages/navigation/tab_view.clvr` | Fixed, keyed, and overflow tab-view card titles, descriptions, and sample tab content | `TabViewPage` in `samples/Gallery/Gallery/Pages/Navigation/TabViewPage.cs` |
| `examples/fluent_gallery/src/pages/overlays/combo_box.clvr` | Strings, typed, placeholder/disabled, and long-list card titles, descriptions, and sample items | `ComboBoxPage` in `samples/Gallery/Gallery/Pages/Overlays/ComboBoxPage.cs` (and city list from `TableViewPage.cs`) |
| `examples/fluent_gallery/src/pages/overlays/command_bar_flyout.clvr` | Standard and context `CommandBarFlyout` card titles, descriptions, and command/context labels | `CommandBarFlyoutPage` in `samples/Gallery/Gallery/Pages/Overlays/CommandBarFlyoutPage.cs` and `MenusPage.cs` |
| `examples/fluent_gallery/src/pages/overlays/dialog.clvr` | Shorthand delete dialog and conditional update-install dialog card titles, descriptions, and dialog copy | `DialogPage` in `samples/Gallery/Gallery/Pages/Overlays/DialogPage.cs` |
| `examples/fluent_gallery/src/pages/overlays/flyout.clvr` | Cart-confirmation flyout, placements, and form flyout card titles, descriptions, and labels | `FlyoutPage` in `samples/Gallery/Gallery/Pages/Overlays/FlyoutPage.cs` |
| `examples/fluent_gallery/src/pages/overlays/popups.clvr` | Placement, light-dismissal, and anchor-rectangle/pointer-offset popup card titles, descriptions, and labels | `PopupsPage` in `samples/Gallery/Gallery/Pages/Overlays/PopupsPage.cs` |
| `examples/fluent_gallery/src/pages/status/info_bar.clvr` | Severities, closable-with-action, and long-message card titles, descriptions, and status messages | `InfoBarPage` in `samples/Gallery/Gallery/Pages/Status/InfoBarPage.cs` |
| `examples/fluent_gallery/src/pages/status/progress.clvr` | Determinate, indeterminate, and paused/error progress card titles and descriptions | `ProgressPage` in `samples/Gallery/Gallery/Pages/Status/ProgressPage.cs` |
| `examples/fluent_gallery/src/pages/status/toast.clvr` | Severities and durations toast card titles, labels, and toast messages | `ToastPage` in `samples/Gallery/Gallery/Pages/Status/ToastPage.cs` and `InfoBarPage.cs` |
| `examples/fluent_gallery/src/pages/status/tooltip.clvr` | Text-tooltips card title and long-wrapping tooltip sample copy | `ToolTipPage` (`TextTips`) in `samples/Gallery/Gallery/Pages/Status/ToolTipPage.cs` |
| `examples/fluent_gallery/src/pages/styling/control_family.clvr` | Filter-chips card title, description, chip labels, and status copy | `ControlFamilyPage` in `samples/Gallery/Gallery/Pages/Styling/ControlFamilyPage.cs` |
| `examples/fluent_gallery/src/pages/styling/state_styles.clvr` | State-layers, shared-style, dynamic-style, and paint-only-effects card titles, descriptions, and labels | `StateStylesPage` in `samples/Gallery/Gallery/Pages/Styling/StateStylesPage.cs` |
| `examples/fluent_gallery/src/pages/styling/themes.clvr` | Theme-per-subtree, derived-theme, and accent-colours card titles, descriptions, and labels | `ThemesPage` in `samples/Gallery/Gallery/Pages/Styling/ThemesPage.cs` |
| `examples/fluent_gallery/src/pages/styling/tokens.clvr` | Colour-tokens, type-ramp, metrics, and elevation card titles, descriptions, and labels | `TokensPage` in `samples/Gallery/Gallery/Pages/Styling/TokensPage.cs` |
| `examples/fluent_gallery/src/pages/text/area.clvr` | Bound, shared-`TextDocument`, read-only/unwrapped, and 100,000-line text-area card titles, descriptions, and labels | `TextAreaPage` in `samples/Gallery/Gallery/Pages/Text/TextAreaPage.cs` |
| `examples/fluent_gallery/src/pages/text/emoji.clvr` | Opening system emoji font note, sample emoji/skin-tone/ZWJ/flag/keycap strings, Windows Segoe UI Emoji flags note, presentation-selector rows (`Heart`, `Smiling face`, `Aeroplane`, `Sun`, `Copyright`), running-text/selection/truncation prose (`InText`), text-field editing card (`InField`), size ramp (`12..64 px`), and opacity sample lines (`Faded`) | `EmojiPage` (`Build`, `Single`, `SkinTones`, `Sequences`, `Flags`, `Keycaps`, `Presentation`, `InText`, `InField`, `Sizes`, `Faded`) in `samples/Gallery/Gallery/Pages/Text/EmojiPage.cs` |
| `examples/fluent_gallery/src/pages/text/field.clvr` | Bound, decorated, states, validation, password, and IME text-field card titles, descriptions, and sample copy | `TextFieldPage` in `samples/Gallery/Gallery/Pages/Text/TextFieldPage.cs` |
| `examples/fluent_gallery/src/pages/text/inline_content.clvr` | Inline-code, RTL highlights, inline-objects, and alignments card titles, descriptions, and inline sample prose | `InlineContentPage` in `samples/Gallery/Gallery/Pages/Text/InlineContentPage.cs` |
| `examples/fluent_gallery/src/pages/text/reveal.clvr` | Streamed-text, word/line units, and styled/link/emoji reveal card titles, descriptions, and sample spans | `RevealPage` in `samples/Gallery/Gallery/Pages/Text/RevealPage.cs` |
| `examples/fluent_gallery/src/pages/text/selection_area.clvr` | Article, nested-quotation, joined-area, non-text-participant (`Swatches`), and Markdown-list (`Steps`) card titles, descriptions, and sample prose | `SelectionAreaPage` (`Article`, `Nested`, `Joined`, `Swatches`, `Steps`) in `samples/Gallery/Gallery/Pages/Text/SelectionAreaPage.cs` |
| `examples/fluent_gallery/src/pages/text/selection_list.clvr` | 500-message virtual-list conversation generator (`SELECTION_CONVERSATION_COUNT`, `selConvAuthor`, `selConvSentence`, `selConvParagraphCount`, `selConvParagraph`, `selConvTranscript`), sample author/sentence datasets, and card copy | `SelectionAreaPage` (`Conversation`) in `samples/Gallery/Gallery/Pages/Text/SelectionAreaPage.cs` |
| `examples/fluent_gallery/src/pages/text/smoke_behaviors.clvr` | Test assertions repeating sample text fixtures (`"Shopping\n- bread\n- milk"`, `"Press Save to keep your changes, or Undo them. This build is preview."`, `"Why do leaves change colour in autumn?"`) | `TextAreaPage.cs`, `InlineContentPage.cs`, `StreamingTextPage.cs` in `samples/Gallery/Gallery/Pages/Text/` |
| `examples/fluent_gallery/src/pages/text/streaming.clvr` | Streamed-answer card title, descriptions, and controls | `StreamingTextPage` in `samples/Gallery/Gallery/Pages/Text/StreamingTextPage.cs` |
| `examples/fluent_gallery/src/pages/text/typography.clvr` | Type-ramp, weights, wrapping, rich-text, selectable-text (`"Select this paragraph..."`, `"Error code 0x80070005..."`), and multilingual script/direction sample lines and card descriptions | `TextPage` (`TypeRamp`, `Weights`, `Wrapping`, `RichText`, `SelectableText`, `Scripts`) in `samples/Gallery/Gallery/Pages/Text/TextPage.cs` |

### 1.2 WinUI 3 / Fluent 2 design values (MIT License, Microsoft), included as a precaution

| Files | `src/theming/palettes.clvr`: Light and Dark semantic color values (`fluentColorsLight`, `fluentColorsDark`), Windows 11 High Contrast Aquatic default colors (`FLUENT_HC_*`), and Fluent UI v9 brand-surface role notes. `src/theming/pure.clvr`: corner radii (`FLUENT_RADIUS_CONTROL = 4`, `FLUENT_RADIUS_OVERLAY = 8`, `FLUENT_RADIUS_CARD = 8`), focus and stroke thicknesses (`FLUENT_FOCUS_OUTER_PX = 2`, `FLUENT_FOCUS_INNER_PX = 1`, `FLUENT_FOCUS_MARGIN_PX = 3`, `FLUENT_STROKE_WIDTH_PX = 1`), motion durations (`83`, `167`, `250`, `333` ms) and cubic-bezier curves, default Windows 11 blue 7-shade accent palette (`fluentDefaultAccentPalette`: `#99EBFF`, `#4CC2FF`, `#0091F8`, `#0078D4`, `#0067C0`, `#003E92`, `#001A68`), 8-step typography ramp (`fluentTypeFontSize*`, `fluentTypeLineHeight*`, `fluentTypeFontWeight*`), elevation shadow metrics (`fluentElevationMetrics`: depths 8/16/32/128, `offsetY` 2/4/8/32, `blurRadius` 5/9/17/65, byte opacities 25/35/48 light and 66/94 dark), and material opacity/blur parameters (`fluentMaterialMetrics`). `src/theming/recipes.clvr`: Acrylic (`#FCFCFC` light / `#2C2C2C` dark) and MicaAlt (`#DADADA` light / `#0A0A0A` dark) base tint colors. `src/pickers/color_picker_parts.clvr`: transparency checkerboard contrast colors (`#FFFFFF`/`#E6E6E6` light, `#2D2D2D`/`#1E1E1E` dark). `src/navigation/title_bar_caption.clvr`: close caption button hover (`#C42B1C`) and pressed (`#B32719`) colors. `.agents/docs/FLUENT2_DESIGN_SPEC.md`: visual token specification tables. |
|---|---|
| Upstream | `microsoft-ui-xaml` (WinUI 3 theme resources), <https://github.com/microsoft/microsoft-ui-xaml>, and Fluent UI React v9 (`microsoft/fluentui`, <https://github.com/microsoft/fluentui>, for brand-surface vs. compound-brand token split and `subtleFillTertiary` light press value). Whether `cuju-fluent` took individual values directly from `microsoft-ui-xaml` / `fluentui`, from Fuju's `FluentTokens.md` / `FluentColors.cs`, or from Microsoft Learn documentation, and from which revision, is not recorded. |
| License | MIT, Copyright (c) Microsoft Corporation ([`LICENSES/microsoft-ui-xaml.MIT.txt`](LICENSES/microsoft-ui-xaml.MIT.txt)) |

Evidence: the color, typography, corner-radius, focus-thickness, motion, elevation-shadow, and
material tokens in `src/theming/{palettes,pure,recipes}.clvr` and `.agents/docs/FLUENT2_DESIGN_SPEC.md`,
together with the `ColorPicker` checkerboard squares in `src/pickers/color_picker_parts.clvr` and
caption close-button colors in `src/navigation/title_bar_caption.clvr`, match values published in
WinUI 3's theme resources (`Common_themeresources_any.xaml`, `Button_themeresources.xaml`,
`CornerRadius_themeresources.xaml`, `TextBlock_themeresources.xaml`,
`AcrylicBrush_themeresources.xaml`, `DependencyProperty.cpp`, `DropShadowRecipe.h`,
`HWCompNodeWinRT.cpp`) as documented in Fuju's `src/Fuju.Fluent/Theming/FluentTokens.md` (at
commit `98ecbcf`, citing `microsoft-ui-xaml` commit `104537a2afa95b43b5b1346036dcfed392e3c8f4`
and `microsoft/fluentui` commit `bf336f64eef56dee2760a3d9b5a5a6ae06280d00`; those are the commits
Fuju records, not ones recorded for `cuju-fluent`). Whether numeric design values require this
notice is not established; the notice is included as a precaution, and the Clever code around the
values stays under `cuju-fluent`'s MIT License. The license text in
[`LICENSES/microsoft-ui-xaml.MIT.txt`](LICENSES/microsoft-ui-xaml.MIT.txt) matches Cuju's copy
(from Fuju's `tools/licenses/texts/microsoft-ui-xaml.LICENSE` at `98ecbcf`).

### 1.3 Verification and CI scripts adapted from Cuju (MIT License)

| Files | `scripts/install-clever.sh`, `scripts/verify.sh`, `.github/workflows/ci.yml` |
|---|---|
| Upstream | Cuju (`cuju`), adapted for `cuju-fluent`'s Clever package, smoke suite, and sibling-checkout CI workflow. |
| License | MIT License, Copyright (c) 2026 Cuju contributors |

Cuju's MIT copyright and permission notice:

```text
MIT License

Copyright (c) 2026 Cuju contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## 2. Audited independent implementations and other references

This section records the cross-language provenance audit results for modules in `cuju-fluent` that
target WinUI 3 / Fluent 2 or Fuju behavioral parity and were verified as independent Clever
implementations (not copied, translated, or ported). Anything later found to be copied, translated,
or ported moves to section 1 with its upstream's notice.

- **Fuju (`98ecbcf`, Apache-2.0).** All confirmed ported or adapted code, prose, datasets, and
  sample-generation logic from Fuju is listed in section 1.1 (81 files total: 3 files in `src/`
  and 78 files in `examples/fluent_gallery/src/`). The remaining tracked files were compared cross-language
  (Clever against Fuju's C# sources in `src/Fuju/`, `src/Fuju.Fluent/`, and `samples/Gallery/`)
  and verified as independent or behavioral-parity-only implementations:
  - **`src/theming/` (outside `chrome.clvr` in 1.1 and design tokens in 1.2)**:
    - `pure.clvr` implements an original fixed-point `/256` RGB accent-shade derivation
      (`deriveAccentPalette`, `tintLightChannel`, `shadeDarkChannel`) with `@noabort` and
      machine-checked `law` proofs (`bv`, `simp`, `decide`), distinct from Fuju's floating-point
      OKLab `AccentShades.cs`.
    - `colors.clvr`, `palettes.clvr` (WCAG AA contrast-guarded brand surface solver
      `resolveBrandFillsLight`/`resolveBrandFillsDark`), `recipes.clvr`, `surface.clvr`,
      `surface_frame.clvr`, `theme.clvr`, `theme_registry.clvr`, `foreground.clvr`,
      `layout_props.clvr`, `salts.clvr`, `a11y_action.clvr`, `container_frame.clvr`, and the
      theming smokes are independent Clever implementations built on Cuju's `SlotKind.DesignToken`
      seam.
  - **`src/primitives/`**: `button_chrome.clvr`, `button_paint.clvr`, `leaf.clvr`,
    `popup_host.clvr`, `split_chrome.clvr`, `subtle_chrome.clvr`, `text_wrap.clvr`,
    `vector_arc.clvr`, and `smoke.clvr` — independent Clever immediate-mode primitives and SVG
    arc/quad path helpers.
  - **`src/inputs/`**: `buttons/`, `selection/`, `text/`, `shared/`, and their smoke modules —
    independent Clever controls targeting WinUI 3 / Fluent 2 behavioral and visual parity.
  - **`src/navigation/` (outside `nav_pill.clvr` and `fluentPersonExtractInitials` in `person_picture.clvr`)**:
    `navigation.clvr`, `navigation_item.clvr`, `navigation_pane.clvr`, `navigation_top.clvr`,
    `navigation_view.clvr`, `navigation_view_body.clvr`, `breadcrumb_bar.clvr`, `segmented.clvr`,
    `selector_bar.clvr`, `title_bar*.clvr`, `tabs/` (`tab_strip.clvr`, `tab_view.clvr`,
    `keyed_tab_*.clvr`), `pager/` (`pips_pager.clvr`, `pager_*.clvr`), `containers/`
    (`expander.clvr`, `separator.clvr`, `settings_*.clvr`, `split_panel.clvr`, `split_view.clvr`),
    `shared/chrome.clvr`, and navigation smokes — independent Clever implementations.
  - **`src/feedback/`**: `info_bar.clvr`, `info_badge.clvr`, `tag.clvr`, `progress_bar.clvr`
    (independent 0.35/0.45 indeterminate sweep bars), `progress_ring.clvr` (independent
    `EasyEase` breathing SVG arc rather than WinUI/Fuju's Lottie timeline), `toast*.clvr`,
    `tool_tip*.clvr`, and feedback smokes — independent Clever implementations.
  - **`src/overlays/`**: `bar_strip.clvr`, `chrome.clvr`, `command_bar*.clvr`,
    `command_button.clvr`, `command_item.clvr`, `content_dialog.clvr`, `context_menu.clvr`,
    `flyout.clvr`, `focus_scope.clvr`, `ime_guard.clvr`, `menu_*.clvr`, `teaching_tip.clvr`, and
    overlay smokes — independent Clever implementations.
  - **`src/collections/`**: `annotated_scroll_bar*.clvr`, `grid_view.clvr`,
    `hierarchy_list.clvr`, `lazy_list.clvr`, `list_view*.clvr`, `semantic_zoom.clvr`,
    `table_view*.clvr`, `tree_view*.clvr`, and collection smokes — independent Clever wrappers and
    controls over Cuju's headless collection primitives.
  - **`src/pickers/`**: `calendar_*.clvr`, `color*.clvr` (outside checkerboard color values in
    1.2), `date*.clvr` (standard Sakamoto day-of-week & Gregorian arithmetic), `time*.clvr`,
    `flyout_columns.clvr`, `trigger.clvr`, and `smoke.clvr` — independent Clever implementations.
  - **`src/composites/`**: `toggle_split_button.clvr` — independent Clever composition of `inputs`
    and `overlays`.
  - **`tests/`**: all 40 smoke test files in `tests/*.clvr` — independent Clever test suites.
  - **`examples/fluent_gallery/src/` (remaining 85 files outside the 78 credited files in 1.1)**:
    - `src/main.clvr`, `src/shell/` (`app.clvr`, `frame.clvr`, `toast_overlay.clvr`), and
      `src/components/` (`accent_picker.clvr`, `code_highlight.clvr` — independent Clever syntax
      lexer using standard Visual Studio syntax colors, `code_view.clvr`, `context_area.clvr`,
      `example_card.clvr`, `geometry.clvr`, `indicators.clvr`, `page_layout.clvr`) — independent
      Clever gallery host, shell, and reusable card/code components.
    - Binary state codecs and pure model helpers in `src/model/` (`accessibility_codec.clvr`,
      `accessibility_state.clvr`, `appearance.clvr`, `codec.clvr`, `decode.clvr`,
      `desktop_codec.clvr`, `encode.clvr`, `history.clvr`, `media_list_codec.clvr`,
      `nav_model.clvr`, `page.clvr`, `registry.clvr`,
      `text_advanced_codec.clvr`, `toasts.clvr`, `windows_codec.clvr`, `windows_state.clvr`).
    - Cuju-specific pages, assets, and page dispatch/helper files in `src/pages/`:
      `pages.clvr`, `routes.clvr`, `accessibility/{accessibility,key_names}.clvr`,
      `basic_input/{basic_input,pickers}.clvr`, `collections/{list,list_grid}.clvr`,
      `desktop/{drag_drop_lists,drag_drop_nested,effect_status,file_pickers_state,metrics,notifications,notifications_state}.clvr`,
      `layout/swatch.clvr`, `media/{image_files,images,images_clip,paths_drawings}.clvr`
      (including the four custom-drawn gallery sample images in `image_files.clvr`),
      `motion/track.clvr`, `navigation/{menu_bars,navigation}.clvr`, `styling/swatches.clvr`,
      `text/{strings,text}.clvr`, and `windows/{title_bar,windows}.clvr`.
    - Gallery smoke harnesses in `src/smoke/*.clvr`, `src/pages/accessibility/smoke*.clvr`, and
      `src/pages/text/{smoke,smoke_selection_list,smoke_widgets,smoke_wrap}.clvr` — independent
      Clever test harnesses (note: several smoke harnesses reference page IDs, test IDs, or short
      button labels defined on the section 1.1 pages in order to drive and assert against them).

## 3. Material compiled into binaries and downstream distributions

A compiled application or gallery binary built with `cuju-fluent` contains, besides `cuju-fluent`'s
own MIT code and section 1's material, the components below. Each keeps its own license.

### 3.1 CleverLang standard library and runtime (`0.3.0`)

Native and WebAssembly builds compile CleverLang's standard library and runtime into the program.
CleverLang is licensed under `Apache-2.0 WITH LLVM-exception`. Its `NOTICE` states that, under the
LLVM Exceptions, the parts of the standard library or runtime that the compiler embeds in a
compiled program may be redistributed in that program without carrying its license or notice, and
that third-party material keeps its own license. It lists one such item that a compiled program
can contain:

> simdutf (MIT License, Copyright 2021 The simdutf authors): the UTF-8 classification tables
> of the Keiser-Lemire lookup algorithm, used in the standard library's vector UTF-8
> validator. A program that compiles in this validator contains material under simdutf's MIT
> license.

A binary distribution built with CleverLang `0.3.0` should therefore include `simdutf`'s notice
(from CleverLang's `bench/utf8/NOTICE`):

```text
Copyright 2021 The simdutf authors

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies
of the Software, and to permit persons to whom the Software is furnished to do
so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

Check the CleverLang release you build with for its current `NOTICE`.

### 3.2 Sibling Clever package dependencies

`clever.toml` and `examples/fluent_gallery/clever.toml` depend on two sibling repositories that
are separate projects outside this repository:

- **`cuju`** (`../cuju`): Cuju's own code is MIT, and it includes Fuju-derived Apache-2.0 shaders
  and ported code, Unicode-3.0 property tables, a Wayland protocol XML description, WinUI 3 design
  values, and Rust crate dependencies in native builds. Downstream binary distributions must carry
  the applicable notices from `cuju/LICENSE`, `cuju/NOTICE`, and `cuju/THIRD-PARTY-NOTICES.md`.
- **`cuju-icons-fluent`** (`../cuju-icons-fluent`, package `cuju.icons.fluent`): `cuju-icons-fluent`'s
  own code is MIT (`cuju-icons-fluent/LICENSE`), and applications compiling `cuju.icons.fluent`
  embed BOTH:
  - **Microsoft Fluent UI System Icons 1.1.347** vector outlines (`src/generated/*.clvr`, MIT
    License, Copyright (c) 2020 Microsoft Corporation; `cuju-icons-fluent/LICENSES/fluentui-system-icons.MIT.txt`),
    and
  - **Fuju-derived Apache-2.0 vector icon wire codec** (`codec/src/lib.clvr`, Apache License 2.0;
    `cuju-icons-fluent/NOTICE` and `cuju-icons-fluent/LICENSES/Apache-2.0.txt`).
  Downstream binary distributions must carry the applicable notices from
  `cuju-icons-fluent/LICENSE`, `cuju-icons-fluent/NOTICE`,
  `cuju-icons-fluent/LICENSES/fluentui-system-icons.MIT.txt`,
  `cuju-icons-fluent/LICENSES/Apache-2.0.txt`, and `cuju-icons-fluent/THIRD-PARTY-NOTICES.md`.

### 3.3 Section 1 material of this repository

- **Fuju-ported code and gallery samples (1.1).** Applications compiling `src/theming/chrome.clvr`,
  `src/navigation/nav_pill.clvr`, or `src/navigation/person_picture.clvr`—and builds of
  `examples/fluent_gallery`—compile in Apache-2.0 material from section 1.1. Compiled outputs do
  not retain source header comments, so any binary distribution containing this material must carry
  [`NOTICE`](NOTICE) and [`LICENSES/Apache-2.0.txt`](LICENSES/Apache-2.0.txt).
- **WinUI 3 / Fluent 2 design values (1.2).** The theming and control token constants are compiled
  into applications that use `cuju-fluent`, so as a precaution a binary distribution should also
  carry [`LICENSES/microsoft-ui-xaml.MIT.txt`](LICENSES/microsoft-ui-xaml.MIT.txt).

## 4. Keeping this file current

- When adding a file or porting code from another project (even into Clever from another
  language), record it in section 1 with its upstream, version or commit, license, and notice, add
  an `SPDX-License-Identifier` + `SOURCE NOTICE` header on the file, update [`NOTICE`](NOTICE) if
  applicable, and add the license text under `LICENSES/` if not already present.
- Keep `clever-toolchain` and `examples/fluent_gallery/clever-toolchain` pinned to the same
  CleverLang release and update the SHA-256 checksums in `scripts/install-clever.sh` whenever the
  pin changes.
