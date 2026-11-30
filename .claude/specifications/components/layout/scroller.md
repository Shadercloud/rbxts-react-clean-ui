# Scroller

`Scroller` wraps a `ScrollingFrame` that scrolls vertically and reserves space for its scrollbar only while content actually overflows (or always, with `stableGutter`). It follows the shared conventions in [Components](../index.md).

## Public API

- `Scroller` is a `React.forwardRef` component; its ref is the `ScrollingFrame` (in both the plain and decorated trees below). `ScrollerProps` is exported.
- Composes `SizeElementProps`, `PositionElementProps`, and `SpacedElementProps` (`spacing`), plus `children` and `AutomaticSizeParent?: boolean` (see below).
- `stableGutter?: boolean` (default `false`): always reserve the scrollbar's gutter, so content width never changes when the bar appears or disappears (like CSS `scrollbar-gutter: stable`).
- `onScroll?: (canvasPosition: Vector2, scroller: ScrollingFrame) => void`: called every time `CanvasPosition` changes, whether from the user or from code.
- `onNearEnd?: () => void` and `nearEndThreshold?: number` (pixels, default `0`, negative treated as `0`): for infinite and cursor-paged lists, see [Near-end callback](#near-end-callback).
- Defaults to filling its parent (`UDim2.fromScale(1, 1)`) and `AutomaticSize.None` when no `Size`/`width`/`height`/`AutomaticSize` is given — unlike `Container`, it does not hug content by default.
- `minWidth`/`maxWidth`/`minHeight`/`maxHeight` follow [Min and max size](../index.md#min-and-max-size) and constrain the Scroller's window, not its canvas. Setting any of them switches to the [decorated tree](#decorated-tree), with the `SizeConstraint` on the wrapper and none on the `ScrollingFrame`.
- `mirror?: boolean` (`MirrorElementProps`) opts this scroller out of right-to-left mirroring; see [Right-to-left](#right-to-left).

## Layout and scrolling

- Scrolls vertically only (`ScrollingDirection.Y`); the canvas height is automatic (`AutomaticCanvasSize.Y`) while `CanvasSize` itself is declared as `UDim2.fromScale(1, 0)`.
- `children` render inside an inner transparent frame (`AutomaticSize.Y`) nested in the scrolling frame. When `AutomaticSizeParent` is `true`, a horizontal `UIListLayout` is also placed directly on the scrolling frame itself; without it, an automatically sized parent does not measure the `Scroller` correctly (a Roblox layout quirk).
- The scrollbar draws over the right edge of the `ScrollingFrame` (`VerticalScrollBarInset` is always `None`), so the window and canvas are always the full width of the `ScrollingFrame` whether or not the bar shows.
- The gap for the bar is reserved once, on the inner content frame (`ScrollerContent`): its width is `100%` minus the gutter (see [Theme](#theme)) while reserving, and `100%` otherwise.
- Without `stableGutter`, it reserves only while content overflows (`AbsoluteCanvasSize.Y > AbsoluteWindowSize.Y`), so content narrows by the gutter when the bar appears.
- With `stableGutter`, it always reserves. Content width is window width minus gutter, whether or not the content overflows.
- With the default gutter, `spacing` only sets the extra gap next to the bar. `Scroller` does not add its own inter-child spacing; nest a [`VStack`](./vstack.md)/[`HStack`](./hstack.md) inside for that.

## Near-end callback

- `onNearEnd` fires when the distance from the bottom of the window to the end of the canvas (`AbsoluteCanvasSize.Y - AbsoluteWindowSize.Y - CanvasPosition.Y`, converted to design pixels under a [UiScaleRoot](./uiscaleroot.md)) is at most `nearEndThreshold`. The check runs on mount and whenever the canvas position, canvas size or window size changes.
- It fires once per approach. After firing it stays quiet until it's re-armed, either because the canvas grew (for example a new page was appended) or because the user scrolled further than the threshold away from the end. If the canvas grows but the end is still within the threshold (the new page didn't fill the window), it fires again.
- Content that doesn't overflow counts as "at the end", so a short or empty list fires on mount. Consumers should guard against firing while a load is already in flight.

## Theme

`Scroller` defaults live under `theme.components.scroller`:

- `barColor: Color3` sets `ScrollBarImageColor3`, and the custom thumb's fill when one is drawn.
- `thickness?: number` (px, default `12`, negative treated as `0`): the native bar's `ScrollBarThickness`, the track's width and the custom thumb's width (and its minimum length).
- `gutter?: number` (px, default `thickness` plus the `spacing` prop's padding, negative treated as `0`): the width taken off `ScrollerContent` while reserving. When set, the `spacing` prop no longer affects the gap. A gutter smaller than `thickness` lets the bar overlap content.
- `trackColor?: Color3` and `trackTransparency?: number` (default `0`): when `trackColor` is set, a track frame (`ScrollerTrack`, `thickness` wide, full height, right edge) is drawn behind the bar while content overflows. `trackTransparency` alone draws nothing.
- `thumbBorderColor?: Color3` and `thumbBorderThickness?: number`: when the thickness is greater than `0`, the native thumb is hidden (`ScrollBarImageTransparency` `1`) and a custom thumb (`ScrollerThumb`, `barColor` fill) is drawn over it. It has an inner `UIStroke` (`ThumbBorder`) of that thickness and colour. An unset colour uses the `UIStroke` default (black).
- No shipped theme sets the optional keys, so they all render a plain 12px native bar.
- `barColor`, `thickness` and `gutter` alone keep the plain tree: a native bar with no track or custom thumb. For example, `thickness: 8, gutter: 12` with `stableGutter` gives an 8px bar in an always-kept 12px gap.

### Decorated tree

With neither `trackColor` nor a positive `thumbBorderThickness`, and no min/max size prop, the root is the `ScrollingFrame` itself (named `name ?? "Scroller"`), as before. With any of them set, the root becomes a transparent `Frame` named `name ?? "Scroller"`. It takes the anchor, position, size, automatic size and `SizeConstraint`, and contains `ScrollerTrack` (ZIndex 1), the `ScrollingFrame` (named `ScrollingFrame`, `fromScale(1, 1)`, ZIndex 2) and `ScrollerThumb` (ZIndex 3, non-`Active`). The `AutomaticSizeParent` list layout stays on the `ScrollingFrame`.

## Right-to-left

Under a `"rtl"` direction (`DirectionProvider`/`CleanUiProvider direction="rtl"`), unless `mirror={false}`:

- The native bar is on the left (`VerticalScrollBarPosition.Left`) and the gutter is reserved on the left. The `ScrollingFrame` gets a `UIPadding` named `ScrollerGutter` with `PaddingLeft = (0, gutter)` and `PaddingRight = (0, -gutter)` while the gutter is reserved (`stableGutter` or scrolling), and `0` on both sides otherwise. `ScrollerContent` keeps its `(1, -gutter)` width and default position, so it starts `gutter` from the frame's left edge and its right edge sits on the frame's right edge.
- The frame's width is the same as under `"ltr"` in every shape: filling the parent, `width="100%"`, auto width (`height` only), with `stableGutter`, with overflowing or short content, and under a `UiScaleRoot`.
- `ScrollerTrack` moves to the left edge (`AnchorPoint (0, 0)`, `Position (0, 0, 0, 0)`), and `ScrollerThumb` too (`AnchorPoint (1, 0)`, `Position.X = (0, thickness)`).
- Positioning props follow [Container](./container.md#right-to-left) (`left`/`right` swap; with neither set the default top-left placement is kept).
- Under `"ltr"`, `VerticalScrollBarPosition` and the thumb's `AnchorPoint` stay unset, `ScrollerGutter` isn't rendered, and track/thumb positions are as before.

## Implementation notes

- Track and thumb outline: a native `ScrollingFrame` has no track and its thumb (`TopImage`/`MidImage`/`BottomImage` tinted by `ScrollBarImageColor3`) can't take a `UIStroke`. Both are therefore drawn as overlay frames. They can't be children of the `ScrollingFrame`: they'd scroll with the canvas, feed `AutomaticCanvasSize`, and be laid out by the `AutomaticSizeParent` `UIListLayout`. That's why the decorated tree adds a wrapper.
- `SizeConstraint` must never be a child of the `ScrollingFrame`: with `AutomaticCanvasSize`, Roblox applies a `UISizeConstraint` under a `ScrollingFrame` to the automatic canvas too, so `maxHeight` capped the canvas at the window height. Content was clipped with no scrollbar and no scrolling (the Scroller story with `maxHeight={200}` on `height="200"`). Any min/max prop therefore forces the wrapper tree; `ScrollerTrack`/`ScrollerThumb` are still only drawn when the theme asks for them.
- The wrapper is only used when the theme or a min/max prop asks for it, so the default instance tree (and anything that finds `Scroller` as a `ScrollingFrame` by name) is unchanged. Toggling the decoration at runtime remounts the `ScrollingFrame`, which loses its scroll position. The signal effect depends on `decorated`/`hasCustomThumb` so it reconnects to the new instance.
- `ScrollerThumb` is purely visual. Dragging still goes to the invisible native thumb underneath, so the custom thumb's geometry must match the native one: length `window^2 / canvas` (at least `thickness`, at most the window), offset `CanvasPosition.Y / (canvas - window) * (window - length)`. The minimum length is a guess at Roblox's own clamp. If the native minimum differs, the overlay drifts from the drag target on very long canvases.
- `ScrollerThumb` `Size`/`Position`/`Visible` are written imperatively from the `CanvasPosition`/`AbsoluteCanvasSize`/`AbsoluteWindowSize` signals, not passed as props. That avoids a re-render per scroll frame, and React never overwrites them because it doesn't own them.
- `onScroll`, `onNearEnd` and `nearEndThreshold` are read through `propsRef` so new callback identities don't reconnect signals. The near-end arm flag and last canvas height are locals of the signal effect, so they reset if the `ScrollingFrame` remounts.
- In the decorated tree, the `ScrollingFrame` is `fromScale(1, 1)` of the wrapper, so automatic sizing of the wrapper from its content (`AutomaticSize`/`AutomaticSizeParent`) doesn't work there. Decorated Scrollers need an explicit or parent-relative size.
- `setFrame` hands the instance to the forwarded ref through `ElementHelper.assignRef`. Don't inline a `forwardedRef !== undefined` check: in browser React (the Loom docs preview) an absent forwarded ref is `null` and that check crashes.
- Gutter reserved once: `stableGutter` used to set `VerticalScrollBarInset` `Always` and also shrink `ScrollerContent` by thickness plus spacing, and the non-stable `ScrollBar` inset did the same while the bar showed. `ScrollerContent`'s scale width is relative to the already inset canvas, so content lost the bar width twice (about 24px). The inset is now always `None` and `ScrollerContent` alone holds the gap. Don't reintroduce an inset without dropping the content offset: with `None` the window width never changes, which is also what keeps `stableGutter` content width truly constant.
- The signal effect depends on `thickness` because `updateThumb` closes over it; without that, a theme change to `thickness` would leave the custom thumb at the old width.
- Under a [UiScaleRoot](./uiscaleroot.md), `updateThumb`/`updateNearEnd` convert `AbsoluteWindowSize.Y`, `AbsoluteCanvasSize.Y` **and `CanvasPosition.Y`** to design pixels (`toDesignPixels(..., useUiScale())`) before mixing them with `thickness` and `nearEndThreshold`, and the thumb's offset `Size`/`Position` are design pixels. `CanvasPosition` is in screen pixels under a `UIScale`, unlike `CanvasSize` offsets (measured in Studio for Textarea, see the scale table in [Textarea](../input/textarea.md)). Before 2.6.0 it was mixed in raw, so at scale 1.5 the thumb sat 1.5x too far down and `onNearEnd` fired early; at scale 1 nothing changes. `onScroll` still receives the raw `CanvasPosition` (screen pixels). The signal effect depends on the scale too.
- Only `useUiScale()` is used, so a plain `UIScale` outside a `UiScaleRoot` (which the hook doesn't know about) still skews the thumb and `onNearEnd`. `Textarea` handles that case by deriving its scale from its own measured size; Scroller doesn't.
- `isScrolling` still compares `AbsoluteCanvasSize.Y > AbsoluteWindowSize.Y` directly: both are screen pixels.
- Don't pin `ScrollerContent` to the right edge (`AnchorPoint.X = 1`, `Position.X = 1`) for `"rtl"`. The `ScrollingFrame` can have `AutomaticSize` X, and content anchored at the right edge made the frame grow by gutter plus bar past its parent (measured 698px -> 718px).
- Don't offset `ScrollerContent` with `Position.X = (0, gutter)` either. `AutomaticSize.X` takes the far edge of `ScrollerContent`'s descendants, including a child wider than `ScrollerContent` that overflows it. The `ltr` width therefore comes from that child measured from `ScrollerContent`'s left edge, and moving `ScrollerContent` right by the gutter widened an auto-width frame by exactly one gutter (measured 300 -> 324 at scale 1, 450 -> 486 at 1.5). The rtl gutter is a `ScrollerGutter` `UIPadding` on the `ScrollingFrame` (`PaddingLeft = gutter`, `PaddingRight = -gutter`). In auto width the two paddings cancel, so the width matches `ltr`. In a fixed width the padded box is shifted right by the gutter and is still the frame's width, so `ScrollerContent`'s `(1, -gutter)` ends on the frame's right edge. Measured in Studio, fill and auto shapes, scale 1 and 1.5. The padding is recomputed every render from `reserveGutter`, so it follows `stableGutter` and whether there is anything to scroll. It is rendered only when mirrored, so the `"ltr"` tree has no extra instance.
- The thumb position is written imperatively in `updateThumb` via `dir.flipPositionX(1, -thickness)`, with the matching `AnchorPoint (1, 0)` set as a prop only when mirrored. The signal effect depends on `dir` so a direction change rewrites it.
- `VerticalScrollBarPosition` uses `dir.flipVerticalScrollBarPosition(undefined)`, which returns `undefined` under `"ltr"` (property left unset) and `Left` under `"rtl"`.
