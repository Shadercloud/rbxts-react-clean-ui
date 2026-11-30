import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Scroller } from "../../../Components/Layout/Scroller";
import { UiScaleRoot } from "../../../Components/Layout/UiScaleRoot";
import { SpacingHelper } from "../../../Helpers/spacing.helper";
import { ThemeProvider } from "../../../Providers/theme.provider";
import { DefaultTheme, extendTheme } from "../../../Theme";
import {
	STUDIO_SKIP_MESSAGE,
	describeGui,
	findDescendant,
	formatRect,
	rect,
	settleFrames,
	waitForDescendant,
	waitForLayout,
	withMounted,
} from "../../Helpers/layout";
import { assertLtrUnchanged, assertNear, withDirection } from "../../Helpers/direction";

const PARENT_WIDTH = 720;
const PARENT_PADDING = 11;
const INNER_WIDTH = PARENT_WIDTH - PARENT_PADDING * 2;
const PARENT_HEIGHT = 300;
const TALL = 2000;
const SHORT = 50;
const THICKNESS = 12;
const GUTTER = THICKNESS + SpacingHelper.GetPadding(DefaultTheme, undefined);

const DECORATED_THEME = extendTheme(DefaultTheme, {
	components: {
		scroller: { trackColor: Color3.fromRGB(200, 200, 200), thumbBorderThickness: 2, thumbBorderColor: Color3.fromRGB(40, 40, 40) },
	},
});

type Shape = "fill" | "percent";

interface ScrollerFixture {
	childHeight: number;
	stableGutter?: boolean;
	shape?: Shape;
	mirror?: boolean;
	scale?: number;
}

function scroller(fixture: ScrollerFixture) {
	const body = (
		<frame key="Parent" BackgroundTransparency={1} Size={UDim2.fromOffset(PARENT_WIDTH, PARENT_HEIGHT)}>
			<uipadding key="ParentPadding" PaddingLeft={new UDim(0, PARENT_PADDING)} PaddingRight={new UDim(0, PARENT_PADDING)} />
			<Scroller
				stableGutter={fixture.stableGutter}
				mirror={fixture.mirror}
				width={fixture.shape === "percent" ? "100%" : undefined}
				height={fixture.shape === "percent" ? 200 : undefined}
			>
				<frame key="Content" Size={new UDim2(1, 0, 0, fixture.childHeight)} BackgroundTransparency={1} />
			</Scroller>
		</frame>
	);

	return fixture.scale === undefined ? body : <UiScaleRoot scale={fixture.scale}>{body}</UiScaleRoot>;
}

function decorated(mirror?: boolean) {
	return (
		<ThemeProvider theme={DECORATED_THEME}>
			<frame key="Parent" BackgroundTransparency={1} Size={UDim2.fromOffset(400, 200)}>
				<Scroller mirror={mirror}>
					<frame key="Content" Size={new UDim2(1, 0, 0, 800)} BackgroundTransparency={1} />
				</Scroller>
			</frame>
		</ThemeProvider>
	);
}

function frameOf(host: Instance): ScrollingFrame {
	const root = waitForDescendant<GuiObject>(host, "Scroller", (gui) => gui.AbsoluteSize.X > 0);
	if (root.IsA("ScrollingFrame")) return root;

	return findDescendant<ScrollingFrame>(root, "ScrollingFrame");
}

function settledContent(frame: ScrollingFrame, reserved: boolean, scale: number): Frame {
	const content = findDescendant<Frame>(frame, "ScrollerContent");
	const expected = frame.AbsoluteSize.X - (reserved ? GUTTER * scale : 0);

	waitForLayout(
		() => (math.abs(content.AbsoluteSize.X - expected) <= 1 ? true : undefined),
		`Timed out waiting for ScrollerContent to be ${expected}px wide (is ${content.AbsoluteSize.X}, frame ${frame.AbsoluteSize.X})`,
	);
	settleFrames(3);

	return content;
}

function assertWidthAndEdges(fixture: ScrollerFixture, reserved: boolean) {
	const scale = fixture.scale ?? 1;

	withMounted(1200, 800, withDirection("rtl", scroller(fixture)), (mounted) => {
		const parent = findDescendant<Frame>(mounted.host, "Parent");
		const frame = frameOf(mounted.host);
		const content = settledContent(frame, reserved, scale);
		const frameRect = rect(frame);
		const contentRect = rect(content);
		const label = `scale ${scale}, child ${fixture.childHeight}px, stableGutter ${fixture.stableGutter === true}, ${fixture.shape ?? "fill"}`;

		assertNear(parent.AbsoluteSize.X, PARENT_WIDTH * scale, 1, `${label}: parent width`);
		assertNear(frameRect.width, INNER_WIDTH * scale, 1, `${label}: ScrollingFrame width must be the parent less padding`);
		assertNear(frameRect.left, parent.AbsolutePosition.X + PARENT_PADDING * scale, 1, `${label}: frame left edge`);
		assertNear(contentRect.right, frameRect.right, 1, `${label}: ScrollerContent right edge vs frame right edge`);
		assertNear(contentRect.left, frameRect.left + (reserved ? GUTTER * scale : 0), 1, `${label}: gutter reserved on the left`);
		Assert.equal(frame.VerticalScrollBarPosition, Enum.VerticalScrollBarPosition.Left, `${label}: bar on the left`);
		Assert.true(
			frameRect.width <= INNER_WIDTH * scale + 1,
			`${label}: ${describeGui(frame)} ${formatRect(frameRect)} grew past its parent's content box`,
		);
	});
}

