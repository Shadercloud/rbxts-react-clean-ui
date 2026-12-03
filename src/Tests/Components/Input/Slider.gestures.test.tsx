import React from "@rbxts/react";
import { Assert, Decorators, DisplayName, Runtime, Tag, Test } from "@rbxts/lunit";

import { Slider, SliderProps } from "../../../Components/Input/Slider";
import { SliderInputContext } from "../../../Components/Input/Slider.drag";
import { assertNear, withDirection } from "../../Helpers/direction";
import { fireHostEvent } from "../../Helpers/fiber";
import { MountedElement, STUDIO_SKIP_MESSAGE, rect, waitForGuiObject, withMounted } from "../../Helpers/layout";
import { hostHandler } from "../../Helpers/press";

const { Each, Skip } = Decorators;

class InputSignal {
	private listeners = new Set<(input: InputObject, processed: boolean) => void>();

	public Connect(listener: (input: InputObject, processed: boolean) => void) {
		this.listeners.add(listener);
		return { Disconnect: () => this.listeners.delete(listener) };
	}

	public fire(input: InputObject) {
		for (const listener of this.listeners) listener(input, false);
		task.wait();
	}
}

function point(track: GuiObject, percent: number) {
	const bounds = rect(track);
	return new Vector3(bounds.left + (bounds.width * percent) / 100, bounds.centerY, 0);
}

function pointer(kind: Enum.UserInputType, position: Vector3) {
	const fields = {
		UserInputType: kind,
		Position: position,
		UserInputState: Enum.UserInputState.Begin as Enum.UserInputState,
	};
	return {
		input: fields as unknown as InputObject,
		move: (position: Vector3) => {
			fields.Position = position;
			fields.UserInputState = Enum.UserInputState.Change;
		},
		end: () => {
			fields.UserInputState = Enum.UserInputState.End;
		},
	};
}

function sliderFixture(props: Partial<SliderProps> = {}, rtl = false) {
	const signals = { InputChanged: new InputSignal(), InputEnded: new InputSignal() };
	const dragged = new Array<number | Vector2>();
	const committed = new Array<number | Vector2>();
	const render = (enabled = true) => {
		const slider = (
			<SliderInputContext.Provider value={signals}>
				<Slider
					max-value={100}
					step={1}
					{...props}
					Interactable={enabled}
					onDragged={(value) => dragged.push(value)}
					onChanged={(value) => committed.push(value)}
				/>
			</SliderInputContext.Provider>
		);
		return rtl ? withDirection("rtl", slider) : slider;
	};
	return { signals, dragged, committed, render };
}

function begin(mounted: MountedElement, name: string, input: InputObject) {
	fireHostEvent(mounted, waitForGuiObject<GuiObject>(mounted.host, name), "InputBegan", input);
}

