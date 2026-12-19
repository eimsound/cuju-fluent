# 主题与设计令牌

`src/theming/` 模块定义 Fluent Design 2 调色板、7 阶强调色派生、排版规范、层级阴影、动效曲线、背景材质、表面容器、装饰绘制辅助以及挂载在 `Ui` 上的 SlotTable 主题注册表。

## 主题模式与配置

`FluentThemeMode` 决定 `cuju.fluent` 如何结合 Cuju 宿主 `SystemEnv` 解析当前调色板：

| 枚举值 | 判别值 | 行为 |
| --- | --- | --- |
| `FluentThemeMode.Light` | `0` | 强制使用 WinUI 3 浅色调色板（`fluentColorsLight`） |
| `FluentThemeMode.Dark` | `1` | 强制使用 Fluent 2 深色调色板（`fluentColorsDark`） |
| `FluentThemeMode.HighContrast` | `2` | 强制使用 Windows 11 高对比度 Aquatic 调色板（`fluentColorsHighContrast`） |
| `FluentThemeMode.System` | `255` | 跟随宿主实时 `ui.themeMode()` 信号，不遮蔽系统主题变化 |

通过 `FluentThemeConfig` 配置主题（也可从 `fluentThemeConfigDefault()` 起步，其默认值为 `FluentThemeMode.System`、跟随宿主强调色、`FluentMaterialKind.Mica` 与标准密度）：

- `mode: FluentThemeMode` 指定主题模式。
- `useCustomAccent: Bool` 与 `customAccentRgba8: U32` 在 `useCustomAccent` 为 `true` 且 Alpha 字节非零时覆盖宿主强调色。颜色采用 Cuju 的 `0xRRGGBBAA` 编码（默认蓝 `FLUENT_DEFAULT_ACCENT_RGBA8 = 0x0078_d4ffu32`）。
- `material: FluentMaterialKind` 指定窗口背景材质配方。
- `compactDensity: Bool` 开启紧凑密度，收窄控件高度并将基础行高不少于 20 像素的排版行高缩减 2 像素。

`resolveFluentTheme(environment, configuration)` 返回解析后的 `FluentTheme`，包含 `mode: ThemeMode`、`isDark: Bool`、`highContrast: Bool`、`compactDensity: Bool`、`material: FluentMaterialKind`、`accentPalette: AccentPalette` 与 `colors: FluentColors`。

## 在 `Ui` 上应用与限定主题作用域

主题状态存放在 Cuju 的 `SlotKind.DesignToken` 槽位中，命名空间为 `"cuju.fluent"`（槽位键为 `"theme"`、`"theme.scope"` 与 `"colors.scope"`）。设计令牌槽位不受 SlotTable 64 帧回收周期影响，并在值变化时自动失效 `ui.memo` 与叶缓存。

| `Ui` 方法 | 可变性 | 行为 |
| --- | --- | --- |
| `setFluentTheme(configuration)` | `&mut Ui` | 将 `FluentThemeConfig` 持久化到 `"theme"` 槽位，更新前景文本色（使 `fluentSystemIcon` 自动继承 `textPrimary`），并将窗口 `ui.clearColor()` 同步为 `solidBackgroundBase`，不改写宿主 `SystemEnv` |
| `withFluentTheme(configuration) { ... }` | `&mut Ui` | 通过 `"theme.scope"` 在子树内临时应用 `FluentThemeConfig`，不修改窗口 `ui.clearColor()` |
| `withFluentMode(mode) { ... }` | `&mut Ui` | 基于当前配置仅在子树内替换 `FluentThemeMode` |
| `withFluentAccent(accentRgba8) { ... }` | `&mut Ui` | 基于当前配置在子树内启用自定义强调色 |
| `withFluentColors(colors) { ... }` | `&mut Ui` | 通过 `"colors.scope"`（260 字节线格式编解码）在子树内覆盖全部 63 项 `FluentColors` |
| `fluentBeginFrameTheme()` | `&mut Ui` | 调用 `syncFluentThemeClearColor()` 同步窗口清屏色并返回当前解析后的 `FluentTheme` |
| `fluentTheme()` / `fluentThemeConfig()` / `fluentColors()` | `&Ui` | 零拷贝纯只读查询，绝不修改 `clearColor`、`SystemEnv` 或 `envEpoch`（另有 `&mut Ui` 便捷方法 `readFluentTheme`、`readFluentThemeConfig`、`readFluentColors`） |
| `fluentTypeStyle(ramp)` | `&Ui` | 按当前 `compactDensity` 解析 `FluentTypographyStyle`（`fontSize`、`lineHeight`、`fontWeight`） |
| `fluentElevation(level)` | `&Ui` | 解析 `FluentShadowRecipe`（`offsetY`、`blurRadius`、`colorRgba8`）；`Rest` 与高对比度模式返回零阴影 |
| `fluentMaterial(kind)` | `&Ui` | 解析 `FluentMaterialRecipe`（`tintRgba8`、`luminosityRgba8`、`fallbackRgba8`、`blurRadius`、`useBackdropBlur`） |

