# Microsoft Fluent Design 2 / WinUI 3 & Fuju Visual Specification for `cuju-fluent`

This document is the authoritative visual and behavioral specification for `cuju-fluent`, derived from Microsoft WinUI 3 (`microsoft/microsoft-ui-xaml`, `Common_themeresources_any.xaml`, `Button_themeresources.xaml`, `TextBox_themeresources.xaml`, `SplitButton_themeresources.xaml`, `CornerRadius_themeresources.xaml`, `DropShadowRecipe.h`) and Fuju (`Fuju.Fluent` `Fluent.cs`, `FluentTokens.md`, `StylePainter.cs`, `ButtonStyles.cs`, `TextFieldStyles.cs`, `SplitButton.cs`).

All WinUI 3 `#AARRGGBB` hex literals are converted to Cuju's `0xRRGGBBAA` (`Rgba8`) packing via `argbToRgba8(...)`.

---

## 1. Curved Split-Stroke Elevation Borders & `InsideBorder` Geometry

WinUI 3 models subtle top/bottom light-catching bevels with 2–3 px linear-gradient border brushes. `cuju-fluent` reproduces these pixel-for-pixel using Fuju's split-stroke quad architecture on top of Cuju's `Ui.paintQuadEdges` and `cuju.wgsl`'s `quarter_ellipse_sdf`.

### 1.1 Elevation Border Brushes (`FluentStrokes`)

| Brush Name | Light Mode (`Main` / `Edge` / `Side`) | Dark Mode (`Main` / `Edge` / `Side`) | High Contrast | Border Widths (`L,T,R,B`) |
|---|---|---|---|---|
| `ControlElevationBorderBrush` | `controlStrokeDefault` / `controlStrokeSecondary` / **`Bottom`** | `controlStrokeDefault` / `controlStrokeSecondary` / **`Top`** | Uniform `controlStrokeDefault` (2 px) | `(1, 1, 1, 1)` |
| `CircleElevationBorderBrush` | `controlStrokeDefault` / `controlStrokeSecondary` / **`Bottom`** | `controlStrokeDefault` / `controlStrokeSecondary` / **`Bottom`** | Uniform `controlStrokeDefault` (2 px) | `(1, 1, 1, 1)` (unsplit via circular guard) |
| `AccentControlElevationBorderBrush` | `controlStrokeOnAccentDefault` / `controlStrokeOnAccentSecondary` / **`Bottom`** | `controlStrokeOnAccentDefault` / `controlStrokeOnAccentSecondary` / **`Bottom`** | Uniform `accentFillDefault` (2 px) | `(1, 1, 1, 1)` |
| `TextControlElevationBorderBrush` | `controlStrokeDefault` / `controlStrongStrokeDefault` / **`Bottom`** | `controlStrokeDefault` / `controlStrongStrokeDefault` / **`Bottom`** | Uniform `controlStrokeDefault` (2 px) | `(1, 1, 1, 1)` |
| `TextControlElevationBorderFocusedBrush` | `controlStrokeDefault` / `accentFillDefault` / **`Bottom`** | `controlStrokeDefault` / `accentFillDefault` / **`Bottom`** | `textPrimary` / `accentFillDefault` / **`Bottom`** (2 px all sides) | `(1, 1, 1, 2)` (`2, 2, 2, 2` in HC) |

**Light vs. Dark `StrokeEdge` Rule:**
- In **Light mode**, `ControlElevationBorderBrush` flips WinUI's 3 px gradient (`ScaleY = -1`) so the stronger shadow-catching `controlStrokeSecondary` (`#29000000`) sits on the **`Bottom`** edge.
- In **Dark mode**, WinUI does not flip the gradient so the subtle top specular highlight `controlStrokeSecondary` (`#18FFFFFF`) sits on the **`Top`** edge.
- `AccentControlElevationBorderBrush`, `TextControlElevationBorderBrush`, and `TextControlElevationBorderFocusedBrush` always place their edge stroke on the **`Bottom`** edge in both Light and Dark modes.
- Pressed and disabled buttons collapse to a uniform border (`FluentStrokeEdge.None`).

### 1.2 `InsideBorder` Background Deflation (`BackgroundSizing`)

