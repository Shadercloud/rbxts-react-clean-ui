# Row

`Row` is the row half of a 12-column responsive grid: it arranges [`Column`](./column.md) children horizontally and supplies them with sizing/breakpoint context. It follows the shared conventions in [Components](../index.md).

## Public API

- Composes `SpacedElementProps` (`spacing`) and `BreakPointElementProps` (`breakpoints`), plus `children`.
- `breakpoints` overrides the active theme's `theme.breakpoints` for resolving which breakpoint the row is currently at.
- `mirror?: boolean` (`MirrorElementProps`) opts this row out of right-to-left mirroring; see [Right-to-left](#right-to-left).

## Layout

- Renders a transparent frame sized `UDim2.fromScale(1, 1)` in width and `AutomaticSize.Y` in height — it fills the parent's width and grows to fit its content vertically.
- Children are arranged with a horizontal `UIListLayout` (`SortOrder.LayoutOrder`) that wraps (`Wraps={true}`) once accumulated column widths exceed the row's width.
- `spacing` resolves through the shared theme spacing scale (`SpacingHelper.GetPadding`) and is used both as the list layout's `Padding` and, via `RowContext`, in each `Column`'s width calculation.

## Composition with Column

- `Row` measures its own `AbsoluteSize.X`, converts it to design pixels (divided by the [UiScaleRoot](./uiscaleroot.md) scale, `1` without one) and exposes it, along with the resolved spacing `UDim` and current `breakpoint`, to descendants through `RowContext`.
- `breakpoint` is derived from the row's own measured width (not the screen/viewport) via `BreakpointHelper.getBreakpoint`, using `breakpoints` (or the theme default).
- `RowContext.children` is the count of direct children of `Row` whose element type is `Column`; `Column` uses this count to divide `12` evenly across columns that don't specify a `span`. Other content passed as a child of `Row` still renders and participates in the list layout, but does not affect this count.

## Right-to-left

Under a `"rtl"` direction (`DirectionProvider`/`CleanUiProvider direction="rtl"`), unless `mirror={false}`:

- The row's `UIListLayout` gets `HorizontalAlignment.Right`, so a row whose columns don't add up to 12 hugs the right edge, and wrapped lines also start from the right (lines still stack top to bottom).
- Children are reversed the same way as [HStack](./hstack.md#right-to-left): each child without an explicit `LayoutOrder` gets `-i` (first child `0`, rightmost). `Column` forwards `LayoutOrder` to its frame for this.
- When the columns wrap, each line is reversed separately, the same way as HStack's wrapped lines. The first column is at the top right, and lines stack top to bottom. For example, three `span={6}` columns give `Second First` on top and `Third` below on the right.
- Like HStack, the columns are only reversed when the row owns its frame's layout: if a child renders a second list/grid layout into the row's frame (an `HStack` placed straight in a `Row`) or extra `GuiObject`s, the children are passed through exactly as under `"ltr"` (see [HStack](./hstack.md#right-to-left)). A reversed row's columns are never remounted.
- Column widths, spans, breakpoints and the `RowContext` values are unchanged. Under `"ltr"` the layout's `HorizontalAlignment` stays unset and children are untouched.

## Implementation notes

- The `Change.AbsoluteSize` handler stores the raw screen width. The design width (`toDesignPixels(width, useUiScale())`) is computed at render and is what `RowContext.width` and the breakpoint use, so under a [UiScaleRoot](./uiscaleroot.md) a scale change alone re-resolves without a size event.
- The reversal lives in `Row` itself (shared `useMirroredChildOrder` from `Layout.mirror.ts`, always with wrapping on, with its `ref` on `RowLayout`), because `Row` renders its own `UIListLayout` (`RowLayout`, full spacing) rather than an `HStack`. See [HStack](./hstack.md#implementation-notes) for how the line breaks are measured. Column widths arrive a render later through `RowContext.width`, so the line split is re-measured from `RowLayout`'s `AbsoluteContentSize` signal. The ownership check (start unmirrored, check the frame in a layout effect, then reverse) and the reason no order may ever be written in a shared parent are in the same HStack notes; `Row` gets them for free from the hook.
