# Slider

`Slider` lets a user pick a numeric value, or a numeric range, by dragging one or two handles along a track. It follows the shared conventions in [Components](../index.md).

## Public API

- `SliderProps extends ContainerProps` (so it accepts the same sizing/position/native `Frame` props as `Container`: `width`, `height`, `top`/`left`/`right`/`bottom`, `center`, `Size`, `Position`, `AnchorPoint`, `ZIndex`, `Change`, `Event`, etc.), plus:
  - `'max-value': number` (required), `'min-value'?: number` (default `0`).
  - `value?: number | Vector2` — initial (or, if `controlled`, current) value. In range mode a `Vector2`'s `X`/`Y` are the lower/upper bounds.
  - `tapToSeek?: boolean` defaults to false. When enabled, pressing the track moves the nearest handle to the press and starts dragging it. Equal distances select the lower handle.
  - `trackPressHeight?: number` sets the full track press area's height in design pixels. It defaults to the drawn bar height and stays vertically centred without changing the slider's layout size.
  - `step?: number` — snap increment, offset from `'min-value'`.
  - `onDragged?`, `onChanged?: (value: number | Vector2) => void` — `onDragged` fires continuously while a handle moves (including once immediately when a drag begins); `onChanged` fires once when the drag ends.
  - `controlled?: boolean` — when `true`, the rendered/tracked value is derived directly from `props.value` (falling back to bounds if it doesn't match `range`'s expected type) instead of internal state.
  - `range?: boolean` — enables a second handle and `Vector2` values.
  - `highlight?: "start" | "end" | "middle"` — which section of the track is drawn with the highlight styling.
