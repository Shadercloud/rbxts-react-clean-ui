# Components

This specification defines conventions shared by every component in `src/Components/`. Component- and category-specific behavior belongs in the corresponding spec file; this file exists so those files don't have to repeat it.

## Props

- A component's public props interface is composed from the shared element-prop interfaces (size, position, background, z-index, intent, icon, spacing/padding, shadow, scalable) rather than redeclaring the same fields per component.
- `scale` (one of `xs`, `sm`, `md`, `lg`, `xl`) is the shared sizing knob: it drives typography, icon size, and spacing together through the theme rather than each being sized independently.
- `intent` (one of `primary`, `secondary`, `success`, `warning`, `danger`, `info`) is the shared semantic-color knob for interactive/status components. It selects a themed color scheme rather than the component taking raw color props as its primary styling surface.
- A component with distinguishable named sub-parts (e.g. an icon or text region) exposes them as properties on the component itself (`Button.Icon`, `Button.Text`) rather than as separately exported components, so a consumer can compose or restyle just that part.

## Theming

- Every themeable component reads its defaults from `theme.components.<name>`, and a corresponding prop always takes precedence over the theme default when both are supplied.
- Interactive components support at least `default` and `hover` visual states from the theme; components with a focus/selected or disabled state add those too. State-dependent colors are resolved from the active `intent` rather than being fixed per component.
- Every complete theme (default, dark, and any other shipped theme) provides a full, distinct set of values for every themeable component — a new component's theme addition is not complete until all shipped themes have concrete values for it, not just the default.
- `ColorHelper.getIntentColors` resolves a scheme from up to three tiers, each layered on top of (not replacing) the ones before it: the theme tier (`theme.colors.intents`), the component tier (the `intents` map passed in from `theme.components.<name>`), and an optional override tier (a per-instance `intents` map, e.g. `Button`'s `styleOverride.intents`) for components that support one. Within each tier, layers apply lowest to highest precedence: the primary intent's `default`, the matching intent's `default`, the primary intent's requested state, then the matching intent's requested state — i.e. every `default` layer in a tier is applied before any state-specific layer in that same tier, so a shared `primary.disabled`-style override can't be clobbered by another intent's own `default` colors. Scalar fields (colors, transparency, etc.) are last-wins: a later layer that sets a field fully replaces the earlier value. The nested-object fields, `backgroundImage`, `backgroundGradient`, and `typography`, instead merge field-by-field across every layer that sets them — a layer only needs to specify the fields it wants to override (e.g. a `hover` layer overriding just `backgroundImage.tintColor`, `backgroundGradient.rotation`, or `weight` within `typography`) and inherits the rest from earlier layers rather than restating the whole object. Within `backgroundGradient`, a layer that sets `colors` also resets `stops`: the merged `stops` is that layer's own `stops`, or unset (even spacing) when it doesn't set any.
- Fallback to `primary`: because every tier starts from the primary layers, an intent with no entry of its own in a tier simply resolves to that tier's `primary` scheme. `theme.colors.intents.secondary` is optional in `ThemeTemplate` (all other intents stay required), and the resolver skips a missing theme-tier intent. So `intent="secondary"` works on any theme and any component, including custom themes that predate it. Every shipped theme defines `secondary` in `colors.intents` and in the intent-keyed records of `button`, `badge`, `card.header`/`card.footer`, `progressBar.fill` and, where those themes style other intents, `toast`/`toast.statusBar`/`tooltip`.
- Every corner-radius value in the library takes a `CssRadius`: a `CssSize` or a theme radius token, `"sm"`, `"md"` or `"lg"`, which resolves to `theme.radius.<token>` (pixels) of the active theme. This covers every `cornerRadius` key under `theme.components` (including the per-corner `CssCornerRadius` fields of `card.header`/`card.footer` and `tabs.button`), `Button`'s `styleOverride.cornerRadius`, `Corners.radius` and `Container.cornerRadius`. Tokens resolve against the theme in the component's context, so they follow a nested theme provider.
- Fonts: every `TypographyStyle` (the six `theme.typography.<variant>` styles and any component or per-scale typography) has a required `font: Enum.Font` and an optional `fontFace?: Font`. Rendered text uses `fontFace` when set, otherwise `font`, with the style's `weight` applied either way (default `Regular`). `fontFace` is how a theme uses a family that isn't in `Enum.Font` (`new Font("rbxasset://fonts/families/....json")`, `Font.fromId(...)`). `font` stays an `Enum.Font` so code that reads it keeps compiling, and it is what text measurement falls back to where Roblox needs an enum (`TextService:GetTextSize`).
- Theme-wide font: `theme.typography.font?: Enum.Font | Font` is a shortcut applied by `createTheme`/`extendTheme`. When an overrides object sets it, every one of the six styles that the same overrides object does not give its own `font` or `fontFace` gets it: an `Enum.Font` becomes that style's `font` (and clears an inherited `fontFace`), a `Font` becomes its `fontFace` (`font` keeps the base theme's enum for measurement). Precedence, highest first: a component's or per-scale typography `font`/`fontFace` → the style's own `font`/`fontFace` set in the same overrides → `typography.font` in those overrides → whatever the base theme's style already had. Later `extendTheme` calls without `typography.font` keep the resolved fonts. A component typography layer that sets `font` without `fontFace` clears the base style's `fontFace` (the more specific layer wins). Shipped themes don't set `typography.font`; they keep per-style fonts.
- A duration/size knob that gates an optional visual effect (animation length, shadow, border) always accepts `0` (or omission) to mean "disabled," rather than requiring a separate boolean toggle.

