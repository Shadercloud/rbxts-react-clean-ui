import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Text } from "../../../Components/Typography/Text";
import { Card } from "../../../Components/Surface/Card";
import { ThemeProvider } from "../../../Providers/theme.provider";
import { WoodenTheme } from "../../../Theme";
import type { Direction } from "../../../Interfaces/semantics";
import { STUDIO_SKIP_MESSAGE, settleFrames, waitForDescendant, withMounted } from "../../Helpers/layout";
import { withDirection } from "../../Helpers/direction";

const ARABIC_TITLE = "\u{627}\u{644}\u{625}\u{639}\u{62F}\u{627}\u{62F}\u{627}\u{62A}";
const HEBREW_TITLE = "\u{5D4}\u{5D2}\u{5D3}\u{5E8}\u{5D5}\u{5EA}";
const MIXED_TITLE = `Settings ${ARABIC_TITLE}`;
const LATIN_TITLE = "Settings";

function wooden(direction: Direction, child: React.ReactElement): React.ReactElement {
	return withDirection(
		direction,
		<ThemeProvider theme={WoodenTheme}>
			<frame key="Column" BackgroundTransparency={1} Size={UDim2.fromOffset(500, 300)}>
				<uilistlayout key="ColumnLayout" SortOrder={Enum.SortOrder.LayoutOrder} />
				{child}
			</frame>
		</ThemeProvider>,
	);
}

function heading(text: string): React.ReactElement {
	return <Text name="Title" variant="heading" text={text} />;
}

function inCardHeader(text: string): React.ReactElement {
	return (
		<Card width="100%">
			<Card.Header>
				<Text name="Title" variant="heading" text={text} />
			</Card.Header>
		</Card>
	);
}

function textLabels(host: Instance): TextLabel[] {
	const found: TextLabel[] = [];
	for (const descendant of host.GetDescendants()) {
		if (descendant.IsA("TextLabel")) found.push(descendant);
	}
	return found;
}

function assertWhole(host: Instance, text: string, direction: Direction) {
	const root = waitForDescendant<GuiObject>(host, "Title", () => true);
	settleFrames(3);

	Assert.true(root.IsA("TextLabel"), `Expected a single TextLabel for ${direction} text, got a ${root.ClassName}`);
	Assert.equal((root as TextLabel).Text, text, "Expected the label to hold the whole string");
	Assert.equal(
		(root as TextLabel).TextDirection,
		direction === "rtl" ? Enum.TextDirection.RightToLeft : Enum.TextDirection.Auto,
	);
	Assert.undefined(root.FindFirstChild("LetterSpacing"), "Expected no per-letter layout");
	Assert.equal(textLabels(host).size(), 1, "Expected exactly one TextLabel in the mount, with no per-character labels");
}

function assertLatinSplit(host: Instance, direction: Direction) {
	const root = waitForDescendant<GuiObject>(host, "Title", () => true);
	settleFrames(3);

	Assert.true(root.IsA("Frame"), `Expected letter-spaced Latin to render a Frame, got a ${root.ClassName}`);
	const layout = root.FindFirstChild("LetterSpacing") as UIListLayout | undefined;
	Assert.notUndefined(layout, "Expected a LetterSpacing layout");
	Assert.equal(layout!.Padding, new UDim(0, 2), "Expected the Wooden heading letterSpacing of 2");
	Assert.equal(
		layout!.HorizontalAlignment,
		direction === "rtl" ? Enum.HorizontalAlignment.Right : Enum.HorizontalAlignment.Left,
	);

	const letters: TextLabel[] = [];
	for (const child of root.GetChildren()) {
		if (child.IsA("TextLabel")) letters.push(child);
	}
	letters.sort((a, b) => a.LayoutOrder < b.LayoutOrder);

	Assert.equal(letters.size(), LATIN_TITLE.size());
	Assert.equal(letters.map((letter) => letter.Text).join(""), LATIN_TITLE, "Expected the letters in reading order");
	for (let index = 1; index < letters.size(); index++) {
		Assert.true(
			letters[index].AbsolutePosition.X > letters[index - 1].AbsolutePosition.X,
			`Expected letter ${index} to sit right of letter ${index - 1}`,
		);
	}
}

@Tag("Studio")
class TextRightToLeftSpacing {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([
		[ARABIC_TITLE, "rtl"],
		[HEBREW_TITLE, "rtl"],
		[MIXED_TITLE, "rtl"],
		[ARABIC_TITLE, "ltr"],
		[HEBREW_TITLE, "ltr"],
		[MIXED_TITLE, "ltr"],
	])
	@DisplayName("A Wooden heading with Arabic, Hebrew or mixed text stays one whole label in either direction, RightToLeft under rtl")
	@Test
	public woodenRtlWhole(text: string, direction: Direction) {
		withMounted(600, 400, wooden(direction, heading(text)), (mounted) => {
			assertWhole(mounted.host, text, direction);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([[ARABIC_TITLE], [MIXED_TITLE]])
	@DisplayName("The rtl settings card's Arabic header title under Wooden is one RightToLeft label, as in the RightToLeft scene")
	@Test
	public woodenCardHeader(text: string) {
		withMounted(600, 400, wooden("rtl", inCardHeader(text)), (mounted) => {
			assertWhole(mounted.host, text, "rtl");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([["rtl"], ["ltr"]])
	@DisplayName("A Latin Wooden heading still splits per letter, in reading order, with the row right-aligned only under rtl")
	@Test
	public woodenLatinSplits(direction: Direction) {
		withMounted(600, 400, wooden(direction, heading(LATIN_TITLE)), (mounted) => {
			assertLatinSplit(mounted.host, direction);
		});
	}
}

export = TextRightToLeftSpacing;
