import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Checkbox } from "../../../Components/Input/Checkbox";
import { ThemeProvider } from "../../../Providers/theme.provider";
import { DefaultTheme, ThemeTemplate, WoodenTheme, extendTheme } from "../../../Theme";
import { STUDIO_SKIP_MESSAGE, waitForGuiObject, withMounted } from "../../Helpers/layout";

const WOODEN_FILL = Color3.fromHex("#A16B30");

const LAYERED_THEME = extendTheme(DefaultTheme, {
	components: {
		checkbox: { backgroundTransparency: 0.5 },
		button: { backgroundTransparency: 0.75 },
	},
});

const BUTTON_ONLY_THEME = extendTheme(DefaultTheme, {
	components: { button: { backgroundTransparency: 1 } },
});

function themedCheckbox(theme: ThemeTemplate, transparency?: number) {
	return (
		<ThemeProvider theme={theme}>
			<Checkbox checked={false} BackgroundTransparency={transparency} />
		</ThemeProvider>
	);
}

function fixtureFor(source: string) {
	if (source === "prop") return themedCheckbox(LAYERED_THEME, 0.25);
	if (source === "checkbox") return themedCheckbox(LAYERED_THEME);
	return themedCheckbox(BUTTON_ONLY_THEME);
}

function strokeOf(box: Instance): UIStroke {
	const stroke = box.FindFirstChild("Stroke") as UIStroke | undefined;
	Assert.notUndefined(stroke, `Expected a Stroke UIStroke directly under ${box.Name}`);
	return stroke!;
}

@Tag("Studio")
class CheckboxThemeValidation {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([
		["prop", 0.25],
		["checkbox", 0.5],
		["button", 1],
	])
	@DisplayName("Fill transparency resolves from the prop, then checkbox.backgroundTransparency, then button.backgroundTransparency")
	@Test
	public fillPrecedence(source: string, expected: number) {
		withMounted(200, 200, fixtureFor(source), (mounted) => {
			const box = waitForGuiObject<ImageButton>(mounted.host, "Checkbox");

			Assert.equal(box.BackgroundTransparency, expected, `${source}: BackgroundTransparency`);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under WoodenTheme the box has an opaque #A16B30 fill and a 3px border")
	@Test
	public woodenFill() {
		withMounted(200, 200, themedCheckbox(WoodenTheme), (mounted) => {
			const box = waitForGuiObject<ImageButton>(mounted.host, "Checkbox");

			Assert.equal(box.BackgroundTransparency, 0, "fill transparency");
			Assert.equal(box.BackgroundColor3, WOODEN_FILL, "fill colour");
			Assert.equal(strokeOf(box).Thickness, 3, "border thickness");
		});
	}
}

export = CheckboxThemeValidation;