Matching Fuju `StylePainter.DeflateInsideBorder`:
- **Standard buttons, Subtle buttons, Text inputs, and ComboBox** use `insideBorder = true` (WinUI `BackgroundSizing="InnerBorderEdge"`).
  - The background fill quad is deflated inward by `(bwLeft, bwTop, bwRight, bwBottom)`:
    - `innerRect = Rect(x + bwL, y + bwT, max(0, w - bwL - bwR), max(0, h - bwT - bwB))`
    - `innerRadii = CornerRadii(max(0, rTL - max(bwL, bwT)), max(0, rTR - max(bwR, bwT)), max(0, rBR - max(bwR, bwB)), max(0, rBL - max(bwL, bwB)))`
  - The deflated fill quad is emitted with zero border (`borderWidths = 0`), followed by transparent-fill border quad(s) at the full outer `bounds` and `radii`.
  - This prevents semi-transparent control fills (`#B3FFFFFF` / `#0FFFFFFF`) and semi-transparent elevation strokes (`#0F000000` / `#12FFFFFF`) from double-blending along the border ring.
- **Accent buttons (and checked ToggleButton / ToggleSplitButton)** use `insideBorder = false` (WinUI `BackgroundSizing="OuterBorderEdge"`).
  - The main quad paints the full-bounds accent background with the main border composited over it, and the split edge quad composites the bottom on-accent shadow stroke over the accent fill.

### 1.3 Curved Corner Tapering via `quarter_ellipse_sdf`

When splitting a border into `main` + `edge` quads via `Ui.paintQuadEdges`, both quads share the **exact same outer `bounds` and `CornerRadii`** (e.g., `(4, 4, 4, 4)`):
- **`FluentStrokeEdge.Bottom`** (e.g., focused `TextBox` with `mainWidth = 1`, `edgeWidth = 2`):
  - Main border quad: `bg = 0`, `border = mainStroke`, `borderWidths = Edges(1, 1, 1, 0)`, `radii = (4, 4, 4, 4)`
  - Edge border quad: `bg = 0`, `border = edgeStroke`, `borderWidths = Edges(0, 0, 0, 2)`, `radii = (4, 4, 4, 4)`
- **`FluentStrokeEdge.Top`** (e.g., Dark-mode Standard `Button` with `mainWidth = 1`, `edgeWidth = 1`):
  - Main border quad: `bg = 0`, `border = mainStroke`, `borderWidths = Edges(1, 0, 1, 1)`, `radii = (4, 4, 4, 4)`
  - Edge border quad: `bg = 0`, `border = edgeStroke`, `borderWidths = Edges(0, 1, 0, 0)`, `radii = (4, 4, 4, 4)`

In `cuju.wgsl`, whenever adjacent edge widths differ (`reduced_x != reduced_y`), the inner border contour evaluates `quarter_ellipse_sdf(cctp_x, cctp_y, ex, ey)` with `ex = max(0, r - reduced_x)` and `ey = max(0, r - reduced_y)`. For `(0, 0, 0, 2)` on `r = 4`, the stroke smoothly curves upward around both bottom 4 px corners and tapers to zero at the vertical tangents—zero overlap with the `(1, 1, 1, 0)` main quad and zero flat rectangular bar artifacts.

### 1.4 `IsCircularShape` Guard

```text
fluentIsCircularShape(bounds, radii) :=
    bounds.height > 0 &&
    (radii.topLeft + radii.bottomLeft) >= (bounds.height - 1.0) &&
    (radii.topRight + radii.bottomRight) >= (bounds.height - 1.0)
```

Splitting top/bottom strokes on a circle or pill (e.g. `height = 20, r = 10`) causes `quarter_ellipse_sdf` to draw a 180° crescent. Whenever `fluentIsCircularShape` is true, `fluentPaintElevationSurface` suppresses the split and paints a single uniform border quad (`mainStrokeRgba8`).

### 1.5 Connected Multi-Part Corners (`SplitButton`, `ToggleSplitButton`)