```clever
impl Ui {
  fun themingDemo(&mut this) {
    setFluentTheme(
      FluentThemeConfig(
        mode = FluentThemeMode.System,
        useCustomAccent = false,
        customAccentRgba8 = 0u32,
        material = FluentMaterialKind.Mica,
        compactDensity = false
      )
    )

    val activeTheme = fluentTheme()
    val titleStyle = fluentTypeStyle(FluentTypeRamp.Title)
    val cardShadow = fluentElevation(FluentElevation.Card)
    val acrylic = fluentMaterial(FluentMaterialKind.Acrylic)

    fluentCard("outer", elevation = FluentElevation.Card) {
      fluentTextBlock(
        "outer.title",
        "Dark=${activeTheme.isDark}, title=${titleStyle.fontSize.truncU32()}px, blur=${cardShadow.blurRadius.truncU32()}px, backdrop=${acrylic.useBackdropBlur}",
        FluentTypeRamp.Body
      )
      withFluentMode(FluentThemeMode.Dark) {
        withFluentAccent(0x107c_10ffu32) {
          fluentCard("nested.dark", secondary = true) {
            fluentTextBlock("nested.label", "Dark emerald subtree", FluentTypeRamp.BodyStrong)
            val _ = fluentButton("nested.action", "Apply", kind = FluentButtonKind.Accent) {}
          }
        }
      }
    }

    val customColors = fluentColors().copy(
      accentFillDefault = 0x8764_b8ffu32
    )
    withFluentColors(customColors) {
      fluentSystemIcon("custom.icon", fluentIconSettings20Regular())
    }
  }
}
```

## 强调色调色板与语义色令牌

`deriveAccentPalette(baseAccentRgba8)` 从任意 `Rgba8` 强调色确定性地派生出 7 阶不透明 `AccentPalette`（`light3`、`light2`、`light1`、`accent`、`dark1`、`dark2`、`dark3`）。传入 `0u32`（Alpha 为 0）或 `FLUENT_DEFAULT_ACCENT_RGBA8`（`#0078D4`）时，直接返回 Windows 11 默认蓝的精确色阶 `fluentDefaultAccentPalette()`（`#99EBFF`、`#4CC2FF`、`#0091F8`、`#0078D4`、`#0067C0`、`#003E92`、`#001A68`）。

`FluentColors` 包含 63 项 `U32` RGBA8 语义色令牌，分为四组：

- **文本令牌（13 项）。** `textPrimary`、`textSecondary`、`textTertiary`、`textDisabled`、`textOnAccentPrimary`、`textOnAccentSecondary`、`textOnAccentDisabled`、`textOnBrandPrimary`、`textOnBrandSecondary`、`textOnBrandDisabled`、`accentTextPrimary`、`accentTextSecondary`、`accentTextTertiary`。
- **填充令牌（31 项）。** 控件填充（`controlFillDefault`、`controlFillSecondary`、`controlFillTertiary`、`controlFillDisabled`、`controlFillInputActive`）、替代与柔和填充、强调填充（`accentFillDefault`、`accentFillSecondary`、`accentFillTertiary`、`accentFillDisabled`、`accentFillSelectedTextBackground`）、品牌填充（`brandFillDefault`、`brandFillSecondary`、`brandFillTertiary`）、卡片与分层背景（`cardBackgroundDefault`、`cardBackgroundSecondary`、`layerFillDefault`、`layerFillAlternative`）、实心背景（`solidBackgroundBase` 至 `solidBackgroundQuarternary`）、`smokeFillDefault` 与 `flyoutBackground`。
- **描边令牌（11 项）。** `controlStrokeDefault`、`controlStrokeSecondary`、`controlStrokeOnAccentDefault`、`controlStrokeOnAccentSecondary`、`controlStrongStrokeDefault`、`cardStrokeDefault`、`surfaceStrokeDefault`、`surfaceStrokeFlyout`、`dividerStrokeDefault`、`focusStrokeOuter`、`focusStrokeInner`。
- **系统状态令牌（8 项）。** `systemAttention`、`systemSuccess`、`systemCaution`、`systemCritical` 及其配套 `*Background` 背景色。

编写自定义控件时需要注意两项对比度约定：

