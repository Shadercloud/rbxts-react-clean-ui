# Table

`Table` presents related values in aligned, content-sized columns using a compound-component API. It follows the shared conventions in [Components](../index.md).

## Public API

- `Table` accepts React children, the shared scalable and size element props, and an optional `name`.
- It exposes `Table.Header`, `Table.Body`, `Table.Row`, `Table.Head`, and `Table.Cell` child components.
- `Table.Head` and `Table.Cell` accept either a `text` prop or React children. `text` takes precedence when both are supplied.
- `Table.Head` and `Table.Cell` accept the full shared `PaddingProps` set and an optional horizontal `align` value.
- The table's `scale` selects cell typography and padding; a cell's own `spacing` prop takes precedence for its padding.
- `mirror?: boolean` (`MirrorElementProps`) opts the table out of right-to-left mirroring; see [Right-to-left](#right-to-left).

## Composition and layout

- `Table.Header` identifies heading rows and applies the themed header background. Its top corners match the table's themed corner radius, while its bottom corners remain square.
- `Table.Body` identifies data rows.
- `Table.Row` lays its direct `Table.Head` and `Table.Cell` children out horizontally without wrapping. Their position within the row determines their zero-based column; non-cell children do not consume a column position.
- Every column uses the largest intrinsic width reported by any heading or body cell at that position. The resulting width is shared by that column in every row, so cell boundaries and content remain aligned even when text lengths differ between rows.
- String content is rendered as a single line with the library `Text` component. Keeping intrinsic text unwrapped makes column measurement independent of the cell's provisional width and prevents measurement/layout feedback. Other React children are rendered unchanged, except that any library `Text` inside them that sets neither `TextWrap` nor `TextWrapped` defaults to no wrapping (see [Text](../typography/text.md)), for the same reason. This covers `Text` rendered by other library components used as cell content (Button, Menu, Tabs, ...). An explicit `TextWrap={true}` or `TextWrapped={true}` opts back in. Overlays opened from a cell (Tooltip, Modal, Select dropdown) are not affected. Rows, sections and non-cell children of a section keep the normal wrapping default.
- With no `width` or `Size`, the table hugs its columns horizontally, like an HTML table without an assigned width, and automatically sizes its height to its rows.
- Supplying `width` or `Size` opts into explicit sizing through the shared size-element rules. At an explicit width, each column receives the same proportion of the available width as its intrinsic width bears to the table's total intrinsic width; corresponding columns therefore stay aligned while wider-content columns retain more space.
- `minWidth`/`maxWidth`/`minHeight`/`maxHeight` follow [Min and max size](../index.md#min-and-max-size) and are forwarded to the table's root `Container`. With an explicit `width` (e.g. `"100%"`), columns divide the clamped width proportionally as above. A table with no `width`/`Size` auto-sizes on X to its columns, and `maxWidth` doesn't narrow it (see the shared note on maximums); set a `width` to cap it.
- Intrinsic cell measurement includes resolved cell padding. Each cell reports both on mount (including a deferred post-mount read after Roblox's automatic layout has settled) and whenever its absolute size changes, so the first render does not depend on a later control or prop update to establish column widths. Widths are recalculated when mounted cell content, typography, scale, padding, or composition changes, and removed cells stop contributing to their column's maximum.
- Body rows have a top divider, including the first body row, which separates the body from the header when one is present.

## Theme

Table defaults live under `theme.components.table`:

- `backgroundColor`, `backgroundTransparency`, `borderColor`, `borderThickness`, and `cornerRadius` style the outer table.
- `rowDividerColor` and `rowDividerThickness` style separators between body rows.
- `header.backgroundColor`, `header.backgroundTransparency`, and `header.typography` style heading rows and text.
- `cell.spacing`, `cell.padding`, and `cell.typography` configure cell padding and body text. Per-cell padding props override the theme through the shared padding-resolution rules.

## Right-to-left

Under a `"rtl"` direction (`DirectionProvider`/`CleanUiProvider direction="rtl"`), unless `mirror={false}`:

- Columns are in reverse order: column 1 is rightmost. Each `TableHead`/`TableCell` container gets `LayoutOrder = -columnIndex`, and the row's list layout gets `HorizontalAlignment.Right`.
- Cell alignment flips: the default `align` (`"Left"`) becomes `Right`, an explicit `"Left"`/`"Right"` (or enum) swaps, `Center` stays.
- Cell padding mirrors through `Padding`, and string cells' `Text` follows its own alignment. Column widths, measuring and wrapping are unchanged.
- Under `"ltr"` the cell containers' `LayoutOrder` and the row layout's `HorizontalAlignment` stay unset.

## Implementation notes

- The measurement frame's `Change.AbsoluteSize` handler (`reportResizedMeasurement`) defers the report with `task.defer` instead of calling `reportWidth` synchronously. In the Loom docs preview, `AbsoluteSize` fires inside the runtime's layout flush, and the instance writes from a state update made there never reach the DOM. The table then stays collapsed to 0 px wide with nothing visible. The deferred report only runs if `measurementRef.current` is still that instance, so a cell that unmounts before the defer runs can't re-add a width that `removeWidth` already dropped.
- Measured cell widths are reported in design pixels (`toDesignPixels(AbsoluteSize.X, useUiScale())`), since column widths are written back as offsets. `reportMeasurement` depends on the scale, so a [UiScaleRoot](./uiscaleroot.md) scale change re-reports from the mount effect.
- Custom cell content is wrapped in the internal `TextWrapDefaultContext` (`src/Contexts/textwrap.context.ts`) with value `false`, placed only around the non-string `content` inside `TableCellContent`'s `TableCellMeasurement` frame. A wrapping `Text` there would size itself from the cell's provisional width, change the measured width, and feed back into the column width. The scope is deliberately narrow: an earlier proposal (external PR #4) had `Text` read the table's section context, which also covered the whole header/body subtree and, through React context crossing portals, Tooltip/Modal/Select popups opened from a row. That would have broken Tooltip wrapping and `maxWidth`. The overlay components reset the context to `true` inside their portals for the same reason (see their specs).
- The row's `HStack` is given `mirror={false}` and an explicit `HorizontalAlignment` (`Right` only when mirrored), and each cell sets its own `LayoutOrder` from its column index. The HStack reversal can't be used because the row's direct children are `TableColumnContext.Provider` elements, not the cells. Because of `mirror={false}` the `HStack` doesn't flip that alignment, so the already-flipped value is correct here; if the `mirror={false}` is ever removed, pass `Left` (or nothing) instead.
- `mirror` reaches the sections, rows and cells through an internal `TableMirrorContext`, provided around the root `VStack`.