Adjacent control halves sharing a 1 px divider suppress interior corner radii and interior seam borders:
- **LTR**: Primary (left) uses `CornerRadii(r, 0, 0, r)` + `Edges(bw, bw, 0, bw)`; Secondary (right) uses `CornerRadii(0, r, r, 0)` + `Edges(0, bw, bw, bw)`.
- **RTL**: Mirrored — Primary (right) uses `CornerRadii(0, r, r, 0)` + `Edges(0, bw, bw, bw)`; Secondary (left) uses `CornerRadii(r, 0, 0, r)` + `Edges(bw, bw, 0, bw)`.

---

## 2. Color Tokens (Light / Dark / High Contrast)

### 2.1 Text Tokens

| `FluentColors` Field | WinUI 3 Key | Light (`#AARRGGBB`) | Dark (`#AARRGGBB`) | High Contrast Role (Aquatic default) |
|---|---|---|---|---|
| `textPrimary` | `TextFillColorPrimary` | `#E4000000` | `#FFFFFFFF` | `WindowText` (`#FFFFFF`) |
| `textSecondary` | `TextFillColorSecondary` | `#9E000000` | `#C5FFFFFF` | `WindowText` (`#FFFFFF`) |
| `textTertiary` | `TextFillColorTertiary` | `#72000000` | `#87FFFFFF` | `WindowText` (`#FFFFFF`) |
| `textDisabled` | `TextFillColorDisabled` | `#5C000000` | `#5DFFFFFF` | `GrayText` (`#A6A6A6`) |
| `textOnAccentPrimary` | `TextOnAccentFillColorPrimary` | Readable contrast on `accentFillDefault` (`#FFFFFF` / `#000000`) | Readable contrast on `accentFillDefault` (`#000000` for bright `AccentLight2` / `#FFFFFF`) | `HighlightText` (`#263B50`) |
| `textOnAccentSecondary` | `TextOnAccentFillColorSecondary` | `#B3FFFFFF` / `#80000000` | `#80000000` / `#B3FFFFFF` | `HighlightText` (`#263B50`) |
| `textOnAccentDisabled` | `TextOnAccentFillColorDisabled` | `#FFFFFFFF` | `#87FFFFFF` | `GrayText` (`#A6A6A6`) |
| `textOnBrandPrimary` | `colorNeutralForegroundOnBrand` | Readable contrast on `brandFill*` (`#FFFFFF` for standard presets; `#000000` for bright custom accents) | Readable contrast on `brandFill*` (`#FFFFFF` for standard presets; `#000000` for bright custom accents) | `HighlightText` (`#263B50`) |
| `textOnBrandSecondary` | `colorNeutralForegroundOnBrand` (secondary) | `#B3FFFFFF` / `#80000000` | `#B3FFFFFF` / `#80000000` | `HighlightText` (`#263B50`) |
| `textOnBrandDisabled` | `TextOnAccentFillColorDisabled` | `#FFFFFFFF` | `#87FFFFFF` | `GrayText` (`#A6A6A6`) |
| `accentTextPrimary` | `AccentTextFillColorPrimary` | `AccentDark2` | `AccentLight3` | `Hotlight` (`#75E9FC`) |
| `accentTextSecondary` | `AccentTextFillColorSecondary` | `AccentDark3` | `AccentLight3` | `Hotlight` (`#75E9FC`) |
| `accentTextTertiary` | `AccentTextFillColorTertiary` | `AccentDark1` | `AccentLight2` | `Hotlight` (`#75E9FC`) |

### 2.2 Fill & Surface Tokens

