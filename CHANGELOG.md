# Changelog

## 2.8.2

### Fixes

- **rtl: wrapping `HStack` and `Row` no longer flood the output with re-entrancy errors.** A mirrored, wrapping stack measures where its lines break by briefly putting its children back in their natural order. With children of uneven sizes, or a parent that sizes to its content, that measurement fired the stack's own size signals while it was still running, and each one started another measurement until Roblox stopped the chain with "Maximum event re-entrancy depth exceeded for Object.AbsoluteSizeChanged" (or `AbsoluteContentSizeChanged`). It happened on mount and on every resize, and the nested measurements could leave the children in the wrong order. The measurement now runs once at a time, and repeats at most once if the size really changed while it ran. Left-to-right and non-wrapping stacks are unchanged.

## 2.8.1

### Fixes

- **Input renders in the docs' Loom preview again.** 2.8.0 read `UserInputService.PreferredInput` on every render, and the preview has no `Enum.PreferredInput`, so every Input demo there failed with a render error. Behaviour in Roblox is unchanged.

## 2.8.0

### Additions

- **Slider track seeking.** Set `tapToSeek` to press the track and drag the nearest handle. Set `trackPressHeight` to extend the hit area in design pixels while preserving the slider's layout height. The default hit area follows the drawn bar. Track seeking respects the layout direction and is off by default.

### Fixes

- **Slider drags belong to the pointer that started them.** A second finger can use another control without moving or committing the slider. Releasing the owning finger or mouse button commits once. Disabling or unmounting the slider cancels the drag.
- **Input accepts taps across the whole field.** Tapping the padding focuses an editable field. A touch drag starting on the padding or text can scroll an enclosing scroller without focusing the field.

## 2.7.2

### Fixes

- **rtl: Grid's measure pass keeps the final cell order.** Inside a parent that sizes to its content, a Grid first lays its cells out in a measure pass and then locks them. Under rtl the measure pass reversed the whole cell list before it wrapped. Rows came out bottom-first (in a one-column Grid the last item sat at the top) until the lock snapped them into order, so anything that read positions before the lock saw a different order, and a player could see a one-frame flip. The measure pass now reverses each row on its own, like the locked layout: it starts at the top right, reads right to left, and goes top to bottom. ltr is unchanged.
- **rtl: switching direction re-measures a Grid.** Changing `direction` (or `mirror`) on a mounted Grid kept its old locked layout. It now runs the measure pass and lock again, and ends with the same instances and properties as a fresh mount in the new direction.

## 2.7.1

### Fixes

- **Input clips long text and follows the caret.** The text box never clipped, so long text spilled out of the field: to the right under ltr and to the left under rtl. It now sits in a clipping `TextClip` frame. While focused, the text scrolls so the caret stays visible. When unfocused, the field shows the start of the text in its own reading direction (the right end for Arabic or Hebrew, the left end for Latin). Text that fits looks the same as before. `ClipsDescendants={false}` keeps the old, unclipped look.
- **Input with an icon no longer overruns its padding.** The text area is now a `Fill` flex item, so it shrinks to the space left beside the icon instead of reaching 26px past the field's edge.
- **rtl: unpositioned components no longer shift off-screen.** An unpositioned `Container`, `FadeGroup` or `Scroller` now stays at its normal top-left origin under rtl. Before, it moved to the top right of its parent, which put it outside a parent that sizes to its content (seen with the Tabs panel). Explicit `left` and `right` still flip.
- **rtl: rows never change vertical order.** An `HStack` or `Row` that shares its parent frame with other content, for example an HStack placed directly in a VStack, keeps the left-to-right child order and never writes a `LayoutOrder`. Before, Roblox re-sorted the whole column. Rows that own their frame still mirror, plain Roblox children (such as a bare `Frame`) are now reversed too, and wrapped rows reverse each line separately with the first child at the top right.
- **rtl: the Scroller keeps its width when it sizes to its content.** A Scroller sized by height only grew by its gutter under rtl. The gutter is now reserved with a `UIPadding`.
- **rtl: icons flip once, and `mirror={false}` covers the whole component.** Button, Input and Menu items no longer swap a directional icon twice. `mirror={false}` now also reaches the inner parts of Toast, BarChart, Input, Select, Textarea, Card, Modal, Menu and the rest.
- **Grid settles when its width depends on its own layout.** Inside a parent that sizes to its content, a Grid could switch between measuring and locked layouts forever. In Roblox that meant endless re-measuring; in the docs preview with the Wooden theme it crashed with "Maximum update depth exceeded". A width change during a measure pass is now applied after the lock.
- **Docs preview (Loom):** the right-to-left scenes render. HStack's child walk, the scroll-bar side and right-to-left text detection now also work in the browser. Letter-spaced Arabic and Hebrew stay whole there instead of being split into separate letters (the Wooden heading). An Input no longer stretches its container while you type.

### Notes

- Input's instance tree changes: the `TextBox` sits inside a new `TextClip` frame, and the inner `FlexItem` uses `FlexMode` `Fill` and `AutomaticSize` `Y`. Short text in a field with no icon lays out exactly as before. A field with an icon now keeps its text area inside the field.

## 2.7.0

### Additions

- **Right-to-left layouts.** `CleanUiProvider` takes `direction?: "ltr" | "rtl"` (default `"ltr"`). Under `"rtl"` every component mirrors, and the docs page "Right-to-left" has a table of what each one does. In short:
  - HStack and Row fill from the right. Grid starts at the top right, so a short last row hugs the right. Table puts column 1 on the right.
  - Pagination, Tabs, Fieldset, Accordion, Button, Badge, Menu, Toast and Modal headers are mirrored.
  - Wrapping rows wrap right to left, with lines still reading top to bottom.
  - The Scroller bar, thumb and gutter are on the left, and the frame keeps the same width as under ltr.
  - Text, Input, Textarea and Select align to the right. ProgressBar and Slider fill from the right, Switch is "on" at the left, and Checkbox puts its label on the left.
  - Toasts are anchored at the top right. Tooltip opens on the mirrored side. Directional icons swap (chevron, arrow and similar left/right pairs). BarChart puts the first bar and the value axis on the right.
  - Padding and BoxShadow swap left and right.
