import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Checkbox } from "../../../Components/Input/Checkbox";
import { STUDIO_SKIP_MESSAGE, withMounted } from "../../Helpers/layout";
import { assertLeftOf, assertLtrUnchanged, guiNamed, withDirection } from "../../Helpers/direction";

function checkbox(mirror?: boolean, label = true) {
	return <Checkbox checked={true} label={label ? "Accept" : undefined} mirror={mirror} />;
}

@Tag("Studio")
class CheckboxRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off a labelled checkbox is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 400,
			height: 200,
			build: (mirror) => checkbox(mirror),
			ready: (mounted) => guiNamed(mounted.host, "CheckboxLabel"),
			verify: (host) => {
				const box = guiNamed(host, "CheckboxBox");

				Assert.equal(box.LayoutOrder, 1);
				Assert.equal(guiNamed(host, "CheckboxLabel").LayoutOrder, 2);
				assertLeftOf(box, guiNamed(host, "CheckboxLabel"), "ltr box first");
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider or an ltr provider an unlabelled checkbox is identical")
	@Test
	public ltrUnlabelled() {
		assertLtrUnchanged({
			width: 400,
			height: 200,
			build: (mirror) => checkbox(mirror, false),
			verify: (host) => Assert.equal(guiNamed(host, "Checkbox").LayoutOrder, 0),
			rtlDiffers: false,
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the label sits on the left of the box")
	@Test
	public labelOnLeft() {
		withMounted(400, 200, withDirection("rtl", checkbox()), (mounted) => {
			const box = guiNamed(mounted.host, "CheckboxBox");
			const label = guiNamed(mounted.host, "CheckboxLabel");

			Assert.equal(box.LayoutOrder, -1);
			Assert.equal(label.LayoutOrder, -2);
			assertLeftOf(label, box, "label left of box");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl an unlabelled checkbox leaves its LayoutOrder unset")
	@Test
	public unlabelledUnset() {
		withMounted(400, 200, withDirection("rtl", checkbox(undefined, false)), (mounted) => {
			Assert.equal(guiNamed(mounted.host, "Checkbox").LayoutOrder, 0);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, the box stays before its label")
	@Test
	public mirrorOffReverts() {
		withMounted(400, 200, withDirection("rtl", checkbox(false)), (mounted) => {
			assertLeftOf(guiNamed(mounted.host, "CheckboxBox"), guiNamed(mounted.host, "CheckboxLabel"), "mirror off");
		});

		withMounted(400, 200, withDirection("rtl", withDirection("ltr", checkbox())), (mounted) => {
			assertLeftOf(guiNamed(mounted.host, "CheckboxBox"), guiNamed(mounted.host, "CheckboxLabel"), "nested ltr");
		});
	}
}

export = CheckboxRightToLeft;
