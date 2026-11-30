# Pagination

`Pagination` renders a controlled page selector with a smart default layout and compound subparts for custom composition. It follows the shared conventions in [Components](../index.md) and [Layout](./index.md).

## Public API

- `Pagination` requires `page` and `onPageChange`, accepts `totalPages?: number`, `hasNextPage?: boolean`, `siblingCount?: number` (default `1`), and optionally accepts `children`.
- It exposes `Pagination.Prev`, `Pagination.Next`, `Pagination.Item`, `Pagination.Ellipsis`, and `Pagination.List`.
- `Pagination.Item` requires `value: number`, accepts the shared padding props, and accepts an optional `layoutOrder?: number` forwarded to the underlying button's `LayoutOrder`.
- `Pagination.List` optionally accepts explicit children. `Prev` and `Next` accept no props. `Ellipsis` accepts an optional `layoutOrder?: number`, forwarded the same way.
- `mirror?: boolean` (`MirrorElementProps`) opts the pagination out of right-to-left mirroring; see [Right-to-left](#right-to-left).
- `Pagination.Prev`, `Pagination.Next` and `Pagination.List` accept `LayoutOrder?: number`, forwarded to their root. The default layout sets it under `"rtl"`; consumers normally leave it unset.

## Composition

- The root computes the visible page window once and shares the controlled page, normalized page count, computed items, navigation bounds, and clamped page-change function through context.
- With no root children, the component renders `Prev`, `List`, and `Next` in that order. When children are supplied, they fully replace this default composition while retaining context access.
- With no explicit children, `Pagination.List` renders the computed page items, assigning each one's `layoutOrder` from its index in the computed window (rather than its page value or key), so items entering/leaving the window as the page changes stay in the correct left-to-right visual order regardless of Roblox instance creation/parenting order. With children, it renders those children unchanged.
- Compound subparts must be descendants of a `Pagination` root.

## Page window and interaction

- The visible window always includes the first and last pages, includes up to `siblingCount` pages on either side of the current page, and represents each omitted contiguous range with one ellipsis.
- When every page fits within the boundary-and-sibling window (`totalPages <= siblingCount * 2 + 5`), every page is rendered without ellipses.
- Once windowing is active, the total rendered item count (numbered items plus ellipses) is constant at exactly `siblingCount * 2 + 5` regardless of the current page, so the rendered bar's width never changes as the user navigates. Near the start or end of the range, where only one ellipsis is needed, the run of consecutive numbers on that side extends to make up the difference instead of shrinking the total count; the middle case (both ellipses shown) is unaffected.
- `totalPages` and `siblingCount` are floored and cannot be negative. The effective page and emitted changes are clamped to the valid range. A non-positive page count renders no numbered items and disables both navigation controls.
- Without `totalPages` (cursor/unknown-length mode), the page is floored and at least `1` with no upper bound. No page items are computed, so `Pagination.List` renders empty and the default composition is just `Prev` and `Next`. `Prev` is enabled above page `1`. `Next` is enabled only when `hasNextPage` is `true` (unset counts as `false`). Emitted pages are floored and at least `1`. `hasNextPage` is ignored when `totalPages` is given.
- Items use the focus state when selected. Activating an item emits its value. Prev and Next emit the adjacent page and are non-interactive at their bounds.

## Layout and theme

- The root is an auto-sized themed `Container` with an inner border, corner radius, and padding, and nothing else — it imposes no layout of its own, so a custom `children` tree fully controls its own layout (direction, spacing, alignment) rather than being nested inside a layout the root provides.
- The default (no-children) composition provides its own non-wrapping horizontal layout wrapping `Prev`, `List`, and `Next`. `Pagination.List` creates a separate auto-sized container for its own non-wrapping horizontal layout.
- Defaults live under `theme.components.pagination`: root background, border, corner radius, spacing, and padding style the outer control; `item` supplies border thickness, corner radius, padding, typography, shadow, and primary intent colors (including a `disabled` variant) shared by page and navigation buttons.
- Controls use `HoverButton`; default, hover, selected/focus, and disabled visuals resolve through `ColorHelper`. Prev/Next use the disabled variant when at their respective bounds. Navigation chevrons render inside `Container` wrappers.
- Item buttons have no native border (`BorderSizePixel` `0`). When `item.borderThickness` is greater than `0`, each button gets a `UIStroke` child named `Stroke` with `ApplyStrokeMode` `Border`, the default (outer) stroke position, `Thickness` = `item.borderThickness`, and `Color` = the resolved `borderColor` for the button's current state (disabled, else selected/focus, else hover, else default). At thickness `0` (every shipped theme) no stroke is rendered. The stroke follows the item's corner radius.

## Animation

- Page and hover-state changes are instantaneous.

## Right-to-left

Under a `"rtl"` direction (`DirectionProvider`/`CleanUiProvider direction="rtl"`), unless `mirror={false}`:

- The whole control is mirrored: `PaginationPrev` is on the right, `PaginationNext` on the left (default layout `LayoutOrder` `0` for Prev, `-1` for List, `-2` for Next, or `-1` for Next with no list), and pages read right to left (page items/ellipses get `LayoutOrder = -index`, so page 1 is rightmost).
- The arrows swap: Prev shows `chevron-right` and Next `chevron-left` (`Icon` swaps directional icons itself). What each button does is unchanged (Prev still goes to `page - 1`).
- Item padding and shadows mirror through `Padding`/`BoxShadow`. `mirror` reaches every subpart through the pagination context.
- A custom `Pagination.List` with `children` gets the HStack reversal only for children without their own order; `Pagination.Item`/`Ellipsis` take their order from `layoutOrder`, which the caller should flip with `dir.flipLayoutOrder`.

## Implementation notes

- The item `Stroke` is rendered inside `PaginationItemVisual`, not `PaginationButton`: the stroke colour depends on hover/selected state, which is only readable via `HoverButtonContext` below `HoverButton`. Its state resolution must stay in sync with the `default`/`hover`/`focus` prop sets passed to `HoverButton` in `PaginationButton`.
- Custom subpart content cannot bypass `PaginationItemVisual` (Item/Prev/Next always render it), so every item button gets the stroke.
- Icons are not flipped in `PaginationItemVisual`: `Icon` already swaps `chevron-left`/`chevron-right` under `"rtl"`, so flipping here too would swap them back. Pass `mirror` instead.
