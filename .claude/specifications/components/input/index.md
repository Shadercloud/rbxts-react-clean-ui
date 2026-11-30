# Input

This specification defines behavior shared by components in `src/Components/Input/`. Component-specific behavior belongs in the corresponding spec file. These components also follow the general conventions in [Components](../index.md).

## Fieldset label activation

- `Checkbox`, `Input`, `Select`, `Switch`, and `Textarea` each read the `FieldsetContext` exported by `src/Components/Layout/Fieldset.tsx` (via `../Layout`) and, when present, subscribe to its `labelActivated` `BindableEvent`.
- Activating a `Fieldset.Label` (clicking/tapping it) fires `labelActivated`, and each subscribed control responds as if it had been activated directly:
  - `Checkbox` toggles: it calls `onChange` with the opposite of its current value, and also flips its internal state when uncontrolled (see [Checkbox](./checkbox.md#public-api)).
  - `Input` captures keyboard focus on its underlying `TextBox`.
  - `Select` opens (or toggles) its dropdown as though its own button were activated.
  - `Switch` toggles the same way as `Checkbox` (ignored while `disabled`).
  - `Textarea` captures focus like `Input`.
- `Button` and `Slider` do not participate in this convention; they ignore `FieldsetContext` entirely.

## Fieldset disabled

- Each of the five controls above treats itself as disabled when its own `disabled` prop is `true` **or** `FieldsetContext.disabled` is `true` (either one disables; a control's `disabled={false}` can't re-enable it inside a disabled `Fieldset`). Disabled then means exactly what that control's own `disabled` prop means (no activation, no `onChange`, its disabled look); see each control's spec.
- Outside a `Fieldset`, or in one without `disabled`, nothing changes.
- `Button` and `Slider` still ignore `FieldsetContext`, including `disabled`.
- This lets a single `Fieldset.Label` act as a click target for whichever control lives in the paired `Fieldset.Control`, without the control needing to know it's paired with a label.

## Right-to-left

- Every Input component except `HoverButton` takes `mirror?: boolean` (`MirrorElementProps`) and follows the direction convention in [shared-modules.md](../../../architecture/shared-modules.md#srccontextsdirectioncontextts): under `"ltr"` (or with no provider) nothing is written differently; under `"rtl"` the layout mirrors unless `mirror={false}`.
- Each component passes its own `mirror` to every library component it renders (`Text`, `Padding`, `BoxShadow` including `FieldBoxShadow`, `Icon`, `Button`, `Input`, `Container`, `HStack`, `VStack`, `FlexItem`, `Scroller`), so `mirror={false}` keeps the whole control left-to-right. It never swaps padding or shadow offsets itself (those decorators already do, and would flip back), and never swaps an icon name itself: it passes the plain name and its `mirror` to `Icon`, which does the swap once.
- Text direction (`TextDirection`) follows the provider's direction even with `mirror={false}`.
- `HoverButton` has no horizontal values of its own and isn't changed.
