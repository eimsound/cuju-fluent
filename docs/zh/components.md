# 组件参考

`cuju.fluent` 中的公开控件全部以 `Ui` 扩展方法形式暴露，并经 `src/lib.clvr` 统一再导出。大多数交互控件接受 `width`、`minWidth`、`height`（为 `0.0f32` 时采用自动或密度驱动尺寸）、用于局部覆盖紧凑密度的 `compact: Bool`，以及在 `PaintSink` 中为空时回退到 `id` 的 `testId: String`。将布局或节点命名委托给 Cuju 原语或父容器的封装与辅助控件不提供 `testId` 及部分尺寸参数，例如 `fluentTextArea`、`fluentTextAreaDoc`、`fluentGridView`、`fluentLazyList`、`fluentHierarchyList`、`fluentSettingsExpanderItem`、`fluentToolTipFor` 与 `fluentToastHost`。各控件支持通过 Cuju 的 `withDirection` 触发 RTL 镜像，并提供键盘焦点框与 `A11y` 语义节点。

## 基础原语与图标

### `src/primitives/`

`src/primitives/` 对外导出 `FluentButtonKind`（`Standard`、`Accent`、`Subtle`），经 `inputs` 与 `cuju.fluent.*` 再导出。目录内其余文件为各控件族共享的内部绘制与交互辅助（叶缓存、按钮与分段外观、弹出层宿主、文本换行与矢量圆弧）。

### 再导出图标库（`cuju.icons.fluent`）

`src/lib.clvr` 公开再导出 `cuju.icons.fluent.*`（Microsoft Fluent UI System Icons 1.1.347）：

- 类型：`FluentSystemIcon`、`FluentSystemIconStyle`、`FluentIconMeta`、`DecodedIconLayer`。
- `Ui` 方法：`fluentSystemIcon(id, icon, sizePixels = 0.0f32, colorRgba8 = null, accessibleName = "")` 分配布局空间并绘制图标；`fluentSystemIconDrawAt(icon, bounds, colorRgba8 = null)` 直接在给定 `Rect` 内绘制。当 `colorRgba8` 为 `null` 时，图标自动跟随当前 Fluent 主题的 `textPrimary` 前景色。
- 目录检索：`fluentIconCatalogCount()`、`fluentIconCatalogMetaAt(index)`、`fluentIconCatalogAt(index)`、`fluentIconCatalogIndexOf(name)`、`fluentIconCatalogFind(name)`、`fluentIconCatalogSearch(...)`，以及生成的具名图标函数（例如 `fluentIconHome20Regular()`、`fluentIconSettings20Regular()`）。

## 输入控件

### 按钮（`src/inputs/buttons/`）

| 控件 | 关键参数与返回值 | 行为说明 |
| --- | --- | --- |
| `fluentButton` | `id`、`label`、`kind: FluentButtonKind? = null`、`enabled = true`、`loading = false`、`onClick: once() -> Unit`，返回 `Bool` | Standard、Accent 或 Subtle 样式 WinUI 3 按钮，带立体曲面描边、加载指示态、Enter/Space 键盘激活与 `A11yRole.Button` |
| `fluentToggleButton` | `id`、`label`、`checked: &mut Bool`、`kind`、`enabled`、`loading`，返回 `Bool` | 可切换按钮，点击后翻转 `checked` 并在激活态切换为强调色样式 |
| `fluentRepeatButton` | `id`、`label`、`delayMilliseconds = 400u32`、`intervalMilliseconds = 80u32`、`kind`、`enabled`、`loading`、`onFire: () -> Unit`，返回 `U32` | 按下时立即触发 `onFire`，按住超过初始延迟后按间隔重复触发；返回本帧触发的节拍次数 |
| `fluentHyperlinkButton` | `id`、`label`、`enabled`、`loading`、`showUnderline = true`、`accessibleName = ""`、`onClick: once() -> Unit`，返回 `Bool` | 强调色内联链接按钮，支持下划线开关与悬停态 |
| `fluentDropDownButton` | `id`、`label`、`isOpen: &mut Bool`、`kind`、`enabled`、`loading`，返回 `Bool` | 带尾部下拉箭头的按钮，点击时切换 `isOpen` 并返回是否变化 |
| `fluentSplitButton` | `id`、`label`、`isOpen: &mut Bool`、`kind`、`enabled`、`loading`、`onPrimaryClick: once() -> Unit`，返回 `Bool` | 左右两段式按钮，主操作区与下拉箭头独立响应 |
| `fluentToggleSplitButtonWithMenu` | `id`、`label`、`checked: Bool`、`hasMenu = true`、`enabled`、`loading`、`openMenu: once(&mut Ui).(Rect, &mut Bool) -> Unit`，返回 `FluentToggleSplitButtonResult` | 可切换分段按钮核心，将菜单渲染委托给 `openMenu` 回调（支持 `Alt+Down` 与 `F4` 展开）；内置 `fluentMenuFlyout` 的组合版见下文“组合控件” |

