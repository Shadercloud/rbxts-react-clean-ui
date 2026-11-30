# Menu

`Menu` is a collapsible vertical navigation list with icon-based items. It uses a compound-component API (`Menu.Item`) and follows the shared conventions in [Components](../index.md).

## Public API

- `MenuProps`: `title: string` (required), `collapsed?: boolean` (default `false`), `children`.
- `collapsed` only seeds the component's internal state at mount — `Menu` is uncontrolled with respect to collapse. There is no `onCollapsedChange` (or equivalent) callback, so a consumer cannot observe or drive the collapsed state from outside; the only way to toggle it is the header's built-in button.
- `Menu` forwards a ref to its outer `Frame`.
- `MenuProps` and `MenuItemProps` both take `mirror?: boolean` (`MirrorElementProps`, default on). `Menu`'s `mirror` applies to the whole menu (outer `Container`, header row, `Scroller` and stacks) and is the default for its items; a `Menu.Item`'s own `mirror` wins over it (forwarded to its `Button`). See Right-to-left.
- `Menu.Item` (`MenuItemProps extends ButtonProps`) additionally requires `title: string`, and accepts every other `ButtonProps` field (`intent`, `disabled`, `fontWeight`, `spacing`, `styleOverride`, `LayoutOrder`, `children`, ...) with the same meaning as on [Button](../input/button.md). See Composition.

## Collapse behavior

- Each `Menu` instance owns an independent `collapsed` boolean, provided to its subtree through `NavigationContext`. Multiple `Menu`s on screen do not share or coordinate collapse state.
- Clicking the header's `bars`-icon button toggles `collapsed`.
- While expanded: the menu `title` and every item's `title` are visible.
- While collapsed: the menu `title` is omitted and each item's `title` is passed as `undefined` to its underlying `Button`, hiding the label while the item's `icon` remains visible. Because the title is omitted rather than truncated, an item with no `icon` becomes unidentifiable while collapsed.

## Composition

- `Menu.Item` renders a `Button` with all of its props, except that `text` is always `collapsed ? undefined : title` (a passed `text` is ignored), `name` defaults to `"MenuItem"` and `group` defaults to `true` (both overridable). Every other prop left unset falls back to `Button`'s own default, so an item with only `title`/`icon`/`Event` renders exactly as before 2.6.0.
- Before 2.6.0 only `title`, `icon` and `Event` reached the `Button`; everything else (`intent`, `disabled`, ...) was silently dropped.
- The whole menu is wrapped in a `Group` (shared sizing scope) so the header button and every item `Button` (all passing `group`) size to the widest visible label; collapsing shrinks the shared width down to the icon-only controls.
- Layout: a `VStack` (`sm` spacing) containing the header row (`bars` button + conditional title `Text`, `variant="heading"`) and a `FlexItem mode="Fill"` wrapping a `Scroller` (`height="100%"`) that contains a `VStack` (`sm` spacing, `HorizontalFlex={Enum.UIFlexAlignment.None}`) rendering `children` directly.
- `Menu` has no dedicated `theme.components.menu` entry. All visual styling is inherited from the composed `Button`, `Text`, `Group`, and `Scroller` components and their own theme values.

## Right-to-left

Under `direction="rtl"`, unless `mirror={false}`:

- Header row: the `bars` toggle button is at the right and the title to its left. `MenuToggleButton` gets `LayoutOrder = -1` and `MenuTitle` `LayoutOrder = -2` (they are `1` and `2` under `"ltr"`, unchanged).
- Items: each `Menu.Item` is a `Button`, which mirrors itself: the icon comes after the text in reading order (at the right of the label) and the content is right-aligned. `Menu.Item` adds nothing of its own; it passes its own `mirror`, or the menu's when unset, to the `Button`.
- `mirror={false}` keeps the menu exactly as under `"ltr"` (only `TextDirection` follows the provider).
- Collapsing, the shared `Group` width and scrolling are unchanged.

## Story

A story should demonstrate: toggling collapse and observing the shared `Group` width shrink to icon-only controls, a menu with more items than its container height (scrolling within the fixed-height parent while the header stays pinned), and items using forwarded Button props (an `intent="danger"` item, a `disabled` item, a `fontWeight` bold item).

## Implementation notes

- `MenuItem` spreads `{...props}` onto `Button` (roblox-ts can't compile object rest destructuring, so `title` can't be split off). The extra `title` key is harmless: `Button` never spreads its props onto an instance, only into `BoxShadow`/`Padding`, which read named fields.
- `name`/`text`/`group` are set after the spread so `MenuItem`'s own defaults win over `Button`'s (`"Button"`, no group).
- The menu's `mirror` reaches `Menu.Item` through `NavigationContext.mirror` (`props.mirror ?? context.mirror`, set after the spread). Every inner `Container`/`VStack`/`HStack`/`FlexItem`/`Scroller`/`Button`/`Text` gets `props.mirror` too: one that doesn't still mirrors under rtl with `mirror={false}` (the outer `Container` alone moved the whole menu to the right).
