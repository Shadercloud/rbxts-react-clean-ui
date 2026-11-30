import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";
import { TextHelper } from "../../Helpers/text.helper";
import { STUDIO_SKIP_MESSAGE } from "./layout";

const { Skip, Each } = Decorators;

const ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}";
const HEBREW = "\u{5E9}\u{5DC}\u{5D5}\u{5DD}";
const ARABIC_INDIC_DIGITS = "\u{660}\u{661}\u{662}";

@Tag("Studio")
class TextHelperDirection {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([[ARABIC], [HEBREW], [`Ahmed ${ARABIC}`], [`${ARABIC} 3`]])
	@DisplayName("Under rtl a line holding any Arabic or Hebrew letter is drawn RightToLeft, even when it opens with a Latin name")
	@Test
	public rtlLetters(text: string) {
		Assert.equal(TextHelper.getTextDirection(text, "rtl"), Enum.TextDirection.RightToLeft);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([["Hello World"], [ARABIC_INDIC_DIGITS], [""]])
	@DisplayName("Under rtl a Latin, digits-only or empty line gets an explicit Auto")
	@Test
	public autoOtherwise(text: string) {
		Assert.equal(TextHelper.getTextDirection(text, "rtl"), Enum.TextDirection.Auto);
	}
}

export = TextHelperDirection;
