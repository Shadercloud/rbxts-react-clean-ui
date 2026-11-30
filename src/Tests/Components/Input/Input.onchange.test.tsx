import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Input, InputProps } from "../../../Components/Input/Input";
import {
	MountedElement,
	STUDIO_SKIP_MESSAGE,
	findDescendant,
	settleFrames,
	waitForGuiObject,
	waitForLayout,
	withMounted,
} from "../../Helpers/layout";

const HOST_WIDTH = 400;
const HOST_HEIGHT = 200;
const WATCH_FRAMES = 10;

interface Recorder {
	changes: string[];
	onChange: (value: string) => void;
}

function recorder(): Recorder {
	const result: Recorder = {
		changes: [],
		onChange: (value) => {
			result.changes.push(value);
		},
	};

	return result;
}

function input(changes: Recorder, props: Partial<InputProps> & { value: string }) {
	return <Input {...props} onChange={changes.onChange} />;
}

function waitForTextBox(mounted: MountedElement): TextBox {
	return findDescendant<TextBox>(waitForGuiObject<ImageLabel>(mounted.host, "Input"), "TextBox");
}

function focus(textBox: TextBox) {
	textBox.CaptureFocus();
	waitForLayout(() => (textBox.IsFocused() ? true : undefined), "Timed out waiting for CaptureFocus to focus the TextBox");
	settleFrames(2);
}

function blur(textBox: TextBox) {
	textBox.ReleaseFocus();
	waitForLayout(() => (!textBox.IsFocused() ? true : undefined), "Timed out waiting for ReleaseFocus to blur the TextBox");
}

function waitForText(textBox: TextBox, expected: string, message: string) {
	waitForLayout(() => (textBox.Text === expected ? true : undefined), `${message} (Text="${textBox.Text}")`);
}

function formatChanges(changes: Recorder): string {
	return `[${changes.changes.map((change) => `"${change}"`).join(", ")}]`;
}

function assertChanges(changes: Recorder, expected: string[], label: string) {
	const actual = formatChanges(changes);
	const wanted = `[${expected.map((change) => `"${change}"`).join(", ")}]`;

	Assert.equal(actual, wanted, `${label}: expected onChange calls ${wanted}, got ${actual}`);
}

@Tag("Studio")
class InputOnChangeValidation {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Mounting an uncontrolled or controlled Input shows its value without calling onChange")
	@Test
	public noChangeOnMount() {
		for (const controlled of [false, true]) {
			const changes = recorder();

			withMounted(HOST_WIDTH, HOST_HEIGHT, input(changes, { value: "hello", controlled }), (mounted) => {
				const textBox = waitForTextBox(mounted);
				settleFrames(WATCH_FRAMES);

				Assert.equal(textBox.Text, "hello", `controlled=${controlled}: expected the mount value in the TextBox`);
				assertChanges(changes, [], `controlled=${controlled} mount`);
			});
		}
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Controlled value updates while unfocused reach the TextBox without calling onChange")
	@Test
	public noChangeOnUpdate() {
		const changes = recorder();

		withMounted(HOST_WIDTH, HOST_HEIGHT, input(changes, { value: "1", controlled: true }), (mounted) => {
			const textBox = waitForTextBox(mounted);
			settleFrames(WATCH_FRAMES);

			mounted.update(input(changes, { value: "2", controlled: true }));
			waitForText(textBox, "2", "Expected the TextBox to follow the new value");
			settleFrames(WATCH_FRAMES);

			mounted.update(input(changes, { value: "", controlled: true }));
			waitForText(textBox, "", "Expected the TextBox to follow an emptied value");
			settleFrames(WATCH_FRAMES);

			assertChanges(changes, [], "Controlled updates");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Each edit typed into the focused TextBox calls onChange once, and blurring adds no echo")
	@Test
	public typedEditsReport() {
		const changes = recorder();

		withMounted(HOST_WIDTH, HOST_HEIGHT, input(changes, { value: "" }), (mounted) => {
			const textBox = waitForTextBox(mounted);
			settleFrames(WATCH_FRAMES);
			focus(textBox);

			textBox.Text = "a";
			settleFrames(3);
			textBox.Text = "ab";
			settleFrames(3);

			blur(textBox);
			settleFrames(WATCH_FRAMES);

			Assert.equal(textBox.Text, "ab", "Expected the typed text to stay after the blur");
			assertChanges(changes, ["a", "ab"], "Typed edits");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A rejected keystroke under Number validation reverts the box and adds no onChange call")
	@Test
	public rejectedNoReport() {
		const changes = recorder();

		withMounted(HOST_WIDTH, HOST_HEIGHT, input(changes, { value: "", validation: "Number" }), (mounted) => {
			const textBox = waitForTextBox(mounted);
			settleFrames(WATCH_FRAMES);
			focus(textBox);

			textBox.Text = "12";
			settleFrames(3);
			textBox.Text = "12a";
			waitForText(textBox, "12", "Expected the rejected keystroke to revert to the last valid text");
			settleFrames(WATCH_FRAMES);

			textBox.Text = "123";
			settleFrames(3);

			assertChanges(changes, ["12", "123"], "Rejected keystroke");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A Number value above max is clamped on blur and onChange gets the clamped text exactly once")
	@Test
	public clampReportsOnce() {
		const changes = recorder();

		withMounted(HOST_WIDTH, HOST_HEIGHT, input(changes, { value: "", validation: "Number", max: 10 }), (mounted) => {
			const textBox = waitForTextBox(mounted);
			settleFrames(WATCH_FRAMES);
			focus(textBox);

			textBox.Text = "50";
			settleFrames(3);

			blur(textBox);
			waitForText(textBox, "10", "Expected the blur to clamp the text to max");
			settleFrames(WATCH_FRAMES);

			assertChanges(changes, ["50", "10"], "Clamp on blur");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A controlled value that fails Number validation is replaced by the last valid text, which is reported")
	@Test
	public invalidValueReverts() {
		const changes = recorder();

		withMounted(HOST_WIDTH, HOST_HEIGHT, input(changes, { value: "1", controlled: true, validation: "Number" }), (mounted) => {
			const textBox = waitForTextBox(mounted);
			settleFrames(WATCH_FRAMES);

			mounted.update(input(changes, { value: "abc", controlled: true, validation: "Number" }));
			settleFrames(WATCH_FRAMES);

			Assert.equal(textBox.Text, "1", "Expected the invalid controlled value to be rejected");
			assertChanges(changes, ["1"], "Invalid controlled value");
		});
	}
}

export = InputOnChangeValidation;
