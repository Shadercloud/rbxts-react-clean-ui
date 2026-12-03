import React from "@rbxts/react";
import { Assert, Decorators, DisplayName, Runtime, Tag, Test } from "@rbxts/lunit";
import { UserInputService } from "@rbxts/services";

import { Input } from "../../../Components/Input/Input";
import { fireHostEvent } from "../../Helpers/fiber";
import {
	MountedElement,
	STUDIO_SKIP_MESSAGE,
	findDescendant,
	rect,
	settleFrames,
	waitForGuiObject,
	waitForLayout,
	withMounted,
} from "../../Helpers/layout";
import { hostHandler } from "../../Helpers/press";

const { Skip, Each } = Decorators;

function field(mode = "editable") {
	return (
		<scrollingframe key="Scroller" Size={UDim2.fromScale(1, 1)} CanvasSize={UDim2.fromOffset(0, 600)}>
			<Input
				value="Field text"
				spacing="xl"
				Position={UDim2.fromOffset(0, 60)}
				disabled={mode === "disabled"}
				TextEditable={mode !== "readOnly"}
			/>
		</scrollingframe>
	);
}

function paddingPoint(root: GuiObject, box: TextBox) {
	const bounds = rect(root);
	const content = rect(box);
	const point = new Vector2(bounds.centerX, bounds.top + 2);
	Assert.true(point.Y < content.top, "Expected the contact to lie in the padding above the text");
	return point;
}

function touchPreferred() {
	return UserInputService.PreferredInput === Enum.PreferredInput.Touch;
}

function dispatch(mounted: MountedElement, surface: GuiObject, event: string, ...args: unknown[]) {
	if (hostHandler(mounted, surface, event) !== undefined) fireHostEvent(mounted, surface, event, ...args);
}

@Tag("Studio")
class InputGestures {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([["touch"], ["mouse"]])
	@DisplayName("A tap or click above the text in the field padding focuses the TextBox")
	@Test
	public paddingFocus(kind: string) {
		withMounted(320, 200, field(), (mounted) => {
			const root = waitForGuiObject<ImageLabel>(mounted.host, "Input");
			const box = waitForGuiObject<TextBox>(root, "TextBox");
			const point = paddingPoint(root, box);
			if (kind === "mouse") {
				fireHostEvent(mounted, root, "InputBegan", {
					UserInputType: Enum.UserInputType.MouseButton1,
					Position: new Vector3(point.X, point.Y, 0),
				});
			} else {
				fireHostEvent(mounted, root, "TouchTap", [point]);
			}
			waitForLayout(() => box.IsFocused() || undefined, "Expected a padding press to focus the field");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([["disabled"], ["readOnly"]])
	@DisplayName("A disabled or read-only field ignores both touch and mouse presses on its padding")
	@Test
	public ignoresPadding(mode: string) {
		withMounted(320, 200, field(mode), (mounted) => {
			const root = waitForGuiObject<ImageLabel>(mounted.host, "Input");
			const box = waitForGuiObject<TextBox>(root, "TextBox");
			const point = paddingPoint(root, box);
			dispatch(mounted, root, "TouchTap", [point]);
			dispatch(mounted, root, "InputBegan", {
				UserInputType: Enum.UserInputType.MouseButton1,
				Position: new Vector3(point.X, point.Y, 0),
			});
			settleFrames(2);
			Assert.false(box.IsFocused());
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([["padding"], ["text"]])
	@DisplayName("Input leaves the TextBox unfocused when a pan begins on its padding or text inside a scroller")
	@Test
	public panWithoutFocus(origin: string) {
		withMounted(320, 200, field(), (mounted) => {
			const scroller = waitForGuiObject<ScrollingFrame>(mounted.host, "Scroller");
			const root = waitForGuiObject<ImageLabel>(scroller, "Input");
			const box = waitForGuiObject<TextBox>(root, "TextBox");
			const surface = origin === "text" ? findDescendant<GuiObject>(root, "TextPress") : root;
			const text = rect(box);
			const point = origin === "text" ? new Vector2(text.centerX, text.centerY) : paddingPoint(root, box);
			if (surface !== root) {
				Assert.equal(surface.Visible, touchPreferred());
				Assert.notUndefined(hostHandler(mounted, surface, "TouchTap"));
				surface.Visible = true;
				settleFrames(2);
				const hit = rect(surface);
				Assert.true(
					hit.left < point.X && point.X < hit.right && hit.top < point.Y && point.Y < hit.bottom,
					"Expected the touch target to cover the TextBox at the pan origin",
				);
				Assert.true(surface.ZIndex > box.ZIndex, "Expected the touch target to receive input above the text");
			}
			const touch = {
				Position: new Vector3(point.X, point.Y, 0),
				UserInputState: Enum.UserInputState.Begin as Enum.UserInputState,
				UserInputType: Enum.UserInputType.Touch,
			};
			dispatch(mounted, surface, "InputBegan", touch);
			if (surface !== root) dispatch(mounted, root, "InputBegan", touch);
			Assert.false(box.IsFocused(), "Touch-down must leave focus available to the scroller");
			touch.Position = touch.Position.sub(new Vector3(0, 40, 0));
			touch.UserInputState = Enum.UserInputState.Change;
			dispatch(mounted, surface, "InputChanged", touch);
			if (surface !== root) dispatch(mounted, root, "InputChanged", touch);
			touch.UserInputState = Enum.UserInputState.End;
			dispatch(mounted, surface, "InputEnded", touch);
			if (surface !== root) dispatch(mounted, root, "InputEnded", touch);
			settleFrames(2);
			Assert.false(box.IsFocused());
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A mouse click on the text focuses through the root only when touch is the preferred input")
	@Test
	public mouseOnText() {
		withMounted(320, 200, field(), (mounted) => {
			const root = waitForGuiObject<ImageLabel>(mounted.host, "Input");
			const box = waitForGuiObject<TextBox>(root, "TextBox");
			const text = rect(box);
			const expected = touchPreferred();
			Assert.equal(findDescendant<GuiObject>(root, "TextPress").Visible, expected);
			fireHostEvent(mounted, root, "InputBegan", {
				UserInputType: Enum.UserInputType.MouseButton1,
				Position: new Vector3(text.centerX, text.centerY, 0),
			});
			if (expected) {
				waitForLayout(() => box.IsFocused() || undefined, "Expected a touch-preferred click on the text to focus");
				return;
			}
			settleFrames(2);
			Assert.false(box.IsFocused(), "Expected the root to leave a text click to the TextBox");
			const point = paddingPoint(root, box);
			fireHostEvent(mounted, root, "InputBegan", {
				UserInputType: Enum.UserInputType.MouseButton1,
				Position: new Vector3(point.X, point.Y, 0),
			});
			waitForLayout(() => box.IsFocused() || undefined, "Expected the same root handler to focus from the padding");
		});
	}
}

export = InputGestures;