- **品牌填充与强调填充的分工。** 在深色模式（`fluentColorsDark`）下，`brandFill*` 采用经过对比度保护的深色阶（与白色 `textOnBrandPrimary` 保持至少 4.5:1 WCAG AA 对比度，且常态、悬停与按下状态之间保持至少 1.10:1 分离度），用于按钮与选择类控件；`accentFill*` 采用明亮的 `palette.light2`，用于进度条、滑块轨道、文本框聚焦底线和导航指示条。
- **高对比度（Aquatic）。** `fluentColorsHighContrast()` 映射到 Windows 11 Aquatic 系统色角色（`#202020` 窗口与按钮底、`#FFFFFF` 文本、`#8EE3F0` 高亮、`#263B50` 高亮文本、`#A6A6A6` 禁用文本、`#75E9FC` 链接高亮）。`fluentStrokeWidth(highContrast)` 返回 `2.0f32`（常规模式为 `1.0f32`），阴影关闭，材质回退为不透明 `solidBackgroundBase`。

`src/theming/pure.clvr` 提供 WinUI `#AARRGGBB` 与 Cuju `0xRRGGBBAA` 互转函数：`argbToRgba8(color)`、`rgba8ToArgb(rgba)` 与 `withAlphaRgba8(rgba, alpha)`。

## 排版规范

`FluentTypeRamp` 定义 8 档 WinUI 3 字号层级。`fluentTypeRampMetrics(ramp)` 返回精确整数参数（`FluentTypeRampMetrics`），`fluentTypographyStyle(ramp, compactDensity)` 返回 `FluentTypographyStyle`（`F32` 像素值与 `U32` 字重）。

| 字阶 | 字号（px） | 标准行高（px） | 紧凑行高（px） | 字重 |
| --- | --- | --- | --- | --- |
| `FluentTypeRamp.Caption` | 12 | 16 | 16 | 400 |
| `FluentTypeRamp.Body` | 14 | 20 | 18 | 400 |
| `FluentTypeRamp.BodyStrong` | 14 | 20 | 18 | 600 |
| `FluentTypeRamp.BodyLarge` | 18 | 24 | 22 | 400 |
| `FluentTypeRamp.Subtitle` | 20 | 28 | 26 | 600 |
| `FluentTypeRamp.Title` | 28 | 36 | 34 | 600 |
| `FluentTypeRamp.TitleLarge` | 40 | 52 | 50 | 600 |
| `FluentTypeRamp.Display` | 68 | 92 | 90 | 600 |

## 层级阴影、动效、材质与圆角

### 圆角、描边与动效时长常量

`src/theming/pure.clvr` 导出 WinUI 3 标准几何与时长常量：

- 圆角：`FLUENT_RADIUS_CONTROL`（`4.0f32`）、`FLUENT_RADIUS_OVERLAY`（`8.0f32`）、`FLUENT_RADIUS_CARD`（`8.0f32`）、`FLUENT_RADIUS_PILL`（`999.0f32`）。
- 焦点与描边：`FLUENT_FOCUS_OUTER_PX`（`2.0f32`）、`FLUENT_FOCUS_INNER_PX`（`1.0f32`）、`FLUENT_FOCUS_MARGIN_PX`（`3.0f32`）、`FLUENT_STROKE_WIDTH_PX`（`1.0f32`）。
- 时长：`FLUENT_DURATION_FASTER_MS`（`83u32`）、`FLUENT_DURATION_FAST_MS`（`167u32`）、`FLUENT_DURATION_NORMAL_MS`（`250u32`）、`FLUENT_DURATION_SLOW_MS`（`333u32`）。

### 层级阴影

`fluentElevationMetrics(level)` 将 5 档 `FluentElevation` 映射到方向性阴影参数：

| 层级 | 深度（px） | Y 偏移（px） | 模糊半径（px） | 浅色透明度（0 到 255） | 深色透明度（0 到 255） |
| --- | --- | --- | --- | --- | --- |
| `FluentElevation.Rest` | 0 | 0 | 0 | 0 | 0 |
| `FluentElevation.Card` | 8 | 2 | 5 | 25 | 66 |
| `FluentElevation.Tooltip` | 16 | 4 | 9 | 35 | 66 |
| `FluentElevation.Flyout` | 32 | 8 | 17 | 35 | 66 |
| `FluentElevation.Dialog` | 128 | 32 | 65 | 48 | 94 |

### 动效曲线

`fluentMotionBezier(curve)` 与 `fluentMotionCurveMetrics(curve)` 定义四条缓动曲线：

| 曲线 | 控制点 `(x1, y1, x2, y2)` | 默认时长（ms） |
| --- | --- | --- |
| `FluentMotionCurve.FastInvoke` | `(0.0, 0.0, 0.0, 1.0)` | 167（`FLUENT_DURATION_FAST_MS`） |
| `FluentMotionCurve.StrongInvoke` | `(0.1, 0.9, 0.2, 1.0)` | 250（`FLUENT_DURATION_NORMAL_MS`） |
| `FluentMotionCurve.ControlFastOutSlowIn` | `(0.0, 0.0, 0.0, 1.0)` | 250（`FLUENT_DURATION_NORMAL_MS`） |
| `FluentMotionCurve.Linear` | `(0.0, 0.0, 1.0, 1.0)` | 83（`FLUENT_DURATION_FASTER_MS`） |

