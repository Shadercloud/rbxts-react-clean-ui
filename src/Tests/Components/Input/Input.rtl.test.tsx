import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Input } from "../../../Components/Input/Input";
import { DefaultIconSet } from "../../../Theme";
import { STUDIO_SKIP_MESSAGE, findDescendant, withMounted } from "../../Helpers/layout";
import { assertLeftOf, assertLtrUnchanged, guiNamed, withDirection } from "../../Helpers/direction";

const ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}";

function image(name: string): string {
	return `rbxassetid://${DefaultIconSet[name as keyof typeof DefaultIconSet]}`;
}

function input(mirror?: boolean, value = "Hello", placeholder = "Name", alignment?: Enum.TextXAlignment) {
	return (
		<frame key="Area" BackgroundTransparency={1} Size={UDim2.fromOffset(300, 60)}>
			<Input
				name="Subject"
				value={value}
				placeholder={placeholder}
				icon="arrow-right"
				TextXAlignment={alignment}
				mirror={mirror}
			/>
		</frame>
	);
}

function box(host: Instance): TextBox {
	return findDescendant<TextBox>(guiNamed(host, "Subject"), "TextBox");
}

@Tag("Studio")
class InputRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the input is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 400,
			height: 200,
			build: (mirror) => input(mirror),
			ready: (mounted) => guiNamed(mounted.host, "InputIcon"),
			verify: (host) => {
				const icon = guiNamed<ImageLabel>(host, "InputIcon");

				Assert.equal(box(host).TextXAlignment, Enum.TextXAlignment.Left);
				Assert.equal(box(host).TextDirection, Enum.TextDirection.Auto);
				Assert.equal(icon.LayoutOrder, 0);
				Assert.equal(icon.Image, image("arrow-right"));
				assertLeftOf(icon, box(host), "ltr icon first");
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the text is right-aligned and the icon moves to the right of the field")
	@Test
	public mirrored() {
		withMounted(400, 200, withDirection("rtl", input()), (mounted) => {
			const icon = guiNamed(mounted.host, "InputIcon");

			Assert.equal(box(mounted.host).TextXAlignment, Enum.TextXAlignment.Right);
			Assert.equal(icon.LayoutOrder, 1);
			assertLeftOf(box(mounted.host), icon, "field left of icon");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a directional icon on the field is drawn as its partner")
	@Test
	public iconSwaps() {
		withMounted(400, 200, withDirection("rtl", input()), (mounted) => {
			Assert.equal(guiNamed<ImageLabel>(mounted.host, "InputIcon").Image, image("arrow-left"));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([
		["Left", "Right"],
		["Right", "Left"],
		["Center", "Center"],
	])
	@DisplayName("Under rtl an explicit TextXAlignment is read as start and end")
	@Test
	public explicitAlignment(given: string, expected: string) {
		const alignment = Enum.TextXAlignment.GetEnumItems().find((item) => item.Name === given)!;

		withMounted(400, 200, withDirection("rtl", input(undefined, "Hello", "Name", alignment)), (mounted) => {
			Assert.equal(box(mounted.host).TextXAlignment.Name, expected);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl Arabic text, or an Arabic placeholder on an empty field, is drawn RightToLeft and Latin is Auto")
	@Test
	public textDirection() {
		withMounted(400, 200, withDirection("rtl", input(undefined, ARABIC)), (mounted) => {
			Assert.equal(box(mounted.host).TextDirection, Enum.TextDirection.RightToLeft);
		});

		withMounted(400, 200, withDirection("rtl", input(undefined, "", ARABIC)), (mounted) => {
			Assert.equal(box(mounted.host).TextDirection, Enum.TextDirection.RightToLeft);
		});

		withMounted(400, 200, withDirection("rtl", input(undefined, "Hello")), (mounted) => {
			Assert.equal(box(mounted.host).TextDirection, Enum.TextDirection.Auto);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off under rtl the layout stays left to right but Arabic text is still RightToLeft")
	@Test
	public mirrorOffReverts() {
		withMounted(400, 200, withDirection("rtl", input(false, ARABIC)), (mounted) => {
			const icon = guiNamed<ImageLabel>(mounted.host, "InputIcon");

			Assert.equal(box(mounted.host).TextXAlignment, Enum.TextXAlignment.Left);
			Assert.equal(box(mounted.host).TextDirection, Enum.TextDirection.RightToLeft);
			Assert.equal(icon.Image, image("arrow-right"));
			assertLeftOf(icon, box(mounted.host), "icon first");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A nested ltr provider inside an rtl root restores left alignment and leaves TextDirection unset")
	@Test
	public nestedLtrRestores() {
		withMounted(400, 200, withDirection("rtl", withDirection("ltr", input(undefined, ARABIC))), (mounted) => {
			Assert.equal(box(mounted.host).TextXAlignment, Enum.TextXAlignment.Left);
			Assert.equal(box(mounted.host).TextDirection, Enum.TextDirection.Auto);
		});
	}
}

export = InputRightToLeft;
