import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { FadeGroup } from "../../../Components/Layout/FadeGroup";
import { STUDIO_SKIP_MESSAGE, assertAlignedLeft, withMounted } from "../../Helpers/layout";
import { assertLtrUnchanged, guiNamed, withDirection } from "../../Helpers/direction";

const WIDTH = 400;
const HEIGHT = 200;

function faded(mirror?: boolean, left?: number) {
	return (
		<frame key="Area" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, HEIGHT)}>
			<FadeGroup mirror={mirror} Size={UDim2.fromOffset(100, 50)} left={left}>
				<frame key="Inner" BackgroundTransparency={1} Size={UDim2.fromScale(1, 1)} />
			</FadeGroup>
		</frame>
	);
}

@Tag("Studio")
class FadeGroupRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the group is placed identically")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: WIDTH,
			height: HEIGHT,
			build: (mirror) => faded(mirror, 8),
			verify: (host) => {
				const group = guiNamed<CanvasGroup>(host, "FadeGroup");
				Assert.equal(group.AnchorPoint, new Vector2(0, 0));
				Assert.equal(group.Position.X, new UDim(0, 8));
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl left 8 is read as start while the default placement stays at the top left")
	@Test
	public mirrorsPlacement() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", faded(undefined, 8)), (mounted) => {
			const group = guiNamed<CanvasGroup>(mounted.host, "FadeGroup");

			Assert.equal(group.AnchorPoint, new Vector2(1, 0));
			Assert.equal(group.Position.X, new UDim(1, -8));
		});

		withMounted(WIDTH, HEIGHT, withDirection("rtl", faded()), (mounted) => {
			const group = guiNamed<CanvasGroup>(mounted.host, "FadeGroup");

			Assert.equal(group.AnchorPoint, new Vector2(0, 0));
			assertAlignedLeft(group, guiNamed(mounted.host, "Area"), 1, "default placement");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, the group stays at the top left")
	@Test
	public mirrorOffReverts() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", faded(false)), (mounted) => {
			assertAlignedLeft(guiNamed(mounted.host, "FadeGroup"), guiNamed(mounted.host, "Area"), 1, "mirror off");
		});

		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", faded())), (mounted) => {
			assertAlignedLeft(guiNamed(mounted.host, "FadeGroup"), guiNamed(mounted.host, "Area"), 1, "nested ltr");
		});
	}
}

export = FadeGroupRightToLeft;
