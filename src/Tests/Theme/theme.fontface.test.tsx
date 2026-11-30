import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Input } from "../../Components/Input/Input";
import { Textarea } from "../../Components/Input/Textarea";
import { Text } from "../../Components/Typography/Text";
import { ThemeProvider } from "../../Providers/theme.provider";
import { DefaultTheme, extendTheme } from "../../Theme";
import { STUDIO_SKIP_MESSAGE, waitForDescendant, waitForGuiObject, withMounted } from "../Helpers/layout";

const FACE_FAMILY = "rbxasset://fonts/families/Merriweather.json";

function faceTheme(element: React.ReactElement) {
	return (
		<ThemeProvider theme={extendTheme(DefaultTheme, { typography: { font: new Font(FACE_FAMILY) } })}>
			{element}
		</ThemeProvider>
	);
}

function assertFamily(label: TextLabel | TextBox, name: string) {
	Assert.equal(label.FontFace.Family, FACE_FAMILY, `${name}: expected the theme fontFace family, got ${label.FontFace.Family}`);
}

@Tag("Studio")
class ThemeFontFaceRendering {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Text renders the family of a theme-wide fontFace")
	@Test
	public textUsesFace() {
		withMounted(300, 100, faceTheme(<Text text="Hello" />), (mounted) => {
			assertFamily(waitForGuiObject<TextLabel>(mounted.host, "Text"), "Text");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Input's TextBox renders the family of a theme-wide fontFace")
	@Test
	public inputUsesFace() {
		withMounted(300, 100, faceTheme(<Input value="Hello" />), (mounted) => {
			const root = waitForGuiObject<GuiObject>(mounted.host, "Input");
			assertFamily(waitForDescendant<TextBox>(root, "TextBox", () => true), "Input");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Textarea's TextBox renders the family of a theme-wide fontFace")
	@Test
	public textareaUsesFace() {
		withMounted(300, 200, faceTheme(<Textarea value="Hello" />), (mounted) => {
			const root = waitForGuiObject<GuiObject>(mounted.host, "Textarea");
			assertFamily(waitForDescendant<TextBox>(root, "TextBox", (box) => box.IsA("TextBox")), "Textarea");
		});
	}
}

export = ThemeFontFaceRendering;