- **Left and Right props read as start and end.** Under rtl, alignment props such as `align`, `HorizontalAlignment` and `TextXAlignment`, Container's `left` and `right`, and Padding's `left` and `right` are flipped. Consumers don't change any props.
- **Text direction.** Under rtl, a label whose text contains an RTL letter (Arabic, Hebrew and similar) gets `TextDirection` `RightToLeft`, and every other label gets `Auto`, so a line that starts with a Latin name still reads correctly. No bidi control characters are inserted. Letter-spaced Text still draws Arabic and Hebrew lines whole.
- **`DirectionProvider`** overrides the direction for a subtree, and providers nest. For example, a game can mirror its windows and keep its HUD left-to-right.
- **`useDirection(mirror?)`** returns `direction`, `isRtl`, `mirrored` and helpers bound to the current direction, so your own native elements can follow it: `flipHorizontalAlignment`, `flipTextXAlignment`, `flipAnchorPoint`, `flipPosition`, `flipCorner`, `flipStartCorner`, `flipLayoutOrder`, `flipIcon`, `flipVerticalScrollBarPosition` and `getTextDirection`. The same functions are exported as `DirectionHelper` (pure, with the direction as the last argument). `TextHelper` gains `hasRightToLeftText` and `getTextDirection`. The `Direction` type is exported.
- **`mirror={false}` opt-out** on every mirrored component keeps that component left-to-right for things that must never flip, such as maps, clocks and 3D previews. Text direction still follows the provider. To keep a whole subtree left-to-right, text included, wrap it in `<DirectionProvider direction="ltr">`.
- **`LayoutOrder` on slot components:** `Pagination.Prev`, `Pagination.Next`, `Pagination.List`, `Tabs.Title`, `Fieldset.Label`, `Fieldset.Control` and `Column` take an optional `LayoutOrder`. `PaginationStepProps` is exported.

### Notes

- Under `"ltr"`, the default, every component draws exactly as in 2.6.1. Tests mount each component with no provider, with `CleanUiProvider`, under an explicit ltr provider, and under rtl with `mirror={false}`, and compare the instance properties.
- **Not mirrored, on purpose:**
  - RadialMenu, which is laid out by angle like a clock.
  - Pie geometry, so the same data looks the same in every language.
  - Gradients and background images.
  - Draggable and Droppable, which follow the pointer.
  - Explicit `Position` and `AnchorPoint` props.
  - Explicit `LayoutOrder`s, which you flip with `flipLayoutOrder`.
  - Wrapped columns in a VStack, which Roblox can't fill right to left.
- Mirroring a row relies on `LayoutOrder`. A custom component inside an HStack or Row must pass `LayoutOrder` on to its root instance, or it can't be reordered.

## 2.6.1

### Fixes

