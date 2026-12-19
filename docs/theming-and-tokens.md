# Theming and tokens

The `src/theming/` module owns Fluent Design 2 color palettes, 7-shade accent derivation, typography, elevation shadows, motion curves, backdrop materials, layout surfaces, chrome painting helpers, and the SlotTable-backed theme registry on `Ui`.

## Theme modes and configuration

`FluentThemeMode` selects how `cuju.fluent` resolves the active palette against Cuju's host `SystemEnv`:

| Variant | Discriminant | Behavior |
| --- | --- | --- |
| `FluentThemeMode.Light` | `0` | Forces the WinUI 3 Light palette (`fluentColorsLight`) |
| `FluentThemeMode.Dark` | `1` | Forces the Fluent 2 Dark palette (`fluentColorsDark`) |
| `FluentThemeMode.HighContrast` | `2` | Forces the Windows 11 High Contrast Aquatic palette (`fluentColorsHighContrast`) |
| `FluentThemeMode.System` | `255` | Follows the live host `ui.themeMode()` signal without shadowing OS changes |

Configure a theme with `FluentThemeConfig` (or start from `fluentThemeConfigDefault()`, which uses `FluentThemeMode.System`, host accent, `FluentMaterialKind.Mica`, and standard density):

- `mode: FluentThemeMode` selects the active mode.
- `useCustomAccent: Bool` and `customAccentRgba8: U32` override the host system accent when `useCustomAccent` is `true` and the alpha byte is non-zero. Colors use Cuju's `0xRRGGBBAA` packing (`FLUENT_DEFAULT_ACCENT_RGBA8 = 0x0078_d4ffu32`).
- `material: FluentMaterialKind` selects the window backdrop material recipe.
- `compactDensity: Bool` enables compact control heights and reduces typography line height by 2 pixels whenever the base line height is at least 20 pixels.

`resolveFluentTheme(environment, configuration)` produces a `FluentTheme` value containing `mode: ThemeMode`, `isDark: Bool`, `highContrast: Bool`, `compactDensity: Bool`, `material: FluentMaterialKind`, `accentPalette: AccentPalette`, and `colors: FluentColors`.

## Applying and scoping themes on `Ui`

Theme state is stored in Cuju's `SlotKind.DesignToken` slots under namespace `"cuju.fluent"` (`"theme"`, `"theme.scope"`, and `"colors.scope"`). Design-token slots are exempt from the 64-frame SlotTable sweep and automatically invalidate `ui.memo` and leaf caches when values change.

| Method on `Ui` | Mutability | Behavior |
| --- | --- | --- |
| `setFluentTheme(configuration)` | `&mut Ui` | Persists `FluentThemeConfig` in the `"theme"` slot, updates foreground colors (so `fluentSystemIcon` inherits `textPrimary`), and syncs window `ui.clearColor()` to `solidBackgroundBase` without overwriting host `SystemEnv` |
| `withFluentTheme(configuration) { ... }` | `&mut Ui` | Scopes `FluentThemeConfig` to a subtree via `"theme.scope"` without mutating window `ui.clearColor()` |
| `withFluentMode(mode) { ... }` | `&mut Ui` | Copies the active config with a new `FluentThemeMode` for a subtree |
| `withFluentAccent(accentRgba8) { ... }` | `&mut Ui` | Copies the active config with `useCustomAccent = true` and `customAccentRgba8` for a subtree |
| `withFluentColors(colors) { ... }` | `&mut Ui` | Scopes an explicit 63-token `FluentColors` record via `"colors.scope"` (260-byte wire codec) for a subtree |
| `fluentBeginFrameTheme()` | `&mut Ui` | Syncs `ui.clearColor()` with the persistent theme (`syncFluentThemeClearColor()`) and returns the resolved `FluentTheme` |
| `fluentTheme()` / `fluentThemeConfig()` / `fluentColors()` | `&Ui` | Pure zero-copy reads that never mutate `clearColor`, `SystemEnv`, or `envEpoch` (`readFluentTheme`, `readFluentThemeConfig`, and `readFluentColors` provide `&mut Ui` equivalents) |
| `fluentTypeStyle(ramp)` | `&Ui` | Resolves `FluentTypographyStyle` (`fontSize`, `lineHeight`, `fontWeight`) and applies active `compactDensity` |
| `fluentElevation(level)` | `&Ui` | Resolves `FluentShadowRecipe` (`offsetY`, `blurRadius`, `colorRgba8`) and returns zero shadow for `Rest` or High Contrast |
| `fluentMaterial(kind)` | `&Ui` | Resolves `FluentMaterialRecipe` (`tintRgba8`, `luminosityRgba8`, `fallbackRgba8`, `blurRadius`, `useBackdropBlur`) |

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

