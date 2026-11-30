# HStack

`HStack` is a layout-only primitive: it renders a horizontal `UIListLayout` alongside its children rather than an instance of its own, so it must be rendered inside an existing `Frame`/`ScrollingFrame` (for example a [`Container`](./container.md)) to have any visible effect. It follows the shared conventions in [Components](../index.md).

## Public API

- `valign` sets the list layout's `VerticalAlignment`.
- `HorizontalFlex` sets `UIFlexAlignment` for distributing children along the main axis (e.g. `SpaceEvenly`).
- `Wraps` defaults to `true` (children wrap onto new rows on overflow) and can be disabled.
- `Padding` (a raw `UDim`) overrides the spacing derived from `spacing`.
- `Event`/`Change` are forwarded to the underlying `UIListLayout` instance.
- `mirror?: boolean` (`MirrorElementProps`) opts this stack out of right-to-left mirroring; see [Right-to-left](#right-to-left).

## Layout

- Without an explicit `Padding`, spacing between children is `ceil(SpacingHelper.GetPadding(theme, spacing) / 2)` pixels — half (rounded up) of what [`VStack`](./vstack.md) uses for the same `spacing` value. This asymmetry is inherent to the current implementation; use `Padding` directly if a specific pixel gap is required regardless of axis.

## Right-to-left

Under a `"rtl"` direction (`DirectionProvider`/`CleanUiProvider direction="rtl"`), unless `mirror={false}`:

- Start is the right edge. `HorizontalAlignment` is read as start/end and flipped: `Left` becomes `Right` and `Right` becomes `Left`, `Center` is unchanged (a binding is flipped through `map`). When it is not passed, the list layout gets `HorizontalAlignment.Right` (the flipped default `Left`).
- Children are reversed: each direct child element that has **no** `LayoutOrder` prop and renders a `GuiObject` (a library component, or a `frame`/`textlabel`/`textbutton`/`textbox`/`imagelabel`/`imagebutton`/`scrollingframe`/`viewportframe`/`videoframe`/`canvasgroup` host element) is given `LayoutOrder = -i`, where `i` is its 0-based position among those children (so the first child is `0` and sits rightmost). Children with an explicit `LayoutOrder` keep it (`LayoutOrder` is not a Left/Right prop), so a component that already orders its own row with `dir.flipLayoutOrder` isn't flipped twice. Fragments and non-`GuiObject` hosts (`uipadding`, `uicorner`, ...) are left alone and not counted.
- With `Wraps` (the default), lines are split where they would break left to right, then each line is reversed: the first child is at the top right, each line starts at the right edge, and lines stack top to bottom. For example, 8 children with room for 6 per line give `F E D C B A` on top and `H G` below, both right-aligned. A stack that fits on one line gets `0, -1, -2, ...` as above. Wrapped lines get other non-positive orders that sort line by line, so don't rely on the exact values.
- On the first mount of a stack that wraps, the line split is measured after layout and applied in the same frame, so the stack never draws in the wrong order. After that it re-measures when the parent's size or the layout's `AbsoluteContentSize` changes.
- Under `"ltr"` (or no provider), or with `mirror={false}`, nothing changes: `HorizontalAlignment` is the value passed (unset when not passed), and children are passed through untouched.

## Implementation notes

- `HorizontalAlignment` goes through `mirrorHorizontalAlignment` (`Layout.mirror.ts`, shared with `VStack` and `FlexItem`), which returns the input untouched unless `dir.mirrored`, so `"ltr"` never writes a value that wasn't passed. Library callers (Button, Toast, ProgressBar) pass their left-to-right alignment and forward `mirror`; they must not pre-flip it, or it double-flips back to left-to-right.
- Explicit child `LayoutOrder`s are deliberately not flipped: components that order their own row with `dir.flipLayoutOrder` (Button, Badge, Checkbox, Toast, Menu, ...) would be turned back to left-to-right.
- The child reversal (`mirrorChildOrder` in `Layout.mirror.ts`) walks `children` by hand and uses `React.cloneElement`, not `React.Children.map`: `Children.map` re-keys every child (`.$key`), which renames the instances and remounts them when the direction changes. It copies the children table key for key, so `cond && <X/>` holes stay holes.
- `isOrderable` compares host types case-insensitively (`element.type.lower()`) against the lowercase GuiObject class list: `@rbxts/react` stores a host element's `type` as the ClassName (`"Frame"`), not the JSX tag (`"frame"`). Before this fix, native children were never reversed. `UI*` instances (`UIPadding`, `UIListLayout`, `UIFlexItem`, ...) aren't in the list, so they are skipped.
- Wrapped lines (`useMirroredChildOrder` in `Layout.mirror.ts`, shared with `Row`): negating `LayoutOrder` reverses the whole sequence before the engine wraps it, so the first child ended up on the bottom line. `UIListLayout` can't fill right to left, so the hook finds the line breaks itself. In a `useLayoutEffect` it collects the stack's own children (the parent's visible `GuiObject`s whose `LayoutOrder` maps back to a child index) and writes ascending `LayoutOrder`s to them directly. It then reads `AbsolutePosition`/`AbsoluteSize` to group them into rows (vertically overlapping boxes share a row, so `valign="Center"` with mixed heights still works), restores the original orders, and stores each row's first index in state (`lineStarts`). Orders are then `start + end - i - (count - 1)` within each line: `-i` for a single line.
- That probe is synchronous because Roblox recomputes layout when `AbsolutePosition`/`AbsoluteSize`/`AbsoluteContentSize` are read (measured in Studio: a reorder or resize shows up on the next read without a frame wait). The state update from a layout effect re-renders before the frame draws.
- The line split always comes from the ascending probe, never from the current reversed layout. Measuring the reversed rows would give breaks counted from the end, and comparing against them can oscillate when widths differ. With non-uniform widths the reversed line can still wrap differently from the probe, so first-child-top-right is only exact for widths the engine wraps the same both ways. If the current layout is a single line with no stored breaks, the write-probe is skipped (a single line is order independent).
- Absolute positioning (Hearthstead's `RightToLeftFlow`) was rejected: it would drop `HorizontalFlex`/`UIFlexItem` (which Fieldset relies on), `Padding`/`VerticalAlignment` handling and the parent's `UIPadding`, and change the instance tree.
- The re-measure signals skip when `AbsoluteContentSize` and the parent's `AbsoluteSize` equal the values recorded after the last measure. The probe's own temporary writes can fire deferred change events, and without that guard they would trigger a measure every frame.
- If two of the parent's children map to the same order (a child with an explicit `LayoutOrder` that collides, or a custom component that doesn't forward `LayoutOrder`), the probe bails and the current orders stay. Under `"ltr"`, `mirror={false}` or `Wraps={false}` the hook does nothing beyond a `ref` on the `UIListLayout` (not an instance property).
- The `LayoutOrder` clone only takes effect on children whose component forwards `LayoutOrder` to its root instance. A custom component that ignores the prop keeps its position (tie order). Fragment children are skipped because cloning a prop onto a Fragment is invalid, and non-`GuiObject` host elements are skipped because `LayoutOrder` doesn't exist on them (setting it errors at runtime).