| `FluentColors` Field | WinUI 3 Key | Light (`#AARRGGBB`) | Dark (`#AARRGGBB`) | High Contrast Role |
|---|---|---|---|---|
| `controlFillDefault` | `ControlFillColorDefault` | `#B3FFFFFF` | `#0FFFFFFF` | `ButtonFace` (`#202020`) |
| `controlFillSecondary` | `ControlFillColorSecondary` | `#80F9F9F9` | `#15FFFFFF` | `ButtonFace` |
| `controlFillTertiary` | `ControlFillColorTertiary` | `#4DF9F9F9` | `#08FFFFFF` | `ButtonFace` |
| `controlFillDisabled` | `ControlFillColorDisabled` | `#4DF9F9F9` | `#0BFFFFFF` | `ButtonFace` |
| `controlFillInputActive` | `ControlFillColorInputActive` | `#FFFFFFFF` | `#B31E1E1E` | `ButtonFace` |
| `subtleFillTransparent` | `SubtleFillColorTransparent` | `#00FFFFFF` | `#00FFFFFF` | Transparent (`#00000000`) |
| `subtleFillSecondary` | `SubtleFillColorSecondary` | `#09000000` | `#0FFFFFFF` | `ButtonFace` |
| `subtleFillTertiary` | `SubtleFillColorTertiary` / `colorSubtleBackgroundPressed` | `#14000000` | `#0AFFFFFF` | `ButtonFace` |
| `subtleFillDisabled` | `SubtleFillColorDisabled` | `#00FFFFFF` | `#00FFFFFF` | Transparent |
| `accentFillDefault` | `AccentFillColorDefault` / `colorCompoundBrandBackground` | `AccentDark1` (indicator / compound brand) | `AccentLight2` (bright indicator; `>= 3:1` vs `#202020` across standard/gallery presets) | `Highlight` (`#8EE3F0`) |
| `accentFillSecondary` | `AccentFillColorSecondary` / `colorCompoundBrandBackgroundHover` | `AccentDark1` @ 90% (`0xE6`) | `AccentLight2` @ 90% (`0xE6`) | `Highlight` |
| `accentFillTertiary` | `AccentFillColorTertiary` / `colorCompoundBrandBackgroundPressed` | `AccentDark1` @ 80% (`0xCC`) | `AccentLight2` @ 80% (`0xCC`) | `Highlight` |
| `accentFillDisabled` | `AccentFillColorDisabled` | `#37000000` | `#28FFFFFF` | `Window` (`#202020`) |
| `accentFillSelectedTextBackground` | `AccentFillColorSelectedTextBackground` | `Accent` | `Accent` | `Highlight` |
| `brandFillDefault` | `colorBrandBackground` | `AccentDark1` (or darkened toward black to keep `>= 4.5:1` vs `#FFFFFF`, e.g. KDE Breeze `#3DAEE9` -> `#29779E`) | `AccentDark1` (or darkened toward black to keep `>= 4.5:1` vs `#FFFFFF`, matches Fluent UI v9 `brand[70]`) | `Highlight` (`#8EE3F0`) |
| `brandFillSecondary` | `colorBrandBackgroundHover` | `AccentDark2` (or contrast-guarded fallback mix keeping `>= 4.5:1` vs `#FFFFFF` and `>= 1.10:1` vs rest) | `Accent` (or contrast-guarded midpoint/mix fallback; opaque, matches Fluent UI v9 `brand[80]`, `>= 4.5:1` vs `#FFFFFF` and `>= 1.10:1` vs rest) | `Highlight` |
| `brandFillTertiary` | `colorBrandBackgroundPressed` | `AccentDark3` (or contrast-guarded mix fallback keeping `>= 4.5:1` vs `#FFFFFF` and `>= 1.10:1` vs rest/hover) | `AccentDark2` (or contrast-guarded mix fallback; opaque, matches Fluent UI v9 `brand[40]`, `>= 4.5:1` vs `#FFFFFF` and `>= 1.10:1` vs rest/hover) | `Highlight` |
| `cardBackgroundDefault` | `CardBackgroundFillColorDefault` | `#B3FFFFFF` | `#0DFFFFFF` | `Window` |
| `cardBackgroundSecondary` | `CardBackgroundFillColorSecondary` | `#80F6F6F6` | `#08FFFFFF` | `Window` |
| `layerFillDefault` | `LayerFillColorDefault` | `#80FFFFFF` | `#4C3A3A3A` | `Window` |
| `layerFillAlt` | `LayerFillColorAlt` | `#FFFFFFFF` | `#0DFFFFFF` | `Window` |
| `solidBackgroundBase` | `SolidBackgroundFillColorBase` | `#FFF3F3F3` | `#FF202020` | `Window` |
| `solidBackgroundSecondary` | `SolidBackgroundFillColorSecondary` | `#FFEEEEEE` | `#FF1C1C1C` | `Window` |
| `solidBackgroundTertiary` | `SolidBackgroundFillColorTertiary` | `#FFF9F9F9` | `#FF282828` | `Window` |
| `solidBackgroundQuarternary` | `SolidBackgroundFillColorQuarternary` | `#FFFFFFFF` | `#FF2C2C2C` | `Window` |
| `smokeFillDefault` | `SmokeFillColorDefault` | `#4D000000` | `#4D000000` | `Window` |
| `flyoutBackground` | `AcrylicInAppFillColorDefaultFallback` | `#FFF9F9F9` | `#FF2C2C2C` | `Window` |

