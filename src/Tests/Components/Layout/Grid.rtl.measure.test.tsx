import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Grid } from "../../../Components/Layout/Grid";
import { CleanUiProvider } from "../../../Providers/app.provider";
import { Direction } from "../../../Interfaces/semantics";
import { DefaultTheme } from "../../../Theme";
import { STUDIO_SKIP_MESSAGE, mountInScreenGui, settleFrames, waitForDescendant } from "../../Helpers/layout";
import { assertSnapshotsEqual, snapshotTree } from "../../Helpers/direction";

const WIDTH = 360;
const HEIGHT = 600;
const CELL_HEIGHT = 30;
const PASS_BUDGET_FRAMES = 240;
const LOCK_SETTLE_FRAMES = 5;
const QUIET_FRAMES = 30;
const TOLERANCE = 1;

interface CellPlace {
	name: string;
	left: number;
	right: number;
	top: number;
	centerX: number;
}

interface PassCapture {
	layoutName: string;
	layoutClass: string;
	startCorner?: Enum.StartCorner;
	horizontalAlignment: Enum.HorizontalAlignment;
	verticalAlignment: Enum.VerticalAlignment;
	gridLeft: number;
	gridRight: number;
	cells: CellPlace[];
}

interface PassResult {
	measure?: PassCapture;
	locked?: PassCapture;
}

function cellNames(count: number): string[] {
	const names: string[] = [];
	for (let index = 1; index <= count; index++) names.push(`Cell${index}`);
	return names;
}

function fixture(direction: Direction, cols: number, count: number) {
	return (
		<CleanUiProvider theme={DefaultTheme} toasts={false} direction={direction}>
			<frame
				key="AutoParent"
				BackgroundTransparency={1}
				Size={UDim2.fromScale(1, 0)}
				AutomaticSize={Enum.AutomaticSize.Y}
			>
				<Grid cols={cols}>
					{cellNames(count).map((name) => (
						<frame key={name} BackgroundTransparency={1} Size={new UDim2(1, 0, 0, CELL_HEIGHT)} />
					))}
				</Grid>
			</frame>
		</CleanUiProvider>
	);
}

function gridLayoutOf(gridFrame: Instance): UIGridStyleLayout | undefined {
	return gridFrame.FindFirstChildWhichIsA("UIGridStyleLayout");
}

function readStartCorner(layout: UIGridStyleLayout): Enum.StartCorner | undefined {
	const [ok, value] = pcall(() => (layout as UIGridLayout).StartCorner);
	return ok ? value : undefined;
}

function capturePass(gridFrame: GuiObject, layout: UIGridStyleLayout, count: number): PassCapture | undefined {
	const cells: CellPlace[] = [];

	for (const name of cellNames(count)) {
		const content = gridFrame.FindFirstChild(name, true);
		if (content === undefined) return undefined;

		const cell = content.Parent;
		if (cell === undefined || !cell.IsA("GuiObject") || cell.AbsoluteSize.Y <= 0) return undefined;

		cells.push({
			name,
			left: cell.AbsolutePosition.X,
			right: cell.AbsolutePosition.X + cell.AbsoluteSize.X,
			top: cell.AbsolutePosition.Y,
			centerX: cell.AbsolutePosition.X + cell.AbsoluteSize.X / 2,
		});
	}

	return {
		layoutName: layout.Name,
		layoutClass: layout.ClassName,
		startCorner: readStartCorner(layout),
		horizontalAlignment: layout.HorizontalAlignment,
		verticalAlignment: layout.VerticalAlignment,
		gridLeft: gridFrame.AbsolutePosition.X,
		gridRight: gridFrame.AbsolutePosition.X + gridFrame.AbsoluteSize.X,
		cells,
	};
}

function capturePasses(direction: Direction, cols: number, count: number): PassResult {
	const mounted = mountInScreenGui(WIDTH, HEIGHT, <frame key="Empty" BackgroundTransparency={1} />);
	const result: PassResult = {};

	try {
		mounted.update(fixture(direction, cols, count));

		for (let frame = 0; frame < PASS_BUDGET_FRAMES; frame++) {
			const gridFrame = mounted.host.FindFirstChild("Grid", true);

			if (gridFrame !== undefined && gridFrame.IsA("GuiObject")) {
				const measureLayout = gridFrame.FindFirstChild("GridMeasureLayout") as UIGridStyleLayout | undefined;
				if (measureLayout !== undefined) {
					const capture = capturePass(gridFrame, measureLayout, count);
					if (capture !== undefined) result.measure = capture;
				}

				const lockLayout = gridFrame.FindFirstChild("GridLayout") as UIGridLayout | undefined;
				if (lockLayout !== undefined && lockLayout.FillDirectionMaxCells === cols) {
					settleFrames(LOCK_SETTLE_FRAMES);

					const settledLayout = gridLayoutOf(gridFrame);
					if (settledLayout !== undefined) result.locked = capturePass(gridFrame, settledLayout, count);
					break;
				}
			}

			task.wait();
		}
	} finally {
		mounted.unmount();
	}

	return result;
}

function describeCells(pass: PassCapture): string {
	return pass.cells
		.map((cell) => string.format("%s(%.0f,%.0f)", cell.name, cell.left, cell.top))
		.join(" ");
}