- **Custom `Table` cell content no longer wraps by default.** A `Text` placed in a `Table.Cell` or `Table.Head` (anywhere inside the cell's content) now stays on one line, like plain string cells already did. This keeps column measurement from depending on the cell's provisional width. Library components inside a cell that render `Text` without a wrap prop, such as `Button` labels, are single-line there too.
- **Wrap precedence for `Text`.** `TextWrap={false}` or `TextWrapped={false}` always turns wrapping off. Otherwise `TextWrap={true}` or `TextWrapped={true}` turns it on, including inside a cell. Otherwise the surrounding default applies. Outside tables the result is the same as in 2.6.0.
- **Popups opened from a cell still wrap.** `Tooltip`, `Modal` and the `Select` dropdown reset the default inside their portals. A `Draggable`'s drag preview keeps the default of where it was dragged from, so it matches the original.

### Notes

- This changes how existing UIs look if they put wrapping `Text` in table cells. Text that wrapped onto several lines now stays on one line. Add `TextWrap={true}` to keep wrapping, or give the text a truncation so it doesn't overflow.

## 2.6.0

### Additions

- **Theme fonts can be `Font` objects.** Typography styles take an optional `fontFace?: Font`, which wins over the `Enum.Font` `font` when set. `font` stays an `Enum.Font`, so code that reads it still compiles, and it is still used where Roblox needs an enum to measure text (the `TextService:GetTextSize` fallbacks). The new exported type `ThemeFont = Enum.Font | Font` is accepted by `TypographyHelper.toFontFace`.
- **A theme-wide font: `typography.font`.** `createTheme` and `extendTheme` apply this optional key, an `Enum.Font` or a `Font`, to every typography style that the same overrides don't give a font of their own. A component's or scale's typography wins over a style's own font in the same overrides, which wins over `typography.font`, which wins over the base theme. No shipped theme sets it.
- **Checkbox `disabled`.** It blocks every toggle, doesn't fire `onChange`, sets `Active` to false, and fades the box and label by the new optional theme key `components.checkbox.disabledTransparency` (default 0.5). An already transparent part stays transparent.
- **Checkbox fill transparency theme key.** The new optional `components.checkbox.backgroundTransparency` is read before `components.button.backgroundTransparency`.
- **`HoverButton` `disableHover`.** While it is set, hover is cleared and ignored. `Button` is now built on `HoverButton` and uses it when disabled.
- **`Button.Text` `fontWeight`.**
- **Pie types are exported:** `PieProps`, `PieValue` and `PieLabel`.

### Fixes

These make documented props work that were ignored before. Only UIs that pass them change.

- **`Fieldset disabled` now disables its controls.** Checkbox, Input, Select, Switch and Textarea inside a disabled Fieldset are disabled, together with their own `disabled` prop, and `Fieldset.Label` stops activating its control. Button and Slider ignore it, as their docs say. Custom content in `Fieldset.Control` isn't disabled.
- **Button `fontWeight` applies to the label**, over the theme and `styleOverride` typography weight.
- **`Select.Option` `BackgroundColor3` applies** in the default state. Hovered and selected options keep the theme's colours, so both stay visible.
- **`Menu.Item` forwards every Button prop** (`intent`, `disabled`, `fontWeight` and the rest). Its defaults are kept: `name` "MenuItem", `group` true, and the label from `title`.
- **`<Slider group>`** inside a `Group` takes the group's shared width. `width` and `Size` still win, and it falls back to `100%` while the group width is 0.
- **`<FlexItem group>`** inside a `Group` now flexes. `UIFlexItem` stays on the frame the list layout places, and `align` works.
- **Tooltip size props size the popup.** `maxWidth` wraps string content. `maxHeight` can't cap a popup that grows with its text, which is an engine limit, and `%` sizes have no useful effect because the popup's wrapper sizes to its content.
- **Pie: lowercase `label-hidden` works**, as the docs say. `Label-hidden` still works but is deprecated, and the lowercase prop wins if both are set. Empty or all-zero `values` now render nothing instead of NaN slices.
- **Draggable's `ref` points at the rendered child** instead of being dropped.
- **Scroller under `UiScaleRoot`:** the custom thumb and `onNearEnd` now convert `CanvasPosition` from screen pixels, so they are correct at scales other than 1. Nothing changes at scale 1. A plain `UIScale` outside a `UiScaleRoot` still isn't handled.
- **Wooden theme checkboxes are visible.** They now have a solid `#A16B30` fill (`checkbox.backgroundTransparency: 0`) under the wood image, instead of no fill. Themes that extend `WoodenTheme` inherit this.
- **`SpinningIcon` starts its tween once on mount** instead of on every render. The spin looks the same.

### Notes

- Other shipped themes and custom themes that don't set the new keys look the same as in 2.5.2.
- `Button` now provides `HoverButtonContext` to its children. A child that read an outer `HoverButton`'s hover state through a `Button` now sees the Button's own state.
- `components.checkbox.borderColor` is still not read. Reading it would recolour every checkbox border, because every theme inherits DefaultTheme's value. It's tracked for the next major version.

## 2.5.2

### Fixes

- **Text: `shrinkToFit` no longer hits "Maximum event re-entrancy depth exceeded for Object.AbsoluteSizeChanged".** The fit search listened to the text's own `AbsoluteSize`, so each trial scale it wrote queued another search. Under Deferred signals (Roblox's default) those queued events ran after the re-entry guard was released and read stale widths, so the searches never settled, and an `AutomaticSize` parent spread the loop to every `shrinkToFit` sibling. A search now runs only when the available width (parent content width, or `maxWidth`) changes, or when the text, font, weight, size, min/max text size, `letterSpacing`, `RichText`, UI scale or `shrinkMinScale` changes. The text's own size changes no longer start one, so its writes can't loop under Immediate or Deferred signals.
- **Each fit does a bounded amount of work.** The first trial comes from a `TextService` width estimate, the search makes at most 5 trial writes, and a check on the following frames (at most 2) steps the scale down if the rendered text still overflows. It never steps back up from its own check.
- **Textarea: `onChange` no longer fires on mount under Deferred signals.** Under Deferred signals (Roblox's default), the `Text` change from the mount value is queued and runs after the `Change.Text` listener is connected, so it reached `onChange` as if the user had typed. The Textarea now keeps the last text it wrote to the box. While the box isn't focused, a `Text` change that matches that text isn't reported. Typed edits always report, and the `maxLength` trim works as before.
- **Input: `onChange` no longer fires on mount under Deferred signals, and no longer reports the same value twice.** `<Input>` had the same cause as the Textarea. It now skips its own writes the same way: while unfocused, a `Text` change matching the text it last wrote isn't reported, and while focused, a change matching the last accepted text isn't reported. What validation accepts or rejects is unchanged.

### Behaviour changes

- Fits are kept within 0.5px of the available width, as before. When the follow-up check has to step down, the text can end up to about one text-size step narrower than the largest fit.
- The first fit waits for the `TextService` measurement. This normally finishes in the same frame but can take longer while a font loads, and until then the text stays at scale 1. When a correction is needed, it lands 1–2 frames later.
- A size change of the text itself, for example a `UIPadding` child edited after mount, no longer triggers a re-fit by itself. It is picked up on the next change of any input listed above.
- Props are unchanged: `shrinkToFit`, `shrinkMinScale`, and `maxWidth` as the shrink width. As in 2.0.4, there is still no work after unmount, and the forwarded ref is still assigned on the letter-spaced path.
- **Textarea: `onChange` now reports only the user's edits, under both signal modes.** Before, a controlled `value` update and the sync after blur each fired `onChange` once, as an echo of the component writing `Text`. They no longer do. Writing `TextBox.Text` through the forwarded ref while unfocused still fires `onChange` unless the text equals the current value.
- **Input: `onChange` now reports only the user's edits, under both signal modes.**
  - A controlled `value` update while unfocused, and the sync after blur, no longer fire it.
  - A rejected keystroke reports nothing. Before, the revert reported the last valid text again.
  - The `min`/`max` clamp on blur is reported once, with the clamped text, instead of twice.
  - An invalid controlled `value` is still reverted and reported once, so the parent learns it was rejected.
  - If the parent changes `value` while the box is focused and the user then types a rejected character, the box's last valid text is no longer reported back. The box shows the parent's value on blur.

## 2.5.1

### Fixes

- **Textarea: long text set while the box isn't focused now draws.** Roblox can leave a TextBox blank when about 20 or more lines are set by script while it isn't focused, for example a form reopening with a long saved draft. The text stays blank until the box is next touched. After any value change that doesn't come from typing (the mount value, a controlled `value` update, or the sync after blur), the TextBox is now shrunk by 1 px for one frame and restored. The nudge leaves the canvas and scroll position alone, doesn't fire `onChange` or apply `maxLength`, and runs once per distinct text.
- **Textarea: caret follow no longer stops a line short in the middle of a wrapping word.** The caret line is now measured to the end of the word the caret is in, so when the word wraps, its second line counts. A single word longer than the field is still broken by the engine, and a caret inside it is measured at the word's last line.
- **Textarea: no 1 px scrollbar sliver when the text exactly fits.** Under a `UIScale`, rounding could make the canvas a fraction taller than the view. Content within 1 screen pixel of the view height now uses the view height, so the bar shows only on a real overflow.
- **Textarea: the TextBox no longer doubles in height before the first measurement.** In Studio, the frames before the hidden measuring labels reported briefly triggered the preview-renderer estimate. The last good height is now kept until a measurement arrives. The estimate is used only if the labels still report nothing after 3 frames, which happens only in the docs Loom preview.
- **Textarea: heights are whole pixels, and the measuring labels match the text width exactly.** A row count whose line height isn't a whole number made a fractional field height, for example 124.8 with `rows={4}` in the default theme. Roblox drew it at 124, so the measured scale came out about 0.994 instead of 1 and text heights were inflated slightly. The field, counter, gap and canvas heights now round up to whole pixels before they're drawn or used in any calculation. The hidden measuring labels take their width from the TextBox's drawn width, so a line can't be measured as one line shorter than it draws. With `rows={4}` the field is now 125 px tall, 1 px taller than before.

### Notes

- Checked in Studio's device emulator (iPhone 17 Pro, simulated touch): a finger drag that starts anywhere in the field, on the text or in the padding, scrolls it, and doesn't focus it. A tap on the text or in the padding focuses it.

## 2.5.0

### Additions

- **`<Textarea>` (Input): a fixed-height multi-line text field.** Typing never resizes it or its parent. Its height comes from `height` (pixels), else `rows`, else `theme.components.textarea.rows` (4), and `minHeight`/`maxHeight` clamp the result. It is built on `<Scroller stableGutter>`, so the text always wraps at the field width minus padding minus the gutter, and the scrollbar can't reflow the text and flicker on and off. The canvas height comes from a hidden measuring label at the wrap width, plus padding, because a wrapped TextBox's own `TextBounds` is clipped to its height. The bar shows only when the text is taller than the field.
- **Caret follow and scrolling.** While you type or move the caret with the arrow keys, the caret's line stays in view. A hidden probe label measures the text before `CursorPosition`, sliced by bytes. It scrolls with the mouse wheel, touch drag, and the gamepad right thumbstick while focused.
- **`maxLength` and `showCount`.** `maxLength` trims typed and pasted input on a code-point boundary. A longer `value` from the parent is not rewritten. `showCount` draws a counter such as `77 / 1,500` under the field.
- **The forwarded ref is the `TextBox`**, so `ref.current?.CaptureFocus()` focuses it. Like `<Input>`, it takes `value`, `controlled`, `onChange`, `placeholder`, `disabled`, `Event` (Focused/FocusLost) and gamepad selection props, and it uses the same `input` theme keys.
- **New optional theme key `components.textarea`** (`rows`, `counter`), set in every shipped theme. Custom themes without it get 4 rows and the default counter style.

### Notes

- Measurements and scroll positions are converted with the scale taken from the field itself, so a plain `UIScale` ancestor works as well as `UiScaleRoot`.
- The Textarea's own height is fixed (field height, plus the counter line and gap with `showCount`), so an `AutomaticSize` parent or a list layout never grows with its text.
- In the docs Loom preview, the text height is measured with `TextService:GetTextSize`, because the preview never reports `TextBounds` for labels. The estimate is generous enough for every shipped theme's font, so the last line can always be scrolled into view, and the preview's own textarea scrollbar can no longer appear. Tight-lined fonts get some extra blank space below the text. Caret follow does nothing in the preview. These are limits of the preview renderer, not of Roblox.
- If a partly typed word wraps to the next line, caret follow can land one line short until the next keystroke. With `RichText`, `CursorPosition` byte counts include markup.

## 2.4.2

### Fixes

- **Pinned text scales with `UiScaleRoot` again.** `UITextSizeConstraint` clamps the text size Roblox renders after every ancestor `UIScale`, so 2.4.0's `ignorePreferredTextSize` pin and `<PinTextSize>` held text at its design size under a root: at scale 3 a 20 px label stayed 20 px while its box grew. The pin is now the design size times the effective scale (`useUiScale()`, so nested roots multiply), and it follows scale changes. With no root it is the same as before.
- **Very large text is no longer capped at 100 px.** A `UITextSizeConstraint` can't go above 100. When the design size times the scale is over 100, no pin is emitted for that label, so it renders at full size (and the player's Text Size setting can affect it again).
- **`shrinkToFit` shrinks pinned text.** Its `UIScale` was clamped by the pin too, so the box shrank while the glyphs didn't. The pin now follows the shrink scale.
- **`Text`'s `minTextSize`/`maxTextSize` are in design pixels under a root.** They are multiplied by the effective scale (and the `shrinkToFit` scale), then clamped to Roblox's 1-100.
- **`toScreenTextSize(size, scale)` / `toScreenTextSizeRange(min, max, scale)`** are new pure helpers for those conversions.

