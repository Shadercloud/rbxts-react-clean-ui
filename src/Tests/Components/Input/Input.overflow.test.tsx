import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Input } from "../../../Components/Input/Input";
import { STUDIO_SKIP_MESSAGE, findDescendant, settleFrames, waitForGuiObject, waitForLayout, withMounted } from "../../Helpers/layout";
import { withDirection } from "../../Helpers/direction";

const AREA_WIDTH = 300;
const TOLERANCE = 1;
const ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}";
const LONG_LATIN = string.rep("The quick brown fox jumps over the lazy dog. ", 3);
const LONG_ARABIC = string.rep(`${ARABIC} `, 24);

type Layout = "ltr" | "rtl";

interface Parts {
	root: ImageLabel;
	clip: Frame;
	box: TextBox;
}

function field(value: string, scale = 1, clips?: boolean, icon?: "search") {
	return (
		<frame key="Area" BackgroundTransparency={1} Size={UDim2.fromOffset(AREA_WIDTH, 60)}>
			<uiscale key="TestScale" Scale={scale} />
			<Input name="Subject" value={value} placeholder="Name" ClipsDescendants={clips} icon={icon} />
		</frame>
	);
}

function typeText(box: TextBox, text: string) {
	box.CaptureFocus();
	waitForLayout(() => (box.IsFocused() ? true : undefined), "Timed out waiting for CaptureFocus to focus the TextBox");

	for (let index = 1; index <= text.size(); index++) {
		box.Text = text.sub(1, index);
		box.CursorPosition = index + 1;
		task.wait();
	}

	settleFrames(4);
}

function contentBox(root: ImageLabel): [number, number] {
	const padding = root.FindFirstChildWhichIsA("UIPadding");
	const width = root.AbsoluteSize.X;
	const left = padding !== undefined ? padding.PaddingLeft.Scale * width + padding.PaddingLeft.Offset * (width / AREA_WIDTH) : 0;
	const right = padding !== undefined ? padding.PaddingRight.Scale * width + padding.PaddingRight.Offset * (width / AREA_WIDTH) : 0;

	return [root.AbsolutePosition.X + left, root.AbsolutePosition.X + width - right];
}

function mount(layout: Layout, element: React.ReactElement): React.ReactElement {
	return layout === "rtl" ? withDirection("rtl", element) : element;
}

function parts(host: Instance): Parts {
	const root = waitForGuiObject<ImageLabel>(host, "Subject");
	const clip = waitForGuiObject<Frame>(root, "TextClip");
	const box = findDescendant<TextBox>(clip, "TextBox");

	waitForLayout(() => (box.TextBounds.X > 0 || box.Text === "" ? true : undefined), "Timed out waiting for the TextBox text to lay out");
	settleFrames(3);

	return { root, clip, box };
}

function textRun(box: TextBox): [number, number] {
	const width = box.TextBounds.X;
	const left = box.AbsolutePosition.X;
	const right = left + box.AbsoluteSize.X;

	if (box.TextXAlignment === Enum.TextXAlignment.Right) {
		return [right - width, right];
	}

	if (box.TextXAlignment === Enum.TextXAlignment.Center) {
		const middle = (left + right) / 2;

		return [middle - width / 2, middle + width / 2];
	}

	return [left, left + width];
}

function clipEdges(clip: Frame): [number, number] {
	return [clip.AbsolutePosition.X, clip.AbsolutePosition.X + clip.AbsoluteSize.X];
}

function describe(p: Parts): string {
	const [runLeft, runRight] = textRun(p.box);
	const [clipLeft, clipRight] = clipEdges(p.clip);

	return `text ${runLeft}..${runRight}, clip ${clipLeft}..${clipRight}, box x ${p.box.AbsolutePosition.X} w ${p.box.AbsoluteSize.X}, cursor ${p.box.CursorPosition}`;
}

function focusAtEnd(box: TextBox) {
	box.CaptureFocus();
	waitForLayout(() => (box.IsFocused() ? true : undefined), "Timed out waiting for CaptureFocus to focus the TextBox");
	box.CursorPosition = box.Text.size() + 1;
	settleFrames(4);
}

