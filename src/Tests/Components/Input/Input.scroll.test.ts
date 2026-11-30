import { Test, Assert, Decorators, Tag, DisplayName } from "@rbxts/lunit";

const { Each } = Decorators;
import {
	InputScrollMetrics,
	resolveInputCaretText,
	resolveInputRightToLeftRun,
	resolveInputScroll,
	resolveInputScrollAnchor,
} from "../../../Components/Input/Input.scroll";

const ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}";

function metrics(overrides: Partial<InputScrollMetrics>): InputScrollMetrics {
	return {
		viewWidth: 100,
		textWidth: 300,
		margin: 2,
		alignment: "Left",
		anchor: "Left",
		focused: true,
		rightToLeft: false,
		...overrides,
	};
}

@Tag("Lune")
class InputScrollValidation {
	@DisplayName("Text no wider than the field gives no scroll layout, with the caret margin only reserved while focused")
	@Test
	public fitsUnchanged() {
		Assert.undefined(resolveInputScroll(metrics({ textWidth: 100, focused: false })));
		Assert.undefined(resolveInputScroll(metrics({ textWidth: 98, focused: true })));
		Assert.notUndefined(resolveInputScroll(metrics({ textWidth: 99, focused: true })));
		Assert.undefined(resolveInputScroll(metrics({ textWidth: 0 })));
		Assert.undefined(resolveInputScroll(metrics({ viewWidth: 0 })));
	}

	@DisplayName("Unfocused overflowing text shows the anchored end: the left end for Left and the right end for Right")
	@Test
	public unfocusedAnchors() {
		const left = resolveInputScroll(metrics({ focused: false, previous: 50 }))!;
		Assert.equal(left.boxWidth, 302);
		Assert.equal(left.windowLeft, 0);

		const right = resolveInputScroll(metrics({ focused: false, anchor: "Right", alignment: "Right" }))!;
		Assert.equal(right.windowLeft, 202);
	}

	@DisplayName("A focused left-to-right caret past the right edge scrolls so the caret plus its margin touches the right edge")
	@Test
	public followsCaretRight() {
		Assert.equal(resolveInputScroll(metrics({ caretWidth: 300 }))!.windowLeft, 202);
		Assert.equal(resolveInputScroll(metrics({ caretWidth: 150 }))!.windowLeft, 52);
	}

	@DisplayName("A caret already inside the window keeps the previous scroll, and one left of it scrolls back by the margin")
	@Test
	public keepsPreviousWindow() {
		Assert.equal(resolveInputScroll(metrics({ caretWidth: 150, previous: 100 }))!.windowLeft, 100);
		Assert.equal(resolveInputScroll(metrics({ caretWidth: 60, previous: 100 }))!.windowLeft, 58);
		Assert.equal(resolveInputScroll(metrics({ caretWidth: 0, previous: 100 }))!.windowLeft, 0);
	}

	@DisplayName("A right-to-left run measures the caret from the right end, so the end of the text is on the left")
	@Test
	public rightToLeftRun() {
		const atEnd = resolveInputScroll(metrics({ alignment: "Right", anchor: "Right", rightToLeft: true, caretWidth: 300 }))!;
		Assert.equal(atEnd.windowLeft, 0);

		const atStart = resolveInputScroll(metrics({ alignment: "Right", anchor: "Right", rightToLeft: true, caretWidth: 0 }))!;
		Assert.equal(atStart.windowLeft, 202);
	}

	@DisplayName("The unfocused anchor is the logical start of the run: the right end for right-to-left, else the left end")
	@Each([
		[false, "Left"],
		[true, "Right"],
	])
	@Test
	public anchors(rightToLeft: boolean, expected: string) {
		Assert.equal(resolveInputScrollAnchor(rightToLeft), expected);
	}

	@DisplayName("The caret text is the byte prefix before CursorPosition, and a cursor of -1 measures nothing")
	@Test
	public caretText() {
		Assert.equal(resolveInputCaretText("Hello", 1), "");
		Assert.equal(resolveInputCaretText("Hello", 3), "He");
		Assert.equal(resolveInputCaretText("Hello", 99), "Hello");
		Assert.undefined(resolveInputCaretText("Hello", -1));
		Assert.equal(resolveInputCaretText(ARABIC, 5), "\u{645}\u{631}");
	}

	@DisplayName("Auto direction follows the first strong letter, and explicit directions are taken as given")
	@Test
	public runDirection() {
		Assert.true(resolveInputRightToLeftRun(ARABIC, "Auto"));
		Assert.true(resolveInputRightToLeftRun(`12 ${ARABIC} abc`, "Auto"));
		Assert.false(resolveInputRightToLeftRun(`abc ${ARABIC}`, "Auto"));
		Assert.false(resolveInputRightToLeftRun("Hello", "Auto"));
		Assert.true(resolveInputRightToLeftRun("Hello", "RightToLeft"));
		Assert.false(resolveInputRightToLeftRun(ARABIC, "LeftToRight"));
	}
}

export = InputScrollValidation;