@Tag("Studio")
class SliderGestures {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName(
		"Another finger can press the opposite handle, move and lift without stealing or committing a range drag",
	)
	@Test
	public ownsFinger() {
		const { signals, dragged, committed, render } = sliderFixture({ range: true, value: new Vector2(20, 80) });
		withMounted(400, 100, render(), (mounted) => {
			const track = waitForGuiObject<Frame>(mounted.host, "HandleContainer");
			const first = pointer(Enum.UserInputType.Touch, point(track, 20));
			const second = pointer(Enum.UserInputType.Touch, point(track, 80));
			begin(mounted, "Handle-0", first.input);
			begin(mounted, "Handle-1", second.input);
			second.move(point(track, 95));
			signals.InputChanged.fire(second.input);
			second.end();
			signals.InputEnded.fire(second.input);
			Assert.deepEqual(dragged, [new Vector2(20, 80)]);
			Assert.equal(committed.size(), 0);
			assertNear(
				waitForGuiObject<Frame>(mounted.host, "Handle-0").Position.X.Scale,
				0.2,
				0.001,
				"lower handle after another touch",
			);

			first.move(point(track, 40));
			signals.InputChanged.fire(first.input);
			first.end();
			signals.InputEnded.fire(first.input);
			signals.InputEnded.fire(first.input);
			Assert.deepEqual(dragged, [new Vector2(20, 80), new Vector2(40, 80)]);
			Assert.deepEqual(committed, [new Vector2(40, 80)]);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Mouse movement drives a button-one drag until release even if a finger moves and lifts")
	@Test
	public mouseDrag() {
		const { signals, dragged, committed, render } = sliderFixture();
		withMounted(400, 100, render(), (mounted) => {
			const track = waitForGuiObject<Frame>(mounted.host, "HandleContainer");
			begin(mounted, "Handle-0", pointer(Enum.UserInputType.MouseButton1, point(track, 0)).input);
			const finger = pointer(Enum.UserInputType.Touch, point(track, 80));
			signals.InputChanged.fire(finger.input);
			finger.end();
			signals.InputEnded.fire(finger.input);
			const movement = pointer(Enum.UserInputType.MouseMovement, point(track, 45));
			signals.InputChanged.fire(movement.input);
			const release = pointer(Enum.UserInputType.MouseButton1, point(track, 50));
			release.end();
			signals.InputEnded.fire(release.input);
			signals.InputChanged.fire(movement.input);
			Assert.deepEqual(dragged, [0, 45]);
			Assert.deepEqual(committed, [50]);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([[false], [true]])
	@DisplayName(
		"An extended track press seeks the nearest range handle and commits its mirrored or left-to-right value",
	)
	@Test
	public seekNearest(rtl: boolean) {
		const { signals, dragged, committed, render } = sliderFixture(
			{
				range: true,
				value: new Vector2(20, 80),
				tapToSeek: true,
				trackPressHeight: 60,
				height: 18,
			},
			rtl,
		);
		withMounted(400, 100, render(), (mounted) => {
			const track = waitForGuiObject<Frame>(mounted.host, "HandleContainer");
			const hit = waitForGuiObject<GuiObject>(mounted.host, "TrackPress");
			Assert.equal(hit.AbsoluteSize.Y, 60);
			Assert.equal(waitForGuiObject<Frame>(mounted.host, "Slider").AbsoluteSize.Y, 18);
			const contact = pointer(Enum.UserInputType.Touch, point(track, 70).add(new Vector3(0, 20, 0)));
			fireHostEvent(mounted, hit, "InputBegan", contact.input);
			const expected = rtl ? new Vector2(30, 80) : new Vector2(20, 70);
			Assert.deepEqual(dragged, [expected]);
			Assert.equal(committed.size(), 0);
			contact.end();
			signals.InputEnded.fire(contact.input);
			Assert.deepEqual(committed, [expected]);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With track seeking off, pressing and releasing the bar leaves the value alone")
	@Test
	public trackOff() {
		const { signals, dragged, committed, render } = sliderFixture({ value: 25, trackPressHeight: 60 });
		withMounted(400, 100, render(), (mounted) => {
			const track = waitForGuiObject<Frame>(mounted.host, "HandleContainer");
			const contact = pointer(Enum.UserInputType.Touch, point(track, 75));
			Assert.undefined(mounted.host.FindFirstChild("TrackPress", true));
			for (const name of ["Bar", "HandleContainer", "Slider"]) {
				const part = waitForGuiObject<Frame>(mounted.host, name);
				if (hostHandler(mounted, part, "InputBegan") !== undefined)
					fireHostEvent(mounted, part, "InputBegan", contact.input);
			}
			contact.end();
			signals.InputEnded.fire(contact.input);
			Assert.equal(dragged.size(), 0);
			Assert.equal(committed.size(), 0);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([["disable"], ["unmount"]])
	@DisplayName("Disabling or removing a slider abandons its held touch without committing")
	@Test
	public cancelsDrag(reason: string) {
		const { signals, dragged, committed, render } = sliderFixture();
		withMounted(400, 100, render(), (mounted) => {
			const track = waitForGuiObject<Frame>(mounted.host, "HandleContainer");
			const first = pointer(Enum.UserInputType.Touch, point(track, 0));
			begin(mounted, "Handle-0", first.input);
			first.move(point(track, 75));
			mounted.update(reason === "disable" ? render(false) : <frame />);
			if (reason === "disable") mounted.update(render(true));
			signals.InputChanged.fire(first.input);
			first.end();
			signals.InputEnded.fire(first.input);
			Assert.deepEqual(dragged, [0]);
			Assert.equal(committed.size(), 0);
		});
	}
}

export = SliderGestures;
