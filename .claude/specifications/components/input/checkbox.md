# Checkbox

`Checkbox` is a clickable `ImageButton` that toggles a boolean value and displays a state-dependent icon, optionally followed by a clickable text label. It follows the shared conventions in [Components](../index.md) and [Input](./index.md).

## Public API

- `CheckboxProps` composes `IntentElementProps`, `PaddingProps`, `BackgroundElementProps`, `SpacedElementProps`, and `ScalableElementProps`, plus `checked?: boolean`, `defaultChecked?: boolean`, `onChange?: (value: boolean) => void`, `'icon-checked'?: IconName`, `'icon-unchecked'?: IconName`, `'intent-checked'?: Intent`, `'intent-unchecked'?: Intent`, `label?: string`, `name?: string`, and `disabled?: boolean`.
- `disabled` (also set by a `disabled` `Fieldset`, see [Fieldset disabled](./index.md#fieldset-disabled)): the box, the label and a paired `Fieldset.Label` no longer toggle, so `onChange` never fires; the box `ImageButton` gets `Active = false`; the fill, border and icon colours resolve from the `disabled` state of `checkbox.intents` instead of `default`; and the checkbox is dimmed (see [Disabled look](#disabled-look)). Unset/`false` = unchanged.
- **Controlled** when `checked` is passed (not `undefined`): the rendered state always follows `checked`. Activation calls `onChange(!checked)` and changes nothing internally; the caller must feed the new value back through `checked` for the visual to change.
- **Uncontrolled** when `checked` is `undefined`: internal state starts at `defaultChecked` (default `false`) and activation flips it, then calls `onChange` with the new value. Changing `defaultChecked` after mount has no effect.
- `onChange` fires only in response to a user toggle (box click, label click, or a paired `Fieldset.Label`). It never fires on mount and never fires when a controlled `checked` prop changes.
- `'icon-checked'` defaults to `"check"`. `'icon-unchecked'` has no default: when omitted, the unchecked state renders no icon.
- `'intent-checked'` defaults to `"success"`; `'intent-unchecked'` defaults to `"primary"`.
- `name` names the root instance (default `"Checkbox"`).

### Breaking changes (2.0.0)

- `checked` used to only seed internal state on mount (the checkbox stayed uncontrolled afterwards). It now makes the checkbox controlled, so a caller passing `checked` without updating it from `onChange` gets a checkbox that no longer changes visually. Use `defaultChecked` for the old seed-only behaviour.
- `onChange` used to fire once right after mount with the initial value. It no longer does; callers that relied on that initial call to sync their own state must read the initial value themselves.
- `mirror?: boolean` (`MirrorElementProps`, mirrored by default): `mirror={false}` keeps this component's layout left-to-right under a `"rtl"` direction. See [Right-to-left](#right-to-left) and the shared rules in [Input](./index.md#right-to-left).

## Behavior

- Activating the box toggles as described above.
- Per the [Input](./index.md) fieldset convention, activating a paired `Fieldset.Label` toggles the checkbox the same way.
- The rendered icon and its colour follow the current checked state: `'icon-checked'`/`'intent-checked'` while checked, `'icon-unchecked'`/`'intent-unchecked'` while unchecked.

## Label

- With `label` unset, the rendered tree is exactly the single box `ImageButton` (named by `name`), with no wrapper.
- With `label` set, the root becomes a transparent, content-sized `Frame` named by `name` (default `"Checkbox"`) laid out as a horizontal, vertically centred, non-wrapping row:
  1. the box `ImageButton`, renamed `"CheckboxBox"`, otherwise identical;
  2. a transparent, content-sized `ImageButton` named `"CheckboxLabel"` (not gamepad-selectable, so gamepad selection stays on the box) containing a non-wrapping `Text` named `"CheckboxLabelText"`.
- Activating the label toggles exactly like activating the box.
- Label text uses the theme typography for the checkbox's `scale` (`theme.typeScaleMap`), merged with `theme.components.checkbox.label.typography`. Text colour is `checkbox.label.textColor`, falling back to `Text`'s default (the theme's `primary` default text colour).
- Gap between box and label is `checkbox.label.gap` (pixels); unset, it is half the resolved spacing at the checkbox's `scale` (`checkbox.spacing` over `theme.spacing`), rounded up, like `HStack`'s default gap.

## Disabled look

- While disabled, every visible part of the checkbox fades toward fully transparent by `theme.components.checkbox.disabledTransparency` (default `0.5`): each transparency `t` becomes `1 - (1 - t) * (1 - disabledTransparency)`. That applies to the box fill (after `BackgroundTransparency`/theme resolution, bindings included), the box's `backgroundImage`, the border stroke, the icon and the label text. An opaque part ends up at `0.5`; a fully transparent fill stays invisible.
- This works for every theme, custom ones included, without a `disabled` entry in `checkbox.intents`. A theme that also defines `checkbox.intents.<intent>.disabled` colours gets those colours, dimmed the same way.
- Enabled checkboxes are unaffected.

## Theme

- `theme.components.checkbox.cornerRadius` sizes the corner radius.
- `theme.components.checkbox.spacing` (tier 2) and `theme.components.checkbox.padding` (tier 3, type `ScaledCssPadding`) are the component-level padding overrides, resolved through the shared [padding resolution](../index.md#padding-resolution), and can be overridden per side by the shared padding props (`spacing`, `top`/`bottom`/`left`/`right`, `padding`, `resolvedPadding`).
- `theme.components.checkbox.intents` (`default` state, plus `disabled` while disabled; the checkbox has no hover treatment) is the single source of the box's colours, layered over `theme.colors.intents` like every intent-keyed component map. Two intent keys pick from it, on purpose: `intent` (default `primary`) styles the box itself and supplies the fill colour, independent of checked state; `'intent-checked'`/`'intent-unchecked'` style the mark and supply the border colour and icon colour for the current state.
- Fill transparency: `props.BackgroundTransparency`, then `theme.components.checkbox.backgroundTransparency`, then `theme.components.button.backgroundTransparency`. The last step is the pre-2.6.0 source, kept as a fallback so themes without the checkbox key render as before. Only the wooden theme sets `checkbox.backgroundTransparency` (`0`).
- Border: an inner stroke with `theme.components.checkbox.borderThickness` and `borderTransparency` (default `0`). `checkbox.borderColor` is required by the template but not read; the border colour always comes from `checkbox.intents` (see Implementation notes).
- `theme.components.checkbox.backgroundImage` (a flat, non-intent-scoped `CssBackgroundImage`) is resolved unconditionally onto the box's `Image*` properties, independently of the background fill. On Roblox's `ImageButton` the `Image` layer renders regardless of `BackgroundTransparency`, so a theme can use `backgroundImage` alone (with transparency `1`) for the whole visible surface.
- `theme.components.checkbox.backgroundGradient` (flat `CssBackgroundGradient`) renders through the `Gradient` decorator (see [Box](../surface/box.md#backgroundgradient)) regardless of state. Theme-only, no instance prop.
- `theme.components.checkbox.disabledTransparency?: number` (optional, `0..1`) is how far a disabled checkbox fades (see [Disabled look](#disabled-look)). Default, Dark and Sandstone set `0.5`, matching `switch.disabledTransparency`; unset = `0.5`. `0` turns the dimming off.
- `theme.components.checkbox.label?: { typography?: Partial<TypographyStyle> | ScaledTypographyStyle; textColor?: Color3; gap?: number }`, all optional, described under Label. No shipped theme sets it.

- Wooden theme: the box draws its tinted `backgroundImage` over a solid `#A16B30` fill (`checkbox.backgroundTransparency: 0`, `checkbox.intents.primary.default.backgroundColor`) with a 3px dark-brown border, so it is visible checked or unchecked even before the image loads.

## Right-to-left

Under `"rtl"` (and `mirror !== false`), with a `label`, the label sits on the left of the box (box `LayoutOrder` `-1`, label `-2`, instead of `1`/`2`). Without a label nothing changes (the box's `LayoutOrder` stays unset). The label text and the box padding mirror through `Text`/`Padding`, which receive the checkbox's `mirror`. The check icon isn't flipped (it isn't directional).

## Story

Worth demonstrating: unchecked and checked boxes under each shipped theme, wooden included (its box must show a fill and border); an uncontrolled checkbox (`defaultChecked`) with `onChange` shown as text, a controlled checkbox driven by story state (including one whose `onChange` is ignored to show it stays put), a checkbox with `label` where clicking the text toggles it, a `Fieldset` checkbox pairing, and a `disabled` checkbox (own prop and inside a disabled `Fieldset`) that ignores clicks.

## Implementation notes

- `toggleRef` holds the latest "toggle" closure and is reassigned every render. The `Fieldset` `labelActivated` connection calls through it, so the effect only depends on `fieldset` and never reads a stale `checked`/`controlled`/`onChange`. Reconnecting on every prop change instead would work but churns the connection each render.
- No shipped theme defines a `disabled` entry in `checkbox.intents`, and `theme.colors.intents` has no `disabled` state, so the `disabled` colour lookup alone gave a disabled checkbox the enabled colours. The dimming (`disabledTransparency`, applied by the local `dim`) is what makes it look disabled; it was chosen over adding `disabled` intent entries to the shipped themes because custom themes get it too.
- `dim` lerps toward `1` rather than setting a fixed value (as `Switch` does with `disabledTransparency`) so a deliberately transparent fill (e.g. a custom theme relying on `backgroundImage` with fill `1`) doesn't suddenly appear at `0.5` when disabled.
- The icon gets `ImageTransparency` and the label `TextTransparency` only while disabled (`undefined` otherwise), and the image transparency is only rewritten while disabled, so an enabled checkbox's instance props are exactly as before.
- The disabled guard lives in `requestChange`, which every activation path (box, label, `labelActivated` via `toggleRef`) goes through.
- `onChange` is called from the activation handlers, not from an effect on the checked value. The old effect-based approach is what fired `onChange` on mount; don't reintroduce it.
- In label mode the box key changes from `name` to `"CheckboxBox"`, so React remounts the box when `label` toggles between set and unset. That is intended: the root has to change from `ImageButton` to `Frame`.
- `checkbox.borderColor` is deliberately not read. `createTheme` merges every custom theme onto `DefaultTheme`, so every theme has a `borderColor` (`#D9DEE8` unless overridden), and using it as the border would recolour every checkbox that today takes its border from the intent colours. Wiring or removing it needs a major version; see `.claude/ISSUES.md`.
- `checkbox.backgroundTransparency` is not set in `DefaultTheme`, `DarkTheme` or `SandstoneTheme` although they would want `0`: a value in `DefaultTheme` would be inherited by every custom theme and override its `button.backgroundTransparency` fallback, and one in Dark/Sandstone would do the same for themes extending them. Their buttons are opaque, so the fallback gives `0` anyway.
