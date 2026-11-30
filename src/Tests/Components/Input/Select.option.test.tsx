import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Select } from "../../../Components/Input/Select";
import { ColorHelper } from "../../../Helpers";
import { OverlayProvider } from "../../../Providers/overlay.provider";
import { DefaultTheme } from "../../../Theme";
import { activateButton, fireHostEvent } from "../../Helpers/fiber";
import { MountedElement, STUDIO_SKIP_MESSAGE, findDescendant, waitForGuiObject, waitForLayout, withMounted } from "../../Helpers/layout";

const CUSTOM_FILL = Color3.fromRGB(13, 99, 177);
const OPTIONS = ["Alpha", "Beta", "Gamma"];

function intentFill(state: "hover" | "focus"): Color3 {
	return ColorHelper.getIntentColors(DefaultTheme, "primary", state, DefaultTheme.components.select.intents).backgroundColor;
}

function colouredSelect() {
	return (
		<OverlayProvider>
			<Select selected={0}>
				{OPTIONS.map((text) => (
					<Select.Option key={text} text={text} BackgroundColor3={CUSTOM_FILL} />
				))}
			</Select>
		</OverlayProvider>
	);
}

function openOptions(mounted: MountedElement): ImageButton[] {
	waitForGuiObject<Frame>(mounted.host, "OverlayProvider");
	const selectRoot = waitForGuiObject<ImageLabel>(mounted.host, "Select");
	activateButton(mounted, findDescendant<ImageButton>(selectRoot, "SelectButton"));
	const dropdown = waitForGuiObject<Frame>(mounted.host, "SelectDropdown");

	return waitForLayout(() => {
		const first = dropdown.FindFirstChild("Option", true);
		if (first === undefined || first.Parent === undefined) return undefined;

		const options: ImageButton[] = [];
		for (const child of first.Parent.GetChildren()) {
			if (child.IsA("ImageButton") && child.Name === "Option") options.push(child);
		}

		return options.size() === OPTIONS.size() ? options : undefined;
	}, `Timed out waiting for ${OPTIONS.size()} Option buttons in the dropdown`);
}

function optionWithText(options: ImageButton[], text: string): ImageButton {
	for (const option of options) {
		const label = option.FindFirstChild("OptionText", true) as TextLabel | undefined;
		if (label !== undefined && label.Text === text) return option;
	}

	return Assert.fail(`Expected an Option showing "${text}"`);
}

@Tag("Studio")
class SelectOptionColorValidation {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("An unselected, unhovered option shows its own BackgroundColor3")
	@Test
	public defaultUsesProp() {
		withMounted(400, 300, colouredSelect(), (mounted) => {
			const option = optionWithText(openOptions(mounted), "Beta");

			Assert.equal(option.BackgroundColor3, CUSTOM_FILL);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Hovering a custom-coloured option switches it to the theme hover colour and leaving restores its own")
	@Test
	public hoverKeepsIntent() {
		withMounted(400, 300, colouredSelect(), (mounted) => {
			const option = optionWithText(openOptions(mounted), "Gamma");
			const hoverFill = intentFill("hover");
			Assert.true(hoverFill !== CUSTOM_FILL, "Expected the theme hover colour to differ from the custom fill");

			fireHostEvent(mounted, option, "MouseEnter", 0, 0);
			waitForLayout(
				() => (option.BackgroundColor3 === hoverFill ? true : undefined),
				`Timed out waiting for the hover colour, got ${option.BackgroundColor3}`,
			);

			fireHostEvent(mounted, option, "MouseLeave", 0, 0);
			waitForLayout(
				() => (option.BackgroundColor3 === CUSTOM_FILL ? true : undefined),
				`Timed out waiting for the custom colour after MouseLeave, got ${option.BackgroundColor3}`,
			);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("The selected option keeps the theme focus colour instead of its own BackgroundColor3")
	@Test
	public selectedKeepsIntent() {
		withMounted(400, 300, colouredSelect(), (mounted) => {
			const option = optionWithText(openOptions(mounted), "Alpha");

			Assert.equal(option.BackgroundColor3, intentFill("focus"));
		});
	}
}

export = SelectOptionColorValidation;
