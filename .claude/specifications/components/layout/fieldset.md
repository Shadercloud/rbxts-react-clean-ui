# Fieldset

`Fieldset` pairs a label with a control (an input, select, checkbox, etc.) in a responsive horizontal row that can wrap to a vertical stack at narrow widths. It follows the shared conventions in [Components](../index.md) and the layout-wide notes in [Layout](./index.md).

This is `src/Components/Layout/Fieldset.tsx`, exported from the package root.

## Public API

- `Fieldset` accepts `disabled?: boolean` (default `false`), `checkbox?: boolean` (default `false`), `wrap?: Breakpoint` (default `"lg"`), and the shared `breakpoints` override from `BreakPointElementProps`.
- The component exposes `Fieldset.Label` and `Fieldset.Control` child components, both requiring a `Fieldset` ancestor (each asserts if used outside one).
- `Fieldset.Label` and `Fieldset.Control` both accept only `children: React.ReactNode` — neither takes styling props of its own.
- `Fieldset` renders its `children` directly; consumers place `Fieldset.Label` and `Fieldset.Control` (in either order) inside it. Order in JSX controls visual order — the `checkbox` variant is typically authored with `Fieldset.Control` before `Fieldset.Label` so the checkbox appears before its text.
- `mirror?: boolean` (`MirrorElementProps`) opts the fieldset row out of right-to-left mirroring; see [Right-to-left](#right-to-left).
- `Fieldset.Label` and `Fieldset.Control` also accept `LayoutOrder?: number`, forwarded to their flex item. The fieldset sets it under `"rtl"`; consumers normally leave it unset.

## Label / control coordination

- `Fieldset.Label` renders its children inside an invisible, auto-sized `ImageButton` that fires a shared `labelActivated` `BindableEvent` (created and owned by the parent `Fieldset`, one per `Fieldset` instance) when activated. Clicking/activating the label does not change any state inside `Fieldset` itself.
- `Fieldset` provides `FieldsetContext` (`disabled`, `checkbox`, `labelActivated`) to its subtree. Compatible controls placed inside `Fieldset.Control` — currently `Checkbox`, `Input`, `Select`, `Switch`, and `Textarea` — read this context directly (not through `Fieldset.Control` itself) and connect to `labelActivated` so that activating the label also activates/toggles the control (e.g. clicking a checkbox's label toggles the checkbox; clicking a select's label opens it). This is how "click the label to activate the control" behavior is implemented — `Fieldset` itself has no knowledge of which control is present.
- `disabled` (provided on `FieldsetContext`):
  - `Fieldset.Label` stops firing `labelActivated`, so clicking the label activates nothing. The label looks the same (it only renders the caller's children).
  - `Checkbox`, `Input`, `Select`, `Switch`, and `Textarea` combine it with their own `disabled` (either disables), per [Input → Fieldset disabled](../input/index.md#fieldset-disabled), so they are inert and take their disabled look.
  - `Fieldset.Control` changes nothing itself; it only sizes the slot. Caller-built content inside it (anything other than the controls above) is not disabled.
- `checkbox` changes only the flex sizing of `Fieldset.Control` (see Layout below); it does not change `Fieldset.Label`'s behavior or force any particular child order.

## Layout

- `Fieldset` renders a `Container` (tracking its own `AbsoluteSize.X`, in design pixels under a [UiScaleRoot](./uiscaleroot.md), for breakpoint calculation) wrapping an `HStack` with vertical-centered alignment and `HorizontalFlex={Enum.UIFlexAlignment.Fill}`, containing the `Fieldset.Label`/`Fieldset.Control` children directly.
- `Fieldset.Label` is a fixed-size flex item (`GrowRatio`/`ShrinkRatio` both `0`) — it never grows or shrinks to fill space.
- `Fieldset.Control` grows and shrinks to fill remaining space (`GrowRatio`/`ShrinkRatio` both `1`) in the default (non-`checkbox`) mode. In `checkbox` mode, it behaves like the label — fixed-size (`GrowRatio`/`ShrinkRatio` both `0`) — since a checkbox control should size to its own content rather than stretch.
- Whether the row wraps to a vertical stack is computed from the `Fieldset`'s own measured width against `breakpoints` (`props.breakpoints` or the theme default) and the `wrap` prop: the row wraps at breakpoints at-or-below `wrap` (default `"lg"`) and stays on one line above it. In practice this means the label/control stack vertically at narrow widths and sit side-by-side once the `Fieldset` is wide enough to cross past the `wrap` breakpoint.
- `Fieldset` has no dedicated background, border, or padding of its own; it relies on its parent for those.

## Theme

`Fieldset` reads no `theme.components.fieldset` entry — it has no dedicated themeable visuals. It only reads `theme.breakpoints` as the default for the `breakpoints` prop.

## Story

The story should demonstrate:
- A standard label + text `Input` pairing and a label + `Select` pairing, both showing the label click activating/opening the control.
- A `checkbox`-mode `Fieldset` (`Control` before `Label`) showing that clicking the label toggles the checkbox.
- Resizing the containing width across the `wrap` breakpoint to show the row switching between inline and stacked layouts (e.g. via a numeric width control on the story, similar to other layout stories).
- A `disabled` toggle on the `Fieldset` that greys out its `Input`/`Select`/`Checkbox` controls and stops label clicks from activating them.

## Loom

- A short form-like scene with two or three `Fieldset` rows (a text input, a select, and a checkbox) at a width that keeps them inline, since this is the common usage shown in the existing `dragdrop`/`Fieldset` example scenes elsewhere in the package.

## Right-to-left

Under a `"rtl"` direction (`DirectionProvider`/`CleanUiProvider direction="rtl"`), unless `mirror={false}`:

- The label/control row is reversed: with `Label` before `Control` in JSX, the label is on the right and the control on its left (the checkbox variant, authored `Control` then `Label`, puts the box on the right). This uses the [HStack](./hstack.md#right-to-left) child reversal (`LayoutOrder` `0`, `-1`, ...) and the row hugs the right edge.
- When the row wraps at narrow widths it still stacks top to bottom, with the first slot on top: the label is above the control (the HStack's wrapped-line handling).
- `mirror` reaches the slots through `FieldsetContext.mirror`, so `mirror={false}` keeps the whole row left to right. Controls inside read their own `mirror`.

## Implementation notes

- `Fieldset.Control` does not set `Interactable`/`Active` on its slot to disable arbitrary children: whether an ancestor's `Interactable` blocks input to descendants wasn't verified, and the library controls read `FieldsetContext.disabled` themselves.
- `Fieldset.Label`'s guard is in its `Activated` handler, not in the controls' `labelActivated` listeners alone, so a caller listening to `labelActivated` directly also sees nothing while disabled.
- The `Change.AbsoluteSize` handler stores the raw screen width. The breakpoint resolves against `toDesignPixels(width, useUiScale())` at render, so a [UiScaleRoot](./uiscaleroot.md) can't push the fieldset into a roomier (non-wrapping) layout.