### 选择与范围（`src/inputs/selection/`）

| 控件 | 关键参数与返回值 | 行为说明 |
| --- | --- | --- |
| `fluentCheckBox` | `id`、`label`、`checked: &mut Bool`、`enabled = true`，返回 `Bool` | 二态复选框，支持勾选动画、键盘切换与 `A11y` 选中状态 |
| `fluentTriStateCheckBox` | `id`、`label`、`state: &mut FluentCheckState`、`enabled = true`，返回 `Bool` | 循环切换 `FluentCheckState`（`Unchecked`、`Checked`、`Indeterminate`）；`fluentCheckStateToCheckState` 与 `fluentCheckStateFromCheckState` 用于和 Cuju `CheckState` 互转 |
| `fluentToggleSwitch` | `id`、`label`、`checked: &mut Bool`、`onText = "On"`、`offText = "Off"`、`enabled = true`，返回 `Bool` | 胶囊形拨动开关，带滑块过渡动画与开关状态标签 |
| `fluentRadioButton` | `id`、`label`、`selected: Bool`、`enabled = true`、`onSelect: once() -> Unit`，返回 `Bool` | 独立单选项，激活时调用 `onSelect` |
| `fluentRadioGroup` | `id`、`label`、`options: &Buf<FluentRadioOption>`、`selectedIndex: &mut U32?`、`horizontal = false`、`enabled = true`，返回 `Bool` | 成组单选列表（`null` 表示未选中），支持方向键游走导航并跳过禁用项（`FluentRadioOption(label, enabled = true)`） |
| `fluentSlider` | `id`、`value: &mut F32`、`minValue = 0.0f32`、`maxValue = 100.0f32`、`step = 1.0f32`、`vertical = false`、`reversed = false`、`tickFrequency = 0.0f32`、`tickPlacement: FluentTickPlacement? = null`、`label = ""`，返回 `Bool` | 支持指针拖拽与键盘步进的范围滑块，`FluentTickPlacement` 可选 `Inline`、`Before`、`After`、`Outside` |

### 文本与表单（`src/inputs/text/`）