## 2.4.1

### Fixes

- **Select: a long selected label stays on one line with the caret and ends in an ellipsis.** The field row wrapped, so a label wider than the field pushed the caret onto a second line and doubled the field's height. The row no longer wraps, the label fills the room left beside the caret, and it truncates with `TextTruncate.AtEnd`. Short labels look the same as before. A letter-spaced `typography` still can't truncate, because it draws one label per character.

## 2.4.0

### Additions

- **Opt out of the player's Text Size setting with `<CleanUiProvider ignorePreferredTextSize>`.** Roblox's accessibility Text Size setting (`GuiService.PreferredTextSize`) enlarges text alone and can break layouts, including those scaled with `UiScaleRoot`. With the prop on, every text label and text box the library renders (all of them go through `Text` or `Input`) gets a `UITextSizeConstraint` named `PinTextSize`, with `MinTextSize = MaxTextSize` set to its resolved text size. The pin follows theme, `scale` and breakpoint sizes and works under `UiScaleRoot`. `shrinkToFit` is unaffected because it shrinks with a `UIScale`. `TextScaled` labels are skipped. When `Text` has `minTextSize`/`maxTextSize`, the pin replaces that constraint and uses the style size clamped into the range. The default is `false`, which leaves the instance tree unchanged.
- **`useIgnorePreferredTextSize()`** returns the provider switch. **`IgnorePreferredTextSizeContext`** is exported too.
- **`<PinTextSize size={n} enabled? />` (Typography)** pins your own native `textlabel`/`textbox`/`textbutton`. It always pins when rendered and does not read the switch, so use `enabled={useIgnorePreferredTextSize()}` to follow it. It renders nothing when `size` is undefined.
- **`TypographyHelper.toTextSize(fontSize)`** converts an `Enum.FontSize` to its pixel size (`Size18` gives `18`).

### Notes

- A pinned label ignores RichText `<font size=...>` markup. The library itself emits no size markup. Components that only render children you pass in (`HoverButton`, `Switch`, `Modal`, `Fieldset`, `Card`) don't pin your own native labels, so use `PinTextSize` there.

## 2.3.1

### Fixes

- **Pie: root is a plain Frame instead of a CanvasGroup, so it never shows a stale capture and uses no off-screen texture.** A Pie mounted under GPU load (seen on PS5) could keep a bad first capture, with wrong wedge cuts and overlapping colours. The BoxShadow and labels now draw unclipped at the edge; `shadowPadding` is unchanged, so the pie keeps its size. A Pie under a rotated parent now draws whole, uncut discs, because Roblox ignores `ClipsDescendants` under rotation.

## 2.3.0

### Additions

