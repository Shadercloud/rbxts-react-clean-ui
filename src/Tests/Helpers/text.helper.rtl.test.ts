import { Test, Assert, Decorators, Tag, DisplayName } from "@rbxts/lunit";
import { TextHelper } from "../../Helpers/text.helper";

const { Each } = Decorators;

const ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}";
const HEBREW = "\u{5E9}\u{5DC}\u{5D5}\u{5DD}";
const SYRIAC = "\u{710}\u{712}";
const THAANA = "\u{780}\u{781}";
const NKO = "\u{7CA}\u{7CB}";
const ADLAM = "\u{1E900}\u{1E901}";
const ARABIC_PRESENTATION_A = "\u{FB50}";
const ARABIC_PRESENTATION_B = "\u{FEFB}";
const HEBREW_PRESENTATION = "\u{FB2A}";
const ARABIC_INDIC_DIGITS = "\u{660}\u{661}\u{662}\u{669}";
const EXTENDED_ARABIC_INDIC_DIGITS = "\u{6F0}\u{6F1}\u{6F9}";
const DEVANAGARI = "\u{928}\u{92E}\u{938}\u{94D}\u{924}\u{947}";
const CYRILLIC = "\u{41F}\u{440}\u{438}\u{432}\u{435}\u{442}";
const CJK = "\u{65E5}\u{672C}\u{8A9E}";
const RLM = "\u{200F}";
const RLE = "\u{202B}";
const RLI = "\u{2067}";
const BOM = "\u{FEFF}";
const INVALID_BYTE = string.char(0xff);

@Tag("Lune")
class TextHelperRightToLeft {
	@Each([[ARABIC], [HEBREW], [SYRIAC], [THAANA], [NKO], [ADLAM]])
	@DisplayName("Arabic, Hebrew and the other right-to-left scripts count as right-to-left text")
	@Test
	public rtlScripts(text: string) {
		Assert.true(TextHelper.hasRightToLeftText(text), `Expected right-to-left for ${text}`);
	}

	@Each([[ARABIC_PRESENTATION_A], [ARABIC_PRESENTATION_B], [HEBREW_PRESENTATION]])
	@DisplayName("Arabic and Hebrew presentation forms count as right-to-left letters")
	@Test
	public presentationForms(text: string) {
		Assert.true(TextHelper.hasRightToLeftText(text), `Expected right-to-left for ${text}`);
	}

	@Each([[`Hello ${ARABIC}`], [`${ARABIC} Hello`], [`Player1 ${HEBREW} 42`], [`${ARABIC_INDIC_DIGITS} ${ARABIC}`]])
	@DisplayName("A line mixing Latin or digits with one right-to-left word is right-to-left wherever the word sits")
	@Test
	public mixedLines(text: string) {
		Assert.true(TextHelper.hasRightToLeftText(text), `Expected right-to-left for ${text}`);
	}

	@Each([["Hello World"], ["Score: 1,250 (x2)"], ["caf\u{E9} na\u{EF}ve"], [CYRILLIC], [DEVANAGARI], [CJK]])
	@DisplayName("Latin, accented Latin and left-to-right scripts are not right-to-left text")
	@Test
	public ltrScripts(text: string) {
		Assert.false(TextHelper.hasRightToLeftText(text), `Expected no right-to-left letter in ${text}`);
	}

	@Each([[ARABIC_INDIC_DIGITS], [EXTENDED_ARABIC_INDIC_DIGITS], [`${ARABIC_INDIC_DIGITS} 12`]])
	@DisplayName("A label of Arabic-Indic digits alone is not right-to-left")
	@Test
	public digitsOnly(text: string) {
		Assert.false(TextHelper.hasRightToLeftText(text), `Expected digits alone not to be right-to-left`);
	}

	@Each([[RLM], [RLE], [RLI], [BOM], [`abc${RLM}def`]])
	@DisplayName("Bidi control characters and the byte order mark on their own are not counted as letters")
	@Test
	public controlsIgnored(text: string) {
		Assert.false(TextHelper.hasRightToLeftText(text), "Expected control characters alone not to be right-to-left");
	}

	@DisplayName("An empty string has no right-to-left text")
	@Test
	public emptyString() {
		Assert.false(TextHelper.hasRightToLeftText(""));
	}

	@DisplayName("Invalid UTF-8 is never right-to-left, even when it also holds an Arabic letter")
	@Test
	public invalidUtf8() {
		Assert.false(TextHelper.hasRightToLeftText(`${ARABIC}${INVALID_BYTE}`));
		Assert.false(TextHelper.hasRightToLeftText(INVALID_BYTE));
	}

	@Each([
		[0x058f, false],
		[0x0590, true],
		[0x065f, true],
		[0x0660, false],
		[0x0669, false],
		[0x066a, true],
		[0x06ef, true],
		[0x06f0, false],
		[0x06f9, false],
		[0x06fa, true],
		[0x08ff, true],
		[0x0900, false],
		[0xfb1c, false],
		[0xfb1d, true],
		[0xfdff, true],
		[0xfe00, false],
		[0xfe6f, false],
		[0xfe70, true],
		[0xfefe, true],
		[0xfeff, false],
		[0x107ff, false],
		[0x10800, true],
		[0x10fff, true],
		[0x11000, false],
		[0x1e7ff, false],
		[0x1e800, true],
		[0x1eeff, true],
		[0x1ef00, false],
	])
	@DisplayName("Code points just inside and just outside each documented right-to-left range are classified correctly")
	@Test
	public rangeBoundaries(codepoint: number, expected: boolean) {
		const text = `a${utf8.char(codepoint)}b`;

		Assert.equal(
			TextHelper.hasRightToLeftText(text),
			expected,
			`U+${string.format("%04X", codepoint)} should ${expected ? "" : "not "}be right-to-left`,
		);
	}

	@Each([[ARABIC], ["Hello"], [""]])
	@DisplayName("Under ltr getTextDirection sets nothing so labels keep the engine default")
	@Test
	public ltrDirectionUnset(text: string) {
		Assert.undefined(TextHelper.getTextDirection(text, "ltr"));
	}
}

export = TextHelperRightToLeft;
