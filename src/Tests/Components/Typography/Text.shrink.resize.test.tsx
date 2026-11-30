import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Text } from "../../../Components/Typography/Text";
import {
	STUDIO_SKIP_MESSAGE,
	rect,
	settleFrames,
	waitForDescendant,
	waitForGuiObject,
	waitForLayout,
	withMounted,
} from "../../Helpers/layout";

const TITLE = "SHRINK THIS TITLE";
const WIDE_SLOT = 600;
const SCALE_EPSILON = 0.01;
const WIDTH_EPSILON = 1;
const SETTLE_FRAMES = 20;
const QUIET_FRAMES = 10;
const MAX_SCALE_WRITES_PER_RESIZE = 8;
const MAX_SIZE_CHANGES_PER_RESIZE = 16;
const MIN_FILL = 0.7;

const LABEL_NAMES = ["Short", "Long", "Spaced"];
const SLOT_PREFIXES = ["Fixed", "Auto"];

const RESIZE_STEPS: [number, number][] = [
	[140, 180],
	[90, 120],
	[220, 260],
	[110, 150],
];

const FOLLOW_STEPS = [120, 70, 100, WIDE_SLOT];

interface LabelSpy {
	name: string;
	root: GuiObject;
	scale: UIScale;
	natural: number;
	scaleWrites: number;
	sizeChanges: number;
	connections: RBXScriptConnection[];
}

function slotTexts(prefix: string) {
	return (
		<>
			<Text name={`${prefix}Short`} text="Profile" TextWrap={false} shrinkToFit={true} LayoutOrder={1} />
			<Text
				name={`${prefix}Long`}
				text="Inventory and equipment overview"
				TextWrap={false}
				shrinkToFit={true}
				LayoutOrder={2}
			/>
			<Text
				name={`${prefix}Spaced`}
				text="SETTINGS AND OPTIONS"
				TextWrap={false}
				letterSpacing={2}
				shrinkToFit={true}
				LayoutOrder={3}
			/>
		</>
	);
}

function resizeApp(slot: number, cap: number) {
	return (
		<frame key="Board" Size={UDim2.fromScale(1, 1)} BackgroundTransparency={1}>
			<frame key="FixedSlot" Size={UDim2.fromOffset(slot, 120)} BackgroundTransparency={1}>
				<uilistlayout key="FixedList" SortOrder={Enum.SortOrder.LayoutOrder} />
				{slotTexts("Fixed")}
			</frame>
			<frame
				key="AutoSlot"
				Position={UDim2.fromOffset(0, 140)}
				Size={UDim2.fromOffset(cap, 0)}
				AutomaticSize={Enum.AutomaticSize.Y}
				BackgroundTransparency={1}
			>
				<uilistlayout key="AutoList" SortOrder={Enum.SortOrder.LayoutOrder} />
				{slotTexts("Auto")}
			</frame>
		</frame>
	);
}

function followApp(slot: number, spaced: boolean, showText = true) {
	return (
		<frame key="Slot" Size={UDim2.fromOffset(slot, 40)} BackgroundTransparency={1}>
			{showText && (
				<Text text={TITLE} TextWrap={false} letterSpacing={spaced ? 2 : undefined} shrinkToFit={true} />
			)}
		</frame>
	);
}

function signalsDeferred(): boolean {
	const event = new Instance("BindableEvent");
	let fired = false;
	event.Event.Connect(() => {
		fired = true;
	});
	event.Fire();
	const deferred = !fired;
	event.Destroy();
	return deferred;
}

function signalMode(): string {
	return signalsDeferred() ? "Deferred" : "Immediate";
}

function shrinkScaleIn(root: Instance): UIScale {
	return waitForDescendant<UIScale>(root, "ShrinkScale", () => true);
}