### 背景材质

`fluentMaterialMetrics(kind)` 与 `fluentMaterialRecipe(kind, colors, isDark, highContrast)` 配置五类背景材质：

| 材质 | 模糊半径（px） | 背景模糊 | 浅色着色 / 亮度透明度 | 深色着色 / 亮度透明度 |
| --- | --- | --- | --- | --- |
| `FluentMaterialKind.Solid` | 0 | `false` | 255 / 255 | 255 / 255 |
| `FluentMaterialKind.Mica` | 60 | `true` | 128 / 255 | 204 / 255 |
| `FluentMaterialKind.MicaAlt` | 60 | `true` | 128 / 255 | 0（单通道回退到 255）/ 255 |
| `FluentMaterialKind.Acrylic` | 30 | `true` | 0 / 217（单通道着色取 217） | 38 / 245（单通道着色取 245） |
| `FluentMaterialKind.Smoke` | 0 | `false` | 77 / 0 | 77 / 0 |

## 表面容器与装饰绘制辅助

`src/theming/surface.clvr` 提供自动应用主题填充、描边、圆角和阴影的布局容器：

- `fluentSurface(id, variant = null, elevation = null, radius = null, padding = 0.0f32, gap = 0.0f32, width = 0.0f32, height = 0.0f32, minWidth = 0.0f32, minHeight = 0.0f32, clip = false, backgroundOverride = null, borderOverride = null, testId = "") { ... }` 默认使用 `FluentSurfaceKind.Layer` 和 `FluentElevation.Rest`。`FluentSurfaceKind` 枚举包含 `Base`、`Secondary`、`Layer`、`LayerAlt`、`Card`、`CardSecondary`、`Acrylic` 与 `Smoke`。为 `backgroundOverride` 或 `borderOverride` 传入 `Some(0u32)` 表示显式透明，传入 `null` 保留主题默认值。
- `fluentCard(id, secondary = false, elevation = null, radius = 8.0f32, padding = 12.0f32, gap = 8.0f32, ...)` 封装 `fluentSurface`，分别选用 `FluentSurfaceKind.Card` 或 `FluentSurfaceKind.CardSecondary`。
- `fluentSurfaceColors(theme, variant)` 返回 `FluentSurfaceColors(backgroundRgba8, borderRgba8, defaultRadius)`。

`src/theming/chrome.clvr` 提供面向自定义控件的底层绘制函数：

- `fluentFocusRing(bounds, radius = 4.0f32)` 与 `fluentPaintFocusRing(ui, colors, bounds, radius)` 绘制 WinUI 3 双层键盘焦点框（内层 1px `focusStrokeInner` + 外层 2px `focusStrokeOuter`）。
- `fluentPaintElevationSurface` 与 `fluentPaintElevationSurfaceEdges` 实现内缩背景填充（`InsideBorder`）及顶部或底部渐变立体描边（`FluentStrokeEdge.None`、`Bottom`、`Top`），避免半透明边框在控件背景上二次叠加。
- `fluentPaintElevationShadow`、`fluentPaintSurfaceChrome`、`fluentPaintOverlayChrome` 与 `fluentPaintCardChrome` 在 `GpuScene` 与 `PaintSink` 之间输出一致的阴影与圆角边框。

## 已验证的纯核心模块

`src/theming/pure.clvr` 不依赖任何外部包，包含 23 条由 `clever prove` 机器校验的 `law`（使用 `bv`、`decide`、`simp` 与 `cases` 策略）：

- `argbToRgba8`、`rgba8ToArgb` 与 `withAlphaRgba8` 的无损往返与通道拆解性质。
- `tintLightChannel`、`shadeDarkChannel`、`fluentDefaultAccentPalette` 与 `deriveAccentPalette` 的单调性与全不透明保证（`alpha == 255`）。
- 标志位打包往返（`packFluentConfigFlags`）、模式归一化（`normalizeFluentConfigMode`）以及 `FluentTypeRamp`、`FluentElevation`、`FluentMotionCurve`、`FluentMaterialKind` 判别值编解码往返。
- 排版字号与行高序关系、层级阴影约束及贝塞尔控制点合法范围。

可执行 `clever checks src/theming/pure.clvr --input` 与 `clever prove src/theming/pure.clvr -o /tmp/pure.proofs.json` 直接核验零陷阱与全部 23 条定理。
