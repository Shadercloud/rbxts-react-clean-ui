import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Select } from "../../../Components/Input/Select";
import { STUDIO_SKIP_MESSAGE, MountedElement, findDescendant, waitForGuiObject, withMounted } from "../../Helpers/layout";
import { activateButton } from "../../Helpers/fiber";
import { assertLeftOf, assertLtrUnchanged, guiNamed, inProviders, withDirection } from "../../Helpers/direction";

function selectFixture(mirror?: boolean) {
	return (
		<frame key="Area" BackgroundTransparency={1} Size={UDim2.fromOffset(300, 60)}>
			<Select selected={0} mirror={mirror}>
				<Select.Option text="Alpha" />
				<Select.Option text="Beta" />
			</Select>
		</frame>
	);
}

function openDropdown(mounted: MountedElement): Frame {
	waitForGuiObject<Frame>(mounted.host, "OverlayProvider");
	activateButton(mounted, waitForGuiObject<ImageButton>(mounted.host, "SelectButton"));
	return waitForGuiObject<Frame>(mounted.host, "SelectDropdown");
}

function optionTexts(dropdown: Instance): TextLabel[] {
	const found: TextLabel[] = [];

	for (const descendant of dropdown.GetDescendants()) {
		if (descendant.IsA("TextLabel") && descendant.Name === "OptionText") found.push(descendant);
	}

	return found;
}

function selectedText(host: Instance): TextLabel {
	return guiNamed<TextLabel>(host, "SelectedText");
}

@Tag("Studio")
class SelectRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the open select is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 400,
			height: 300,
			build: (mirror) => selectFixture(mirror),
			ready: (mounted) => {
				guiNamed(mounted.host, "SelectCaret");
				openDropdown(mounted);
			},
			verify: (host) => {
				const option = optionTexts(host)[0];

				Assert.equal(selectedText(host).TextXAlignment, Enum.TextXAlignment.Left);
				Assert.equal(guiNamed(host, "SelectCaret").LayoutOrder, 0);
				assertLeftOf(selectedText(host), guiNamed(host, "SelectCaret"), "ltr caret on the right");
				Assert.equal(option.AnchorPoint, new Vector2(0, 0));
				Assert.equal(option.Position, new UDim2(0, 0, 0, 0));
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the caret moves to the left of the right-aligned selected text")
	@Test
	public caretOnLeft() {
		withMounted(400, 300, inProviders(selectFixture(), "rtl"), (mounted) => {
			const caret = guiNamed(mounted.host, "SelectCaret");

			Assert.equal(caret.LayoutOrder, -1);
			assertLeftOf(caret, selectedText(mounted.host), "caret left of text");
			Assert.equal(selectedText(mounted.host).TextXAlignment, Enum.TextXAlignment.Right);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl each option's text is anchored to the dropdown's right edge")
	@Test
	public optionsRight() {
		withMounted(400, 300, inProviders(selectFixture(), "rtl"), (mounted) => {
			const dropdown = openDropdown(mounted);
			const options = optionTexts(dropdown);

			Assert.true(options.size() >= 2, "Expected both options in the dropdown");
			for (const option of options) {
				Assert.equal(option.AnchorPoint, new Vector2(1, 0));
				Assert.equal(option.Position, UDim2.fromScale(1, 0));
			}
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, the caret stays on the right of left-aligned text")
	@Test
	public mirrorOffReverts() {
		withMounted(400, 300, inProviders(selectFixture(false), "rtl"), (mounted) => {
			assertLeftOf(selectedText(mounted.host), guiNamed(mounted.host, "SelectCaret"), "mirror off");
			Assert.equal(selectedText(mounted.host).TextXAlignment, Enum.TextXAlignment.Left);
		});

		withMounted(400, 300, inProviders(withDirection("ltr", selectFixture()), "rtl"), (mounted) => {
			assertLeftOf(selectedText(mounted.host), guiNamed(mounted.host, "SelectCaret"), "nested ltr");
			const dropdown = openDropdown(mounted);
			Assert.equal(findDescendant<TextLabel>(dropdown, "OptionText").AnchorPoint, new Vector2(0, 0));
		});
	}
}

export = SelectRightToLeft;
