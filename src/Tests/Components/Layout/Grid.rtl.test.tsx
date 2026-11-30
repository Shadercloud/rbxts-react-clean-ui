import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Grid } from "../../../Components/Layout/Grid";
import {
	STUDIO_SKIP_MESSAGE,
	MountedElement,
	assertAlignedLeft,
	assertAlignedRight,
	waitForDescendant,
	withMounted,
} from "../../Helpers/layout";
import {
	assertLeftOf,
	assertLtrUnchanged,
	assertOrderedLeftToRight,
	assertOrderedRightToLeft,
	guiNamed,
	withDirection,
} from "../../Helpers/direction";

const WIDTH = 300;
const HEIGHT = 400;
const NAMES = ["Cell1", "Cell2", "Cell3", "Cell4", "Cell5"];

function grid(mirror?: boolean) {
	return (
		<Grid cols={3} mirror={mirror}>
			{NAMES.map((name) => (
				<frame key={name} BackgroundTransparency={1} Size={new UDim2(1, 0, 0, 30)} />
			))}
		</Grid>
	);
}

function waitForLock(mounted: MountedElement): UIGridLayout {
	return waitForDescendant<UIGridLayout>(mounted.host, "GridLayout", (layout) => layout.FillDirectionMaxCells === 3);
}

function cells(root: Instance): GuiObject[] {
	return NAMES.map((name) => guiNamed(root, name));
}

function cellOf(content: GuiObject): GuiObject {
	return content.Parent as GuiObject;
}

@Tag("Studio")
class GridRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the locked grid is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: WIDTH,
			height: HEIGHT,
			build: (mirror) => grid(mirror),
			ready: (mounted) => waitForLock(mounted),
			settle: 15,
			verify: (host) => {
				const layout = waitForDescendant<UIGridLayout>(host, "GridLayout", () => true);
				const orders = cells(host).map((content) => cellOf(content).LayoutOrder);

				Assert.equal(layout.StartCorner, Enum.StartCorner.TopLeft);
				Assert.equal(layout.HorizontalAlignment, Enum.HorizontalAlignment.Left);
				Assert.equal(orders.join(","), "0,1,2,3,4", "cell LayoutOrder is the 0-based index");
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the grid starts at the top right corner and each row reads right to left")
	@Test
	public startsTopRight() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", grid()), (mounted) => {
			const layout = waitForLock(mounted);
			const gridFrame = guiNamed(mounted.host, "Grid");
			const [c1, c2, c3, c4] = cells(mounted.host);

			Assert.equal(layout.StartCorner, Enum.StartCorner.TopRight);
			Assert.equal(layout.HorizontalAlignment, Enum.HorizontalAlignment.Right);
			assertAlignedRight(cellOf(c1), gridFrame, 1, "Cell1 in the top-right cell");
			assertOrderedRightToLeft([c1, c2, c3], "first row");
			Assert.true(c4.AbsolutePosition.Y > c1.AbsolutePosition.Y, "rows still go top to bottom");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a short last row hugs the right edge")
	@Test
	public shortRowHugsRight() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", grid()), (mounted) => {
			waitForLock(mounted);
			const gridFrame = guiNamed(mounted.host, "Grid");
			const [c1, , , c4, c5] = cells(mounted.host);

			assertAlignedRight(cellOf(c4), gridFrame, 1, "Cell4 starts the last row at the right edge");
			assertLeftOf(c5, c4, "Cell5 left of Cell4");
			Assert.true(math.abs(c4.AbsolutePosition.X - c1.AbsolutePosition.X) <= 1, "Cell4 sits under Cell1");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off under rtl the grid fills from the top left again")
	@Test
	public mirrorOffReverts() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", grid(false)), (mounted) => {
			const layout = waitForLock(mounted);
			const gridFrame = guiNamed(mounted.host, "Grid");
			const [c1, c2, c3] = cells(mounted.host);

			Assert.equal(layout.StartCorner, Enum.StartCorner.TopLeft);
			assertAlignedLeft(cellOf(c1), gridFrame, 1, "Cell1 in the top-left cell");
			assertOrderedLeftToRight([c1, c2, c3], "first row");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A nested ltr provider inside an rtl root fills the grid from the top left")
	@Test
	public nestedLtrRestores() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", grid())), (mounted) => {
			waitForLock(mounted);
			const [c1, c2, c3] = cells(mounted.host);

			assertOrderedLeftToRight([c1, c2, c3], "first row");
		});
	}
}

export = GridRightToLeft;