| 控件 | 关键参数与返回值 | 行为说明 |
| --- | --- | --- |
| `fluentTextBlock` | `id`、`text`、`ramp: FluentTypeRamp? = null`、`muted = false`、`wrap = false` | 按 `FluentTypeRamp`（默认 `Body`）绘制非交互文本；`muted` 为 `true` 时使用 `textSecondary` |
| `fluentTextBox` | `id`、`text: &mut String`、`placeholder = ""`、`enabled = true`、`readOnly = false`、`invalid = false`，返回 `Bool` | 单行输入框，带 WinUI 3 底部焦点高亮线、`invalid` 校验错误态以及 Cuju 原生/GPU IME 组合输入支持 |
| `fluentPasswordBox` | `id`、`password: &mut String`、`placeholder = ""`、`revealToggle = true`、`enabled = true`，返回 `Bool` | 掩码密码框，可选显示明文切换按钮，点击后在掩码与明文之间切换并保持状态 |
| `fluentNumberBox` | `id`、`value: &mut F32`、`minValue = -1000000.0f32`、`maxValue = 1000000.0f32`、`step = 1.0f32`、`enabled = true`，返回 `Bool` | 数字输入框，提供增减微调按钮、范围钳制与键盘步进 |
| `fluentAutoSuggestBox` | `id`、`query: &mut String`、`suggestions: &Buf<String>`、`selectedIndex: &mut I32`、`placeholder = ""`、`enabled = true`，返回 `Bool` | 文本输入框配建议浮层，支持键盘上下选择建议项 |
| `fluentComboBox` | `id`、`items: &Buf<String>`、`selectedIndex: &mut I32`、`placeholder = ""`、`enabled = true`，返回 `Bool` | 下拉选择框，带可滚动弹出列表、键盘展开/上下选择与轻触关闭 |
| `fluentTextArea` / `fluentTextAreaDoc` | `id`、`text: &mut String`（或 `document: &mut TextDocument`）、`width = 320.0f32`、`height = 0.0f32`、`wrap = true`、`readOnly = false`、`enabled = true`、`placeholder = ""`、`header = ""`、`styleOverride: TextAreaStyle? = null` | 多行可滚动文本编辑器，样式由 `fluentTextAreaStyle` 构建（`fluentTextArea` 返回 `Bool`，`fluentTextAreaDoc` 返回 `TextAreaResult`） |

## 导航与容器

### 导航壳层与选择器（`src/navigation/`）

- **`fluentNavigationView`** 接收 `items: &Buf<FluentNavItem>`、`selectedIndex: &mut U32`、`paneOpen: &mut Bool`、`paneMode: FluentNavPaneMode? = null`（`Left`、`LeftCompact`、`Top`）、`hideInlineToggle = false` 与内容回调。使用 `fluentNavItem`、`fluentNavHeader` 与 `fluentNavFooterItem` 构造导航项。需要自定义窗口壳层（如 `examples/fluent_gallery`）时，可直接调用 `fluentNavPaneExpandedWidth`、`fluentNavPaneWidth` 与独立侧栏 `fluentNavSidePane`（激活项时返回 `U32?`）。
- **`fluentTitleBar`**（`title`、`subtitle`、`showBack`、`isMaximized: Bool? = null`、`onBack`）与 **`fluentTitleBarShell`**（`title`、`canGoBack`、`appIcon`、`isMaximized: Bool? = null`、`onBack`、`onTogglePane` 及自定义中间内容槽）绘制自定义窗口标题栏，窗口控制按钮对接 Cuju `WindowActionKind`。
- **`fluentBreadcrumbBar`**（`items: &Buf<String>`、`clickedIndex: &mut I32`）绘制可点击的路径面包屑，窄宽度下自动裁剪。
- **`fluentSegmented`**（`labels: &Buf<String>`、`selectedIndex: &mut U32`）与 **`fluentSelectorBar`** / **`fluentSelectorBarItems`**（`FluentSelectorBarItem`）提供带激活态指示条和方向键游走的水平选项条。
- **`fluentPersonPicture`**（`displayName`、`initials`、`size = 48.0f32`、`showRing`、`ringColor`、`backgroundColor`、`presence: FluentPresenceKind? = null`、`badgeCount = 0u32`）绘制圆形头像，支持首字母提取（`fluentPersonExtractInitials`）、确定性背景色（`fluentPersonAvatarColor`）及 `FluentPresenceKind` 在线状态徽章（`None`、`Available`、`Away`、`Busy`、`Offline`）。

### 标签页（`src/navigation/tabs/`）

- **`fluentTabView`**（`tabs: &Buf<String>`、`activeIndex: &mut U32`、`onCloseIndex: &mut I32`、`closable = false`、`content`）提供基于索引的标签栏与内容容器。
- **`fluentKeyedTabView`** 与 **`fluentKeyedTabViewPanel`**（`items: &Buf<FluentKeyedTabItem>`、`selectedKey: String`、`tabWidth = 160.0f32`、`showAddButton = true`、`canReorder = true`、`canTearOut = false`、`tearOutThreshold = 40.0f32`）支持稳定字符串键、拖拽重排、可选拖出检测和键盘切换，返回 `FluentKeyedTabViewResult`。

