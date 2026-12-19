# cuju-fluent

`cuju-fluent`（CleverLang 包名 `cuju.fluent`）是面向 [Cuju](https://github.com/eimsound/cuju) 的 Fluent Design 2 / WinUI 3 设计系统与控件库，完全使用 CleverLang 编写。它在 Cuju 无头 `Ui` 运行时之上提供 Fluent 主题、层级阴影、排版规范、图标、输入控件、导航壳层、反馈提示、浮层与菜单、虚拟化集合以及日期、时间与颜色选择器。

## 架构与包边界

`cuju.fluent` 遵守 `clever.toml` 与 `src/lib.clvr` 定义的单向依赖规则。

```mermaid
flowchart LR
  APP["应用层 (例如 examples/fluent_gallery)"]
  FLUENT["cuju.fluent (cuju-fluent)"]
  ICONS["cuju.icons.fluent (cuju-icons-fluent)"]
  CUJU["cuju (无头 Ui、布局、GPU 与 PaintSink)"]

  APP --> FLUENT
  APP --> CUJU
  FLUENT --> CUJU
  FLUENT --> ICONS
  ICONS --> CUJU
```

- **单向依赖边界。** `cuju.fluent` 在 `[deps]` 中依赖 `cuju`（`../cuju`）和 `cuju.icons.fluent`（`../cuju-icons-fluent`）。`cuju` 不依赖也不感知 `cuju.fluent`，`cuju.fluent` 仅通过公开契约与 `cuju` 交互。
- **零能力库设计。** `src/` 下没有任何文件请求 `Io`、文件系统、网络或进程能力。所有控件只接收 `&mut Ui` 或 `&Ui` 与纯数据值，副作用队列和应用入口由宿主程序管理。
- **基于 SlotTable 的主题注册表。** 主题配置与子树局部覆盖保存在 Cuju 的 `SlotKind.DesignToken` 槽位中，通过 `designSlotId`、`putDesignTokenBytes`、`withDesignTokenBytes`、`withDesignTokenSlotBytes` 与 `peekDesignTokenBytes` 读写。设计令牌槽位接入了 Cuju 的 epoch 追踪，因此 `ui.memo`、叶节点缓存与 `uiStepFast == uiStepNaive` 一致性能够跨帧保持。
- **双后端渲染。** 所有控件同时绘制到 `GpuScene`（原生 Vulkan/Wayland 与无头 GPU）和 `PaintSink`。绘制作用域保证 `BeginNode`/`EndNode` 与 `PushClip`/`PopClip` 严格配对。控件同时支持 RTL 布局镜像并输出 `A11y` 无障碍节点元数据。
- **零外部依赖的已验证主题核心。** `src/theming/pure.clvr` 不导入任何外部模块，在 `@noabort` 约束下保持 0 个运行时陷阱点。其 23 条机器证明的 `law` 覆盖 ARGB/RGBA8 通道转换、7 阶强调色派生、排版、层级阴影、动效、材质参数与线格式标志位编解码。

## 模块地图

`src/lib.clvr` 统一再导出 9 个子模块和 `cuju.icons.fluent.*`。`src/` 内部的模块依赖保持严格下三角结构。`theming` 不导入任何 `self.*`，`primitives` 只依赖 `theming`。各控件族只依赖 `theming`、`primitives` 及自身内部辅助模块，`composites` 负责组合 `inputs` 与 `overlays`。

| 模块 | 源码目录 | 职责 |
| --- | --- | --- |
| Theming | `src/theming/` | 主题模式、63 项 `FluentColors` 语义色令牌、7 阶 `AccentPalette`、排版、阴影、动效、材质、`fluentSurface`、`fluentCard`、装饰绘制辅助与 SlotTable 主题注册表 |
| Primitives | `src/primitives/` | `FluentButtonKind`（`Standard`、`Accent`、`Subtle`）以及叶缓存、按钮/分段外观、弹出层宿主、文本换行与矢量圆弧内部辅助 |
| Icons | `cuju.icons.fluent`（再导出） | Microsoft Fluent UI System Icons（`FluentSystemIcon`、`FluentSystemIconStyle`）、`fluentSystemIcon`、`fluentSystemIconDrawAt` 以及图标目录查找与搜索 |
| Inputs | `src/inputs/`（`buttons/`、`selection/`、`text/`） | 按钮、复选框、开关、单选组、滑块、单行与多行文本输入、下拉组合框、数字输入框与自动建议框 |
| Navigation | `src/navigation/`（`tabs/`、`pager/`、`containers/`） | `NavigationView`、标签页与可拖拽键控标签页、面包屑、分段选择器、自定义标题栏、分页器、头像组件、折叠面板、设置卡片与分栏视图 |
| Feedback | `src/feedback/` | `FluentSeverity`、信息条、徽章、标签、进度条与进度环、内联吐司、`FluentToasts` 队列与 `fluentToastHost`、悬停工具提示 |
| Overlays | `src/overlays/` | 浮出层、菜单浮出层、右键上下文菜单、菜单栏、命令栏、教学提示与带 IME 键盘保护的模态 `ContentDialog` |
| Collections | `src/collections/` | 虚拟化 `ListView`、`TreeView`、`TableView`、`GridView`、`LazyList`、`HierarchyList`、`AnnotatedScrollBar` 与 `SemanticZoom` |
| Pickers | `src/pickers/` | `FluentDate`、`FluentTime`、`CalendarView`、`CalendarDatePicker`、`DatePicker`、`TimePicker` 与 HSV/RGB/Hex `ColorPicker` |
| Composites | `src/composites/` | `fluentToggleSplitButton`，组合 `inputs` 中的切换分段按钮与 `overlays` 中的 `fluentMenuFlyout` |

## 文档索引

| 文档 | 内容范围 |
| --- | --- |
| [快速上手](quickstart.md) | 环境前置条件、同级仓库布局、安装 Clever 0.3.0、在 Cuju 应用中接入 `cuju.fluent`、运行首次检查与示例画廊 |
| [主题与设计令牌](theming-and-tokens.md) | Light、Dark 与 High Contrast（Aquatic）调色板、强调色派生、排版、阴影、动效、材质、容器与 SlotTable 局部主题作用域 |
| [组件参考](components.md) | 按源码目录整理的公开类型、控件参数、键盘导航、无障碍语义与 CleverLang 使用示例 |
| [示例画廊与验证](gallery-and-verification.md) | 运行 67 页 `examples/fluent_gallery` 应用、`scripts/verify.sh` 步骤与环境变量、形式化证明、CI 工作流与故障排查 |
