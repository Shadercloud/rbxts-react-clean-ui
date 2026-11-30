# BoxShadow

`BoxShadow` renders a Roblox drop-shadow instance (`UIShadow`) from either a CSS-style shadow value or a fully-specified shadow object. It follows the shared conventions in [Components](../index.md).

## Public API

- Accepts a `completeShadow` prop (offset, blur radius, spread, color, and transparency all specified together). When present, it fully determines the rendered shadow and no other prop is consulted.
- Without `completeShadow`, it accepts a CSS-style shadow shorthand via either a `box-shadow` prop or a `value` prop (`box-shadow` takes precedence). This shorthand is parsed into offset/blur/spread the same way box-shadow theme values are parsed elsewhere in the library.
- `color` and `transparency` props override the shadow's color and transparency; without them it falls back to `theme.components.boxShadow.color`/`.transparency`.
- Accepts an optional `zindex` prop, defaulting to `-1` so the shadow renders behind sibling content.
- Renders nothing if no shadow value is available (no `completeShadow`, and no usable `box-shadow`/`value`) or if the shorthand fails to parse.
- Accepts `mirror?: boolean` (`MirrorElementProps`). Under a `"rtl"` direction (unless `mirror={false}`) the shadow's horizontal offset is negated (both the scale and pixel parts), for the shorthand and `completeShadow` alike, so a shadow cast to the right falls to the left. Vertical offset, blur, spread, colour and transparency are unchanged, and under `"ltr"` or with no provider the instance is exactly as before.

## Implementation notes

- `useDirection` is called first, before the `completeShadow`/theme branch, so the hook order doesn't depend on which branch runs (the theme `useContext` is still inside the `else` branch, as it always was).
- The offset is negated with `0 - x` rather than `-x`, and only when `dir.mirrored`; the `shadowProps` table is otherwise passed through untouched. A component that reserves room for its shadow (e.g. `Pie`'s inset) should mirror that room through `Padding` rather than re-reading the offset.