### 分页器（`src/navigation/pager/`）

- **`fluentPipsPager`**（`pageCount`、`selectedIndex`、`maxVisiblePips = 5u32`、`orientation: FluentOrientation? = null`、`previousButtonVisibility`、`nextButtonVisibility`，按钮可见性为 `FluentPipsPagerButtonVisibility`：`Collapsed`、`Visible`、`VisibleOnPointerOver`）返回新选中的页索引（`U32`）。
- **`fluentPagerControl`**（`pageCount`、`selectedPageIndex`、`displayMode: FluentPagerControlDisplayMode? = null`（`Auto`、`ButtonPanel`、`ComboBox`、`NumberBox`）、四组按钮可见性 `FluentPagerControlButtonVisibility`（`Visible`、`HiddenOnEdge`、`Hidden`）、`prefixText = "Page"`、`suffixText = ""`）返回选中的页索引（`U32`）。

### 布局与折叠容器（`src/navigation/containers/`）

| 控件 | 关键参数 | 行为说明 |
| --- | --- | --- |
| `fluentExpander` | `id`、`header`、`expanded: &mut Bool`、`subtitle = ""`、`content` | 带旋转箭头的可折叠卡片容器 |
| `fluentSettingsCard` | `id`、`title`、`description = ""`、`icon: FluentSystemIcon? = null`、`trailingWidth = 0.0f32`、`trailing` | 桌面端单行设置项，窄视口下自动折行堆叠 |
| `fluentSettingsExpander` / `fluentSettingsExpanderWithHeader` | `id`、`title`、`description = ""`、`icon: FluentSystemIcon? = null`、`initialExpanded = false`、`hasControlledExpanded = false`、`expanded = false`、`enabled = true`、必填 `headerRight`（仅 `fluentSettingsExpanderWithHeader`）、`body`，返回 `Bool` | 支持受控或非受控展开态的设置分组；不需要右侧头部操作槽时使用 `fluentSettingsExpander`，需要时使用 `fluentSettingsExpanderWithHeader`（`headerRight` 为必填参数） |
| `fluentSettingsExpanderItem` | `id`、`title`、`description = ""`、`showTopDivider = true`、`trailing` | 用于 `fluentSettingsExpander` 内部堆叠的子项行，提供可选 1px 顶部分隔线与尾部控件槽 |
| `fluentCollapsiblePane` | `id`、`isOpen: &mut Bool`、`mode: FluentPaneDisplayMode`、`placeEnd = false`、`dimContent = true`、`paneWidth = 320.0f32`、`compactWidth = 48.0f32`、`pane`、`content` | 支持 `FluentPaneDisplayMode`（`Overlay`、`Inline`、`CompactOverlay`、`CompactInline`）的折叠侧栏容器 |
| `fluentSplitPanel` | `id`、`orientation: FluentOrientation? = null`、`initialRatio = 0.5f32`、`minFirst = 48.0f32`、`minSecond = 48.0f32`、`dividerSize = 8.0f32`、`ratio: F32? = null`、`first`、`second` | 可拖拽调整比例的双栏容器；传入 `ratio = Some(...)` 为受控模式，传入 `null` 为非受控持久化拖拽 |
| `fluentSplitView` | `id`、`paneWidthPixels: &mut F32`、`minPanePixels = 120.0f32`、`maxPanePixels = 320.0f32`、`pane`、`content` | 按像素宽度调整的侧边栏与主内容分栏容器 |
| `fluentSeparator` | `id`、`vertical = false`、`width = 0.0f32`、`height = 0.0f32` | 使用 `dividerStrokeDefault` 绘制的 1px 分隔线（包括高对比度在内的所有主题默认均为 1px，除非显式指定 `width` 或 `height`） |

