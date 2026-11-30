import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Slider } from "../../../Components/Input/Slider";
import { STUDIO_SKIP_MESSAGE, rect, withMounted } from "../../Helpers/layout";
import { assertLeftOf, assertLtrUnchanged, assertNear, guiNamed, withDirection } from "../../Helpers/direction";

function slider(mirror?: boolean, highlight: "start" | "end" = "start") {
	return <Slider max-value={100} value={25} highlight={highlight} mirror={mirror} />;
}

function rangeSlider() {
	return <Slider max-value={100} range={true} value={new Vector2(20, 80)} highlight="middle" />;
}

function handleFraction(host: Instance, index = 0): number {
	const container = guiNamed(host, "HandleContainer");
	const handle = guiNamed(host, `Handle-${index}`);
	const containerRect = rect(container);

	return (rect(handle).centerX - containerRect.left) / containerRect.width;
}

@Tag("Studio")
class SliderRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the slider is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 400,
			height: 100,
			build: (mirror) => slider(mirror),
			ready: (mounted) => guiNamed(mounted.host, "Handle-0"),
			verify: (host) => {
				const highlight = guiNamed(host, "Highlight");

				assertNear(handleFraction(host), 0.25, 0.01, "ltr handle at 25%");
				Assert.equal(highlight.AnchorPoint, new Vector2(0, 0.5));
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the minimum is at the right edge, so 25 of 100 sits 75% along from the left")
	@Test
	public handleMirrored() {
		withMounted(400, 100, withDirection("rtl", slider()), (mounted) => {
			assertNear(handleFraction(mounted.host), 0.75, 0.01, "rtl handle");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a start highlight grows leftwards from the right edge to the handle")
	@Test
	public startHighlightRight() {
		withMounted(400, 100, withDirection("rtl", slider()), (mounted) => {
			const highlight = guiNamed(mounted.host, "Highlight");
			const bar = guiNamed(mounted.host, "Bar");

			assertNear(rect(highlight).right, rect(bar).right, 1, "highlight right edge on the bar's right edge");
			assertNear(rect(highlight).left, rect(guiNamed(mounted.host, "Handle-0")).centerX, 2, "highlight ends at the handle");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl an end highlight starts at the left edge")
	@Test
	public endHighlightLeft() {
		withMounted(400, 100, withDirection("rtl", slider(undefined, "end")), (mounted) => {
			const highlight = guiNamed(mounted.host, "Highlight");

			assertNear(rect(highlight).left, rect(guiNamed(mounted.host, "Bar")).left, 1, "highlight on the bar's left edge");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a range's first handle is the right-hand one")
	@Test
	public rangeFirstOnRight() {
		withMounted(400, 100, withDirection("rtl", rangeSlider()), (mounted) => {
			assertLeftOf(guiNamed(mounted.host, "Handle-1"), guiNamed(mounted.host, "Handle-0"), "second handle left of first");
			assertNear(handleFraction(mounted.host, 0), 0.8, 0.01, "value.X 20 at 80%");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, 25 of 100 sits 25% along from the left")
	@Test
	public mirrorOffReverts() {
		withMounted(400, 100, withDirection("rtl", slider(false)), (mounted) => {
			assertNear(handleFraction(mounted.host), 0.25, 0.01, "mirror off");
		});

		withMounted(400, 100, withDirection("rtl", withDirection("ltr", slider())), (mounted) => {
			assertNear(handleFraction(mounted.host), 0.25, 0.01, "nested ltr");
		});
	}
}

export = SliderRightToLeft;