function spyOn(host: Instance, name: string): LabelSpy {
	const root = waitForGuiObject<GuiObject>(host, name);
	const spy: LabelSpy = {
		name,
		root,
		scale: shrinkScaleIn(root),
		natural: 0,
		scaleWrites: 0,
		sizeChanges: 0,
		connections: [],
	};

	spy.connections.push(
		spy.scale.GetPropertyChangedSignal("Scale").Connect(() => {
			spy.scaleWrites += 1;
		}),
	);
	spy.connections.push(
		root.GetPropertyChangedSignal("AbsoluteSize").Connect(() => {
			spy.sizeChanges += 1;
		}),
	);

	return spy;
}

function resetSpies(spies: LabelSpy[]) {
	for (const spy of spies) {
		spy.scaleWrites = 0;
		spy.sizeChanges = 0;
	}
}

function watchReentrancy(messages: string[]): RBXScriptConnection {
	return game.GetService("LogService").MessageOut.Connect((message) => {
		if (message.find("re-entrancy", 1, true)[0] !== undefined) messages.push(message);
	});
}

function limitFor(spy: LabelSpy, slot: number, cap: number): number {
	return spy.name.sub(1, 5) === "Fixed" ? slot : cap;
}

function parentWidthOf(spy: LabelSpy): number {
	const parent = spy.root.Parent;
	return parent !== undefined && parent.IsA("GuiObject") ? parent.AbsoluteSize.X : -1;
}

function spacedFor(kind: string): boolean {
	return kind === "spaced";
}