## 反馈控件（`src/feedback/`）

按严重级别着色的反馈控件共享 `FluentSeverity`（`Informational`、`Success`、`Warning`、`Error`）以及辅助函数 `fluentSeverityAccentColor`、`fluentSeverityBackgroundColor` 和 `fluentSeverityIcon`。

- **`fluentInfoBar`** 与 **`fluentInfoBarWithAction`**（`title`、`isOpen: &mut Bool`、`message = ""`、`severity`、`closable = true`，以及 `actionText`、`onAction`）绘制可关闭的内联状态横幅。
- **`fluentInfoBadge`**（`value = 0i32`、`severity`、`isDot = false`）绘制数字或圆点状态徽章。
- **`fluentTag`**（`label`、`closed: &mut Bool`、`accent = false`、`closable = false`）绘制胶囊标签，可选关闭按钮。
- **`fluentProgressBar`**（`progress = 0.0f32`、`indeterminate = false`、`severity: FluentSeverity? = null`、`label = ""`）与 **`fluentProgressRing`**（`progress = 0.0f32`、`sizePixels = 0.0f32`、`indeterminate = false`、`label = ""`）显示确定进度或不确定循环动画（`severity = null` 使用强调色，`Some(FluentSeverity.*)` 使用对应状态色）。
- **`fluentToast`** 绘制由 `visible: &mut Bool` 控制的单条内联通知。若需托管通知队列，在应用状态中保存 `FluentToasts`（由 `fluentToastsNew()` 创建，使用 `pressedIds: Buf<U32>` 缓冲待消费的动作点击），使用 `toasts.show(...)` 或 `toasts.showWithAction(...)` 入队，用 `toasts.takeAction(id)` 消费动作点击，用 `toasts.dismissAll()` 清空，并通过 **`fluentToastHost`**（`maxVisible = 4u32`、`width = 340.0f32`、`margin = 20.0f32`、`topInset = 0.0f32`）在浮层渲染通知栈。
- **`fluentToolTip`** 按显式锚点矩形绘制工具提示；**`fluentToolTipFor`**（`anchorId: U64`、`text`、`side: OverlaySide? = null`、`openDelayMilliseconds = 500u32`）自动管理悬停与焦点延迟、相邻提示预热窗口以及 `Escape` 关闭。

## 浮层与菜单（`src/overlays/`）

浮层控件通过 Cuju 的浮层通道（`beginOverlay` / `endOverlay`）绘制，内置轻触关闭、`Escape` 退出与焦点隔离。

