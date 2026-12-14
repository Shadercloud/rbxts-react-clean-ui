import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { STUDIO_SKIP_MESSAGE, settleFrames, withMounted } from "../../Helpers/layout";
import { guiNamed } from "../../Helpers/direction";
import {
	CELL_NAMES,
	HOST_HEIGHT,
	MAX_ORDER_WRITES,
	MOUNT_WIDTH,
	QUIET_FRAMES,
	RESIZE_WIDTHS,
	SETTLE_FRAMES,
	cells,
	layoutOrders,
	stackApp,
	walkWidths,
} from "../../Helpers/mirror";

interface StackWatch {
	writes: Map<string, number>;
	messages: string[];
	reset: () => void;
	stop: () => void;
}

function emptyApp() {
	return <frame key="Empty" BackgroundTransparency={1} Size={UDim2.fromOffset(10, 10)} />;
}

function signalMode(): string {
	const event = new Instance("BindableEvent");
	let fired = false;
	event.Event.Connect(() => {
		fired = true;
	});
	event.Fire();
	event.Destroy();
	return fired ? "Immediate" : "Deferred";
}

function watchStack(host: Instance): StackWatch {
	const writes = new Map<string, number>();
	const messages: string[] = [];
	const connections: RBXScriptConnection[] = [];
	const watched = new Set<Instance>();

	const attach = (instance: Instance) => {
		if (!instance.IsA("GuiObject") || watched.has(instance) || !CELL_NAMES.includes(instance.Name)) return;

		watched.add(instance);
		connections.push(
			instance.GetPropertyChangedSignal("LayoutOrder").Connect(() => {
				writes.set(instance.Name, (writes.get(instance.Name) ?? 0) + 1);
			}),
		);
	};

	for (const descendant of host.GetDescendants()) attach(descendant);
	connections.push(host.DescendantAdded.Connect(attach));
	connections.push(
		game.GetService("LogService").MessageOut.Connect((message) => {
			if (message.find("re-entrancy", 1, true)[0] !== undefined) messages.push(message);
		}),
	);

	return {
		writes,
		messages,
		reset: () => writes.clear(),
		stop: () => {
			for (const connection of connections) connection.Disconnect();
		},
	};
}

function totalWrites(watch: StackWatch): number {
	let total = 0;
	for (const [, count] of watch.writes) total += count;
	return total;
}

function describeWrites(watch: StackWatch): string {
	return CELL_NAMES.map((name) => `${name}=${watch.writes.get(name) ?? 0}`).join(", ");
}

function assertNoStorm(watch: StackWatch, label: string) {
	Assert.equal(
		watch.messages.size(),
		0,
		`${label}: expected no re-entrancy warnings, got ${watch.messages.size()} (LayoutOrder writes ${describeWrites(watch)}): ${watch.messages[0] ?? ""}`,
	);

	for (const name of CELL_NAMES) {
		const count = watch.writes.get(name) ?? 0;
		Assert.true(
			count <= MAX_ORDER_WRITES,
			`${label}: LayoutOrder of ${name} was rewritten ${count} times, expected at most ${MAX_ORDER_WRITES} (${describeWrites(watch)})`,
		);
	}
}

@Tag("Studio")
class LayoutMirrorReentrancy {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Mounting an rtl wrapping stack with uneven children measures its lines without a re-entrancy storm")
	@Each([["fixed"], ["auto"]])
	@Test
	public quietMount(shape: string) {
		const mode = signalMode();

		withMounted(MOUNT_WIDTH, HOST_HEIGHT, emptyApp(), (mounted) => {
			const watch = watchStack(mounted.host);

			try {
				mounted.update(stackApp("rtl", shape));
				guiNamed(mounted.host, "F");
				settleFrames(SETTLE_FRAMES);

				assertNoStorm(watch, `mounting the ${shape} stack (${mode} signals)`);
			} finally {
				watch.stop();
			}
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Resizing the host of an rtl wrapping stack re-measures in bounded work and logs no re-entrancy warning")
	@Each([["fixed"], ["auto"]])
	@Test
	public quietResize(shape: string) {
		const mode = signalMode();

		withMounted(MOUNT_WIDTH, HOST_HEIGHT, stackApp("rtl", shape), (mounted) => {
			guiNamed(mounted.host, "F");
			settleFrames(SETTLE_FRAMES);

			const watch = watchStack(mounted.host);

			try {
				for (const width of RESIZE_WIDTHS) {
					watch.reset();
					mounted.resize(width, HOST_HEIGHT);
					settleFrames(SETTLE_FRAMES);

					assertNoStorm(watch, `resizing the ${shape} stack to ${width}px (${mode} signals)`);

					watch.reset();
					settleFrames(QUIET_FRAMES);

					Assert.equal(
						totalWrites(watch),
						0,
						`the ${shape} stack kept rewriting LayoutOrder once settled at ${width}px (${mode} signals): ${describeWrites(watch)}`,
					);
				}
			} finally {
				watch.stop();
			}
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("An ltr wrapping stack never touches LayoutOrder on mount or resize")
	@Test
	public ltrNeverReorders() {
		withMounted(MOUNT_WIDTH, HOST_HEIGHT, emptyApp(), (mounted) => {
			const watch = watchStack(mounted.host);

			try {
				mounted.update(stackApp("ltr", "auto"));
				guiNamed(mounted.host, "F");
				settleFrames(SETTLE_FRAMES);

				walkWidths(mounted, SETTLE_FRAMES, (width) => {
					Assert.equal(totalWrites(watch), 0, `LayoutOrder writes under ltr at ${width}px: ${describeWrites(watch)}`);
					Assert.equal(watch.messages.size(), 0, `re-entrancy warnings under ltr at ${width}px: ${watch.messages[0] ?? ""}`);
				});

				for (const cell of cells(mounted.host)) {
					Assert.equal(cell.LayoutOrder, 0, `${cell.Name} keeps the engine default LayoutOrder under ltr`);
				}
			} finally {
				watch.stop();
			}
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("An rtl stack that does not wrap keeps its mounted orders through every resize without probing")
	@Each([["fixed"], ["auto"]])
	@Test
	public singleLineNeverProbes(shape: string) {
		withMounted(MOUNT_WIDTH, HOST_HEIGHT, stackApp("rtl", shape, false), (mounted) => {
			guiNamed(mounted.host, "F");
			settleFrames(SETTLE_FRAMES);

			const orders = layoutOrders(mounted.host);
			const watch = watchStack(mounted.host);

			try {
				Assert.equal(orders, "A=0|B=-1|C=-2|D=-3|E=-4|F=-5", "single-line rtl orders after mount");

				walkWidths(mounted, SETTLE_FRAMES, (width) => {
					Assert.equal(totalWrites(watch), 0, `LayoutOrder writes in the single-line stack at ${width}px: ${describeWrites(watch)}`);
					Assert.equal(watch.messages.size(), 0, `re-entrancy warnings at ${width}px: ${watch.messages[0] ?? ""}`);
					Assert.equal(layoutOrders(mounted.host), orders, `single-line orders at ${width}px`);
				});
			} finally {
				watch.stop();
			}
		});
	}
}

export = LayoutMirrorReentrancy;
