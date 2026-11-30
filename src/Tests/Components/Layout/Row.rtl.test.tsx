import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Row } from "../../../Components/Layout/Row";
import { Column } from "../../../Components/Layout/Column";
import { STUDIO_SKIP_MESSAGE, assertAlignedLeft, assertAlignedRight, findDescendant, withMounted } from "../../Helpers/layout";
import {
	assertLtrUnchanged,
	assertOrderedLeftToRight,
	assertOrderedRightToLeft,
	guiNamed,
	withDirection,
} from "../../Helpers/direction";

const WIDTH = 600;
const HEIGHT = 300;

function column(name: string, span: number) {
	return (
		<Column name={name} span={span}>
			<frame key={`${name}Content`} BackgroundTransparency={1} Size={new UDim2(1, 0, 0, 40)} />
		</Column>
	);
}

function row(mirror?: boolean, span = 3) {
	return (
		<Row mirror={mirror}>
			{column("First", span)}
			{column("Second", span)}
			{column("Third", span)}
		</Row>
	);
}

function columns(root: Instance): GuiObject[] {
	return ["First", "Second", "Third"].map((name) => guiNamed(root, name));
}

@Tag("Studio")
class RowRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the row is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: WIDTH,
			height: HEIGHT,
			build: (mirror) => row(mirror),
			ready: (mounted) => guiNamed(mounted.host, "Third"),
			verify: (host) => {
				Assert.equal(findDescendant<UIListLayout>(host, "RowLayout").HorizontalAlignment, Enum.HorizontalAlignment.Left);
				for (const item of columns(host)) Assert.equal(item.LayoutOrder, 0, `${item.Name} LayoutOrder`);
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the first column is rightmost and a row short of 12 spans hugs the right edge")
	@Test
	public columnsFromRight() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row()), (mounted) => {
			const rowFrame = guiNamed(mounted.host, "Row");
			const [first, second, third] = columns(mounted.host);

			assertOrderedRightToLeft([first, second, third], "rtl columns");
			assertAlignedRight(first, rowFrame, 1, "first column at the right edge");
			Assert.equal(findDescendant<UIListLayout>(mounted.host, "RowLayout").HorizontalAlignment, Enum.HorizontalAlignment.Right);
			Assert.equal(first.LayoutOrder, 0);
			Assert.equal(second.LayoutOrder, -1);
			Assert.equal(third.LayoutOrder, -2);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl columns that wrap start each line from the right and lines still go downwards")
	@Test
	public wrapsFromRight() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row(undefined, 6)), (mounted) => {
			const rowFrame = guiNamed(mounted.host, "Row");
			const [first, second, third] = columns(mounted.host);

			Assert.true(
				first.AbsolutePosition.Y <= second.AbsolutePosition.Y && first.AbsolutePosition.Y < third.AbsolutePosition.Y,
				`the first column must be on the top line (First y=${first.AbsolutePosition.Y}, Second y=${second.AbsolutePosition.Y}, Third y=${third.AbsolutePosition.Y})`,
			);
			assertAlignedRight(first, rowFrame, 1, "the top line starts at the right edge");
			assertOrderedRightToLeft([first, second], "top line");
			assertAlignedRight(third, rowFrame, 1, "the wrapped line starts at the right edge");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off under rtl columns run left to right from the left edge")
	@Test
	public mirrorOffReverts() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row(false)), (mounted) => {
			const rowFrame = guiNamed(mounted.host, "Row");
			const [first, second, third] = columns(mounted.host);

			assertOrderedLeftToRight([first, second, third], "mirror off");
			assertAlignedLeft(first, rowFrame, 1, "first column at the left edge");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A nested ltr provider inside an rtl root lays columns out left to right")
	@Test
	public nestedLtrRestores() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", row())), (mounted) => {
			assertOrderedLeftToRight(columns(mounted.host), "nested ltr");
		});
	}
}

export = RowRightToLeft;
