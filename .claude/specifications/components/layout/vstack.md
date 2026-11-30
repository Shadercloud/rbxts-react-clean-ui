# VStack

`VStack` is `HStack`'s vertical counterpart: a layout-only primitive that renders a vertical `UIListLayout` alongside its children, with no instance of its own. It follows the shared conventions in [Components](../index.md).

## Public API

- `valign` and `VerticalAlignment` both set `UIListLayout.VerticalAlignment`; `VerticalAlignment` takes precedence when both are supplied.
- `HorizontalFlex` defaults to `Enum.UIFlexAlignment.Fill` (children stretch to the full available width unless a child overrides it); `VerticalFlex` has no default.
- `Padding` (a raw `UDim`) overrides the spacing derived from `spacing`.
- Children are sorted by `LayoutOrder` (`SortOrder.LayoutOrder`).
- `Event`/`Change` are forwarded to the underlying `UIListLayout` instance.
- `mirror?: boolean` (`MirrorElementProps`) opts this stack out of right-to-left mirroring; see [Right-to-left](#right-to-left).

## Layout

- Without an explicit `Padding`, spacing between children is `SpacingHelper.GetPadding(theme, spacing)` pixels — the full value, unlike [`HStack`](./hstack.md)'s halved value for the same `spacing`.

## Right-to-left

Under a `"rtl"` direction (`DirectionProvider`/`CleanUiProvider direction="rtl"`), unless `mirror={false}`:

- `HorizontalAlignment` is read as start/end and flipped: `Left` becomes `Right` and `Right` becomes `Left`, `Center` is unchanged (a binding is flipped through `map`). When it is not passed, the list layout gets `HorizontalAlignment.Right` (children that don't fill the width hug the right edge). Under `"ltr"` or with `mirror={false}` it is the value passed (unset when not passed).
- Child order is vertical and not changed. With `Wraps`, wrapped columns still go left to right (Roblox has no right-to-left fill for a vertical list).
