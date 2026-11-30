import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { ProgressBar } from "../../../Components/Surface/ProgressBar";
import { STUDIO_SKIP_MESSAGE, findDescendant, rect, waitForDescendant, withMounted } from "../../Helpers/layout";
import { assertLeftOf, assertLtrUnchanged, assertNear, guiNamed, withDirection } from "../../Helpers/direction";

const WIDTH = 400;

function bar(mirror?: boolean) {
	return (
		<frame key="Area" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, 100)}>
			<ProgressBar value={25} label="Loading" showValue={true} striped={false} mirror={mirror} />
		</frame>
	);
}

function settledFill(host: Instance): Frame {
	return waitForDescendant<Frame>(host, "Fill", (fill) => {
		const track = fill.Parent as GuiObject;
		return track.AbsoluteSize.X > 0 && math.abs(fill.AbsoluteSize.X - track.AbsoluteSize.X * 0.25) <= 1;
	});
}

@Tag("Studio")
class ProgressBarRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the bar is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 500,
			height: 200,
			build: (mirror) => bar(mirror),
			ready: (mounted) => settledFill(mounted.host),
			verify: (host) => {
				const fill = settledFill(host);
				const header = findDescendant<UIListLayout>(findDescendant(host, "ProgressBarHeader"), "HStack");

				Assert.equal(fill.AnchorPoint, new Vector2(0, 0));
				Assert.equal(fill.Position, UDim2.fromScale(0, 0));
				Assert.equal(guiNamed(host, "ProgressBarValue").LayoutOrder, 0);
				Assert.equal(header.HorizontalAlignment, Enum.HorizontalAlignment.Left);
				assertNear(rect(fill).left, rect(fill.Parent as GuiObject).left, 1, "fill grows from the left");
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the fill grows from the right edge of the track")
	@Test
	public fillFromRight() {
		withMounted(500, 200, withDirection("rtl", bar()), (mounted) => {
			const fill = settledFill(mounted.host);
			const track = fill.Parent as GuiObject;

			Assert.equal(fill.AnchorPoint, new Vector2(1, 0));
			Assert.equal(fill.Position, UDim2.fromScale(1, 0));
			assertNear(rect(fill).right, rect(track).right, 1, "fill right edge on the track's right edge");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the value sits on the left of the header and the label on the right")
	@Test
	public headerSwaps() {
		withMounted(500, 200, withDirection("rtl", bar()), (mounted) => {
			const value = guiNamed(mounted.host, "ProgressBarValue");
			const label = guiNamed(mounted.host, "ProgressBarLabel");

			Assert.equal(value.LayoutOrder, -1);
			assertLeftOf(value, label, "value left of label");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, the fill grows from the left and the label leads")
	@Test
	public mirrorOffReverts() {
		withMounted(500, 200, withDirection("rtl", bar(false)), (mounted) => {
			const fill = settledFill(mounted.host);

			assertNear(rect(fill).left, rect(fill.Parent as GuiObject).left, 1, "mirror off fill");
			assertLeftOf(guiNamed(mounted.host, "ProgressBarLabel"), guiNamed(mounted.host, "ProgressBarValue"), "mirror off header");
		});

		withMounted(500, 200, withDirection("rtl", withDirection("ltr", bar())), (mounted) => {
			const fill = settledFill(mounted.host);

			assertNear(rect(fill).left, rect(fill.Parent as GuiObject).left, 1, "nested ltr fill");
		});
	}
}

export = ProgressBarRightToLeft;