**Fluent UI v9 Brand Surface vs. Accent Indicator Split:**
- **Brand-filled interactive surfaces** (`brandFillDefault` / `brandFillSecondary` / `brandFillTertiary` paired with `textOnBrandPrimary` / `textOnBrandSecondary` / `textOnBrandDisabled`) correspond to Fluent UI v9 `colorBrandBackground` / `Hover` / `Pressed` and `colorNeutralForegroundOnBrand` (`#FFFFFF`). Accent `Button`, checked `ToggleButton`, Accent `SplitButton`, checked `ToggleSplitButton`, checked/indeterminate `CheckBox`, selected `RadioButton`, checked `ToggleSwitch`, dialog/teaching-tip Accent action buttons, and checked `CommandBar` toggle buttons ALWAYS use white foreground (`#FFFFFF`) in both Light and Dark modes (High Contrast uses `FLUENT_HC_HIGHLIGHT_TEXT`), darkening brighter desktop or custom accents (such as KDE Plasma Breeze `#3DAEE9` or `#FFD700`) toward black while preserving hue so all three states maintain `>= 4.5:1` WCAG AA contrast against white and `>= 1.10:1` pairwise separation.
- **Accent indicators on dark/light surfaces** (`accentFillDefault` / `accentFillSecondary` / `accentFillTertiary` paired with `textOnAccent*`) correspond to Fluent UI v9 `colorCompoundBrandBackground` / `colorCompoundBrandStroke`. In Dark mode, `accentFill*` uses `AccentLight2` (maintaining `>= 3:1` against `#202020` across standard and gallery presets) so progress bars, progress rings, text-field focus underlines, slider active tracks/dots, navigation pills, and selector bars remain high-contrast on dark backgrounds.

### 2.3 Stroke Tokens

| `FluentColors` Field | WinUI 3 Key | Light (`#AARRGGBB`) | Dark (`#AARRGGBB`) | High Contrast Role |
|---|---|---|---|---|
| `controlStrokeDefault` | `ControlStrokeColorDefault` | `#0F000000` | `#12FFFFFF` | `ButtonText` (`#FFFFFF`) |
| `controlStrokeSecondary` | `ControlStrokeColorSecondary` | `#29000000` | `#18FFFFFF` | `ButtonText` |
| `controlStrokeOnAccentDefault` | `ControlStrokeColorOnAccentDefault` | `#14FFFFFF` | `#14FFFFFF` | `ButtonText` |
| `controlStrokeOnAccentSecondary` | `ControlStrokeColorOnAccentSecondary` | `#66000000` | `#23000000` | `ButtonText` |
| `controlStrongStrokeDefault` | `ControlStrongStrokeColorDefault` | `#72000000` | `#8BFFFFFF` | `ButtonText` |
| `cardStrokeDefault` | `CardStrokeColorDefault` | `#0F000000` | `#19000000` | `WindowText` |
| `surfaceStrokeDefault` | `SurfaceStrokeColorDefault` | `#66757575` | `#66757575` | `WindowText` |
| `surfaceStrokeFlyout` | `SurfaceStrokeColorFlyout` | `#0F000000` | `#33000000` | `WindowText` |
| `dividerStrokeDefault` | `DividerStrokeColorDefault` | `#0F000000` | `#15FFFFFF` | `WindowText` |
| `focusStrokeOuter` | `FocusStrokeColorOuter` | `#E4000000` | `#FFFFFFFF` | `WindowText` |
| `focusStrokeInner` | `FocusStrokeColorInner` | `#B3FFFFFF` | `#B3000000` | `Window` |