function assertReadingOrder(pass: PassCapture, cols: number, direction: Direction, label: string) {
	const cells = pass.cells;
	const layout = `${label} via ${pass.layoutName}:${pass.layoutClass} [${describeCells(pass)}]`;

	if (direction === "rtl") {
		Assert.true(
			math.abs(cells[0].right - pass.gridRight) <= TOLERANCE,
			`${layout}: expected ${cells[0].name} in the top-right cell (right edge ${cells[0].right} vs grid ${pass.gridRight})`,
		);
	} else {
		Assert.true(
			math.abs(cells[0].left - pass.gridLeft) <= TOLERANCE,
			`${layout}: expected ${cells[0].name} in the top-left cell (left edge ${cells[0].left} vs grid ${pass.gridLeft})`,
		);
	}

	for (let index = 1; index < cells.size(); index++) {
		const previous = cells[index - 1];
		const current = cells[index];

		if (index % cols === 0) {
			Assert.true(
				current.top > previous.top + TOLERANCE,
				`${layout}: expected ${current.name} to start a row below ${previous.name}`,
			);
		} else {
			Assert.true(
				math.abs(current.top - previous.top) <= TOLERANCE,
				`${layout}: expected ${current.name} on the same row as ${previous.name}`,
			);

			const inOrder =
				direction === "rtl"
					? current.centerX < previous.centerX - 0.5
					: current.centerX > previous.centerX + 0.5;
			Assert.true(
				inOrder,
				`${layout}: expected ${current.name} ${direction === "rtl" ? "left" : "right"} of ${previous.name}`,
			);
		}
	}
}

function assertStartCorner(pass: PassCapture, direction: Direction, label: string) {
	const layout = `${label} via ${pass.layoutName}:${pass.layoutClass}`;
	const rtl = direction === "rtl";

	if (pass.startCorner !== undefined) {
		Assert.equal(
			pass.startCorner,
			rtl ? Enum.StartCorner.TopRight : Enum.StartCorner.TopLeft,
			`${layout}: StartCorner`,
		);
	} else {
		Assert.equal(
			pass.horizontalAlignment,
			rtl ? Enum.HorizontalAlignment.Right : Enum.HorizontalAlignment.Left,
			`${layout}: HorizontalAlignment of a layout without a StartCorner`,
		);
		Assert.equal(
			pass.verticalAlignment,
			Enum.VerticalAlignment.Top,
			`${layout}: VerticalAlignment of a layout without a StartCorner`,
		);
	}
}

function waitForSettledLock(host: Instance, cols: number): GuiObject {
	waitForDescendant<UIGridLayout>(
		host,
		"GridLayout",
		(layout) => layout.FillDirectionMaxCells === cols,
		`Timed out waiting for the Grid to lock with cols=${cols}`,
	);
	settleFrames(QUIET_FRAMES);

	const gridFrame = host.FindFirstChild("Grid", true);
	Assert.notUndefined(gridFrame, "Expected to find the Grid's root frame");
	return gridFrame as GuiObject;
}

function layoutSnapshot(host: Instance): Map<string, string> {
	const gridFrame = host.FindFirstChild("Grid", true);
	Assert.notUndefined(gridFrame, "Expected to find the Grid's root frame");

	const layout = gridLayoutOf(gridFrame!);
	Assert.notUndefined(layout, "Expected the Grid to render a layout object");
	return snapshotTree(layout!, { geometry: false });
}

@Tag("Studio")
class GridRightToLeftMeasure {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("In a content-sized parent the measure pass and the lock place cells in the same reading order")
	@Each([
		["rtl", 1, 4],
		["rtl", 2, 4],
		["rtl", 3, 5],
		["ltr", 1, 4],
		["ltr", 3, 5],
	])
	@Test
	public passesAgree(direction: Direction, cols: number, count: number) {
		const result = capturePasses(direction, cols, count);
		const label = `${direction} cols=${cols} cells=${count}`;

		Assert.notUndefined(result.measure, `${label}: never observed a laid-out measure pass before the lock`);
		Assert.notUndefined(result.locked, `${label}: the grid never locked`);

		assertStartCorner(result.measure!, direction, `${label} measure pass`);
		assertStartCorner(result.locked!, direction, `${label} locked pass`);
		assertReadingOrder(result.measure!, cols, direction, `${label} measure pass`);
		assertReadingOrder(result.locked!, cols, direction, `${label} locked pass`);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Switching direction on a locked grid re-measures and settles like a fresh mount in the new direction")
	@Each([
		["rtl", "ltr"],
		["ltr", "rtl"],
	])
	@Test
	public switchMatchesFresh(from: Direction, to: Direction) {
		const cols = 3;
		const count = 5;
		const label = `${from} -> ${to}`;

		const fresh = mountInScreenGui(WIDTH, HEIGHT, fixture(to, cols, count));
		let freshFirst = new Map<string, string>();
		let freshSettled = new Map<string, string>();
		try {
			freshFirst = layoutSnapshot(fresh.host);
			freshSettled = snapshotTree(waitForSettledLock(fresh.host, cols));
		} finally {
			fresh.unmount();
		}

		const switched = mountInScreenGui(WIDTH, HEIGHT, fixture(from, cols, count));
		const added: string[] = [];
		let connection: RBXScriptConnection | undefined;
		try {
			waitForSettledLock(switched.host, cols);

			connection = switched.host.DescendantAdded.Connect((descendant) => {
				if (descendant.IsA("UIGridStyleLayout")) added.push(descendant.Name);
			});

			switched.update(fixture(to, cols, count));
			const switchedFirst = layoutSnapshot(switched.host);
			const switchedSettled = snapshotTree(waitForSettledLock(switched.host, cols));

			assertSnapshotsEqual(freshFirst, switchedFirst, `${label} layout object one frame after the switch`);
			Assert.true(
				added.includes("GridMeasureLayout"),
				`${label}: a fresh mount starts with a GridMeasureLayout but the switched grid never re-measured (layouts added: ${added.size() > 0 ? added.join(", ") : "none"})`,
			);
			assertSnapshotsEqual(freshSettled, switchedSettled, `${label} settled grid`);
		} finally {
			connection?.Disconnect();
			switched.unmount();
		}
	}
}

export = GridRightToLeftMeasure;
