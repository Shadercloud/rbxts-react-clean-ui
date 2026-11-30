import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Badge } from "../../../Components/Surface/Badge";
import { DefaultIconSet } from "../../../Theme";
import { STUDIO_SKIP_MESSAGE, withMounted } from "../../Helpers/layout";
import { assertLeftOf, assertLtrUnchanged, guiNamed, withDirection } from "../../Helpers/direction";

function image(name: string): string {
	return `rbxassetid://${DefaultIconSet[name as keyof typeof DefaultIconSet]}`;
}

function badge(mirror?: boolean) {
	return <Badge text="New" icon="arrow-right" mirror={mirror} />;
}

@Tag("Studio")
class BadgeRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the badge is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 400,
			height: 200,
			build: (mirror) => badge(mirror),
			ready: (mounted) => guiNamed(mounted.host, "BadgeText"),
			verify: (host) => {
				const icon = guiNamed<ImageLabel>(host, "BadgeIcon");
				const text = guiNamed(host, "BadgeText");

				Assert.equal(icon.LayoutOrder, 1);
				Assert.equal(text.LayoutOrder, 2);
				Assert.equal(icon.Image, image("arrow-right"));
				assertLeftOf(icon, text, "ltr icon first");
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the text comes first on the left, the icon follows on the right and points the other way")
	@Test
	public reversed() {
		withMounted(400, 200, withDirection("rtl", badge()), (mounted) => {
			const icon = guiNamed<ImageLabel>(mounted.host, "BadgeIcon");
			const text = guiNamed(mounted.host, "BadgeText");

			Assert.equal(icon.LayoutOrder, -1);
			Assert.equal(text.LayoutOrder, -2);
			assertLeftOf(text, icon, "text left of icon");
			Assert.equal(icon.Image, image("arrow-left"));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, the icon stays first and keeps its image")
	@Test
	public mirrorOffReverts() {
		withMounted(400, 200, withDirection("rtl", badge(false)), (mounted) => {
			const icon = guiNamed<ImageLabel>(mounted.host, "BadgeIcon");

			assertLeftOf(icon, guiNamed(mounted.host, "BadgeText"), "mirror off");
			Assert.equal(icon.Image, image("arrow-right"));
		});

		withMounted(400, 200, withDirection("rtl", withDirection("ltr", badge())), (mounted) => {
			assertLeftOf(guiNamed(mounted.host, "BadgeIcon"), guiNamed(mounted.host, "BadgeText"), "nested ltr");
		});
	}
}

export = BadgeRightToLeft;