- **菜单项（`FluentMenuItem`、`FluentMenuItemKind`）。** 使用 `fluentMenuItem`、`fluentMenuCheckItem`、`fluentMenuRadioItem`、`fluentMenuHeader`、`fluentMenuSeparator` 与 `fluentMenuAddSubmenu` 构造菜单数据，并用 `fluentMenuClickedId(items, clickedIndex)` 取回被点击项的 ID。
- **命令项（`FluentCommandItem`、`FluentCommandKind`）。** 使用 `fluentCommandItem`、`fluentCommandToggle` 与 `fluentCommandSeparator` 构造工具栏项。
- **`fluentFlyout`**（`anchorBounds`、`isOpen: &mut Bool`、`placement: OverlaySide? = null`、`lightDismiss = true`、`content`）将自定义内容锚定到目标矩形。
- **`fluentMenuFlyout`**（`anchorBounds`、`items`、`isOpen: &mut Bool`、`clickedIndex: &mut I32`）绘制支持子菜单、勾选/单选标记、快捷键文本与方向键导航的弹出菜单。
- **`fluentContextMenu`**（`x`、`y`、`items`、`isOpen: &mut Bool`、`clickedIndex: &mut I32`）按调用方提供的坐标和 `isOpen` 状态打开菜单。**`fluentContextMenuFor`**（`targetId: U64`、`items`、`clickedIndex: &mut I32`）自动监听 `targetId` 上的鼠标右键与键盘上下文请求（`Shift+F10` 和 `KEY_CONTEXT_MENU`）并管理展开状态。
- **`fluentMenuBar`**（`titles`、`menus`、`openMenuIndex: &mut I32`、`clickedMenuIndex: &mut I32`、`clickedItemIndex: &mut I32`）提供水平菜单栏，支持悬停切换与顶层菜单间方向键移动。
- **`fluentCommandBar`**（`items`、`clickedIndex: &mut I32`、`maxPrimary = 4u32`）在空间不足时自动将超出上限的主命令和次命令收入溢出菜单。**`fluentCommandBarFlyout`** 与 **`fluentCommandBarFlyoutFor`** 可将浮动命令条锚定到矩形或节点 ID。
- **`fluentTeachingTip`**（`title`、`anchorBounds`、`isOpen: &mut Bool`、`actionClicked: &mut Bool`、`subtitle = ""`、`actionLabel = ""`、`closeLabel = "Close"`、`lightDismiss = true`）支持长文本自动换行，并在窄视口内保持边界不溢出。
- **`fluentContentDialog`**（`title`、`isOpen: &mut Bool`、`result: &mut FluentDialogResult`、`primaryText = ""`、`secondaryText = ""`、`closeText = "Close"`、`primaryEnabled = true`、`defaultButton: FluentDialogResult? = null`、`body`）在半透明烟幕遮罩之上居中显示模态对话框。它限制焦点在对话框内循环，按 `Enter` 触发 `defaultButton`，按 `Escape` 返回 `FluentDialogResult.Close`，并在对话框内文本编辑器处于 IME 组合态时保护 `Enter`/`Escape` 不误关对话框。

## 集合控件（`src/collections/`）

| 控件 | 关键类型与参数 | 行为说明 |
| --- | --- | --- |
| `fluentListView` | `items: &Buf<String>`、`selection: &mut SelectionModel`、`rowHeight = 36.0f32`、`viewportHeight = 200.0f32`、`multiSelect = false`，返回 `Bool` | 虚拟化字符串列表，支持单选、多选、扩展选择、方向键导航与键入首字定位（type-ahead） |
| `fluentTreeView` | `nodes: &Buf<TreeNode>`（`treeNode(id, label, parentIndex = null, depth = 0u32, hasChildren = false)`）、`expandedIds: &mut Buf<U64>`、`selectedId: &mut U64?`，返回 `Bool` | 支持节点展开/收起（`null` 表示未选中）与键盘导航的层级树视图 |
| `fluentTableView` | `columns: &Buf<TableColumn>`（`tableColumn`）、`rows: &Buf<Buf<String>>`、`model: &mut TableModel`（`tableModelNew()`、`tableClearSelection`）、`multiSelect = false`、`sortRows = true`、`rowsVersion: U64? = null`，返回 `Bool` | 带吸顶表头的虚拟化数据表：点击可排序列头切换排序（支持数值解析）、拖拽列边界调整列宽、纵横双向滚动、`Shift`/`Ctrl`/`Ctrl+A` 多选，以及通过 `model.invokedRow` 上报双击或 `Enter` 激活行 |
| `fluentGridView` | `itemCount`、`viewportWidth`、`viewportHeight`、`selection: &mut SelectionModel`、`itemWidth = 160.0f32`、`itemHeight = 120.0f32`、`spacing = 8.0f32`、`itemBuilder` | 基于 `fluentGridViewStyle` 的虚拟化多列网格视图 |
| `fluentLazyList` | `itemCount`、`viewportWidth`、`viewportHeight`、`state: &mut LazyListState`、`gap = 0.0f32`、`overscanPixels = 120.0f32`、`itemBuilder` | 基于 `fluentLazyListStyle` 的不定高虚拟化列表 |
| `fluentHierarchyList` | `nodes: &mut Buf<TreeNodeSpec>`、`viewportWidth`、`viewportHeight`、`state: &mut HierarchyListState`、`rowBuilder` | 基于 `fluentHierarchyListStyle` 的自定义行虚拟化层级列表 |
| `fluentAnnotatedScrollBar` | `labels: &Buf<FluentAnnotatedScrollBarLabel>`、`scrollOffset`、`maxOffset`、`viewportHeight`，返回 `FluentAnnotatedScrollBarResult` | 带分段标注、指针拖拽定位与详情气泡的垂直滚动条 |
| `fluentSemanticZoom` | `id`、`isZoomedIn: Bool`、`showToggleButton = true`、`zoomedInBody`、`zoomedOutBody`，返回 `FluentSemanticZoomResult` | 在自定义放大视图与缩小总览之间切换，提供浮动切换按钮以及键盘和 `Ctrl+Wheel` 缩放快捷键 |
| `fluentSemanticZoomWithGroups` | `id`、`groups: &Buf<FluentSemanticZoomGroup>`、`isZoomedIn: Bool`、`activeGroupIndex = -1i32`、`tileColumns = 3u32`、`tileHeight = 72.0f32`、`zoomedInBody`，返回 `FluentSemanticZoomResult` | 将自定义放大视图与内置分组磁贴网格（`fluentSemanticZoomGroupTiles`、`fluentSemanticZoomGroupHeader`）结合；点击磁贴后自动缩回放大视图并上报所选分组 |