function blur(box: TextBox) {
	box.ReleaseFocus();
	waitForLayout(() => (!box.IsFocused() ? true : undefined), "Timed out waiting for ReleaseFocus to blur the TextBox");
	settleFrames(4);
}

function assertStartShown(p: Parts, rightToLeftRun: boolean, label: string) {
	const [clipLeft, clipRight] = clipEdges(p.clip);

	if (rightToLeftRun) {
		Assert.true(
			math.abs(p.box.AbsolutePosition.X + p.box.AbsoluteSize.X - clipRight) <= TOLERANCE,
			`${label}: expected the right end of the text at the field's right edge (${describe(p)})`,
		);
	} else {
		Assert.true(
			math.abs(p.box.AbsolutePosition.X - clipLeft) <= TOLERANCE,
			`${label}: expected the left end of the text at the field's left edge (${describe(p)})`,
		);
	}
}

function assertInside(x: number, p: Parts, label: string) {
	const [clipLeft, clipRight] = clipEdges(p.clip);

	Assert.true(x >= clipLeft - TOLERANCE && x <= clipRight + TOLERANCE, `${label}: expected x ${x} inside the field (${describe(p)})`);
}

@Tag("Studio")
class InputOverflow {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([["ltr"], ["rtl"]])
	@DisplayName("Unfocused long Latin text is clipped to the field's content area and shows its left end, in an rtl field too")
	@Test
	public longTextClipped(layout: Layout) {
		withMounted(400, 200, mount(layout, field(LONG_LATIN)), (mounted) => {
			const p = parts(mounted.host);

			Assert.true(p.clip.ClipsDescendants, "Expected the TextClip frame to clip by default");
			Assert.true(p.box.TextBounds.X > p.clip.AbsoluteSize.X, `Expected the long text to be wider than the field (${describe(p)})`);
			Assert.true(
				p.clip.AbsolutePosition.X >= p.root.AbsolutePosition.X
					&& p.clip.AbsolutePosition.X + p.clip.AbsoluteSize.X <= p.root.AbsolutePosition.X + p.root.AbsoluteSize.X,
				`Expected the clip area inside the field (${describe(p)})`,
			);
			Assert.true(p.root.AbsoluteSize.X <= AREA_WIDTH + TOLERANCE, `Expected the field to keep its width, got ${p.root.AbsoluteSize.X}`);
			assertStartShown(p, false, layout);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([
		["ltr", "latin", 1],
		["ltr", "latin", 1.5],
		["rtl", "latin", 1],
		["rtl", "latin", 1.5],
		["rtl", "arabic", 1],
		["rtl", "arabic", 1.5],
	])
	@DisplayName("While focused with the caret at the end the end of the text is scrolled inside the field, and blur returns to the text's logical start")
	@Test
	public caretAtEndVisible(layout: Layout, alphabet: string, scale: number) {
		const arabic = alphabet === "arabic";

		withMounted(600, 300, mount(layout, field(arabic ? LONG_ARABIC : LONG_LATIN, scale)), (mounted) => {
			const p = parts(mounted.host);

			focusAtEnd(p.box);

			const endOnLeft = arabic;
			waitForLayout(() => {
				const [runLeft, runRight] = textRun(p.box);
				const [clipLeft, clipRight] = clipEdges(p.clip);
				const x = endOnLeft ? runLeft : runRight;

				return x >= clipLeft - TOLERANCE && x <= clipRight + TOLERANCE ? true : undefined;
			}, `${layout}/${alphabet}@${scale}: timed out waiting for the text's end to scroll inside the field (${describe(p)})`);

			const [runLeft, runRight] = textRun(p.box);
			assertInside(endOnLeft ? runLeft : runRight, p, `${layout}/${alphabet}@${scale} end`);
			Assert.true(p.box.TextBounds.X > p.clip.AbsoluteSize.X, `Expected the text to still overflow (${describe(p)})`);

			blur(p.box);
			assertStartShown(p, arabic, `${layout}/${alphabet}@${scale} after blur`);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([["ltr"], ["rtl"]])
	@DisplayName("Short text keeps the TextBox at the full field width with no offset, focused or not")
	@Test
	public shortTextUnchanged(layout: Layout) {
		withMounted(400, 200, mount(layout, field("Hello")), (mounted) => {
			const p = parts(mounted.host);
			const check = (label: string) => {
				Assert.equal(p.box.Size, UDim2.fromScale(1, 0), `${label}: Size`);
				Assert.equal(p.box.Position, UDim2.fromScale(0, 0), `${label}: Position`);
				Assert.true(math.abs(p.box.AbsolutePosition.X - p.clip.AbsolutePosition.X) <= TOLERANCE, `${label}: x (${describe(p)})`);
				Assert.true(math.abs(p.box.AbsoluteSize.X - p.clip.AbsoluteSize.X) <= TOLERANCE, `${label}: width (${describe(p)})`);
			};

			check("unfocused");
			focusAtEnd(p.box);
			check("focused");
			blur(p.box);
			check("blurred");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([
		["ltr", 1],
		["ltr", 1.5],
		["rtl", 1],
		["rtl", 1.5],
	])
	@DisplayName("With an icon, typing long text keeps TextClip inside the padded content box beside the icon and the field width unchanged")
	@Test
	public iconTypingStaysInside(layout: Layout, scale: number) {
		withMounted(600, 300, mount(layout, field("", scale, undefined, "search")), (mounted) => {
			const p = parts(mounted.host);
			const icon = findDescendant<GuiObject>(p.root, "InputIcon");
			const emptyX = p.root.AbsolutePosition.X;
			const emptyWidth = p.root.AbsoluteSize.X;
			const label = `${layout}@${scale}`;

			const check = (stage: string) => {
				const [contentLeft, contentRight] = contentBox(p.root);
				const [clipLeft, clipRight] = clipEdges(p.clip);
				const iconLeft = icon.AbsolutePosition.X;
				const iconRight = iconLeft + icon.AbsoluteSize.X;
				const where = `${label} ${stage}: content ${contentLeft}..${contentRight}, icon ${iconLeft}..${iconRight}, ${describe(p)}`;

				Assert.true(clipLeft >= contentLeft - TOLERANCE && clipRight <= contentRight + TOLERANCE, `Expected TextClip inside the padded content box (${where})`);
				Assert.true(
					layout === "rtl" ? clipRight <= iconLeft + TOLERANCE : clipLeft >= iconRight - TOLERANCE,
					`Expected TextClip not to overlap the icon (${where})`,
				);
				Assert.true(math.abs(p.root.AbsoluteSize.X - emptyWidth) <= TOLERANCE, `Expected the field width to stay ${emptyWidth} (${where})`);
				Assert.true(math.abs(p.root.AbsolutePosition.X - emptyX) <= TOLERANCE, `Expected the field not to move (${where})`);
			};

			check("empty");
			typeText(p.box, string.rep("abcdefghij ", 6));
			Assert.true(p.box.TextBounds.X > p.clip.AbsoluteSize.X, `Expected the typed text to overflow (${describe(p)})`);
			check("typed");
			blur(p.box);
			check("blurred");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([
		["ltr", 1],
		["ltr", 1.5],
		["rtl", 1],
		["rtl", 1.5],
	])
	@DisplayName("With an icon the field, icon, flex item, clip and TextBox rects match the expected geometry empty, short, long, typed and blurred")
	@Test
	public iconGeometry(layout: Layout, scale: number) {
		const label = `${layout}@${scale}`;

		const check = (p: Parts, stage: string, mode: "fit" | "start" | "end") => {
			const icon = findDescendant<GuiObject>(p.root, "InputIcon");
			const flex = p.clip.Parent as GuiObject;
			const list = p.root.FindFirstChildWhichIsA("UIListLayout")!;
			const gap = list.Padding.Offset * scale;
			const [contentLeft, contentRight] = contentBox(p.root);
			const iconLeft = icon.AbsolutePosition.X;
			const iconRight = iconLeft + icon.AbsoluteSize.X;
			const [clipLeft, clipRight] = clipEdges(p.clip);
			const boxLeft = p.box.AbsolutePosition.X;
			const boxRight = boxLeft + p.box.AbsoluteSize.X;
			const where = `${label} ${stage}: root ${p.root.AbsolutePosition.X}+${p.root.AbsoluteSize.X}, content ${contentLeft}..${contentRight}, icon ${iconLeft}..${iconRight}, gap ${gap}, flex ${flex.AbsolutePosition.X}+${flex.AbsoluteSize.X}, ${describe(p)}`;
			const near = (actual: number, expected: number, what: string) =>
				Assert.true(math.abs(actual - expected) <= TOLERANCE, `${what}: expected ${expected}, got ${actual} (${where})`);

			near(p.root.AbsoluteSize.X, AREA_WIDTH * scale, "root width");
			near(icon.AbsoluteSize.X, 20 * scale, "icon width");

			if (layout === "rtl") {
				near(iconRight, contentRight, "icon right");
				near(clipLeft, contentLeft, "clip left");
				near(clipRight, iconLeft - gap, "clip right");
			} else {
				near(iconLeft, contentLeft, "icon left");
				near(clipLeft, iconRight + gap, "clip left");
				near(clipRight, contentRight, "clip right");
			}

			near(flex.AbsolutePosition.X, p.clip.AbsolutePosition.X, "flex x");
			near(flex.AbsoluteSize.X, p.clip.AbsoluteSize.X, "flex width");
			near(p.box.AbsolutePosition.Y, p.clip.AbsolutePosition.Y, "box y");
			near(p.box.AbsoluteSize.Y, p.clip.AbsoluteSize.Y, "box height");

			if (mode === "fit") {
				near(boxLeft, clipLeft, "box left");
				near(boxRight, clipRight, "box right");
			} else {
				Assert.true(
					p.box.AbsoluteSize.X >= p.box.TextBounds.X - TOLERANCE && p.box.AbsoluteSize.X <= p.box.TextBounds.X + 2 * scale + TOLERANCE,
					`box width should be the text width plus the caret margin (${where})`,
				);

				if (mode === "start") {
					near(boxLeft, clipLeft, "box left at start");
				} else {
					near(boxRight, clipRight, "box right at end");
				}
			}
		};

		withMounted(600, 300, mount(layout, field("", scale, undefined, "search")), (mounted) => {
			const p = parts(mounted.host);

			check(p, "empty", "fit");
			typeText(p.box, "Hello");
			check(p, "short typed", "fit");
			blur(p.box);
			check(p, "short blurred", "fit");
			typeText(p.box, string.rep("abcdefghij ", 6));
			check(p, "long typed", "end");
			blur(p.box);
			check(p, "long blurred", "start");
		});

		withMounted(600, 300, mount(layout, field(LONG_LATIN, scale, undefined, "search")), (mounted) => {
			const p = parts(mounted.host);

			check(p, "long mounted", "start");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([["ltr"], ["rtl"]])
	@DisplayName("ClipsDescendants false keeps long text unclipped and unscrolled even with the caret at the end")
	@Test
	public optOut(layout: Layout) {
		withMounted(400, 200, mount(layout, field(LONG_LATIN, 1, false)), (mounted) => {
			const p = parts(mounted.host);

			Assert.false(p.clip.ClipsDescendants, "Expected the TextClip frame not to clip");
			Assert.false(p.box.ClipsDescendants, "Expected the TextBox not to clip");

			focusAtEnd(p.box);
			Assert.equal(p.box.Size, UDim2.fromScale(1, 0), "Expected the TextBox to stay at the field width");
			Assert.equal(p.box.Position, UDim2.fromScale(0, 0), "Expected no scroll offset");
			blur(p.box);
		});
	}
}

export = InputOverflow;
