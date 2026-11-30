# Pie Chart

`Pie` displays proportional values as segments of a circle, with optional per-segment labels, hover highlighting, and click selection. It follows the shared requirements in [Charts](./index.md) and the general conventions in [Components](../index.md).

## Public API

- The component accepts a single required `values: PieValue[]` prop (via `PieProps`), plus `label-distance?`, `label-hover?`, `label-hidden?`, `Label-hidden?` (deprecated), `label-spacing?`, `hover-darken?`, `onChangeSelected?`, and `onClick?`.
- `PieValue`: `value: number`, `color?: Color3`, `label?: string | PieLabel`.
- `PieLabel`: `text?: string`, `spacing?: ScaleSize | "None"`, `content?: React.ReactNode`, `BackgroundColor3?: Color3`, `BorderColor3?: Color3`.
- `PieProps`, `PieValue` and `PieLabel` are exported from `Pie.tsx` and, through the Chart barrel, from the package index (like `BarChart`'s interfaces), per the [Charts](./index.md) interface convention. They are specific to `Pie`, so they stay in its source file.
- `mirror?: boolean` (`MirrorElementProps`) opts the Pie out of right-to-left mirroring; see [Right-to-left](#right-to-left).
- `label-hidden` hides every label. `Label-hidden` (capital `L`) is the pre-2.6.0 name, still accepted but **deprecated**; use `label-hidden`. When both are set, `label-hidden` wins. Neither set = labels shown.

## Segments

- Segment order follows `values` array order, laid out clockwise starting at 12 o'clock (`Top`).
- Each value's share of the circle is `value / totalValue` where `totalValue` is the sum of all `values[].value`.
- **Empty or zero total**: when `totalValue` is not above `0` (an empty `values` array, or all values `0`), the Pie renders no segments and no labels (just its empty root and `HitArea`), never computes a `NaN` share, and hovering never selects a segment (`onChangeSelected` only ever reports `-1`). No error is raised.
- Segments are rendered as a sequence of half-circle radial-gradient masks (one per `Top`/`Bottom` half in use), splitting a single value's wedge across the `Top`/`Bottom` boundary when it doesn't fit within the remaining space of the current half. This is an implementation detail of how proportions become masked colored discs, not a data-facing behavior.
- Without an explicit `color`, a segment uses `theme.components.charts.colors[index % colors.size()]` (the same shared chart palette [Charts](./index.md) describes for other chart types).
- The disc is clipped to a circle via a full corner radius on the outer frame; there is no square/other outer shape option.

## Hover and selection

- Hovering the pie's circular area computes the pointer's angle from center (adjusted for `GuiService`'s inset) and maps it to a normalized position around the circle, then walks `values` in order accumulating percentages to find which segment contains that position; pointer positions outside the inscribed circle (`min(width, height) / 2`) clear the hover.
- The hovered segment's color is darkened (or lightened, if `hover-darken` is negative) by `Lerp`-ing toward black or white by `abs(hover-darken)`. `hover-darken` defaults to `0.2` when omitted. `theme.components.charts.pie.hoverDarken` is declared in the theme shape but is **not read** by the component — there is currently no way to change this default via the theme, only via the `hover-darken` prop per-instance.
- `onChangeSelected(index, value)` fires whenever the hovered index changes (including transitions to no hover, where `index` is `-1` and `value` is `undefined`); it does not fire repeatedly while hovering the same segment.
- `onClick(index, value)` fires on `InputEnded` for `MouseButton1` (i.e. on release) while a segment is currently hovered; releasing outside any segment does not fire it.
- Mouse leaving the whole chart clears the hover the same way as moving outside the inscribed circle.

## Labels

- A value renders a label only when `label` is set, labels aren't hidden (`label-hidden`, or the deprecated `Label-hidden`), and (if `label-hover` is `true`) only while that value's segment is the hovered one.
- Label position is the angular midpoint of the segment's wedge, at a radius of `label-distance` (default `0.3`, range conceptually `0`–`1`) from center — except when there is exactly one value, in which case its label is centered.
- A `string` label, or a `PieLabel` with `text` set, renders as a themed pill: background/border/typography/corner radius/padding each individually overridable per-label (`BackgroundColor3`, `BorderColor3`, `spacing`) and otherwise falling back to `theme.components.charts.pie.labels.*`, which in turn falls back further to the corresponding `theme.components.box.*` value where the pie-label theme field is `undefined`.
- If a `PieLabel` has both `text` and `content` set, `text` takes precedence and `content` is ignored — the label is never rendered as a hybrid.
- A `PieLabel` with only `content` set (no `text`) renders that content directly inside a transparent, auto-sized, centered frame at the computed position, with no background/border/padding/typography applied by `Pie` itself.

## Right-to-left

The circle is a data graphic, not text, so its geometry does not mirror: under `"rtl"` the segments start at the same angle and sweep in the same direction as under `"ltr"`, labels sit at the same angular positions, and hover hit-testing is unchanged. Readers of right-to-left scripts read clockwise pies the same way, and mirroring would make the same data look different depending on the UI language.

What does follow the direction (unless `mirror={false}`) is limited to the horizontal decoration around the disc and inside label pills:

- The `boxShadow` horizontal offset is mirrored (see [BoxShadow](../decorator/boxshadow.md)), and the space reserved for it swaps sides with it, so the disc keeps the same size.
- A label pill's left/right padding swaps (see [Padding](../decorator/padding.md)); with the uniform padding the Pie uses this looks identical. Its `BoxShadow` follows the same rule as above.
- Label text direction is handled by `Text` itself.

`Pie` has no legend; if one is added, its layout and text alignment should mirror.

## Theme

Pie defaults live under `theme.components.charts.pie`:

- `boxShadow` (`CssBoxShadow`, not the general `CssShadow` most other components use) — an optional shadow around the entire disc. When present, extra padding is reserved around the whole chart (spread plus blur, shifted by the shadow offset) so the shadow fits inside the Pie's own bounds.
- `hoverDarken` — declared but currently unused; see above.
- `labels.spacing`, `labels.backgroundColor`, `labels.backgroundTransparency`, `labels.typography`, `labels.borderColor`, `labels.borderThickness`, `labels.cornerRadius` — each falls back to the equivalent `theme.components.box.*` value when undefined (except `spacing` and `typography`, which have no such box fallback and instead fall back to the shared spacing/typography helpers' own defaults).

## Layout

- The chart fills its parent per the shared chart layout specification ([Charts](./index.md)).
- Unlike `BarChart`, `Pie` has no theme-driven tween/animation — segments and labels appear immediately with no grow-in or fade effect.

## Story

A story should demonstrate: string labels, a custom-styled `PieLabel` (background/border override), a `PieLabel` using `content` for fully custom React content, `label-hover` (labels appearing only on hover), and the `onChangeSelected`/`onClick` callbacks. Use `label-hidden` (not the deprecated `Label-hidden`) for a hide-labels toggle, and show an all-zero data set rendering an empty Pie.

## Implementation notes

- `Label-hidden` is marked deprecated only in this spec and the docs: `src/` has no comments, so the type carries no `@deprecated` JSDoc tag. Remove it in the next major.
- The zero-total guard (`hasTotal`) skips the whole `values.forEach` (segments and labels) and short-circuits the `MouseMoved` hit-test to `changeHover(-1)`, so `value / totalValue` is never evaluated with a `0` total.

- **The root is a plain `Frame`, not a `CanvasGroup`.** A `CanvasGroup` draws its subtree to an off-screen texture and only re-captures when something inside changes, so a bad first capture (seen on PS5 when the Pie mounted while the GPU was busy: segments cut wrong, colours overlapping) stayed on screen permanently. Each `CanvasGroup` also costs texture memory, which is tight on consoles. It did nothing else useful: the disc shape comes from each `SegmentFill`'s own `UICorner` (0.5) clipped to half by its `ClipsDescendants` `SegmentWedge`, the `UICorner` (1) sits on `HitArea`, nothing sets `GroupTransparency`/`GroupColor3`, and segment colours are opaque. Don't put it back.
- **The `boxShadow` `UIShadow` now draws unclipped.** Under the old `CanvasGroup` it was clipped to the root's bounds. The `shadowPadding` inset (spread + blur, shifted by the shadow offset) is kept unchanged so the disc's drawn size stays the same for existing users; it now simply leaves room for the shadow inside the Pie's bounds. Labels near the edge (large `label-distance`) are likewise no longer clipped at the root's bounds.
- **Rotated ancestors.** Roblox `ClipsDescendants` stops working under a rotated ancestor, and `SegmentWedge` relies on it to halve each disc. The old `CanvasGroup` root happened to shield that; a Pie placed inside a rotated container will now show unclipped full discs. `Pie` has no rotation of its own, so this only matters for consumers rotating a parent.
- The hover hit-test stays in screen pixels under a `UiScaleRoot`: `MouseMoved` coordinates, `GuiService:GetGuiInset()`, `AbsolutePosition` and `AbsoluteSize` are all screen pixels and nothing is written back as an offset.
- `mirror` is passed straight to the Pie's `Padding` and `BoxShadow` children (the shadow inset, the label pill padding/shadow, and the disc's `completeShadow`). `shadowPadding` is still computed from the unmirrored shadow offset: `Padding`'s left/right swap under `"rtl"` produces exactly the inset for the mirrored `BoxShadow` offset, so don't negate the offset there as well.
