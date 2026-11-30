import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Text } from "../../../Components/Typography/Text";
import { STUDIO_SKIP_MESSAGE, findDescendant, settleFrames, waitForDescendant, withMounted } from "../../Helpers/layout";
import { assertLtrUnchanged, withDirection } from "../../Helpers/direction";

const ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}";
const HEBREW = "\u{5E9}\u{5DC}\u{5D5}\u{5DD}";
const NAME_THEN_ARABIC = `Ahmed ${ARABIC}`;

type Align = "Left" | "Right" | "Center";

function column(children: React.ReactNode) {
	return (
		<frame key="Column" BackgroundTransparency={1} Size={UDim2.fromOffset(400, 300)}>
			<uilistlayout key="ColumnLayout" SortOrder={Enum.SortOrder.LayoutOrder} />
			{children}
		</frame>
	);
}

function texts(mirror?: boolean) {
	return column(
		<>
			<Text name="Plain" text="Hello there" mirror={mirror} LayoutOrder={1} />
			<Text name="AlignedRight" text="Right aligned" align="Right" mirror={mirror} LayoutOrder={2} />
			<Text name="EnumCenter" text="Centred" TextXAlignment={Enum.TextXAlignment.Center} mirror={mirror} LayoutOrder={3} />
			<Text name="Spaced" text="Spaced" letterSpacing={2} mirror={mirror} LayoutOrder={4} />
		</>,
	);
}

function single(text: string, options: { mirror?: boolean; align?: Align; letterSpacing?: number } = {}) {
	return column(<Text name="Label" text={text} align={options.align} letterSpacing={options.letterSpacing} mirror={options.mirror} />);
}

function label(host: Instance, name = "Label"): TextLabel {
	return waitForDescendant<TextLabel>(host, name, () => true);
}

@Tag("Studio")
class TextRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off Latin text is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 500,
			height: 400,
			build: (mirror) => texts(mirror),
			ready: (mounted) => waitForDescendant<Frame>(mounted.host, "Spaced", () => true),
			verify: (host) => {
				Assert.equal(label(host, "Plain").TextXAlignment, Enum.TextXAlignment.Left);
				Assert.equal(label(host, "AlignedRight").TextXAlignment, Enum.TextXAlignment.Right);
				Assert.equal(label(host, "Plain").TextDirection, Enum.TextDirection.Auto);
				Assert.equal(findDescendant<UIListLayout>(host, "LetterSpacing").HorizontalAlignment, Enum.HorizontalAlignment.Left);
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under ltr Arabic text keeps the engine default TextDirection and left alignment")
	@Test
	public ltrArabicUnset() {
		withMounted(500, 300, single(ARABIC), (mounted) => {
			const text = label(mounted.host);

			Assert.equal(text.TextDirection, Enum.TextDirection.Auto);
			Assert.equal(text.TextXAlignment, Enum.TextXAlignment.Left);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([
		["Left", "Right"],
		["Right", "Left"],
		["Center", "Center"],
	])
	@DisplayName("Under rtl align is read as start and end, so Left and Right swap and Center stays")
	@Test
	public alignmentSwaps(align: Align, expected: string) {
		withMounted(500, 300, withDirection("rtl", single("Hello", { align })), (mounted) => {
			Assert.equal(label(mounted.host).TextXAlignment.Name, expected);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl an unset alignment becomes Right and an enum TextXAlignment Right becomes Left")
	@Test
	public defaultAndEnum() {
		withMounted(500, 300, withDirection("rtl", texts()), (mounted) => {
			Assert.equal(label(mounted.host, "Plain").TextXAlignment, Enum.TextXAlignment.Right);
			Assert.equal(label(mounted.host, "EnumCenter").TextXAlignment, Enum.TextXAlignment.Center);
		});

		withMounted(
			500,
			300,
			withDirection("rtl", column(<Text name="Label" text="Enum" TextXAlignment={Enum.TextXAlignment.Right} />)),
			(mounted) => {
				Assert.equal(label(mounted.host).TextXAlignment, Enum.TextXAlignment.Left);
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([[ARABIC], [HEBREW], [NAME_THEN_ARABIC]])
	@DisplayName("Under rtl a line with an Arabic or Hebrew letter, even one opening with a Latin name, is drawn RightToLeft")
	@Test
	public rtlTextDirection(text: string) {
		withMounted(500, 300, withDirection("rtl", single(text)), (mounted) => {
			Assert.equal(label(mounted.host).TextDirection, Enum.TextDirection.RightToLeft);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a Latin-only line gets TextDirection Auto")
	@Test
	public latinAuto() {
		withMounted(500, 300, withDirection("rtl", single("Hello World")), (mounted) => {
			Assert.equal(label(mounted.host).TextDirection, Enum.TextDirection.Auto);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off under rtl the alignment stays Left but Arabic still gets RightToLeft")
	@Test
	public mirrorOffKeepsDirection() {
		withMounted(500, 300, withDirection("rtl", single(ARABIC, { mirror: false })), (mounted) => {
			const text = label(mounted.host);

			Assert.equal(text.TextXAlignment, Enum.TextXAlignment.Left);
			Assert.equal(text.TextDirection, Enum.TextDirection.RightToLeft);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A nested ltr provider inside an rtl root restores left alignment and the default TextDirection")
	@Test
	public nestedLtrRestores() {
		withMounted(500, 300, withDirection("rtl", withDirection("ltr", single(ARABIC))), (mounted) => {
			const text = label(mounted.host);

			Assert.equal(text.TextXAlignment, Enum.TextXAlignment.Left);
			Assert.equal(text.TextDirection, Enum.TextDirection.Auto);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([[ARABIC], [NAME_THEN_ARABIC]])
	@DisplayName("Under rtl letter-spaced Arabic is still drawn as one RightToLeft label, never split per letter")
	@Test
	public spacedArabicWhole(text: string) {
		withMounted(500, 300, withDirection("rtl", single(text, { letterSpacing: 4 })), (mounted) => {
			const root = waitForDescendant<GuiObject>(mounted.host, "Label", () => true);
			settleFrames(3);

			Assert.true(root.IsA("TextLabel"), `Expected a single TextLabel, got a ${root.ClassName}`);
			Assert.equal((root as TextLabel).Text, text);
			Assert.equal((root as TextLabel).TextDirection, Enum.TextDirection.RightToLeft);
			Assert.undefined(root.FindFirstChild("LetterSpacing"), "Expected no per-letter layout");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl letter-spaced Latin keeps its letter order but its row hugs the right")
	@Test
	public spacedLatinRight() {
		withMounted(500, 300, withDirection("rtl", single("abc", { letterSpacing: 4 })), (mounted) => {
			const root = waitForDescendant<Frame>(mounted.host, "Label", () => true);
			const layout = findDescendant<UIListLayout>(root, "LetterSpacing");
			const letters: TextLabel[] = [];

			for (const child of root.GetChildren()) {
				if (child.IsA("TextLabel")) letters.push(child);
			}
			letters.sort((a, b) => a.LayoutOrder < b.LayoutOrder);

			Assert.equal(layout.HorizontalAlignment, Enum.HorizontalAlignment.Right);
			Assert.equal(letters.map((letter) => letter.Text).join(""), "abc");
			for (const letter of letters) {
				Assert.equal(letter.TextDirection, Enum.TextDirection.Auto, "per-letter labels get no TextDirection");
			}
		});
	}
}

export = TextRightToLeft;
