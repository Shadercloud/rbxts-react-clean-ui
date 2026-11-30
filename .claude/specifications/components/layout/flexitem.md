# FlexItem

`FlexItem` is a [`Container`](./container.md) that additionally participates in a parent's `UIListLayout` as a flexible item and, by default, lays out its own children horizontally. It follows the shared conventions in [Components](../index.md).

## Public API

- Extends `ContainerProps` (all of `Container`'s sizing/position/z-index/group props) plus `children`.
- `mode` sets `UIFlexItem.FlexMode` and defaults to `"Grow"` (also accepts `"None"`, `"Shrink"`, `"Fill"`, `"Custom"`).
- `GrowRatio`/`ShrinkRatio`/`ItemLineAlignment` map directly to the same `UIFlexItem` properties (`ItemLineAlignment` = this item's cross-axis alignment within its parent's flex line; unset = the parent layout's).
- `align` sets the `HorizontalAlignment` of `FlexItem`'s own internal `UIListLayout`, controlling how *its* children are aligned within it. `HorizontalFlex` sets that layout's `HorizontalFlex`.
- `direction?: "horizontal" | "vertical"` sets the internal layout's `FillDirection`. Unset = `"horizontal"`, as before. `"vertical"` stacks the children top-to-bottom with the same `align`/`HorizontalFlex` and no padding (it is not a `VStack`: no default `HorizontalFlex = Fill`, no theme gap).
- `layout?: boolean` — `false` renders no internal `UIListLayout` at all, so the children can bring their own (e.g. a `VStack` or `HStack` with its gap/flex settings). `align`, `HorizontalFlex` and `direction` then have no effect. Unset/`true` = the internal layout is rendered, as before.
- `mirror?: boolean` (`MirrorElementProps`) opts this item (and, through the spread props, its `Container`) out of right-to-left mirroring; see [Right-to-left](#right-to-left).

## Composition

- Renders a `UIFlexItem` (`FlexItemConstraint`) and, unless `layout={false}`, a `UIListLayout` (`FlexItemLayout`) as additional children passed into the underlying `Container`, alongside `props.children`.
- The `UIFlexItem` only affects layout when `FlexItem` is placed as a direct child of a frame governed by a `UIListLayout` — i.e. inside another layout primitive such as [`Row`](./row.md), [`HStack`](./hstack.md), or [`VStack`](./vstack.md) (or a raw frame with its own `uilistlayout`). Used outside such a parent, `mode`/`GrowRatio`/`ShrinkRatio` have no visible effect.
- `group: true` (inherited from `ContainerProps`) with a [`Group`](./group.md) ancestor sizes like [Container's group sizing](./container.md#group-sizing): the default width (no `Size`/`width`/`height`) is the group's shared width, and the children are measured and reported through a `Group.Element` frame. The flex behaviour is kept:
  - `FlexItemConstraint` stays a direct child of the root, so `mode`/`GrowRatio`/`ShrinkRatio`/`ItemLineAlignment` work as without `group`.
  - Unless `layout={false}`, the root keeps a `FlexItemLayout` (`direction`, `align`, no `HorizontalFlex`) that places the `GroupElement` frame, and the `GroupElement` frame holds a second layout, `FlexItemContentLayout` (`direction`, `HorizontalFlex`), that lays out the children. So `align` positions the content inside the flexed width as before. `HorizontalFlex` only acts inside the content-hugging `GroupElement` frame, where there is no free space, so it has no visible effect with `group`.
  - With `layout={false}` there is no layout at either level; children bring their own inside the `GroupElement` frame.
  - Without a `Group` ancestor (or without `group`) the tree is exactly the ungrouped one.
- A filling column holding a vertical stack is `<FlexItem layout={false}><VStack>...</VStack></FlexItem>` (or `direction="vertical"` when no gap is needed).

## Right-to-left

Under a `"rtl"` direction (`DirectionProvider`/`CleanUiProvider direction="rtl"`), unless `mirror={false}`:

- `align` is read as start/end and flipped on its list layout (`FlexItemLayout`): `Left` becomes `Right` and `Right` becomes `Left`, `Center` is unchanged, for an enum, a `"Left"`/`"Right"`/`"Center"` string (stays a string) or a binding (flipped through `map`). So `<FlexItem align="Right">` sits at the left edge under rtl. When `align` is not passed, the layout gets `HorizontalAlignment.Right`.
- The `Container` it renders mirrors its default position as described in [Container](./container.md#right-to-left).
- Under `"ltr"` or with `mirror={false}` the layout gets `align` exactly as passed (unset when it is).

## Implementation notes

- `align` goes through `mirrorHorizontalAlignment` (`Layout.mirror.ts`, shared with `HStack`/`VStack`). Callers pass their left-to-right `align` and forward `mirror`; pre-flipping it (as `Toast` once did with `dir.mirrored ? "Left" : "Right"`) double-flips.
- With `group`, `FlexItem` renders `Container` with `group={false}` and does the grouping itself: it passes `Size = fromOffset(group.size.X, 0)` plus `AutomaticSize = SizeHelper.GetAutoSize(props)` (the values `Container` would have used) when no `Size`/`width`/`height` is set, and wraps only the children (and `FlexItemContentLayout`) in `Group.Element`. Letting `Container` group put the `UIFlexItem` and the layout inside the measurement frame, where they did nothing: in Studio a `group` `FlexItem` in an `HStack` stayed at its 50 px content width instead of growing to the free 300 px.
- The root `FlexItemLayout` has no `HorizontalFlex` with `group`: `Fill` there would stretch the `GroupElement` frame, which would then report the stretched width back into the group.
- A frame with two `UIListLayout`s lays out unpredictably (only one wins), so a `FlexItem` holding a `VStack`/`HStack` needs `layout={false}`. Keep the `FlexItemLayout` gated on `layout !== false` rather than trying to merge it with a child stack's layout.