### 2.4 Default 7-Shade Accent Palette (Windows 11 Blue)

| Shade | `Light3` | `Light2` | `Light1` | `Accent` | `Dark1` | `Dark2` | `Dark3` |
|---|---|---|---|---|---|---|---|
| Hex | `#99EBFF` | `#4CC2FF` | `#0091F8` | `#0078D4` | `#0067C0` | `#003E92` | `#001A68` |

### 2.5 System Status Tokens

| Role | Light Foreground / Background | Dark Foreground / Background | High Contrast |
|---|---|---|---|
| Attention | `Accent` / `#80F6F6F6` | `AccentLight2` / `#08FFFFFF` | `Highlight` / `Window` |
| Success | `#FF0F7B0F` / `#FFDFF6DD` | `#FF6CCB5F` / `#FF393D1B` | `WindowText` / `Window` |
| Caution | `#FF9D5D00` / `#FFFFF4CE` | `#FFFCE100` / `#FF433519` | `WindowText` / `Window` |
| Critical | `#FFC42B1C` / `#FFFDE7E9` | `#FFFF99A4` / `#FF442726` | `WindowText` / `Window` |

---

## 3. Corner Radii, Strokes & Focus Visual

| Token | Value | Usage |
|---|---|---|
| `ControlCornerRadius` (`FLUENT_RADIUS_CONTROL`) | `4 px` | Buttons, TextBox, ComboBox, list items, tooltips, progress bars |
| `OverlayCornerRadius` (`FLUENT_RADIUS_OVERLAY`) | `8 px` | Flyouts, MenuFlyout, ContentDialog, TeachingTip, cards (`FLUENT_RADIUS_CARD = 8 px`) |
| `PillCornerRadius` (`FLUENT_RADIUS_PILL`) | `999 px` (clamped to `h / 2`) | ToggleSwitch track, pills, badges |
| `ControlStrokeWidth` (`FLUENT_STROKE_WIDTH_PX`) | `1 px` (`2 px` in High Contrast) | Control & surface borders |
| `TextControlFocusedBorderBottom` | `2 px` | Focused text input bottom accent border (`1, 1, 1, 2`; `2, 2, 2, 2` in HC) |
| `FocusVisualSecondaryThickness` (`FLUENT_FOCUS_INNER_PX`) | `1 px` | Inner keyboard focus ring (`focusStrokeInner`) |
| `FocusVisualPrimaryThickness` (`FLUENT_FOCUS_OUTER_PX`) | `2 px` | Outer keyboard focus ring (`focusStrokeOuter`) |
| `FocusVisualMargin` (`FLUENT_FOCUS_MARGIN_PX`) | `3 px` (`-3` outset) | Dual-layer focus ring outset; painted only when `ui.isFocusVisible(nodeId)` |

---

## 4. Typography Ramp (`FluentTypeRamp`)

Primary family: `Segoe UI Variable` (`Small` / `Text` / `Display` optical sizes) -> `Segoe UI` -> platform interface font.

| Ramp | Font Size | Line Height (Standard / Compact) | Font Weight |
|---|---|---|---|
| `Caption` | `12 px` | `16 px` / `16 px` | `400` (Regular) |
| `Body` | `14 px` | `20 px` / `18 px` | `400` (Regular) |
| `BodyStrong` | `14 px` | `20 px` / `18 px` | `600` (SemiBold) |
| `BodyLarge` | `18 px` | `24 px` / `22 px` | `400` (Regular) |
| `Subtitle` | `20 px` | `28 px` / `26 px` | `600` (SemiBold) |
| `Title` | `28 px` | `36 px` / `34 px` | `600` (SemiBold) |
| `TitleLarge` | `40 px` | `52 px` / `50 px` | `600` (SemiBold) |
| `Display` | `68 px` | `92 px` / `90 px` | `600` (SemiBold) |

---

## 5. Elevation Depths & Shadow Parameters (`FluentElevation`)

WinUI 3 layering depths (`DropShadowRecipe.h` with `e = min(64, depth / 2)` and `blurRadius = e + 1`). Shadows are disabled (`0`) in High Contrast mode and for `Layer` / `Control` (`Rest`) depths where elevation borders convey depth.

