import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Scroller } from "../../../Components/Layout/Scroller";
import { UiScaleRoot } from "../../../Components/Layout/UiScaleRoot";
import { ThemeProvider } from "../../../Providers/theme.provider";
import { DefaultTheme, extendTheme } from "../../../Theme";
import { STUDIO_SKIP_MESSAGE, settleFrames, waitForDescendant, waitForLayout, withMounted } from "../../Helpers/layout";

const HOST_WIDTH = 450;
const HOST_HEIGHT = 300;
const CONTENT_HEIGHT = 600;
const THRESHOLD = 20;

const THUMB_THEME = extendTheme(DefaultTheme, {
	components: { scroller: { thumbBorderThickness: 2, thumbBorderColor: Color3.fromRGB(40, 40, 40) } },
});

const THICKNESS = math.max(0, THUMB_THEME.components.scroller.thickness ?? 12);

function scaledScroller(scale: number, log: { nearEnd: number }) {
	return (
		<ThemeProvider theme={THUMB_THEME}>
			<UiScaleRoot scale={scale}>
				<Scroller nearEndThreshold={THRESHOLD} onNearEnd={() => log.nearEnd++}>
					<frame key="Content" Size={new UDim2(1, 0, 0, CONTENT_HEIGHT)} BackgroundTransparency={1} />
				</Scroller>
			</UiScaleRoot>
		</ThemeProvider>
	);
}

function waitForCanvas(host: Instance, scale: number): ScrollingFrame {
	const frame = waitForDescendant<GuiObject>(host, "Scroller", () => true);
	const scrolling = frame.IsA("ScrollingFrame") ? frame : frame.FindFirstChildWhichIsA("ScrollingFrame", true);
	Assert.notUndefined(scrolling, "Expected a ScrollingFrame inside the Scroller");

	return waitForLayout(
		() =>
			scrolling!.AbsoluteCanvasSize.Y >= CONTENT_HEIGHT * scale - 1 && scrolling!.AbsoluteWindowSize.Y > 0
				? scrolling
				: undefined,
		`Timed out waiting for the canvas to reach ${CONTENT_HEIGHT * scale}px on screen`,
	);
}

function designMaxScroll(scrolling: ScrollingFrame, scale: number): number {
	return (scrolling.AbsoluteCanvasSize.Y - scrolling.AbsoluteWindowSize.Y) / scale;
}

function scrollToDesign(scrolling: ScrollingFrame, designY: number, scale: number) {
	scrolling.CanvasPosition = new Vector2(0, designY * scale);
	settleFrames(2);
}

@Tag("Studio")
class ScrollerUiScaleValidation {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([[1.5], [1]])
	@DisplayName("Halfway down the canvas the custom thumb sits halfway along its travel, in design pixels")
	@Test
	public thumbAtHalf(scale: number) {
		const log = { nearEnd: 0 };

		withMounted(HOST_WIDTH, HOST_HEIGHT, scaledScroller(scale, log), (mounted) => {
			const scrolling = waitForCanvas(mounted.host, scale);
			scrollToDesign(scrolling, designMaxScroll(scrolling, scale) / 2, scale);

			const thumb = waitForDescendant<Frame>(mounted.host, "ScrollerThumb", (gui) => gui.Visible);
			const windowHeight = scrolling.AbsoluteWindowSize.Y / scale;
			const canvasHeight = scrolling.AbsoluteCanvasSize.Y / scale;
			const length = math.min(windowHeight, math.max(THICKNESS, (windowHeight * windowHeight) / canvasHeight));
			const progress = scrolling.CanvasPosition.Y / scale / (canvasHeight - windowHeight);
			const expected = progress * (windowHeight - length);
			const actual = thumb.Position.Y.Offset;
			const content = waitForDescendant<Frame>(scrolling, "Content", () => true);
			const shifted = scrolling.AbsolutePosition.Y - content.AbsolutePosition.Y;

			Assert.true(
				math.abs(shifted - scrolling.CanvasPosition.Y) <= 1,
				`scale ${scale}: expected CanvasPosition.Y (${scrolling.CanvasPosition.Y}) to be the content's on-screen shift (${shifted})`,
			);

			Assert.true(
				math.abs(progress - 0.5) <= 0.01,
				`scale ${scale}: expected the canvas to be scrolled halfway, got progress ${progress}`,
			);
			Assert.true(
				math.abs(actual - expected) <= 1,
				`scale ${scale}: expected the thumb offset near ${expected}, got ${actual}`,
			);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([[1.5], [1]])
	@DisplayName("onNearEnd stays quiet 40 design pixels from the end and fires once within the 20px threshold")
	@Test
	public nearEndDistance(scale: number) {
		const log = { nearEnd: 0 };

		withMounted(HOST_WIDTH, HOST_HEIGHT, scaledScroller(scale, log), (mounted) => {
			const scrolling = waitForCanvas(mounted.host, scale);
			settleFrames(2);
			const maxScroll = designMaxScroll(scrolling, scale);
			const baseline = log.nearEnd;

			scrollToDesign(scrolling, maxScroll - 40, scale);
			Assert.equal(log.nearEnd - baseline, 0, `scale ${scale}: expected no near-end call 40px from the end`);

			scrollToDesign(scrolling, maxScroll - 10, scale);
			Assert.equal(log.nearEnd - baseline, 1, `scale ${scale}: expected one near-end call 10px from the end`);
		});
	}
}

export = ScrollerUiScaleValidation;