- `BackgroundTransparency` defaults to `1` (the root frame is otherwise invisible; only the track/handle sub-frames are drawn). The slider's height defaults to `theme.components.slider.height` unless `Size`/`height` overrides it, and its width defaults to `100%` unless `Size`/`width` overrides it. Each axis falls back on its own, so `width` alone keeps the theme height and `height` alone keeps the full width.
- `group?: boolean` (from `ContainerProps`): with `group` set and a [`Group`](../layout/group.md) ancestor, the slider's default width becomes the group's shared width (the widest member's reported width, in pixels) instead of `100%`, so it lines up with grouped `Container`s/`Button`s, matching `Container`'s group-derived default width. `width`/`Size` still win, and the height is unaffected. While the group's width is `0` (no member has reported yet, or no other member reports), the default stays `100%`. The slider never reports a width itself (it has no content width). Without `group` or without a `Group` ancestor, sizing is unchanged.
- `minWidth`/`maxWidth`/`minHeight`/`maxHeight` follow [Min and max size](../index.md#min-and-max-size); the `UISizeConstraint` is a direct child of the root `Frame`. The track and handles are scale-sized inside it, so they follow the clamped width. The other `ContainerProps` extras (`padding`, `cornerRadius`, `border*`) remain inert on `Slider`.
- `mirror?: boolean` (`MirrorElementProps`, mirrored by default): `mirror={false}` keeps this component's layout left-to-right under a `"rtl"` direction. See [Right-to-left](#right-to-left) and the shared rules in [Input](./index.md#right-to-left).

## Interaction

- A primary mouse press or touch on a handle starts a drag. A track press also starts one when `tapToSeek` is enabled. Additional presses, including on the other handle, leave the active drag alone.
- Touch movement and release belong to the opening finger's `InputObject`. A mouse drag follows mouse movement and ends on primary button release. Setting the root's `Interactable` to false, cancelling the owning input, or unmounting abandons the drag without firing `onChanged`.
- The value implied by a pointer position is computed from `containerRef`'s `AbsoluteSize`/`AbsolutePosition`, clamped to `[min-value, max-value]`, then (if `step` is set) snapped to the nearest multiple of `step` offset from `min-value`, with decimal precision preserved based on `step`'s own decimal places.
- In `range` mode, the handle being dragged (`activeHandleRef`, `0` or `1`) is clamped against the other handle's current value: handle `0` (lower) cannot exceed handle `1`'s value, and handle `1` (upper) cannot go below handle `0`'s value — the handles cannot cross.
- Releasing the pointer (`InputEnded` for `MouseButton1`/`Touch`) ends the drag, clears hover-drag visual state, and fires `onChanged` with the final value.
- Hovering a handle (independent of dragging) tracks a `hoveredHandle` used only for the box-shadow visual below.

## Layout

- The track ("bar") is centered in the slider frame at `theme.components.slider.bar.height`, full width.
- Handles are positioned inside an inset sub-frame (inset by `theme.components.slider.bar.padding` on both sides) at `UDim2.fromScale(position, 0.5)`, where `position` is the value normalized to `[0, 1]` across `[min-value, max-value]`. A handle's own size is height-driven via `uiaspectratioconstraint` (`theme.components.slider.handle.aspectRatio`, default `1`, `DominantAxis.Height`).
- The `highlight` frame, when set, spans: from the track start to the (first) handle for `"start"`; from the (last) handle to the track end for `"end"`; or between both handles for `"middle"` (falls back to the first handle's position alone if there's no second value).

## Theme

`theme.components.slider` supplies:

- `height` — the slider's own default height.
- `bar.height`, `bar.padding`, `bar.borderColor`, `bar.borderThickness`, `bar.cornerRadius`, `bar.backgroundColor`, `bar.backgroundTransparency` for the track.
- `bar.highlight.borderColor`, `bar.highlight.backgroundColor`, `bar.highlight.backgroundTransparency` for the highlighted section.
- `handle.boxShadow` (shown only while a handle is hovered or actively being dragged), `handle.borderColor`, `handle.borderThickness`, `handle.cornerRadius`, `handle.backgroundColor`, `handle.backgroundTransparency`, `handle.aspectRatio`.
- There is no `intent` prop and no themed color states beyond hover-triggered shadow visibility — handle/track colors are fixed, not intent-driven.

## Right-to-left

Under `"rtl"` (and `mirror !== false`) the slider fills from the right: `min-value` is at the right edge and `max-value` at the left.

- Each handle's `Position` X scale is `1 - fraction` (the anchor stays centred).
- Pointer input is mapped the same way: the fraction under the pointer is `1 - (x - left) / width`, so dragging left increases the value.
- The highlight's `AnchorPoint`/`Position` are mirrored: `"start"` grows leftwards from the right edge, `"end"` rightwards from the left edge, `"middle"` spans between the two handles. Sizes are unchanged.
- A range's first handle (`value.X`) is therefore the right-hand one.

`Slider` has no label or value text, so there's nothing to swap there. The handle shadow mirrors through `BoxShadow`, which receives `mirror`.

## Story

Worth demonstrating: a `Group` with a couple of `group` buttons above a `group` slider that matches their width, a single-value slider with `onDragged`/`onChanged` wired to visible state, a `step` example, a `range` slider with `highlight="middle"`, and the three `highlight` options on non-range sliders.

## Implementation notes

- `group` only consumes the group width; it doesn't wrap anything in `Group.Element`. The track and handles are scale-sized, so a content-hugging measurement frame around them would measure 0, and reporting the root's own width while also adopting the group width would feed back into itself. The `100%` fallback at a group width of `0` keeps a group of only sliders from collapsing to 0 px.

- **Handles get `Active={props.tapToSeek}`.** With `tapToSeek`, `TrackPress` spans the track behind the handles, so a press on a handle also lies over `TrackPress`. An `Active` handle sinks that press, so `TrackPress` never runs its nearest-handle seek for it. The `dragInput` guard in `beginDragging` only covers this if the handle's `InputBegan` runs first, which Roblox doesn't document. Without the sink, overlapping range handles break: a press on the top handle (`Handle-1`) could be seeked to the lower handle (ties go lower), which then can't move right past `Handle-1`. Sinking applies only to the `InputObject` that landed on the handle, so other fingers still reach whatever they press. Without `tapToSeek` there is nothing under the handles to protect, so `Active` stays unset as before 2.8.0.
- `dragInput` records the opening input synchronously. The touch object remains stable across the gesture, while mouse motion uses a separate input object. Clear the ref before notifying the release callback to prevent duplicate commits.
- The root `Size` passes `width ?? "100%"` and `height ?? theme.height` to `SizeHelper.GetSize` rather than using its `defaultSize` argument. `GetSize` only uses `defaultSize` when *both* `width` and `height` are unset, so `<Slider width="100%" />` used to get a 0 px tall root: the track and handles collapsed (seen in the docs' Loom preview, and the same in Roblox).
- Pointer-to-value maths stays in screen pixels under a `UiScaleRoot`: it only takes the ratio of `InputObject.Position` against the container's `AbsolutePosition`/`AbsoluteSize`, so there is nothing to convert.
- RTL: the input mapping reads `dir.mirrored` from `mirroredRef` (updated each render), because `getNumberFromInput` is a `useCallback` with no dependencies that the input connections capture.
