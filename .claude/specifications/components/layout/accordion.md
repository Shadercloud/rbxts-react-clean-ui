# Accordion

`Accordion` displays vertically stacked sections whose content can be expanded and collapsed. It uses a compound-component API so consumers can compose each section's header and content. It follows the shared conventions in [Components](../index.md).

## Public API

- `Accordion` accepts `children`, `defaultValue`, `value`, `onValueChange`, `collapsible`, `multiple`, `autoSize`, `keepMounted`, `animationDuration`, and `name` props in addition to the scalable element props used by other layout components.
- `multiple` (default `false`) selects the mode. The component's props are `AccordionProps | AccordionMultipleProps`, discriminated on `multiple`:
  - Single mode, `AccordionProps` (`multiple` omitted or `false`): `defaultValue`/`value` are `string`, and `onValueChange` receives `string | undefined` (`undefined` when the open section was collapsed).
  - Multiple mode, `AccordionMultipleProps` (`multiple={true}`, must be a literal `true` for the types to narrow): `defaultValue`/`value` are `string[]`, and `onValueChange` receives the complete next `string[]` of open values, ordered by item order.
- `onValueChange` receives the complete next value after a section is opened or closed.
- `autoSize` (default `false`): see Layout.
- `keepMounted` (default `false`): see Expansion behavior.
- Supplying `value` makes the accordion controlled. Without `value`, the accordion owns its state and initializes it from `defaultValue`.
- `collapsible` defaults to `false` in single mode. When `false`, activating the open section does not close it. Multiple mode always permits individual sections to be collapsed.
- The component exposes `Accordion.Item`, `Accordion.Header`, and `Accordion.Content` child components.
- `mirror?: boolean` (`MirrorElementProps`) opts the accordion layout out of right-to-left mirroring; see [Right-to-left](#right-to-left).

## Composition

- `Accordion.Item` defines one section and requires a unique `value: string` prop.
- `Accordion.Item` accepts an optional `disabled` prop. A disabled item cannot change state and its header uses the disabled visual treatment.
- `Accordion.Header` defines the interactive header and accepts React children. It may also accept an optional leading `icon` using the library's existing icon type, plus the full shared `PaddingProps` set (`spacing`, `top`/`bottom`/`left`/`right`, `padding`, `resolvedPadding` — no `PositionElementProps` collision on this sub-part), which overrides that header's own padding per side against `theme.components.accordion.header.spacing`/`.padding`.
- `Accordion.Content` contains the content associated with the header and accepts React children, plus the same full `PaddingProps` set as `Accordion.Header`, overriding per side against `theme.components.accordion.content.spacing`/`.padding`.
- Only direct `Accordion.Item` children are treated as sections. Other direct children are ignored.
- Each item uses the first direct `Accordion.Header` and first direct `Accordion.Content` child it contains. An item without a header is not rendered.
- An item without content still renders its header but does not expand.
- `Accordion.Header` and `Accordion.Content` should both accept `text` prop.  If this is set then use this an create a `<Text>` component with this text.  If `text` props is undefined then use the children instead.

## Expansion behavior

- Activating a closed, enabled header opens its item.
- In single mode, opening an item closes the previously open item.
- In multiple mode, opening or closing an item does not affect other items.
- Controlled and uncontrolled accordions follow the same interaction rules. In controlled mode, interaction calls `onValueChange` but the rendered state changes only when the consumer supplies a new `value`.
- Values in `value` or `defaultValue` that do not match a rendered item are ignored.
- If items change, open values for removed items are discarded from uncontrolled state and omitted from the next change notification.
- By default the expanded content is mounted only while its item is open. Closing an item unmounts its content after any closing animation completes.
- With `keepMounted`, every item's content is mounted from the first render and never unmounted by closing. A closed item's content is collapsed to zero height and made invisible (so it cannot be seen, clicked, or gamepad-selected), and its component state survives close/reopen. Opening and closing animate exactly as in the default mode.
- In single mode, if more than one value is supplied at runtime (e.g. after switching `multiple` off), only the first matching value is treated as open.

## Input and feedback

- The entire header is an activation target and uses `HoverButton` so mouse, touch, and gamepad activation are consistent with existing controls.
- Headers display default, hover, focus/expanded, and disabled visual states from the theme.
- Each header includes a trailing expand indicator. It points toward the content when expanded and away from it when collapsed.
- The indicator is decorative and does not create a separate activation target.
- Disabled headers do not respond to activation and do not emit `onValueChange`.

## Layout

- By default the accordion fills its parent (100% width and height) and clips its content.
- With `autoSize`, the accordion still fills its parent's width but its height is automatic from its items, so it grows and shrinks as sections open and close (following the height animation) instead of filling the parent's height.
- Items always size their height to their header plus their (animated) content height, in both modes.
- Items are arranged vertically and fill the accordion's available width.
- Headers use automatic height based on their content and fill the available width.
- Header content is aligned horizontally, with the label area filling remaining space and the expand indicator aligned to the trailing edge.
- Expanded content uses automatic height based on its children and fills the available width.
- Spacing inside headers and content uses the shared theme spacing system.
- Adjacent item borders must not render as visually doubled.

## Theme

Accordion defaults live under `theme.components.accordion`:

- `borderColor`, `borderThickness`, and `cornerRadius` style the outer accordion and its items.
- `spacing` controls spacing between accordion items.
- `header.spacing`, `header.padding`, `header.typography`, and `header.intents` configure header padding (tier 2/3 of the shared [padding resolution](../index.md#padding-resolution); a per-header `padding`/`spacing`/`resolvedPadding` prop is the tier-4 override — see Composition), text, and default, hover, focus, and disabled states.
- `header.intents.<intent>.<state>.backgroundImage` is supported the same way as other intent-driven components (e.g. Button, Card, Tabs): each header state resolves its own background image on top of `backgroundColor`/`backgroundTransparency`, so a theme can render a 9-slice background image per header state instead of a flat color. `backgroundGradient` is **not** supported here — the header renders through `HoverButton`'s flat instance-prop swapping, which can't carry a child `<uigradient>` element the way the other intent-driven components can.
- `header.indicatorSize` and `header.indicatorColor` configure the expand indicator.
- `content.spacing`, `content.padding`, `content.backgroundColor`, and `content.backgroundTransparency` configure the expanded content area (`content.spacing`/`content.padding` are the tier 2/3 padding overrides; a per-content padding prop is the tier-4 override).
- `animation.duration` controls expand, collapse, and indicator-rotation duration. A duration of `0` disables animation.
- Component props that expose a corresponding style override take precedence over theme defaults.
- `Enum.BorderStrokePosition.Outer` should be used for the main border in order to not be over lapped by the accordion child backgrounds
- If the theme calls for a cornerRadius then the first header should have a `<uicorner>` with `TopLeftRadius` and `TopRightRadius` matching that teme cornerRadius so as not to overlap the main accordion border.

- Each individual theme should have a set of customized accordion colors.  Ensure that the header buttons are distinct and clearly separate the different content sections.

## Animation

- Opening and closing animate the content height and clip overflowing content for the duration of the transition.
- The expand indicator rotates in sync with the content transition.
- Animation uses the library's established tweening utilities and must not change the accordion's final measured size.
- Rapid repeated activation continues from the current visual state rather than producing overlapping animations.

## Story

The main story `<Container>` should have a 75% width and a fixed pixel height.

The story should demonstrate:
- `Accordion.Header` and `Accordion.Content` that utilize the `text` prop and ones that use custom child elements instead.
- Collapsible single-mode behavior.
- A disabled item and content with different heights.

The story should also demonstrate the opt-in modes: `multiple` (several sections open at once), `autoSize` (the accordion's height following its content rather than the fixed-height story container), and `keepMounted` (content holding local state, e.g. a counter or text input, that survives closing and reopening its section).

Custom story controls should be limited to `collapsible`, `multiple`, `autoSize`, `keepMounted`, and animation enabled or disabled.

## Loom

- The Loom scene uses a fixed-width `Container` with enough height to show one expanded section without clipping.
- It demonstrates three items, with the first item initially expanded and one item disabled.

## Right-to-left

Under a `"rtl"` direction (`DirectionProvider`/`CleanUiProvider direction="rtl"`), unless `mirror={false}`:

- Each header row is reversed: the header icon (if any) is on the right, then the text, and the chevron moves to the left edge (`AccordionHeaderIcon`, `AccordionHeaderTextContainer`, `AccordionChevronContainer` get `LayoutOrder` `0`, `-1`, `-2`, or `0`, `-1` without an icon, from the HStack reversal).
- The chevron is `chevron-down` and rotates 0 to 180 on open; it is symmetric, so neither icon nor rotation changes. A directional header `icon` (e.g. `arrow-right`) is swapped by `Icon` itself.
- Header and content padding swap sides (through `Padding`) and the header/content `Text` follows its own right-to-left alignment. Expansion, animation and dividers are unchanged.

## Implementation notes

- The exported `AccordionProps` stays the original single-mode interface (plus `multiple?: false` and the new opt-in props) so `interface X extends AccordionProps` and existing `(value: string | undefined)` callbacks still compile; multiple mode is the separate exported `AccordionMultipleProps`, and the component takes `AccordionProps | AccordionMultipleProps`. Widening `onValueChange` to a `string | string[]` parameter would have broken existing typed callbacks.
- Instance tree per item: `AccordionItem-<value>` (imagelabel) > `AccordionHeaderButton-<value>` and, when mounted, `ContentClip` (frame, `ClipsDescendants`, height tweened) > `Content` (frame, `AutomaticSize` Y). Opened/closed state is observable through `ContentClip.Visible` and its height; with the default mode a closed item has no `ContentClip` at all.
- `RenderedAccordionItem` height goal normally comes from the `Content` frame's `AbsoluteSize` change handler. With `keepMounted` the content is already measured when reopened, so no change fires; the `props.open` effect therefore also re-reads `contentRef`'s `AbsoluteSize.Y` and sets the goal. This also fixes reopening a section mid-close in the default mode, which previously left `ContentClip` stuck at height 0.
- `keepMounted` hides closed content with `ContentClip.Visible={mounted}` in addition to the zero height: a zero-height clip alone still leaves the content gamepad-selectable. The `mounted` state still means "open or animating closed".
- `autoSize` only drops the root's `height="100%"` and sets `AutomaticSize` Y; items were already `AutomaticSize` Y via `Container width="100%"`, so the root follows the tweened `ContentClip` heights and the animation still works.
- The height goal is `toDesignPixels(Content.AbsoluteSize.Y, useUiScale())`, because `ContentClip`'s height is an offset in design pixels. Under a [UiScaleRoot](./uiscaleroot.md) the unconverted screen height would open the clip `scale` times too tall.
- `mirror` is passed down as a prop (`RenderedAccordionItem` -> `AccordionHeaderVisual`) to every `HStack`, `VStack`, `Container`, `Padding`, `Icon` and `Text`, not read from a context. The marker sub-components take no `mirror`.