@Tag("Studio")
class ScrollerRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the plain scroller is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 800,
			height: 400,
			build: (mirror) => scroller({ childHeight: TALL, mirror }),
			ready: (mounted) => settledContent(frameOf(mounted.host), true, 1),
			verify: (host) => {
				const frame = frameOf(host);
				const content = findDescendant<Frame>(frame, "ScrollerContent");

				Assert.equal(frame.VerticalScrollBarPosition, Enum.VerticalScrollBarPosition.Right);
				Assert.equal(content.Position, new UDim2(0, 0, 0, 0), "ScrollerContent Position stays at the default");
				Assert.equal(frame.AnchorPoint, new Vector2(0, 0));
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the decorated scroller is identical")
	@Test
	public decoratedLtrUnchanged() {
		assertLtrUnchanged({
			width: 600,
			height: 400,
			build: (mirror) => decorated(mirror),
			ready: (mounted) => waitForDescendant<Frame>(mounted.host, "ScrollerThumb", (thumb) => thumb.Visible),
			verify: (host) => {
				const track = findDescendant<Frame>(host, "ScrollerTrack");
				const thumb = findDescendant<Frame>(host, "ScrollerThumb");

				Assert.equal(track.AnchorPoint, new Vector2(1, 0));
				Assert.equal(track.Position, UDim2.fromScale(1, 0));
				Assert.equal(thumb.AnchorPoint, new Vector2(0, 0));
				Assert.equal(thumb.Position.X, new UDim(1, -THICKNESS));
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([
		[1, "fill"],
		[1.5, "fill"],
		[1, "percent"],
		[1.5, "percent"],
	])
	@DisplayName("Under rtl an overflowing scroller stays as wide as its padded parent and its content ends on the frame's right edge")
	@Test
	public widthOverflowing(scale: number, shape: Shape) {
		assertWidthAndEdges({ childHeight: TALL, scale, shape }, true);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([
		[1, "fill"],
		[1.5, "fill"],
		[1, "percent"],
		[1.5, "percent"],
	])
	@DisplayName("Under rtl a scroller with nothing to scroll stays as wide as its padded parent with full-width content")
	@Test
	public widthShort(scale: number, shape: Shape) {
		assertWidthAndEdges({ childHeight: SHORT, scale, shape }, false);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([
		[1, 50],
		[1.5, 50],
		[1, 2000],
		[1.5, 2000],
	])
	@DisplayName("Under rtl with stableGutter the frame keeps the padded parent width and the gutter stays on the left")
	@Test
	public widthStableGutter(scale: number, childHeight: number) {
		assertWidthAndEdges({ childHeight, scale, stableGutter: true }, true);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([[1], [1.5]])
	@DisplayName("A height-only scroller that sizes its own width is exactly as wide under rtl as under ltr")
	@Test
	public autoWidthMatchesLtr(scale: number) {
		const fixture = (
			<UiScaleRoot scale={scale}>
				<frame key="Parent" BackgroundTransparency={1} Size={UDim2.fromOffset(PARENT_WIDTH, PARENT_HEIGHT)}>
					<Scroller height={200}>
						<frame key="Content" Size={UDim2.fromOffset(300, TALL)} BackgroundTransparency={1} />
					</Scroller>
				</frame>
			</UiScaleRoot>
		);
		let ltrWidth = 0;

		withMounted(1200, 800, fixture, (mounted) => {
			const frame = frameOf(mounted.host);
			settleFrames(10);
			ltrWidth = frame.AbsoluteSize.X;
		});

		withMounted(1200, 800, withDirection("rtl", fixture), (mounted) => {
			const frame = frameOf(mounted.host);
			settleFrames(10);
			const content = findDescendant<Frame>(frame, "ScrollerContent");

			assertNear(frame.AbsoluteSize.X, ltrWidth, 1, `scale ${scale}: rtl auto width vs ltr`);
			assertNear(rect(content).right, rect(frame).right, 1, `scale ${scale}: content right edge`);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the themed track sits on the left edge and the custom thumb is anchored to it")
	@Test
	public trackAndThumbLeft() {
		withMounted(600, 400, withDirection("rtl", decorated()), (mounted) => {
			const wrapper = waitForDescendant<Frame>(mounted.host, "Scroller", (gui) => gui.AbsoluteSize.X > 0);
			const track = findDescendant<Frame>(wrapper, "ScrollerTrack");
			const thumb = waitForDescendant<Frame>(wrapper, "ScrollerThumb", (gui) => gui.Visible);

			Assert.equal(track.AnchorPoint, new Vector2(0, 0));
			Assert.equal(track.Position, new UDim2(0, 0, 0, 0));
			Assert.equal(thumb.AnchorPoint, new Vector2(1, 0));
			Assert.equal(thumb.Position.X, new UDim(0, THICKNESS));
			assertNear(rect(track).left, rect(wrapper).left, 1, "track on the left edge");
			assertNear(rect(thumb).left, rect(wrapper).left, 1, "thumb on the left edge");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off under rtl the bar and gutter stay on the right")
	@Test
	public mirrorOffReverts() {
		withMounted(1200, 800, withDirection("rtl", scroller({ childHeight: TALL, mirror: false })), (mounted) => {
			const frame = frameOf(mounted.host);
			const content = settledContent(frame, true, 1);

			Assert.equal(frame.VerticalScrollBarPosition, Enum.VerticalScrollBarPosition.Right);
			assertNear(rect(content).left, rect(frame).left, 1, "content starts at the frame's left edge");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A nested ltr provider inside an rtl root keeps the bar on the right")
	@Test
	public nestedLtrRestores() {
		withMounted(1200, 800, withDirection("rtl", withDirection("ltr", scroller({ childHeight: TALL }))), (mounted) => {
			const frame = frameOf(mounted.host);
			settledContent(frame, true, 1);

			Assert.equal(frame.VerticalScrollBarPosition, Enum.VerticalScrollBarPosition.Right);
		});
	}
}

export = ScrollerRightToLeft;