| Level | Depth (`px`) | `offsetY` (`px`) | `blurRadius` (`px`) | Cuju `sigma` (`blurRadius * 0.5`) | Light Alpha (byte) | Dark Alpha (byte) |
|---|---|---|---|---|---|---|
| `Layer` (`Rest`) | `1` | `0` | `0` | `0.0` | `0` | `0` |
| `Control` (`Rest`) | `2` | `0` | `0` | `0.0` | `0` | `0` |
| `Card` | `8` | `2` | `5` | `2.5` | `25` (`~0.10`) | `66` (`~0.26`) |
| `Tooltip` | `16` | `4` | `9` | `4.5` | `35` (`~0.14`) | `66` (`~0.26`) |
| `Flyout` | `32` | `8` | `17` | `8.5` | `35` (`~0.14`) | `66` (`~0.26`) |
| `Dialog` | `128` | `32` | `65` | `32.5` | `48` (`~0.19`) | `94` (`~0.37`) |

---

## 6. Motion Durations & Easings (`FluentMotion`)

| Token | Duration | Easing Curve (`cubic-bezier`) | Usage |
|---|---|---|---|
| `ControlFaster` (`FLUENT_DURATION_FASTER_MS`) | `83 ms` | Linear `(0, 0, 1, 1)` | Button background `BrushTransition`, opacity & color state fades |
| `ControlFast` (`FLUENT_DURATION_FAST_MS`) | `167 ms` | `FastOutSlowIn` `(0, 0, 0, 1)` | Fast invoke, direct exits, collapse |
| `ControlNormal` (`FLUENT_DURATION_NORMAL_MS`) | `250 ms` | `FastOutSlowIn` `(0, 0, 0, 1)` | Standard transitions, menu popup slide |
| `ControlSlow` (`FLUENT_DURATION_SLOW_MS`) | `333 ms` | `FastOutSlowIn` `(0, 0, 0, 1)` | Larger entrances, expander expand |
| `PointToPoint` | `250 ms` | `PointToPoint` `(0.55, 0.55, 0, 1)` | Existing element repositioning |
| `StrongInvoke` | `250 ms` | `StrongInvoke` `(0.1, 0.9, 0.2, 1)` | Reposition / popup entrance impulse |

---

## 7. Control Sizing & Spacing Metrics

| Control / Metric | Standard Density | Compact Density | Notes |
|---|---|---|---|
| `Button` / `ToggleButton` / `SubtleButton` | minHeight `32 px`, padX `12 px`, radius `4 px` | height `28 px`, padX `8 px` | `83 ms` linear background transition |
| `SplitButton` / `ToggleSplitButton` | height `32 px`, divider `1 px`, secondary width `32 px`, chevron `12 px` | height `28 px` | Connected corners `(4,0,0,4)` + `(0,4,4,0)` (mirrored in RTL); `Alt+Down` / `F4` opens menu |
| `DropDownButton` | height `32 px`, chevron `12 px`, gap `8 px` | height `28 px` | Standard/Subtle elevation surface |
| `TextBox` / `PasswordBox` / `NumberBox` / `AutoSuggestBox` / `ComboBox` | minHeight `32 px`, minWidth `64 px` (default auto `120–260 px`), radius `4 px` | height `28 px` | Text padding `10–11 px` start; focused bottom accent `2 px` |
| `CheckBox` | box `20 × 20 px`, radius `4 px`, stroke `1 px`, row minHeight `32 px` | `20 × 20 px`, row `28 px` | Label gap `8 px` |
| `RadioButton` | circle `20 × 20 px`, stroke `1 px`, inner dot `12 px` | `20 × 20 px` | Circular guard prevents split-stroke crescent |
| `ToggleSwitch` | track `40 × 20 px`, radius `10 px`, knob `12 px` (hover `14 px`) | `40 × 20 px` | Pill guard prevents split-stroke crescent |
| Spacing (`FluentMetrics`) | Button/Header `8 px`, Label/Content `12 px`, Surface padding `16 px` | — | Matches WinUI `content-basics` |