### Padding resolution

A component with the standard padding/spacing prop set (`spacing`, `top`/`bottom`/`left`/`right`, `padding`, `resolvedPadding` — see `PaddingProps`) resolves its per-side padding through `SpacingHelper.GetResolvedPadding`, which layers four tiers, each falling back to the one below when unset, merged **per side** rather than wholesale:

1. **Global spacing** — `theme.spacing: ScaleSizeValue<number>`, keyed by scale name.
2. **Component spacing** — `theme.components.<name>.spacing?: ScaleSizeValue<number>`, overriding the global map per scale key (falling back to the global map for any key it doesn't define).
3. **Component padding** — `theme.components.<name>.padding?: CssPadding | ScaleSizeValue<CssPadding>` (a `ScaledCssPadding`) — a fixed quad, or a quad keyed the same way as tier 2 — overriding tiers 1/2 at the active scale key.
4. **Inline prop** — `resolvedPadding` (raw, wins outright and skips every other tier) > individual `top`/`bottom`/`left`/`right` > instance `padding` (a single quad, not scale-indexed) > tiers 3/2/1 at the active scale key.

The active scale key is `props.spacing` (if set and not `"None"`), else a component's own pinned default if it has one (e.g. `Card.Header`/`Card.Footer` always pin `"md"` regardless of `theme.default.spacing`), else `theme.default.spacing`. This key selects both the tier-1/2 magnitude and which tier-3 quad shape applies — `spacing` is not a separate override that bypasses tier 3, it is what tiers 1/2/3 all key off of. `spacing === "None"` forces `0` for every side not otherwise overridden, before any per-side/instance-`padding` override applies on top.

Because resolution merges per side, setting only one side (e.g. `top`) leaves the other sides to fall through tiers 3/2/1 rather than resetting the whole quad to the generic global default — a partial override never silently discards a sibling side's component- or theme-driven value.

A component built on `PositionElementProps` (which declares `top`/`left`/`right`/`bottom` as *position* offsets, `CssSize`) cannot also cleanly extend the full `PaddingProps` (same names, `ScaleSize` scale keys) — on those components, only `spacing`, `padding`, and `resolvedPadding` are safe, collision-free padding-prop additions; per-side padding overrides aren't exposed there (`Box`, `Card.Header`, `Card.Footer`, `Tooltip`).

## Composition and layout

- Components compose from other library components (layout primitives, `Icon`, `Text`, decorators) rather than hand-rolling equivalent Roblox instances inline, so behavior/theming stays centralized.
- A component that needs a corner radius, drop shadow, or padding applies it via the shared decorator components rather than reimplementing the underlying `Instance` properties directly.
- Every native `GuiObject` the library renders (`frame`, `imagelabel`, `imagebutton`, `textlabel`, `textbox`, `scrollingframe`, `canvasgroup`, ...) has `BorderSizePixel` `0` unless it is explicitly set; visible borders are drawn with `UIStroke`. Where a component forwards native props, an explicit caller `BorderSizePixel` still wins (pass-through as `props.BorderSizePixel === undefined ? 0 : props.BorderSizePixel`, or `BorderSizePixel={0}` placed before a props spread). Anything rendered through `Container` inherits this.
- Unless a component's spec says otherwise, it sizes to fill the width made available by its parent and sizes its height automatically to its content.

## Min and max size

Every component whose props include `SizeElementProps` accepts `minWidth`, `maxWidth`, `minHeight` and `maxHeight` (`CssPixelSize`: a number, `"25"` or `"25px"`; pixels only, `%` is not accepted). They clamp the component's resolved size like CSS `min-width`/`max-width`: minimums apply whatever produced the size (`Size`, `width`/`height`, `%`, or `AutomaticSize`), but maximums only cap an explicit or `%` size on that axis. On an axis that auto-sizes to child instances, the engine's `MaxSize` doesn't stop the growth, so give that axis a `width`/`height` to cap it. A `TextLabel`'s own wrapped text is the exception: its `AutomaticSize` respects `MaxSize` and wraps at it (see `Text`). Typical use: `width="100%" maxWidth={1200}` fills the parent up to a desktop width.

- On an axis that auto-sizes, the engine applies `MinSize` to the size inside the element's own `UIPadding` and then adds the padding: a native auto-sized `Frame` with `MinSize.X = 700`, 10px left/right `UIPadding` and a 100px child lays out 720px wide (Studio, 2026-11-30). Components inherit this; an explicit size is clamped to the minimum exactly.

- With none of the four set, no `UISizeConstraint` is rendered and the component's instance tree is unchanged.
- With any set, one `UISizeConstraint` named `SizeConstraint` is rendered on the component's visible sized instance (not on a full-parent centring wrapper). An unset minimum is `0`; an unset maximum is unbounded (`math.huge`). A maximum below its minimum is raised to the minimum; a negative minimum is `0`.
- Where a component wraps its visible instance in an outer instance that resolves its `Size` from the same props (an overlay or label wrapper), both get the constraint, so the wrapper and the visible part stay the same size. The component's spec says where.
- Roblox honours only one `UISizeConstraint` per instance. Don't also pass a `<uisizeconstraint>` child to a component when using these props.
- A component that takes `SizeElementProps` but ignores its size props entirely (its spec says so) also ignores these.

## Player text size (PreferredTextSize)

- `CleanUiProvider`'s `ignorePreferredTextSize` (default `false`) opts every library-drawn text out of Roblox's player Text Size setting (`GuiService.PreferredTextSize`), so text scales only with the UI (`UiScaleRoot`). With it off, nothing changes.
- With it on, every `TextLabel`/`TextBox` the library renders gets a `UITextSizeConstraint` named `PinTextSize` with `MinTextSize = MaxTextSize =` the label's resolved text size (the theme/typography size actually applied, after `scale`, breakpoints and per-component typography) times the effective `useUiScale()`, because the constraint clamps the size rendered after ancestor `UIScale`s. When that product is over `100` (the constraint's limit) the label gets no pin. It follows the size when that changes. Labels with `TextScaled` get no pin. See [Text](typography/text.md#player-text-size) and [PinTextSize](typography/pintextsize.md).
- All library text is drawn by `Text`, `Input`'s `TextBox` or `Textarea`'s `TextBox` (and its measurement probe), so components built on them (Button, Select, Badge, Tabs, Tooltip, Toast, Menu, RadialMenu, Table, BarChart, Pie, Pagination, Increment, Checkbox, ProgressBar, Accordion) need no wiring of their own. Components that only render caller-supplied children (HoverButton, Switch, Modal, Fieldset, Card, ...) draw no text of their own: a `Text` inside them is pinned, a caller's own native text instance needs `PinTextSize`. A new component that draws its own native text instance must add the pin the same way.
- The pin overrides RichText `<font size="...">` markup on the pinned label: with the switch on, sized runs inside user-supplied RichText render at the label's size. The library itself emits no size markup.

## Interaction

- Pointer/gamepad activation on a clickable surface goes through the shared hover-aware button primitive so default/hover (and selected/focus) states stay consistent across components, rather than each component wiring its own `MouseEnter`/`MouseLeave` handling.
- A component that can be disabled does not fire its change/activation callbacks while disabled, and renders a distinct disabled visual state from the theme.

## Animation

- Where a component animates a transition (expand/collapse, value change, mount), the animation uses the library's shared tweening utility and is driven by a theme (or prop) duration that can be set to `0` to disable it outright.
- Repeated/rapid triggering of an animated transition continues smoothly from the current visual state rather than restarting or stacking animations.
