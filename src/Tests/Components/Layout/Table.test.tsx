import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Table } from "../../../Components/Layout/Table";
import { Text } from "../../../Components/Typography/Text";
import {
	STUDIO_SKIP_MESSAGE,
	assertAllDescendantsContained,
	assertContained,
	assertSizeApprox,
	assertStackedVertically,
	findDescendant,
	waitForGuiObject,
	waitForLayout,
	withMounted,
} from "../../Helpers/layout";

const COLUMN_COUNT = 3;
const BODY_ROW_COUNT = 2;
const LONG_SENTENCE = "This is a long sentence that would happily wrap onto several lines if it were allowed to";

type WrapFlag = "unset" | "true" | "false";

function wrapValue(flag: WrapFlag): boolean | undefined {
	return flag === "unset" ? undefined : flag === "true";
}

function cellTextTable(cellText: React.ReactElement, headText?: React.ReactElement) {
	return (
		<Table>
			<Table.Header>
				<Table.Row>
					<Table.Head>{headText ?? <Text name="HeadText" text="Head" />}</Table.Head>
				</Table.Row>
			</Table.Header>
			<Table.Body>
				<Table.Row>
					<Table.Cell>{cellText}</Table.Cell>
				</Table.Row>
			</Table.Body>
		</Table>
	);
}

function waitForLabel(host: Instance, name: string): TextLabel {
	return waitForGuiObject<TextLabel>(host, name);
}

function assertSingleLine(label: TextLabel, context: string) {
	const bounds = waitForLayout(
		() => (label.TextBounds.Y > 0 && label.TextBounds.Y === label.TextBounds.Y ? label.TextBounds : undefined),
		`${context}: timed out waiting for ${label.GetFullName()} to measure its text`,
	);
	Assert.true(
		bounds.Y < label.TextSize * 1.5,
		`${context}: expected a single line, got TextBounds.Y=${bounds.Y} at TextSize=${label.TextSize}`,
	);
}

function tableFixture(width?: number) {
	return (
		<Table width={width}>
			<Table.Header>
				<Table.Row>
					<Table.Head text="Name" />
					<Table.Head text="Role" />
					<Table.Head text="Score" />
				</Table.Row>
			</Table.Header>
			<Table.Body>
				<Table.Row>
					<Table.Cell text="Alice" />
					<Table.Cell text="Engineer" />
					<Table.Cell text="92" />
				</Table.Row>
				<Table.Row>
					<Table.Cell text="Bob" />
					<Table.Cell text="Designer" />
					<Table.Cell text="88" />
				</Table.Row>
			</Table.Body>
		</Table>
	);
}

function getCells(root: Instance): GuiObject[] {
	const cells: GuiObject[] = [];
	for (const descendant of root.GetDescendants()) {
		if (descendant.IsA("GuiObject") && (descendant.Name === "TableHead" || descendant.Name === "TableCell")) {
			cells.push(descendant);
		}
	}
	return cells;
}

function waitForColumnsMeasured(host: Instance): ImageLabel {
	const tableRoot = waitForGuiObject<ImageLabel>(host, "Table");

	waitForLayout(() => {
		const cells = getCells(tableRoot);
		const expected = COLUMN_COUNT * (BODY_ROW_COUNT + 1);
		if (cells.size() !== expected) return undefined;
		return cells.every((cell) => cell.AbsoluteSize.X > 0 && cell.AbsoluteSize.Y > 0) ? true : undefined;
	}, "Timed out waiting for every tableRoot cell to be measured with a non-zero size");

	task.wait();
	task.wait();

	return tableRoot;
}

function getRows(section: Instance): GuiObject[] {
	const rows: GuiObject[] = [];
	for (const child of section.GetChildren()) {
		if (child.IsA("GuiObject") && child.Name === "TableRow") rows.push(child);
	}
	return rows;
}

