import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Button } from "../../../Components/Input/Button";
import { DefaultIconSet } from "../../../Theme";
import { STUDIO_SKIP_MESSAGE, findDescendant, withMounted } from "../../Helpers/layout";
import { assertLeftOf, assertLtrUnchanged, guiNamed, withDirection } from "../../Helpers/direction";

function image(name: string): string {
	return `rbxassetid://${DefaultIconSet[name as keyof typeof DefaultIconSet]}`;
}

function button(mirror?: boolean, width?: number) {
	return (
		<frame key="Area" BackgroundTransparency={1} Size={UDim2.fromOffset(300, 60)}>
			<Button name="Subject" text="Next" icon="arrow-right" width={width} mirror={mirror} />
		</frame>
	);
}

function contentRow(host: Instance): UIListLayout {
	return findDescendant<UIListLayout>(guiNamed(host, "Subject"), "HStack");
}

@Tag("Studio")
class ButtonRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the button is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 400,
			height: 200,
			build: (mirror) => button(mirror),
			ready: (mounted) => guiNamed(mounted.host, "ButtonText"),
			verify: (host) => {
				const icon = guiNamed<ImageLabel>(host, "ButtonIcon");

				Assert.equal(icon.LayoutOrder, 1);
				Assert.equal(guiNamed(host, "ButtonText").LayoutOrder, 2);
				Assert.equal(icon.Image, image("arrow-right"));
				Assert.equal(contentRow(host).HorizontalAlignment, Enum.HorizontalAlignment.Left);
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the text reads first on the left and the icon follows on the right")
	@Test
	public iconAfterText() {
		withMounted(400, 200, withDirection("rtl", button()), (mounted) => {
			const icon = guiNamed(mounted.host, "ButtonIcon");
			const text = guiNamed(mounted.host, "ButtonText");

			Assert.equal(icon.LayoutOrder, -1);
			Assert.equal(text.LayoutOrder, -2);
			assertLeftOf(text, icon, "text left of icon");
			Assert.equal(contentRow(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Right);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a directional icon is drawn as its partner, so arrow-right shows arrow-left")
	@Test
	public iconSwaps() {
		withMounted(400, 200, withDirection("rtl", button()), (mounted) => {
			Assert.equal(guiNamed<ImageLabel>(mounted.host, "ButtonIcon").Image, image("arrow-left"));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a button with a width keeps its content centred")
	@Test
	public fillCentred() {
		withMounted(400, 200, withDirection("rtl", button(undefined, 200)), (mounted) => {
			Assert.equal(contentRow(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Center);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off under rtl the icon leads, keeps its own image and the row is not right-aligned")
	@Test
	public mirrorOffReverts() {
		withMounted(400, 200, withDirection("rtl", button(false)), (mounted) => {
			const icon = guiNamed<ImageLabel>(mounted.host, "ButtonIcon");

			assertLeftOf(icon, guiNamed(mounted.host, "ButtonText"), "icon first");
			Assert.equal(icon.Image, image("arrow-right"));
			Assert.equal(contentRow(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Left);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A nested ltr provider inside an rtl root restores the icon-first order and image")
	@Test
	public nestedLtrRestores() {
		withMounted(400, 200, withDirection("rtl", withDirection("ltr", button())), (mounted) => {
			const icon = guiNamed<ImageLabel>(mounted.host, "ButtonIcon");

			assertLeftOf(icon, guiNamed(mounted.host, "ButtonText"), "icon first");
			Assert.equal(icon.Image, image("arrow-right"));
		});
	}
}

export = ButtonRightToLeft;
