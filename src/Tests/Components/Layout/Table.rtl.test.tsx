import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Table } from "../../../Components/Layout/Table";
import { STUDIO_SKIP_MESSAGE, settleFrames, withMounted } from "../../Helpers/layout";
import {
	assertLtrUnchanged,
	assertOrderedLeftToRight,
	assertOrderedRightToLeft,
	guiNamed,
	withDirection,
} from "../../Helpers/direction";

const WIDTH = 600;
const HEIGHT = 300;
const HEADS = ["Name", "Role", "Level"];

function tableFixture(mirror?: boolean) {
	return (
		<Table mirror={mirror}>
			<Table.Header>
				<Table.Row>
					{HEADS.map((text) => (
						<Table.Head text={text} />
					))}
				</Table.Row>
			</Table.Header>
			<Table.Body>
				<Table.Row>
					<Table.Cell text="Ada" />
					<Table.Cell text="Pilot" />
					<Table.Cell text="7" />
				</Table.Row>
			</Table.Body>
		</Table>
	);
}

function labelWithText(root: Instance, text: string): TextLabel {
	for (const descendant of root.GetDescendants()) {
		if (descendant.IsA("TextLabel") && descendant.Text === text && descendant.AbsoluteSize.X > 0) return descendant;
	}

	return Assert.fail(`Expected a laid-out TextLabel reading "${text}" under ${root.GetFullName()}`);
}

function heads(host: Instance): GuiObject[] {
	return HEADS.map((text) => labelWithText(host, text));
}

function containerOf(label: Instance): GuiObject {
	let current: Instance | undefined = label;

	while (current !== undefined && current.Name !== "TableHead" && current.Name !== "TableCell") {
		current = current.Parent;
	}

	return current as GuiObject;
}

function ready(host: Instance) {
	guiNamed(host, "TableBody");
	labelWithText(host, "Level");
	settleFrames(5);
}

@Tag("Studio")
class TableRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the table is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: WIDTH,
			height: HEIGHT,
			build: (mirror) => tableFixture(mirror),
			ready: (mounted) => ready(mounted.host),
			settle: 10,
			verify: (host) => {
				const name = containerOf(labelWithText(host, "Name"));
				const layout = name.FindFirstChild("TableCellLayout") as UIListLayout;

				Assert.equal(name.LayoutOrder, 0, "cell container LayoutOrder stays unset");
				Assert.equal(layout.HorizontalAlignment, Enum.HorizontalAlignment.Left);
				assertOrderedLeftToRight(heads(host), "ltr columns");
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl column 1 is rightmost in both the header and the body, and cells align to the right")
	@Test
	public columnsReversed() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", tableFixture()), (mounted) => {
			ready(mounted.host);
			const headLabels = heads(mounted.host);
			const cellLabels = ["Ada", "Pilot", "7"].map((text) => labelWithText(mounted.host, text));
			const containers = headLabels.map(containerOf);

			assertOrderedRightToLeft(headLabels, "header");
			assertOrderedRightToLeft(cellLabels, "body");
			Assert.equal(containers[0].LayoutOrder, 0);
			Assert.equal(containers[1].LayoutOrder, -1);
			Assert.equal(containers[2].LayoutOrder, -2);
			Assert.equal((containers[0].FindFirstChild("TableCellLayout") as UIListLayout).HorizontalAlignment, Enum.HorizontalAlignment.Right);
			Assert.true(
				math.abs(cellLabels[0].AbsolutePosition.X - headLabels[0].AbsolutePosition.X) <= containers[0].AbsoluteSize.X,
				"Ada stays under the Name column",
			);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, column 1 stays leftmost")
	@Test
	public mirrorOffReverts() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", tableFixture(false)), (mounted) => {
			ready(mounted.host);
			assertOrderedLeftToRight(heads(mounted.host), "mirror off");
		});

		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", tableFixture())), (mounted) => {
			ready(mounted.host);
			assertOrderedLeftToRight(heads(mounted.host), "nested ltr");
		});
	}
}

export = TableRightToLeft;