function firstCellText(row: Instance): string {
	const label = row.FindFirstChildWhichIsA("TextLabel", true);
	Assert.notUndefined(label, `Expected a TextLabel inside ${row.GetFullName()}`);
	return label!.Text;
}

@Tag("Studio")
class TableMountValidation {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("The header row sits above the body rows, which follow in declaration order")
	@Test
	public headerThenRowsInOrder() {
		withMounted(500, 300, tableFixture(), (mounted) => {
			const tableRoot = waitForColumnsMeasured(mounted.host);

			const header = findDescendant<ImageLabel>(tableRoot, "TableHeader");
			const body = findDescendant<ImageLabel>(tableRoot, "TableBody");
			const bodyRows = getRows(body);

			Assert.equal(bodyRows.size(), BODY_ROW_COUNT, "Expected two body rows");
			Assert.equal(firstCellText(bodyRows[0]), "Alice");
			Assert.equal(firstCellText(bodyRows[1]), "Bob");

			assertStackedVertically([header, ...bodyRows], "header then body rows");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Every row renders exactly one cell per column of the data")
	@Test
	public columnCountMatchesData() {
		withMounted(500, 300, tableFixture(), (mounted) => {
			const tableRoot = waitForColumnsMeasured(mounted.host);

			const header = findDescendant<ImageLabel>(tableRoot, "TableHeader");
			const body = findDescendant<ImageLabel>(tableRoot, "TableBody");

			const headerRows = getRows(header);
			Assert.equal(headerRows.size(), 1, "Expected a single header row");
			Assert.equal(getCells(headerRows[0]).size(), COLUMN_COUNT, "Expected one TableHead per column");

			for (const row of getRows(body)) {
				Assert.equal(getCells(row).size(), COLUMN_COUNT, `Expected ${COLUMN_COUNT} cells in ${row.GetFullName()}`);
			}
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no width the tableRoot hugs its columns and every visible descendant stays inside it")
	@Test
	public cellsContained() {
		withMounted(500, 300, tableFixture(), (mounted) => {
			const tableRoot = waitForColumnsMeasured(mounted.host);

			assertContained(tableRoot, mounted.host, "tableRoot vs host");
			assertAllDescendantsContained(tableRoot, "auto-width tableRoot");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("An explicit width pins the tableRoot to that pixel width while cells stay inside it")
	@Test
	public explicitWidth() {
		withMounted(500, 300, tableFixture(300), (mounted) => {
			const tableRoot = waitForColumnsMeasured(mounted.host);

			assertSizeApprox(tableRoot, 300, undefined, 1, "explicit width tableRoot");
			assertAllDescendantsContained(tableRoot, "explicit width tableRoot");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A custom Text child of a body cell renders with TextWrapped off and stays on one line")
	@Test
	public cellTextUnwrapped() {
		withMounted(300, 300, cellTextTable(<Text name="CellText" text={LONG_SENTENCE} />), (mounted) => {
			const label = waitForLabel(mounted.host, "CellText");

			Assert.false(label.TextWrapped, "Expected Text inside Table.Cell to default to TextWrapped=false");
			assertSingleLine(label, "cell text");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A custom Text child of a header cell also defaults to TextWrapped off")
	@Test
	public headTextUnwrapped() {
		withMounted(
			300,
			300,
			cellTextTable(<Text name="CellText" text="Cell" />, <Text name="HeadText" text={LONG_SENTENCE} />),
			(mounted) => {
				const label = waitForLabel(mounted.host, "HeadText");

				Assert.false(label.TextWrapped, "Expected Text inside Table.Head to default to TextWrapped=false");
				assertSingleLine(label, "head text");
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Text nested in a frame inside a cell is still cell content and stays unwrapped")
	@Test
	public nestedCellUnwrapped() {
		withMounted(
			300,
			300,
			cellTextTable(
				<frame key="Wrapper" BackgroundTransparency={1} AutomaticSize={Enum.AutomaticSize.XY}>
					<Text name="CellText" text={LONG_SENTENCE} />
				</frame>,
			),
			(mounted) => {
				const label = waitForLabel(mounted.host, "CellText");

				Assert.false(label.TextWrapped, "Expected Text nested inside a cell's frame to default to TextWrapped=false");
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([
		["true", "unset", true],
		["unset", "true", true],
		["true", "true", true],
		["false", "unset", false],
		["unset", "false", false],
		["false", "true", false],
		["true", "false", false],
		["false", "false", false],
	])
	@DisplayName("Inside a cell, an explicit false on either wrap prop wins, otherwise an explicit true wraps")
	@Test
	public cellOverrides(textWrap: WrapFlag, textWrapped: WrapFlag, expected: boolean) {
		withMounted(
			300,
			300,
			cellTextTable(
				<Text name="CellText" text={LONG_SENTENCE} TextWrap={wrapValue(textWrap)} TextWrapped={wrapValue(textWrapped)} />,
			),
			(mounted) => {
				const label = waitForLabel(mounted.host, "CellText");

				Assert.equal(
					label.TextWrapped,
					expected,
					`TextWrap=${textWrap} TextWrapped=${textWrapped}: unexpected TextWrapped on the cell's label`,
				);
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Plain string cell and head content still renders as an unwrapped single line")
	@Test
	public stringCellUnwrapped() {
		withMounted(
			300,
			300,
			<Table>
				<Table.Header>
					<Table.Row>
						<Table.Head text={LONG_SENTENCE} />
					</Table.Row>
				</Table.Header>
				<Table.Body>
					<Table.Row>
						<Table.Cell text={LONG_SENTENCE} />
					</Table.Row>
				</Table.Body>
			</Table>,
			(mounted) => {
				const tableRoot = waitForGuiObject<ImageLabel>(mounted.host, "Table");
				const head = waitForGuiObject<GuiObject>(tableRoot, "TableHead");
				const cell = waitForGuiObject<GuiObject>(tableRoot, "TableCell");

				for (const [label, owner] of [
					["head", head],
					["cell", cell],
				] as const) {
					const text = waitForLabel(owner, "Text");
					Assert.false(text.TextWrapped, `Expected the ${label}'s string content to stay unwrapped`);
					assertSingleLine(text, `${label} string content`);
				}
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Text placed in the body or a row but outside any cell keeps wrapping by default")
	@Test
	public outsideCellWraps() {
		withMounted(
			300,
			300,
			<Table>
				<Table.Body>
					<Text name="BodyText" text={LONG_SENTENCE} />
					<Table.Row>
						<Text name="RowText" text="Row" />
						<Table.Cell>
							<Text name="CellText" text="Cell" />
						</Table.Cell>
					</Table.Row>
				</Table.Body>
			</Table>,
			(mounted) => {
				Assert.true(waitForLabel(mounted.host, "BodyText").TextWrapped, "Expected a body-level Text to keep wrapping");
				Assert.true(waitForLabel(mounted.host, "RowText").TextWrapped, "Expected a row-level Text outside a cell to keep wrapping");
				Assert.false(waitForLabel(mounted.host, "CellText").TextWrapped, "Expected the control Text inside the cell to be unwrapped");
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A Text rendered beside a Table, outside it, still wraps by default")
	@Test
	public siblingTextWraps() {
		withMounted(
			300,
			300,
			<frame key="Stack" BackgroundTransparency={1} Size={UDim2.fromScale(1, 1)}>
				<uilistlayout key="Layout" />
				{cellTextTable(<Text name="CellText" text="Cell" />)}
				<Text name="OutsideText" text={LONG_SENTENCE} />
			</frame>,
			(mounted) => {
				Assert.false(waitForLabel(mounted.host, "CellText").TextWrapped, "Expected the control Text inside the cell to be unwrapped");
				Assert.true(waitForLabel(mounted.host, "OutsideText").TextWrapped, "Expected Text outside the Table to keep wrapping");
			},
		);
	}
}

export = TableMountValidation;
