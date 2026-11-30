import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Tooltip } from "../../../Components/Interaction/Tooltip";
import { TooltipPlacement } from "../../../Components/Interaction/Tooltip.placement";
import { ThemeProvider } from "../../../Providers/theme.provider";
import { STUDIO_SKIP_MESSAGE, MountedElement, rect, waitForGuiObject, waitForLayout, withMounted } from "../../Helpers/layout";
import { FAST_THEME } from "../../Helpers/tooltip";
import { assertLtrUnchanged, inProviders, withDirection } from "../../Helpers/direction";

const WIDTH = 600;
const HEIGHT = 400;

function tooltip(mirror?: boolean, placement: TooltipPlacement = "Left") {
	return (
		<ThemeProvider theme={FAST_THEME}>
			<Tooltip content="Helpful hint" placement={placement} open={true} mirror={mirror}>
				<frame key="Trigger" BackgroundTransparency={1} Size={UDim2.fromOffset(100, 40)} Position={UDim2.fromOffset(250, 180)} />
			</Tooltip>
		</ThemeProvider>
	);
}

function popupOf(mounted: MountedElement): CanvasGroup {
	const overlay = waitForGuiObject<Frame>(mounted.host, "OverlayProvider");
	const popup = waitForGuiObject<CanvasGroup>(overlay, "Tooltip");

	return waitForLayout(
		() => (popup.GroupTransparency <= 0.01 ? popup : undefined),
		"Timed out waiting for the tooltip to finish fading in",
	);
}

function trigger(mounted: MountedElement): Frame {
	return waitForGuiObject<Frame>(mounted.host, "Trigger");
}

@Tag("Studio")
class TooltipRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off an open tooltip is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: WIDTH,
			height: HEIGHT,
			build: (mirror) => tooltip(mirror),
			ready: (mounted) => popupOf(mounted),
			settle: 10,
			verify: (host) => {
				const popup = host.FindFirstChild("Tooltip", true) as CanvasGroup;
				const target = host.FindFirstChild("Trigger", true) as Frame;

				Assert.equal(popup.AnchorPoint, new Vector2(1, 0.5));
				Assert.true(rect(popup).right <= rect(target).left + 1, "ltr Left opens on the left");
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl placement Left opens on the right of the trigger, anchored like an ltr Right tooltip")
	@Test
	public leftOpensRight() {
		withMounted(WIDTH, HEIGHT, inProviders(tooltip(), "rtl"), (mounted) => {
			const popup = popupOf(mounted);

			Assert.equal(popup.AnchorPoint, new Vector2(0, 0.5));
			Assert.true(
				rect(popup).left >= rect(trigger(mounted)).right - 1,
				`expected the popup (left ${rect(popup).left}) right of the trigger (right ${rect(trigger(mounted)).right})`,
			);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl placement Right opens on the left of the trigger")
	@Test
	public rightOpensLeft() {
		withMounted(WIDTH, HEIGHT, inProviders(tooltip(undefined, "Right"), "rtl"), (mounted) => {
			const popup = popupOf(mounted);

			Assert.true(rect(popup).right <= rect(trigger(mounted)).left + 1, "popup left of the trigger");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, placement Left opens on the left")
	@Test
	public mirrorOffReverts() {
		withMounted(WIDTH, HEIGHT, inProviders(tooltip(false), "rtl"), (mounted) => {
			Assert.true(rect(popupOf(mounted)).right <= rect(trigger(mounted)).left + 1, "mirror off");
		});

		withMounted(WIDTH, HEIGHT, inProviders(withDirection("ltr", tooltip()), "rtl"), (mounted) => {
			Assert.true(rect(popupOf(mounted)).right <= rect(trigger(mounted)).left + 1, "nested ltr");
		});
	}
}

export = TooltipRightToLeft;
