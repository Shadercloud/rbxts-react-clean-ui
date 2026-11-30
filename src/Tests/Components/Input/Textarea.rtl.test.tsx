import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Textarea } from "../../../Components/Input/Textarea";
import { SpacingHelper } from "../../../Helpers/spacing.helper";
import { DefaultTheme } from "../../../Theme";
import { STUDIO_SKIP_MESSAGE, findDescendant, waitForDescendant, withMounted } from "../../Helpers/layout";
import { assertLtrUnchanged, guiNamed, withDirection } from "../../Helpers/direction";

const ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}";

function textarea(mirror?: boolean, value = "Hello there") {
	return (
		<frame key="Area" BackgroundTransparency={1} Size={UDim2.fromOffset(300, 200)}>
			<Textarea value={value} showCount={true} maxLength={50} mirror={mirror} />
		</frame>
	);
}

function textBox(host: Instance): TextBox {
	return waitForDescendant<TextBox>(guiNamed(host, "Textarea"), "TextBox", () => true);
}

function counter(host: Instance): TextLabel {
	return findDescendant<TextLabel>(guiNamed(host, "Textarea"), "Counter");
}

@Tag("Studio")
class TextareaRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the textarea is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 400,
			height: 300,
			build: (mirror) => textarea(mirror),
			ready: (mounted) => textBox(mounted.host),
			settle: 10,
			verify: (host) => {
				Assert.equal(textBox(host).TextXAlignment, Enum.TextXAlignment.Left);
				Assert.equal(textBox(host).TextDirection, Enum.TextDirection.Auto);
				Assert.equal(counter(host).TextXAlignment, Enum.TextXAlignment.Right);
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the text is right-aligned, inset by the right padding, and the counter is left-aligned")
	@Test
	public mirrored() {
		const resolved = SpacingHelper.GetResolvedPadding(DefaultTheme, {});

		withMounted(400, 300, withDirection("rtl", textarea()), (mounted) => {
			const box = textBox(mounted.host);

			Assert.equal(box.TextXAlignment, Enum.TextXAlignment.Right);
			Assert.equal(box.Position.X.Offset, resolved.right, "text box inset by the right padding");
			Assert.equal(counter(mounted.host).TextXAlignment, Enum.TextXAlignment.Left);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl Arabic text is drawn RightToLeft and Latin text gets Auto")
	@Test
	public textDirection() {
		withMounted(400, 300, withDirection("rtl", textarea(undefined, ARABIC)), (mounted) => {
			Assert.equal(textBox(mounted.host).TextDirection, Enum.TextDirection.RightToLeft);
		});

		withMounted(400, 300, withDirection("rtl", textarea()), (mounted) => {
			Assert.equal(textBox(mounted.host).TextDirection, Enum.TextDirection.Auto);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off under rtl the text stays left-aligned but Arabic is still RightToLeft")
	@Test
	public mirrorOffReverts() {
		withMounted(400, 300, withDirection("rtl", textarea(false, ARABIC)), (mounted) => {
			Assert.equal(textBox(mounted.host).TextXAlignment, Enum.TextXAlignment.Left);
			Assert.equal(textBox(mounted.host).TextDirection, Enum.TextDirection.RightToLeft);
			Assert.equal(counter(mounted.host).TextXAlignment, Enum.TextXAlignment.Right);
		});

		withMounted(400, 300, withDirection("rtl", withDirection("ltr", textarea(undefined, ARABIC))), (mounted) => {
			Assert.equal(textBox(mounted.host).TextXAlignment, Enum.TextXAlignment.Left);
			Assert.equal(textBox(mounted.host).TextDirection, Enum.TextDirection.Auto);
		});
	}
}

export = TextareaRightToLeft;