@Tag("Studio")
class TextShrinkResize {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Resizing fixed and auto-sized parents of several shrinking texts settles in bounded work that fits each width")
	@Test
	public boundedResizeWork() {
		const mode = signalMode();
		const messages: string[] = [];
		const spies: LabelSpy[] = [];
		let logConnection: RBXScriptConnection | undefined;

		withMounted(WIDE_SLOT, 300, resizeApp(WIDE_SLOT, WIDE_SLOT), (mounted) => {
			try {
				logConnection = watchReentrancy(messages);

				for (const prefix of SLOT_PREFIXES) {
					for (const label of LABEL_NAMES) spies.push(spyOn(mounted.host, `${prefix}${label}`));
				}

				settleFrames(SETTLE_FRAMES);

				for (const spy of spies) {
					Assert.true(
						math.abs(spy.scale.Scale - 1) <= 0.001,
						`${spy.name}: expected scale 1 in a ${WIDE_SLOT}px parent, got ${spy.scale.Scale}`,
					);
					spy.natural = rect(spy.root).width;
				}

				for (const [slot, cap] of RESIZE_STEPS) {
					resetSpies(spies);
					mounted.update(resizeApp(slot, cap));
					settleFrames(SETTLE_FRAMES);

					for (const spy of spies) {
						Assert.true(
							spy.scaleWrites <= MAX_SCALE_WRITES_PER_RESIZE,
							`${spy.name} (${mode} signals): resizing to ${slot}/${cap}px wrote ShrinkScale ${spy.scaleWrites} times, expected at most ${MAX_SCALE_WRITES_PER_RESIZE}`,
						);
						Assert.true(
							spy.sizeChanges <= MAX_SIZE_CHANGES_PER_RESIZE,
							`${spy.name} (${mode} signals): resizing to ${slot}/${cap}px fired AbsoluteSize ${spy.sizeChanges} times, expected at most ${MAX_SIZE_CHANGES_PER_RESIZE}`,
						);
					}

					resetSpies(spies);
					settleFrames(QUIET_FRAMES);

					for (const spy of spies) {
						Assert.equal(
							spy.scaleWrites + spy.sizeChanges,
							0,
							`${spy.name} (${mode} signals): expected no ShrinkScale writes or AbsoluteSize changes once settled at ${slot}/${cap}px, got ${spy.scaleWrites} writes and ${spy.sizeChanges} size changes`,
						);

						const limit = limitFor(spy, slot, cap);
						const width = rect(spy.root).width;
						const target = math.min(spy.natural, limit);

						Assert.true(
							width <= limit + WIDTH_EPSILON,
							`${spy.name}: expected the visual width ${width} to fit within ${limit}px (scale ${spy.scale.Scale}, parent width ${parentWidthOf(spy)})`,
						);
						Assert.true(
							width >= target * MIN_FILL,
							`${spy.name}: expected the visual width ${width} to fill at least ${MIN_FILL * 100}% of ${target}px, the scale ${spy.scale.Scale} collapsed`,
						);
					}
				}
			} finally {
				logConnection?.Disconnect();
				for (const spy of spies) {
					for (const connection of spy.connections) connection.Disconnect();
				}
			}
		});

		Assert.equal(
			messages.size(),
			0,
			`Expected no re-entrancy warnings under ${mode} signals, got ${messages.size()}: ${messages[0] ?? ""}`,
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Narrowing the slot shrinks the scale further and widening it grows the scale back, fitting at every width")
	@Each([["spaced"], ["plain"]])
	@Test
	public followsResizes(kind: string) {
		const spaced = spacedFor(kind);

		withMounted(800, 200, followApp(WIDE_SLOT, spaced), (mounted) => {
			const root = waitForGuiObject<GuiObject>(mounted.host, "Text");
			const scale = shrinkScaleIn(root);
			settleFrames(5);

			let previous = scale.Scale;
			let previousSlot = WIDE_SLOT;
			Assert.true(math.abs(previous - 1) <= 0.001, `Expected scale 1 in the ${WIDE_SLOT}px slot, got ${previous}`);

			for (const slot of FOLLOW_STEPS) {
				const narrower = slot < previousSlot;
				const before = previous;
				mounted.update(followApp(slot, spaced));

				previous = waitForLayout(
					() => {
						const value = scale.Scale;
						const fits = rect(root).width <= slot + WIDTH_EPSILON;
						const moved = narrower ? value < before - SCALE_EPSILON : value > before + SCALE_EPSILON;
						return fits && moved ? value : undefined;
					},
					`Timed out waiting for ${kind} text to ${narrower ? "shrink" : "grow"} from scale ${before} and fit ${slot}px (scale ${scale.Scale}, width ${rect(root).width})`,
				);
				settleFrames(3);

				const settled = scale.Scale;
				Assert.true(settled <= 1, `Expected the scale never to exceed 1, got ${settled}`);
				Assert.true(
					rect(root).width <= slot + WIDTH_EPSILON,
					`Expected ${kind} text ${rect(root).width}px to still fit ${slot}px after settling`,
				);
				previous = settled;
				previousSlot = slot;
			}

			Assert.true(math.abs(previous - 1) <= 0.001, `Expected the scale back at 1 in the ${WIDE_SLOT}px slot, got ${previous}`);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("After the text is removed, resizing its old slot logs no errors or re-entrancy warnings")
	@Each([["spaced"], ["plain"]])
	@Test
	public quietAfterRemoval(kind: string) {
		const spaced = spacedFor(kind);
		const messages: string[] = [];
		let connection: RBXScriptConnection | undefined;

		withMounted(400, 200, followApp(60, spaced), (mounted) => {
			const root = waitForGuiObject<GuiObject>(mounted.host, "Text");
			waitForLayout(
				() => (shrinkScaleIn(root).Scale < 1 - SCALE_EPSILON ? true : undefined),
				`Timed out waiting for ${kind} text to shrink into 60px`,
			);
			settleFrames(3);

			try {
				connection = game.GetService("LogService").MessageOut.Connect((message, messageType) => {
					if (messageType === Enum.MessageType.MessageError || message.find("re-entrancy", 1, true)[0] !== undefined)
						messages.push(message);
				});

				mounted.update(followApp(60, spaced, false));
				settleFrames(2);
				Assert.undefined(mounted.host.FindFirstChild("Text", true), "Expected the Text to be removed from the slot");

				for (const slot of [40, 120, 80]) {
					mounted.update(followApp(slot, spaced, false));
					settleFrames(3);
				}
			} finally {
				connection?.Disconnect();
			}
		});

		Assert.equal(
			messages.size(),
			0,
			`Expected no errors or re-entrancy warnings after removing ${kind} text, got ${messages.size()}: ${messages[0] ?? ""}`,
		);
	}
}

export = TextShrinkResize;
