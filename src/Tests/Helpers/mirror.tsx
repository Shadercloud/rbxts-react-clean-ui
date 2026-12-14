import React from "@rbxts/react";
import { Assert } from "@rbxts/lunit";

import { HStack } from "../../Components/Layout/HStack";
import type { Direction } from "../../Interfaces/semantics";
import { MountedElement, settleFrames, withMounted } from "./layout";
import { guiNamed, withDirection } from "./direction";

export const HOST_HEIGHT = 600;
export const MOUNT_WIDTH = 300;
export const RESIZE_WIDTHS = [400, 200, 500, 250, 300];
export const SETTLE_FRAMES = 20;
export const WALK_FRAMES = 8;
export const QUIET_FRAMES = 10;
export const DRIFT_FRAMES = 5;
export const MAX_ORDER_WRITES = 16;

export const CELLS: [string, number, number][] = [
	["A", 100, 20],
	["B", 100, 60],
	["C", 200, 60],
	["D", 200, 20],
	["E", 100, 40],
	["F", 150, 20],
];

export const UNIFORM_CELLS: [string, number, number][] = [
	["A", 100, 20],
	["B", 100, 60],
	["C", 100, 60],
	["D", 100, 20],
	["E", 100, 40],
	["F", 100, 20],
];

export const CELL_NAMES = CELLS.map(([name]) => name);

export function stackApp(direction: Direction, shape: string, wraps = true, sizes = CELLS) {
	const auto = shape === "auto";

	return withDirection(
		direction,
		<frame
			key="Stack"
			BackgroundTransparency={1}
			Size={new UDim2(1, 0, 0, auto ? 0 : 400)}
			AutomaticSize={auto ? Enum.AutomaticSize.Y : Enum.AutomaticSize.None}
		>
			<HStack Wraps={wraps} Padding={new UDim(0, 0)}>
				{sizes.map(([name, width, height]) => (
					<frame key={name} BackgroundTransparency={1} Size={UDim2.fromOffset(width, height)} />
				))}
			</HStack>
		</frame>,
	);
}

export function cells(host: Instance): GuiObject[] {
	return CELL_NAMES.map((name) => guiNamed(host, name));
}

export function lineTops(host: Instance): number[] {
	const origin = guiNamed(host, "Stack").AbsolutePosition.Y;
	return cells(host).map((cell) => math.round(cell.AbsolutePosition.Y - origin));
}

export function describeTops(tops: number[]): string {
	return CELL_NAMES.map((name, index) => `${name}=${tops[index]}`).join("|");
}

export function mirroredOrders(tops: number[]): string {
	const count = tops.size();
	const starts = [0];

	for (let index = 1; index < count; index++) {
		if (tops[index] !== tops[index - 1]) starts.push(index);
	}

	const firstFinish = starts.size() > 1 ? starts[1] - 1 : count - 1;

	return CELL_NAMES.map((name, index) => {
		let start = 0;
		let finish = count - 1;

		for (const lineStart of starts) {
			if (lineStart <= index) {
				start = lineStart;
			} else {
				finish = lineStart - 1;
				break;
			}
		}

		return `${name}=${start + finish - index - firstFinish}`;
	}).join("|");
}

export function layoutOrders(host: Instance): string {
	return cells(host)
		.map((cell) => `${cell.Name}=${cell.LayoutOrder}`)
		.join("|");
}

export function walkWidths(mounted: MountedElement, frames: number, visit: (width: number) => void) {
	visit(MOUNT_WIDTH);

	for (const width of RESIZE_WIDTHS) {
		mounted.resize(width, HOST_HEIGHT);
		settleFrames(frames);
		visit(width);
	}
}

export function ltrLineTops(shape: string, sizes: [string, number, number][]): number[][] {
	const tops: number[][] = [];

	withMounted(MOUNT_WIDTH, HOST_HEIGHT, stackApp("ltr", shape, true, sizes), (mounted) => {
		guiNamed(mounted.host, "F");
		settleFrames(WALK_FRAMES);
		walkWidths(mounted, WALK_FRAMES, () => tops.push(lineTops(mounted.host)));
	});

	return tops;
}

export function assertSettled(mounted: MountedElement, width: number, orders: string, tops: string) {
	settleFrames(DRIFT_FRAMES);

	Assert.equal(layoutOrders(mounted.host), orders, `LayoutOrder values drifted once settled at ${width}px`);
	Assert.equal(describeTops(lineTops(mounted.host)), tops, `line tops drifted once settled at ${width}px`);
}
