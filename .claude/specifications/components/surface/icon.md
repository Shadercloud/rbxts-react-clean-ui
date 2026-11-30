# Icon

`Icon` displays a theme-resolved icon image, with optional fixed rotation or continuous spinning. It follows the shared conventions in [Components](../index.md).

## Public API

- `IconProps extends IconElementProps, ScalableElementProps, React.InstanceProps<ImageLabel>`, plus `color?: Color3`, `Size?: UDim2`, `spinning?: boolean`, `speed?: number`, and `Rotation?: number | Binding<number>`.
- Nearly all native `ImageLabel` properties are forwarded individually (not via a raw spread), including `Change` and `Event`; `Image` and `ImageColor3` are always computed internally and cannot be overridden directly.

## Resolution

- `icon` is resolved as `theme.icons[props.icon] ?? DefaultIconSet[props.icon]` — a theme only needs to override the specific icons it wants to replace. When `icon` is `undefined`, `Image` is `undefined`.
- Size is `props.Size` when supplied; otherwise `theme.iconSize[props.scale ?? theme.default.scale]` (a square `UDim2.fromOffset`).
- `ImageColor3` is `props.color`, falling back to `theme.colors.intents.primary.default.textColor` (not a hard-coded white — it happens to be white only if the active theme's primary text color is white).

## Spinning

- When `spinning` is true, `Icon` renders a `SpinningIcon` wrapper instead: an invisible auto-sized `frame` containing the same `Icon` element with `Rotation` bound to an infinitely-repeating linear tween from `0` to `360` degrees over `speed` seconds (default `1`).
- When spinning, only `Size`, `color`, `icon`, and `scale` reach the inner rotating `Icon`; `name` and `LayoutOrder` go on the outer `frame` (so a spinning icon keeps its place in a parent list layout); other native `ImageLabel` props are not forwarded.
- The spin starts once, when the spinning icon mounts, and loops forever. `speed` is read only at mount: changing it on a mounted spinning icon has no effect until it remounts (e.g. `spinning` toggled off and on).
- An explicit `Rotation` prop is not meaningful together with `spinning` — the spinning wrapper's own tweened rotation binding takes over the `Rotation` value regardless of any `Rotation` passed in.

## Theme

- `theme.icons` — a partial override map of icon name to asset id.
- `theme.iconSize` — a `ScaleSizeValue<number>` used to size icons by `scale`.
- `theme.colors.intents.primary.default.textColor` — the default tint when `color` is not supplied.

## Implementation notes

- `SpinningIcon`'s `setGoal(360)`/`start()` effect has an empty dependency array. Before 2.6.0 it had none and re-ran on every render, which was harmless: Ripple's `Tween:setGoal` is a no-op when the goal is unchanged and `start()` only re-adds an already scheduled tween. `useTween` captures its options (`duration: speed`) when it creates the tween, so re-running never applied a new `speed` either.
- `useTween`'s own mount effect (connect `onChange`, `start()`) is declared first, so it runs before ours; ours then sets the goal on a tween that is already reporting to the binding.