- **Global UI scaling with `UiScaleRoot` (Layout).** `<UiScaleRoot scale={1.25}>` renders a transparent frame sized `UDim2.fromScale(1/scale, 1/scale)` with a `UIScale` inside it, so after scaling it exactly fills its parent and its children lay out in design pixels (screen pixels / scale). `ZIndex` and `name` are forwarded and the ref points to the frame. Nested roots multiply. With scale 1, or with no root, the instance tree is the same as before.
- **`useUiScale()`** returns the effective scale from the nearest root(s), or 1 with none. **`useDesignViewportSize()`** returns `CurrentCamera.ViewportSize / scale` and updates on viewport resize, scale change and camera change. **`UiScaleContext`** is exported too.
- **`toDesignPixels` / `toScreenPixels`** are pure helpers for a `number` or a `Vector2`. They return the same type they're given.

### Fixes

- **Breakpoints resolve in design pixels.** `BreakpointProvider`, `useBreakpoint`'s viewport fallback, `Row`, `Grid` and `Fieldset` divide the measured `AbsoluteSize` by the effective scale, so a panel no longer picks a roomier layout at a larger scale.
- **Components are scale-correct under a root.** Measured screen-pixel sizes and positions that are written back into offsets are now converted to design pixels. This covers `Accordion`, `Group`, `Table`, `Card`, `Input`/`Select` fields, the `Select` dropdown, `Text` `shrinkToFit`, `Scroller`, `Draggable` and `Tooltip` placement. The `RadialMenu` hit test converts its ring thickness to screen pixels.
- **Portalled overlays keep the right size and place.** When the `OverlayProvider` sits at a different scale from the component, the `Tooltip`, `Select` dropdown, `Modal` and `Draggable` preview are wrapped in a relative-scale frame (`UiScaleOverlay`). `Modal` and `Draggable` keep their stacking order.

## 2.2.0

### Additions

