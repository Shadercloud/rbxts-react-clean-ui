import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Switch } from "../../../Components/Input/Switch";
import { STUDIO_SKIP_MESSAGE, findDescendant, rect, settleFrames, withMounted } from "../../Helpers/layout";
import { assertLtrUnchanged, guiNamed, withDirection } from "../../Helpers/direction";

const SETTLE = 30;

function toggle(checked: boolean, mirror?: boolean) {
	return <Switch checked={checked} mirror={mirror} />;
}

function thumbSide(host: Instance): "left" | "right" {
	const track = guiNamed(host, "Switch");
	const thumb = findDescendant<Frame>(track, "Thumb");
	settleFrames(SETTLE);

	return rect(thumb).centerX < rect(track).centerX ? "left" : "right";
}

@Tag("Studio")
class SwitchRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the switch is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 200,
			height: 100,
			build: (mirror) => toggle(true, mirror),
			settle: SETTLE,
			verify: (host) => {
				Assert.equal(findDescendant<Frame>(host, "Thumb").AnchorPoint, new Vector2(0, 0.5));
				Assert.equal(thumbSide(host), "right", "ltr on sits right");
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the thumb sits on the right when off and on the left when on")
	@Test
	public thumbMirrored() {
		withMounted(200, 100, withDirection("rtl", toggle(false)), (mounted) => {
			Assert.equal(thumbSide(mounted.host), "right", "off");
			Assert.equal(findDescendant<Frame>(mounted.host, "Thumb").AnchorPoint, new Vector2(1, 0.5));
		});

		withMounted(200, 100, withDirection("rtl", toggle(true)), (mounted) => {
			Assert.equal(thumbSide(mounted.host), "left", "on");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, an off switch keeps its thumb on the left")
	@Test
	public mirrorOffReverts() {
		withMounted(200, 100, withDirection("rtl", toggle(false, false)), (mounted) => {
			Assert.equal(thumbSide(mounted.host), "left", "mirror off");
		});

		withMounted(200, 100, withDirection("rtl", withDirection("ltr", toggle(false))), (mounted) => {
			Assert.equal(thumbSide(mounted.host), "left", "nested ltr");
		});
	}
}

export = SwitchRightToLeft;