## Accent palettes and semantic color tokens

`deriveAccentPalette(baseAccentRgba8)` produces a deterministic opaque 7-shade `AccentPalette` (`light3`, `light2`, `light1`, `accent`, `dark1`, `dark2`, `dark3`). Passing `0u32` (zero alpha) or `FLUENT_DEFAULT_ACCENT_RGBA8` (`#0078D4`) returns the exact Windows 11 blue `fluentDefaultAccentPalette()` (`#99EBFF`, `#4CC2FF`, `#0091F8`, `#0078D4`, `#0067C0`, `#003E92`, `#001A68`).

`FluentColors` contains 63 semantic `U32` RGBA8 tokens grouped into four families:

- **Text (13 tokens).** `textPrimary`, `textSecondary`, `textTertiary`, `textDisabled`, `textOnAccentPrimary`, `textOnAccentSecondary`, `textOnAccentDisabled`, `textOnBrandPrimary`, `textOnBrandSecondary`, `textOnBrandDisabled`, `accentTextPrimary`, `accentTextSecondary`, `accentTextTertiary`.
- **Fill (31 tokens).** Control fills (`controlFillDefault`, `controlFillSecondary`, `controlFillTertiary`, `controlFillDisabled`, `controlFillInputActive`), alternative and subtle fills, accent fills (`accentFillDefault`, `accentFillSecondary`, `accentFillTertiary`, `accentFillDisabled`, `accentFillSelectedTextBackground`), brand fills (`brandFillDefault`, `brandFillSecondary`, `brandFillTertiary`), cards and layers (`cardBackgroundDefault`, `cardBackgroundSecondary`, `layerFillDefault`, `layerFillAlternative`), solid backgrounds (`solidBackgroundBase` through `solidBackgroundQuarternary`), `smokeFillDefault`, and `flyoutBackground`.
- **Stroke (11 tokens).** `controlStrokeDefault`, `controlStrokeSecondary`, `controlStrokeOnAccentDefault`, `controlStrokeOnAccentSecondary`, `controlStrongStrokeDefault`, `cardStrokeDefault`, `surfaceStrokeDefault`, `surfaceStrokeFlyout`, `dividerStrokeDefault`, `focusStrokeOuter`, `focusStrokeInner`.
- **System status (8 tokens).** Paired foreground and background tokens for `systemAttention`, `systemSuccess`, `systemCaution`, and `systemCritical`.

Two contrast details matter when building custom controls:

- **Brand fills versus accent fills.** In Dark mode (`fluentColorsDark`), `brandFill*` uses deep contrast-guarded shades (meeting at least 4.5:1 WCAG AA contrast against white `textOnBrandPrimary`, with at least 1.10:1 separation across rest, hover, and pressed states) for buttons and selection controls, while `accentFill*` uses bright `palette.light2` for indicators such as progress tracks, sliders, focus underlines, and navigation pills.
- **High Contrast (Aquatic).** `fluentColorsHighContrast()` maps tokens onto Windows 11 Aquatic system roles (`#202020` window and button face, `#FFFFFF` text, `#8EE3F0` highlight, `#263B50` highlight text, `#A6A6A6` disabled text, `#75E9FC` hotlight). `fluentStrokeWidth(highContrast)` returns `2.0f32` instead of `1.0f32`, shadows are disabled, and materials fall back to opaque `solidBackgroundBase`.

Color helper functions in `src/theming/pure.clvr` convert between WinUI `#AARRGGBB` and Cuju `0xRRGGBBAA`: `argbToRgba8(color)`, `rgba8ToArgb(rgba)`, and `withAlphaRgba8(rgba, alpha)`.