- **`Scroller` bar sizing is themeable.** Two new optional keys under `theme.components.scroller`: `thickness` (the bar's width in px, default 12) and `gutter` (the gap kept to the right of the content for the bar, default `thickness` plus the `spacing` padding). The native bar, the custom thumb and the track all use `thickness`. When `gutter` is set, the `spacing` prop no longer changes the gap. A theme that sets only `barColor`, `thickness` and `gutter` gets a plain native bar with no track and no custom thumb. Shipped themes don't set either key, so they look the same as before.

### Fixes

- **`Scroller` reserves the bar gap once.** With `stableGutter`, the canvas was inset by the bar (`VerticalScrollBarInset = Always`) and `ScrollerContent` was narrowed by `thickness + spacing` as well, so content came out about 24px narrower than the window. The same thing happened without `stableGutter` while the bar was shown. The inset is now always `None` and only `ScrollerContent` reserves the gap. With `stableGutter`, content width is the window width minus `gutter`, whether or not the bar is shown, and never changes. Without it, the gap is reserved only while the bar is shown. With the default keys and the bar shown, content is now 12px wider than before (frame width minus 24 instead of minus 36), which matches the gap the old code meant to keep.

## 2.1.2

### Fixes

- **Letter-spaced `Text` no longer draws non-English letters as "?".** With `letterSpacing` set, the text was split into one label per byte, so accented Latin, Cyrillic, CJK and emoji characters (two to four bytes each in UTF-8) were cut into invalid pieces. Text is now split by grapheme cluster, so a letter stays with its combining marks and an emoji or flag sequence stays whole. ASCII text renders exactly as before.
- **Letter-spaced `Text` leaves right-to-left and joined scripts unspaced.** Text containing Hebrew, Arabic, Indic or other right-to-left or joined-script characters (or invalid UTF-8) is drawn as a single label with no letter spacing, because one label per character would reverse the reading order and break letter joining.
- **`Select` search matches accented, Greek and Cyrillic letters regardless of case.** The search only lowercased ASCII, so "é" did not find "École". Latin-1, Latin Extended-A, Greek and basic Cyrillic capitals are now folded too. Other scripts, Turkish dotted/dotless i, German sharp s and composed versus decomposed forms are still compared as written.

### Additions

- **`TextHelper` is exported.** `splitGraphemes`, `lowercase`, `isComplexScript` and `isValidUtf8` are the helpers behind the fixes above.

## 2.1.1

### Additions

- **`RadialMenu` custom content.** Items take `content` (replaces the ring icon and label) and `centerContent` (replaces the centre icon, title and description while selected), and `placeholder` takes `centerContent`. Item content can be a node or a function of `{ selected, hovered }`, so it can react to hover and selection. Content is display-only: it can't capture input, so angle/radius selection is unaffected. `RadialMenuContent` and `RadialMenuItemState` are exported. Menus that only use `icon`, `text` and `description` render as before.

## 2.1.0

### Additions

- **`RadialMenu` (Navigation).** A donut-shaped selection ring of icon items. The selected item's segment fills with the accent colour, and the centre shows its icon, `text` and `description`, or an optional `placeholder` when nothing is selected. Selection is controlled (`value`) or uncontrolled (`defaultValue`), and both report through `onValueChange`, like `Tabs`. Segments are hit-tested by angle and radius, the hovered segment is shaded, and the selected wedge rotates along the shortest arc. `size`, `thickness` and `showLabels` adjust the ring. New theme key: `theme.components.radialMenu`, set in every shipped theme.
- **The Navigation folder is exported through its barrel**, so every Navigation component is available from the package root, not only `Menu`.

## 2.0.4

### Fixes

- **`Text` with `shrinkToFit` no longer floods the output on unmount.** React detaches a removed tree (`Parent = nil`) before the passive effect cleanup disconnects the shrink listeners. In a detached tree under a `UIListLayout`, each `AbsoluteSize` read flipped the text's size and re-fired `AbsoluteSizeChanged` inside the handler, hitting "Maximum event re-entrancy depth exceeded" (around 130 warnings per text). The shrink handler now does nothing while the text isn't in the DataModel. Plain and letter-spaced text are both fixed.
- **Letter-spaced `Text` forwards `ref`.** With `letterSpacing` set, a forwarded `ref` was never assigned. It now receives the text's Frame, the same way plain text passes its TextLabel.

## 2.0.3

### Fixes

- **Controlled `Input` no longer loses keystrokes.** In controlled mode the box's `Text` was rewritten to `value` on every commit, so a render worked out before the next keystroke could put "2" back after the user had typed "24". While the box has focus, `value` is no longer written into it; `onChange` still fires on every keystroke. A changed `value` is applied when focus is lost, or straight away while the box isn't focused, so a parent that reformats on blur still sees its value appear. Uncontrolled mode gets the same guard.
- **`Tooltip` works on a bare `HoverButton`.** `HoverButton` ignored a top-level `Event` prop, so the hover handlers `Tooltip` adds were dropped and the tooltip never opened. `HoverButton` now accepts an optional `Event`, which runs after the matching `default.Event` (or state set) handler, and forwards `ref`. Wrapping the button in a `Container` is no longer needed. Buttons that only use `default.Event` behave as before.
- **`ProgressBar` keeps its height when only `width` is set.** Like `Slider` in 2.0.2, the default size only applied when both `width` and `height` were unset, so `<ProgressBar width="50%" />` had a 0px tall track. Each axis now falls back on its own: width to 100%, height to the theme height for the bar's `scale`. A ProgressBar given only `height` (with or without a `label`/`showValue` header) is now full width instead of 0px wide. Bars with neither set, or with `Size`, render as before.

## 2.0.2

### Fixes

- **`Slider` keeps its height when only `width` is set.** The default size only applied when both `width` and `height` were unset, so `<Slider width="100%" />` was 0px tall and its track and handles collapsed (in Roblox and in the docs' Loom previews). Each axis now falls back on its own: width to 100%, height to the theme height. A Slider given only `height` is now full width instead of 0px wide.

## 2.0.1

### Fixes

- **Components render in the Loom browser preview again.** Browser React passes a missing forwarded ref as `null`, which `Text`, `Scroller` and `BreakpointProvider` didn't guard against, so any scene containing them crashed with "Cannot set properties of null". Refs now go through a null-safe `ElementHelper.assignRef`.
- **Loom runtime gaps.** `Select` no longer requires `Enum.ItemLineAlignment`, `Text`'s shrink-to-fit uses `FindFirstChildOfClass`, and `Tooltip` treats a missing `GuiService.TopbarInset` as no topbar. Behaviour in Roblox is unchanged.
- **`Table` sizes to its columns in Loom.** Column-width reports from `AbsoluteSize` changes are now deferred, so an auto-width table no longer collapses to zero width in the preview.

### Known issues

- The Loom preview of `Text`'s `maxWidth` wrapping, `outline` and `shrinkToFit` (the Text page's "Fitting text" demo) doesn't match Roblox, because Loom doesn't yet support those engine features ([astra-void/loom#43](https://github.com/astra-void/loom/issues/43)). They work in Roblox.

## 2.0.0

### Behaviour changes (check before upgrading)

- **Theme corner radii can now be tokens.** Every `cornerRadius` theme key (and the `CssCornerRadius` fields) is now `CssRadius` (`CssSize | "sm" | "md" | "lg"`) instead of `CssSize`. Code that only *sets* radius values is unaffected. Code that *reads* one and passes it to `SizeHelper.toUDim` no longer type-checks; use `SizeHelper.toRadius(theme, value)`, which resolves tokens from `theme.radius`.
- **Modal only takes the selection for gamepad players.** A modal used to set `GuiService.SelectedObject` on every open, so mouse, keyboard and touch players saw Roblox's selection outline. It now selects `initialFocus` (or its panel) only while the last input is a gamepad, and follows input switches while open: switching to a gamepad selects into the topmost modal, and switching away clears a selection inside it. On close, the previous selection is restored for gamepad players and cleared otherwise. Pass `selectionMode="always"` for the old behaviour.
- **`Checkbox` and `Switch` are controlled when `checked` is passed.** `checked` used to only seed the initial state, and `onChange` fired once on mount with that value. Now a passed `checked` controls the value: the control shows the prop, and a click or `Fieldset.Label` activation calls `onChange(!checked)` without changing internal state, so a `checked` without an `onChange` that feeds it back is frozen. `onChange` never fires on mount or when the prop changes. For the old seed-only behaviour, use the new `defaultChecked`.

### Additions

- **`Checkbox` label and `Switch` `LayoutOrder`.** `Checkbox` takes an optional `label` (clicking it toggles), styled by the new optional theme key `checkbox.label?: { typography?, textColor?, gap? }`. `Switch` takes `LayoutOrder`.
- **Styleable, clickable `Badge`.** Per-instance `BackgroundColor3`, `BackgroundTransparency`, `textColor`, `iconColor` (falls back to the text colour), `borderColor`, `borderThickness`, `borderTransparency`, `borderPosition` and `padding`, all falling back to the theme intent as before. `onClick` turns the badge into a clickable pill with hover and press shading from the new theme keys `badge.hoverDarken` and `badge.pressDarken` (Default and Sandstone darken by 0.08 / 0.16; Dark lightens by 0.1 / 0.2), or from the `hoverStyle` / `pressStyle` props (`BadgeStateStyle`).
- **`FlexItem` direction and optional layout.** `direction?: "horizontal" | "vertical"` sets its list layout's direction, and `layout={false}` drops the layout so a child `VStack` or `HStack` can own it, e.g. a filling column `<FlexItem layout={false}><VStack>…</VStack></FlexItem>`. `ItemLineAlignment?: Enum.ItemLineAlignment` sets where the item sits within its line in a wrapping list layout.
- **Press-down activation.** `Button` and `HoverButton` take `pressOn?: "down" | "up"` (default `"up"`). With `"down"`, a mouse or touch press fires `Event.Activated` on press-down instead of release, and `onRelease?: (button, input) => void` fires when that press ends, even if the pointer was dragged off, for on-screen controls like sprint. Gamepad and keyboard activation is unchanged and gets no `onRelease`.
- **`Button` `fill` and `width`; `width` on `Select` and `Increment`.** `Button` takes `width` and `fill` (grow to share a row equally, as a direct child of a list layout). `Select` and `Increment` now honour `width` instead of always filling their parent; unset, they fill it as before.

- **`GamepadSelectionGuard` and `useGamepadSelection`.** `<GamepadSelectionGuard>` (place-wide, renders no instances) clears any selection set while the last input isn't a gamepad. It also blocks Roblox's keyboard UI-navigation toggle, so leave it out (or pass `enabled={false}`) in games that use keyboard navigation. `useGamepadSelection(target?, options?)` is the shared hook behind it and Modal, with `enabled`, `scope`, `mode`, `restoreOnRelease`, `clearOnSelectionChange` and `canTakeSelection` options. `GamepadHelper` exposes `isGamepadInputType`, `isGamepadActive`, `trySetSelectedObject` and `isSelectionWithin`.

- **Sunk-field theming for `Input` and `Select`.** New optional theme keys on `theme.components.input` and `.select`, for fields that look cut into the panel behind them. Unset, both components draw exactly as before.
  - `boxShadow?: CssShadow | CssBoxShadow`: an outer shadow. The table form carries its own colour, so a 0px-blur 1px-down light lip can be drawn.
  - `innerShadow?: { color: Color3; transparency: number; size: number }`: a dark band inside the border along the top edge, fading out `size` px down, clipped to the corners and drawn under the text.
  - `states?: { hover?, focus?, disabled? }`: each overrides `borderColor`, `borderThickness`, `backgroundColor`, `backgroundTransparency` and `backgroundGradient`. Priority is disabled, then focus, then hover. Input is in focus while its TextBox is focused; Select while its list is open.
  - Select only, `caret?: { size?, backgroundColor?, backgroundTransparency?, backgroundGradient?, borderColor?, borderThickness?, cornerRadius?, iconColor?, margin? }`: a box behind the caret icon. `margin` may be negative.
  - Select only, `dropDown?: { cornerRadius?, borderColor?, borderThickness?, boxShadow?, gap? }`: the list's own corners, border, shadow and gap below the field. Each falls back to the field's value; `gap` defaults to 0.
- **`disabled` prop on `Input` and `Select`.** Input's TextBox can't be edited or focused (and drops focus); Select's list can't be opened (and closes if open). Both use `states.disabled`, and ignore a paired `Fieldset.Label`.
- **`Container` border, padding and corner radius.** New optional props `borderThickness`, `borderColor`, `borderTransparency`, `borderPosition` (`"inner" | "outer"`, default `"inner"`), `padding` (`CssPadding`) and `cornerRadius` (`CssRadius`), replacing hand-written `uistroke`/`Padding`/`Corners` children. Nothing extra is drawn when they're unset.
- **`HoverButton` border props.** The same four border props, set top-level or per state (`default`/`hover`/`focus`; the state value wins).
- **Radius tokens.** `Corners.radius` and every radius prop and theme key accept `"sm"`, `"md"` and `"lg"`, mapped to `theme.radius`. New `SizeHelper.resolveRadius` and `SizeHelper.toRadius`.
- **Interactive, pinned and long-press tooltips.** New opt-in `Tooltip` props, all ignored when `open` is set. Unset, tooltips behave as before.
  - `interactive?: boolean`: the pointer can move from the trigger onto the popup, which stays open while the pointer is over either and closes `theme.components.tooltip.closeDelay` seconds (default 0.15) after it leaves both.
  - `pinOnPress?: boolean`: a click or tap on the trigger pins the tooltip open until the trigger or the popup is pressed again.
  - Interactive and `pinOnPress` popups are `Active`, so they block clicks to whatever is behind them.
  - `longPress?: boolean`: on touch, holding for `theme.components.tooltip.longPressDelay` seconds (default 0.5) shows the tooltip until the finger lifts.
  - A tooltip opened inside an interactive or pinned tooltip keeps its parent open, and a trigger covered by an open interactive popup doesn't open its own tooltip.
- **Min and max sizes.** `SizeElementProps` gains `minWidth`, `maxWidth`, `minHeight` and `maxHeight` (`CssPixelSize`: `number | "${number}" | "${number}px"`), so "fills the page, capped at its desktop width" is `width="100%" maxWidth={1200}`. Any of them draws one `UISizeConstraint` (named `SizeConstraint`) on the element the size props size: Container's inner element (not the `center` wrapper), and through it Box, FlexItem, Card, ProgressBar, Table and Toast, plus FadeGroup, Scroller (the window, not the canvas; a Scroller with any of these props is wrapped in a `Frame` named `Scroller` that carries the constraint, so give it a size), Slider and Modal (which stays centred and draggable). An unset min is 0 and an unset max is unlimited; nothing is drawn when all four are unset. The max limits cap sizes set with `Size`, `width`/`height` or `%`, but not growth from `AutomaticSize` (a Roblox `UISizeConstraint` limit); the min limits apply to both. Tooltip popups don't honour size props yet.
- **Scroller gutter, callbacks and ref.** `Scroller` now forwards a ref to its `ScrollingFrame` (and `ScrollerProps` is exported). New optional props:
  - `stableGutter?: boolean`: always reserve the scrollbar's gutter, so content doesn't shift sideways when the bar appears.
  - `onScroll?: (canvasPosition: Vector2, scroller: ScrollingFrame) => void`.
  - `onNearEnd?: () => void` with `nearEndThreshold?: number` (pixels, default 0), for infinite and cursor-paged lists. It fires once per approach to the end and re-arms when the canvas grows or the user scrolls away. It also fires on mount when the content doesn't fill the window, so guard against loading twice.
- **Scroller track and thumb theming.** New optional `theme.components.scroller` keys `trackColor`, `trackTransparency`, `thumbBorderThickness` and `thumbBorderColor`. Roblox's scrollbar has no track and its thumb can't be outlined, so when any of these are set the Scroller draws its own track and thumb in a wrapper frame over the (hidden, still draggable) native thumb. A Scroller styled this way needs an explicit or parent-relative size.
- **Text wrapping, outline, shrink to fit and text size cap.** New optional `Text` props. Unset, Text renders the same tree as before.
  - `minWidth`, `maxWidth`, `minHeight`, `maxHeight`: the shared size limits. `maxWidth` alone gives an auto-sized label that wraps once it reaches that width.
  - `outline?: TypographyOutline | boolean` (`{ color?, thickness?, transparency? }`): a contextual `UIStroke` around the text, for words read over the 3D world. `true` uses the theme style's outline or black, 1px; `false` turns off a theme outline. New theme key `TypographyStyle.outline`.
  - `shrinkToFit?: boolean` and `shrinkMinScale?: number`: scale the text down (never up) to fit `maxWidth` or the parent's inner width, for letter-spaced text that can't wrap.
  - `minTextSize?` and `maxTextSize?`: cap `TextScaled` text through a `UITextSizeConstraint`.
- **Pagination without a page count.** `totalPages` is now optional. Without it, Pagination shows only Prev and Next, and Next is enabled while the new `hasNextPage?: boolean` is true.

## 1.7.0

### Additions

- **`Tabs.Title` icons.** New optional `icon?: IconName` draws an icon before the title text, or on its own when `text` is omitted or empty, for icon-only tab rows. The icon takes the title text colour in every state. `iconScale?: ScaleSize` overrides its size (default `theme.default.scale`, the scale the title typography uses). Titles without an icon render exactly as before.
- **`theme.components.tabs.button.iconColor`** (optional `Color3`): one fixed colour for tab title icons in every state. Unset, the icon follows the title text colour.

## 1.6.1

### Fixes

- Theme fonts whose enum name differs from their family (Fantasy, Garamond, Bodoni, Antique, ...) now render correctly instead of falling back to Builder Sans.

## 1.6.0

### Behaviour changes (check before upgrading)

- **Tooltips stay on screen.** A tooltip now measures itself before it appears and keeps itself inside the overlay, clear of the Roblox topbar. `placement` (`Top`, `Bottom`, `Left`, `Right`, default `Top`) is now the *preferred* side: if the popup doesn't fit there but fits on the opposite side, it opens on the opposite side; if it fits on neither, it takes the side with more room. It then shifts along the edge to stay inside, and the pointer moves the other way so it still points at the middle of the trigger, staying clear of the rounded corners. `Center` never flips. A tooltip that used to open off-screen or under the topbar's core buttons now opens somewhere else.
- **The topbar band is excluded.** The band's bottom is `GuiService.TopbarInset.Max.Y`, converted into the overlay's ScreenGui space, so it works with `IgnoreGuiInset` on or off, and it follows `TopbarInset` changes.
- **No flash on show.** The popup stays fully transparent until it has been measured once, and the fade-in starts from there.

### Additions

- **`placement="Auto"`.** Picks the best side for where the trigger is. A side where the popup fits beats one where it doesn't; among those, the one needing the least sideways shift wins (so the popup stays centred on the trigger), then the one with the most room. Ties go to Top, Bottom, Right, Left. If no side fits, the side with the most room wins.
- **`theme.components.tooltip.edgeMargin`** (number, px, default `8`): the minimum gap between a tooltip and the overlay's edges and the topbar.

### Fixes

- A `Left` / `Right` tooltip's pointer is now centred on the content when the theme's `boxShadow` is uneven. It used to sit a couple of pixels off.

## 1.5.0

### Additions

- **`Button` `modal` prop.** New `modal?: boolean` (default `false`) sets the native `GuiButton.Modal` on the Button's `ImageButton`, freeing the mouse cursor in first-person / shift-lock while the button is visible. Unrelated to the library's `Modal` component. ([#2](https://github.com/Shadercloud/rbxts-react-clean-ui/issues/2))
- **`HoverButton` forwards `Modal`.** It was previously dropped when set in `default` / `hover` / `focus`.

## 1.4.0

### Behaviour changes (bug fixes, check before upgrading)

- **Droppable `onDrop` fires once, on release.** It used to fire on every drag move, and on every overlapping target. It now fires once, when the pointer is released over the target, and only on the winning target. For hover feedback, use the new `onDragEnter` / `onDragLeave`.
- **The topmost drop target wins.** Where targets overlap, the one drawn on top now wins, taking into account ZIndex, `ZIndexBehavior` (Global and Sibling), sibling and ancestor order, and `DisplayOrder` across ScreenGuis. It used to be the target with the lowest ZIndex. `onDragged` / `onDropped` report that same target.

### Fixes and additions

1. **`Draggable.Handle` wraps native elements.** `<frame>`, `<imagebutton>` and so on now work as handles. Before, a native child got a literal `Event` prop, the mount threw, and the whole root unmounted. The child's own `InputBegan` still runs. `Tooltip` had the same bug when wrapping a native element, and it is fixed too.
2. **Choose which inputs start a drag.** New `Draggable` prop `inputTypes?: Enum.UserInputType[]`, which defaults to `[MouseButton1, Touch]`. A drag ends when the same input type is released. Every drag callback now receives a `DragEventInfo` (`{ inputType, input, position, id? }`), so you can treat a right-drag differently: `Droppable.onDrop(draggedObject, info)`, `Draggable.onStartDrag(info)`, `onDragged(droppable, info)`, `onDropped(droppable, info)`.
3. **`onDrop` fires once, on release** (see above). New `Droppable` props `onDragEnter` / `onDragLeave` (`(draggedObject, info) => void`) fire on the winning target only.
4. **The topmost drop target wins** (see above). Targets that are hidden, clipped away at the pointer, or inside a disabled ScreenGui are ignored.
5. **Droppables are found wherever they are mounted:** sibling trees, separate ScreenGuis, separate React roots. They register in a shared module-level registry, so you no longer need a full-screen wrapper frame or a provider.
6. **The drag preview is inert.** Tooltips, handles, droppables and nested draggables inside the preview are disabled, and tooltips inside the item being dragged close during the drag. New `Draggable` prop `renderOverlay?: () => ReactNode` renders a custom preview instead of cloning the item.
7. **Accordion opt-in sizing and modes.** New props, all default `false`:
   - `autoSize`: the height follows the content.
   - `multiple`: several items can be open at once. `value` and `defaultValue` become `string[]`; the type is `AccordionMultipleProps`.
   - `keepMounted`: closed content stays mounted and hidden, so its state survives.

   Also fixed: reopening a section while it was still closing left it at height 0.
8. **Tooltip `disabled` and controlled `open`.** `disabled` wins over `open`. The child element tree is identical in every state, so it is safe to toggle under a `Draggable.Handle` mid-drag.
9. **New `FadeGroup` component.** A `CanvasGroup`-backed container that fades or tints its whole subtree through `GroupTransparency` / `GroupColor3`. It takes the same size and position props as `Container`.
10. **`Tabs.Body` accepts `LayoutOrder`, and `Button` has `padding?: CssPadding` in its types.** `padding` already worked at runtime. Also fixed: a Button's icon, spinning or not, now gets its `LayoutOrder` (1), and `LayoutOrder` on `Button.Icon` is no longer ignored.

### Other

- `Text` now applies `Size` and `AutomaticSize` when passed. Before, it always used `0,0` with `AutomaticSize.XY` and ignored both props. If you already pass either one to `Text`, check that layout.
- The Wooden theme defines `draggable.placeholder` colours.

### Tooling

- Added `eslint.config.js`. ESLint 9 no longer reads `.eslintrc.json`, so `npm run lint` had stopped working.