## 选择器（`src/pickers/`）

- **日期计算与选择器。** `FluentDate` 配套提供 `fluentIsLeapYear`、`fluentDaysInMonth`、`fluentDateDayOfWeek`、`fluentDateNormalize`、`fluentDateCompare`、`fluentDateClamp`、`fluentDateToSerial`、`fluentDateFromSerial`、`fluentDateAddDays`、`fluentDateFormat` 与 `fluentDateFormatIso`。
    - **`fluentCalendarView`**（`selected: FluentDate`、`today = null`、`minDate = null`、`maxDate = null`、`inFlyout = false`）绘制支持月/年/十年视图切换（`FluentCalendarMode`）的交互日历，并返回更新后的 `FluentDate`。
    - **`fluentCalendarDatePicker`**（`value: FluentDate? = null`、`header = ""`、`placeholder = "Pick a date"`、`isoFormat = false`、`today = null`、`minDate = null`、`maxDate = null`）在浮层中打开 `fluentCalendarView` 并返回 `FluentDate?`（`null` 时显示 `placeholder`）。
    - **`fluentDatePicker`**（`value: FluentDate`、`header = ""`、`minYear = 1900i32`、`maxYear = 2100i32`）通过月、日、年三列浮层选择器选取日期。
- **时间计算与选择器。** `FluentTime` 配套提供 `fluentTimeNormalize`、`fluentTimeHour12`、`fluentTimeIsPm`、`fluentTimeFrom12h` 与 `fluentTimeFormat`。**`fluentTimePicker`**（`value: FluentTime`、`header = ""`、`use24HourClock = false`、`minuteIncrement = 1i32`）提供小时、分钟和 AM/PM 分列选择浮层。
- **颜色计算与选择器。** `FluentHsv`、`fluentHsvToRgba8`、`fluentRgba8ToHsv`、`fluentRgba8ToHex` 与 `fluentHexToRgba8` 支撑 **`fluentColorPicker`**（`rgba8: U32`、`isAlphaEnabled = true`、`showHex = true`、`showChannels = true`、`showSwatches = true`），返回所选的 `U32` RGBA8 颜色值。

## 组合控件（`src/composites/`）

- **`fluentToggleSplitButton`**（`id`、`label`、`checked: Bool`、`items: &Buf<FluentMenuItem>`、`enabled = true`、`loading = false`）将 `src/inputs/` 中的 `fluentToggleSplitButtonWithMenu` 与 `src/overlays/` 中的 `fluentMenuFlyout` 组合在一起，返回 `FluentToggleSplitButtonResult(checked, toggled, isOpen, selectedIndex, selectedItemId)`，同时保持 `src/inputs/` 不依赖 `src/overlays/`。

## 综合使用示例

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