## Typography ramp

`FluentTypeRamp` defines 8 WinUI 3 text ramps. `fluentTypeRampMetrics(ramp)` returns exact integer metrics (`FluentTypeRampMetrics`), and `fluentTypographyStyle(ramp, compactDensity)` returns `FluentTypographyStyle` (`F32` pixel sizes and `U32` weight).

| Ramp | Font size (px) | Standard line height (px) | Compact line height (px) | Font weight |
| --- | --- | --- | --- | --- |
| `FluentTypeRamp.Caption` | 12 | 16 | 16 | 400 |
| `FluentTypeRamp.Body` | 14 | 20 | 18 | 400 |
| `FluentTypeRamp.BodyStrong` | 14 | 20 | 18 | 600 |
| `FluentTypeRamp.BodyLarge` | 18 | 24 | 22 | 400 |
| `FluentTypeRamp.Subtitle` | 20 | 28 | 26 | 600 |
| `FluentTypeRamp.Title` | 28 | 36 | 34 | 600 |
| `FluentTypeRamp.TitleLarge` | 40 | 52 | 50 | 600 |
| `FluentTypeRamp.Display` | 68 | 92 | 90 | 600 |

## Elevation, motion, materials, and radii

### Radii, strokes, and motion durations

`src/theming/pure.clvr` exports the standard WinUI 3 geometry and duration constants:

- Corner radii: `FLUENT_RADIUS_CONTROL` (`4.0f32`), `FLUENT_RADIUS_OVERLAY` (`8.0f32`), `FLUENT_RADIUS_CARD` (`8.0f32`), `FLUENT_RADIUS_PILL` (`999.0f32`).
- Focus and strokes: `FLUENT_FOCUS_OUTER_PX` (`2.0f32`), `FLUENT_FOCUS_INNER_PX` (`1.0f32`), `FLUENT_FOCUS_MARGIN_PX` (`3.0f32`), `FLUENT_STROKE_WIDTH_PX` (`1.0f32`).
- Durations: `FLUENT_DURATION_FASTER_MS` (`83u32`), `FLUENT_DURATION_FAST_MS` (`167u32`), `FLUENT_DURATION_NORMAL_MS` (`250u32`), `FLUENT_DURATION_SLOW_MS` (`333u32`).

### Elevation levels

`fluentElevationMetrics(level)` maps each `FluentElevation` variant to directional shadow metrics:

| Level | Depth (px) | Offset Y (px) | Blur radius (px) | Light opacity (0 to 255) | Dark opacity (0 to 255) |
| --- | --- | --- | --- | --- | --- |
| `FluentElevation.Rest` | 0 | 0 | 0 | 0 | 0 |
| `FluentElevation.Card` | 8 | 2 | 5 | 25 | 66 |
| `FluentElevation.Tooltip` | 16 | 4 | 9 | 35 | 66 |
| `FluentElevation.Flyout` | 32 | 8 | 17 | 35 | 66 |
| `FluentElevation.Dialog` | 128 | 32 | 65 | 48 | 94 |

### Motion curves

`fluentMotionBezier(curve)` and `fluentMotionCurveMetrics(curve)` define four easing curves:

| Curve | Control points `(x1, y1, x2, y2)` | Default duration (ms) |
| --- | --- | --- |
| `FluentMotionCurve.FastInvoke` | `(0.0, 0.0, 0.0, 1.0)` | 167 (`FLUENT_DURATION_FAST_MS`) |
| `FluentMotionCurve.StrongInvoke` | `(0.1, 0.9, 0.2, 1.0)` | 250 (`FLUENT_DURATION_NORMAL_MS`) |
| `FluentMotionCurve.ControlFastOutSlowIn` | `(0.0, 0.0, 0.0, 1.0)` | 250 (`FLUENT_DURATION_NORMAL_MS`) |
| `FluentMotionCurve.Linear` | `(0.0, 0.0, 1.0, 1.0)` | 83 (`FLUENT_DURATION_FASTER_MS`) |

### Backdrop materials

`fluentMaterialMetrics(kind)` and `fluentMaterialRecipe(kind, colors, isDark, highContrast)` configure five material kinds:

| Material | Blur radius (px) | Backdrop blur | Light tint / luminosity alpha | Dark tint / luminosity alpha |
| --- | --- | --- | --- | --- |
| `FluentMaterialKind.Solid` | 0 | `false` | 255 / 255 | 255 / 255 |
| `FluentMaterialKind.Mica` | 60 | `true` | 128 / 255 | 204 / 255 |
| `FluentMaterialKind.MicaAlt` | 60 | `true` | 128 / 255 | 0 (falls back to 255) / 255 |
| `FluentMaterialKind.Acrylic` | 30 | `true` | 0 / 217 (single-pass tint uses 217) | 38 / 245 (single-pass tint uses 245) |
| `FluentMaterialKind.Smoke` | 0 | `false` | 77 / 0 | 77 / 0 |

## Surface containers and chrome helpers

`src/theming/surface.clvr` provides layout containers that apply theme fills, strokes, corner radii, and elevation shadows automatically:

- `fluentSurface(id, variant = null, elevation = null, radius = null, padding = 0.0f32, gap = 0.0f32, width = 0.0f32, height = 0.0f32, minWidth = 0.0f32, minHeight = 0.0f32, clip = false, backgroundOverride = null, borderOverride = null, testId = "") { ... }` defaults to `FluentSurfaceKind.Layer` and `FluentElevation.Rest`. `FluentSurfaceKind` variants are `Base`, `Secondary`, `Layer`, `LayerAlt`, `Card`, `CardSecondary`, `Acrylic`, and `Smoke`. Passing `Some(0u32)` for `backgroundOverride` or `borderOverride` overrides the color to transparent; `null` keeps the theme default.
- `fluentCard(id, secondary = false, elevation = null, radius = 8.0f32, padding = 12.0f32, gap = 8.0f32, ...)` wraps `fluentSurface` with `FluentSurfaceKind.Card` or `FluentSurfaceKind.CardSecondary`.
- `fluentSurfaceColors(theme, variant)` returns `FluentSurfaceColors(backgroundRgba8, borderRgba8, defaultRadius)`.

Low-level chrome helpers in `src/theming/chrome.clvr` support custom controls that need WinUI 3 elevation borders and focus visuals:

- `fluentFocusRing(bounds, radius = 4.0f32)` and `fluentPaintFocusRing(ui, colors, bounds, radius)` draw the dual-layer WinUI 3 keyboard focus visual (1px `focusStrokeInner` plus 2px `focusStrokeOuter`).
- `fluentPaintElevationSurface` and `fluentPaintElevationSurfaceEdges` paint deflated `InsideBorder` fills and curved top or bottom elevation border strokes (`FluentStrokeEdge.None`, `Bottom`, `Top`) without double-blending translucent borders over backgrounds.
- `fluentPaintElevationShadow`, `fluentPaintSurfaceChrome`, `fluentPaintOverlayChrome`, and `fluentPaintCardChrome` paint shadows and rounded borders consistently on both `GpuScene` and `PaintSink`.

## Verified pure theming core

`src/theming/pure.clvr` has zero external dependencies and carries 23 machine-checked `law` proofs (`bv`, `decide`, `simp`, and `cases` proofs) verified by `clever prove`:

- Lossless roundtrip and channel decomposition of `argbToRgba8`, `rgba8ToArgb`, and `withAlphaRgba8`.
- Monotonicity and guaranteed opacity (`alpha == 255`) of `tintLightChannel`, `shadeDarkChannel`, `fluentDefaultAccentPalette`, and `deriveAccentPalette`.
- Wire-flag packing roundtrip (`packFluentConfigFlags`), mode normalization (`normalizeFluentConfigMode`), and enum discriminant roundtrips for `FluentTypeRamp`, `FluentElevation`, `FluentMotionCurve`, and `FluentMaterialKind`.
- Ordering and validity bounds for typography metrics, elevation shadows, and motion Bezier control points.

Run `clever checks src/theming/pure.clvr --input` and `clever prove src/theming/pure.clvr -o /tmp/pure.proofs.json` to verify zero trap sites and all 23 laws directly.
