import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { HStack } from "../../../Components/Layout/HStack";
import { Container } from "../../../Components/Layout/Container";
import { VStack } from "../../../Components/Layout/VStack";
import { FlexItem } from "../../../Components/Layout/FlexItem";
import { Button } from "../../../Components/Input/Button";
import { Text } from "../../../Components/Typography/Text";
import { Tabs } from "../../../Components/Layout/Tabs";
import { Row } from "../../../Components/Layout/Row";
import { Column } from "../../../Components/Layout/Column";
import { Checkbox } from "../../../Components/Input/Checkbox";
import { Slider } from "../../../Components/Input/Slider";
import type { Direction } from "../../../Interfaces/semantics";
import {
	STUDIO_SKIP_MESSAGE,
	assertAlignedLeft,
	assertAlignedRight,
	findDescendant,
	settleFrames,
	withMounted,
} from "../../Helpers/layout";
import {
	assertLtrUnchanged,
	assertNear,
	assertOrderedLeftToRight,
	assertOrderedRightToLeft,
	guiNamed,
	inProviders,
	withDirection,
} from "../../Helpers/direction";

const WIDTH = 400;
const HEIGHT = 200;

function child(name: string, order?: number) {
	return <frame key={name} BackgroundTransparency={1} Size={UDim2.fromOffset(60, 30)} LayoutOrder={order} />;
}

function stack(mirror?: boolean, props: { HorizontalAlignment?: Enum.HorizontalAlignment; orders?: boolean } = {}) {
	return (
		<frame key="Stack" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, 100)}>
			<HStack mirror={mirror} HorizontalAlignment={props.HorizontalAlignment}>
				<uipadding key="StackPadding" />
				{child("First", props.orders ? 1 : undefined)}
				{child("Second", props.orders ? 2 : undefined)}
				<textlabel key="Third" Text="Third" BackgroundTransparency={1} Size={UDim2.fromOffset(60, 30)} LayoutOrder={props.orders ? 3 : undefined} />
			</HStack>
		</frame>
	);
}

function componentStack() {
	return (
		<frame key="Stack" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, 100)}>
			<HStack>
				<Container name="First" Size={UDim2.fromOffset(60, 30)} />
				<Container name="Second" Size={UDim2.fromOffset(60, 30)} />
				<Container name="Third" Size={UDim2.fromOffset(60, 30)} />
			</HStack>
		</frame>
	);
}

function wrapping() {
	return (
		<frame key="Stack" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, 200)}>
			<HStack Wraps={true} Padding={new UDim(0, 0)}>
				{["A", "B", "C", "D", "E", "F", "G", "H"].map((name) => (
					<Container name={name} Size={UDim2.fromOffset(60, 30)} />
				))}
			</HStack>
		</frame>
	);
}

function oneComponentPerLine() {
	return (
		<frame key="Area" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, 400)}>
			<frame key="Narrow" BackgroundTransparency={1} Size={UDim2.fromOffset(120, 200)}>
				<HStack valign="Center">
					<FlexItem name="TitleItem">
						<Text name="Title" text="A settings window title" />
					</FlexItem>
					<Button name="Close" icon="times" />
				</HStack>
			</frame>
			<frame key="Buttons" BackgroundTransparency={1} Position={UDim2.fromOffset(200, 0)} Size={UDim2.fromOffset(120, 200)}>
				<HStack>
					<Button name="Save" text="Save changes" icon="check" />
					<Button name="Cancel" text="Cancel changes" icon="times" />
					<Button name="Next" text="Next page please" icon="arrow-right" />
				</HStack>
			</frame>
		</frame>
	);
}

function sharedParent() {
	return (
		<frame key="Column" BackgroundTransparency={1} Size={UDim2.fromOffset(300, 400)}>
			<VStack>
				<HStack>
					<Button name="Save" text="Save" icon="check" />
					<Button name="Cancel" text="Cancel" icon="times" />
					<Button name="Next" text="Next" icon="arrow-right" />
				</HStack>
				<Container name="Sibling" Size={UDim2.fromOffset(60, 20)} />
			</VStack>
		</frame>
	);
}

function storyColumn(title = "Settings", headerWraps = true) {
	return (
		<frame key="Column" BackgroundTransparency={1} Size={UDim2.fromOffset(380, 700)}>
			<VStack>
				<HStack valign="Center" Wraps={headerWraps}>
					<FlexItem name="TitleItem">
						<Text name="Title" text={title} />
					</FlexItem>
					<Button name="Close" icon="times" />
				</HStack>
				<Tabs defaultValue="general">
					<Tabs.List>
						<Tabs.Title value="general" text="General" icon="cog" />
						<Tabs.Title value="data" text="Data" icon="table" />
					</Tabs.List>
					<Tabs.Body>
						<Tabs.Content value="general">
							<Text name="TabText" text="General settings" />
						</Tabs.Content>
					</Tabs.Body>
				</Tabs>
				<HStack valign="Center">
					<Button name="Save" text="Save" icon="check" intent="success" />
					<Button name="Cancel" text="Cancel" icon="times" />
					<Button name="Next" text="Next" icon="arrow-right" intent="info" />
				</HStack>
				<Row>
					<Column name="LeftColumn" span={6}>
						<frame key="LeftContent" BackgroundTransparency={1} Size={new UDim2(1, 0, 0, 20)} />
					</Column>
					<Column name="RightColumn" span={6}>
						<frame key="RightContent" BackgroundTransparency={1} Size={new UDim2(1, 0, 0, 20)} />
					</Column>
				</Row>
				<Checkbox name="Notify" defaultChecked />
				<Slider name="Volume" min-value={0} max-value={100} value={30} />
			</VStack>
		</frame>
	);
}

function columnRects(direction: Direction, headerWraps: boolean): Map<string, string> {
	const rects = new Map<string, string>();

	withMounted(380, 700, inProviders(storyColumn(undefined, headerWraps), direction), (mounted) => {
		guiNamed(mounted.host, "Volume");
		settleFrames(12);

		const column = guiNamed(mounted.host, "Column");
		const origin = column.AbsolutePosition;
		const seen = new Map<string, number>();

		for (const child of column.GetChildren()) {
			if (!child.IsA("GuiObject")) continue;

			const index = seen.get(child.Name) ?? 0;
			seen.set(child.Name, index + 1);

			const position = child.AbsolutePosition.sub(origin);
			rects.set(
				`${child.Name}#${index}`,
				string.format("%.1f,%.1f %.1fx%.1f", position.X, position.Y, child.AbsoluteSize.X, child.AbsoluteSize.Y),
			);
		}
	});

	return rects;
}

function assertSharedParentMatchesLtr(headerWraps: boolean) {
	const ltr = columnRects("ltr", headerWraps);
	const rtl = columnRects("rtl", headerWraps);
	const differences: string[] = [];

	for (const [name, expected] of ltr) {
		const actual = rtl.get(name);
		if (actual !== expected) differences.push(`${name}: ltr ${expected}, rtl ${actual ?? "missing"}`);
	}

	for (const [name, actual] of rtl) {
		if (!ltr.has(name)) differences.push(`${name}: only under rtl at ${actual}`);
	}

	Assert.true(ltr.size() >= 8, `expected every child of the shared parent to be measured, got ${ltr.size()}`);
	Assert.true(differences.size() === 0, `shared parent differs under rtl:\n  ${differences.join("\n  ")}`);
}

function instancesUnder(root: Instance): Set<Instance> {
	const found = new Set<Instance>();
	for (const descendant of root.GetDescendants()) found.add(descendant);
	return found;
}

function assertSameInstances(before: Set<Instance>, root: Instance, label: string) {
	const after = instancesUnder(root);
	const lost: string[] = [];

	for (const instance of before) {
		if (!after.has(instance)) lost.push(instance.Name);
	}

	Assert.true(lost.size() === 0, `${label}: instances were recreated (${lost.join(", ")})`);
	Assert.equal(after.size(), before.size(), `${label}: descendant count`);
}

function lineTops(direction: Direction, names: string[], build = oneComponentPerLine): number[] {
	let tops: number[] = [];

	withMounted(WIDTH, 400, withDirection(direction, build()), (mounted) => {
		const found = items(mounted.host, names);
		settleFrames(10);
		tops = found.map((gui) => gui.AbsolutePosition.Y);
	});

	return tops;
}

function items(root: Instance, names: string[]): GuiObject[] {
	return names.map((name) => guiNamed(root, name));
}

@Tag("Studio")
class HStackRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the stack tree is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: WIDTH,
			height: HEIGHT,
			build: (mirror) => stack(mirror),
			verify: (host) => {
				const layout = findDescendant<UIListLayout>(host, "HStack");
				Assert.equal(layout.HorizontalAlignment, Enum.HorizontalAlignment.Left, "HorizontalAlignment stays the engine default");
				Assert.equal(findDescendant<Frame>(host, "First").LayoutOrder, 0);
				Assert.equal(findDescendant<Frame>(host, "Second").LayoutOrder, 0);
				Assert.equal(findDescendant<TextLabel>(host, "Third").LayoutOrder, 0);
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the first child sits at the right edge and the rest follow leftwards")
	@Test
	public ordersFromRight() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack()), (mounted) => {
			const stackFrame = guiNamed(mounted.host, "Stack");
			const [first, second, third] = items(mounted.host, ["First", "Second", "Third"]);

			assertOrderedRightToLeft([first, second, third], "rtl order");
			assertAlignedRight(first, stackFrame, 1, "first child hugs the right edge");
			Assert.equal(findDescendant<UIListLayout>(mounted.host, "HStack").HorizontalAlignment, Enum.HorizontalAlignment.Right);
			Assert.equal(first.LayoutOrder, 0);
			Assert.equal(second.LayoutOrder, -1);
			Assert.equal(third.LayoutOrder, -2);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl library component children are reversed so the first one sits at the right edge")
	@Test
	public componentsFromRight() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", componentStack()), (mounted) => {
			const stackFrame = guiNamed(mounted.host, "Stack");
			const [first, second, third] = items(mounted.host, ["First", "Second", "Third"]);

			assertOrderedRightToLeft([first, second, third], "rtl component order");
			assertAlignedRight(first, stackFrame, 1, "first component hugs the right edge");
			Assert.equal(first.LayoutOrder, 0);
			Assert.equal(second.LayoutOrder, -1);
			Assert.equal(third.LayoutOrder, -2);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Children that set their own LayoutOrder keep it under rtl and are not flipped twice")
	@Test
	public explicitOrderKept() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(undefined, { orders: true })), (mounted) => {
			const stackFrame = guiNamed(mounted.host, "Stack");
			const [first, second, third] = items(mounted.host, ["First", "Second", "Third"]);

			Assert.equal(first.LayoutOrder, 1);
			Assert.equal(second.LayoutOrder, 2);
			Assert.equal(third.LayoutOrder, 3);
			assertOrderedLeftToRight([first, second, third], "explicit order");
			assertAlignedRight(third, stackFrame, 1, "the row still hugs the right edge");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl an explicit Left alignment is read as start and flips to Right")
	@Test
	public explicitAlignmentFlips() {
		withMounted(
			WIDTH,
			HEIGHT,
			withDirection("rtl", stack(undefined, { HorizontalAlignment: Enum.HorizontalAlignment.Left })),
			(mounted) => {
				const stackFrame = guiNamed(mounted.host, "Stack");
				const [first, second, third] = items(mounted.host, ["First", "Second", "Third"]);

				Assert.equal(findDescendant<UIListLayout>(mounted.host, "HStack").HorizontalAlignment, Enum.HorizontalAlignment.Right);
				assertOrderedRightToLeft([first, second, third], "children reversed");
				assertAlignedRight(first, stackFrame, 1, "row starts at the right edge");
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl an explicit Right alignment flips to Left and Center stays Center")
	@Test
	public explicitRightAndCenter() {
		withMounted(
			WIDTH,
			HEIGHT,
			withDirection("rtl", stack(undefined, { HorizontalAlignment: Enum.HorizontalAlignment.Right })),
			(mounted) => {
				Assert.equal(findDescendant<UIListLayout>(mounted.host, "HStack").HorizontalAlignment, Enum.HorizontalAlignment.Left);
			},
		);

		withMounted(
			WIDTH,
			HEIGHT,
			withDirection("rtl", stack(undefined, { HorizontalAlignment: Enum.HorizontalAlignment.Center })),
			(mounted) => {
				Assert.equal(findDescendant<UIListLayout>(mounted.host, "HStack").HorizontalAlignment, Enum.HorizontalAlignment.Center);
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off under rtl an explicit Left alignment is kept as Left")
	@Test
	public explicitMirrorOff() {
		withMounted(
			WIDTH,
			HEIGHT,
			withDirection("rtl", stack(false, { HorizontalAlignment: Enum.HorizontalAlignment.Left })),
			(mounted) => {
				Assert.equal(findDescendant<UIListLayout>(mounted.host, "HStack").HorizontalAlignment, Enum.HorizontalAlignment.Left);
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off under rtl children run left to right from the left edge")
	@Test
	public mirrorOffReverts() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(false)), (mounted) => {
			const stackFrame = guiNamed(mounted.host, "Stack");
			const [first, second, third] = items(mounted.host, ["First", "Second", "Third"]);

			assertOrderedLeftToRight([first, second, third], "mirror off");
			assertAlignedLeft(first, stackFrame, 1, "first child at the left edge");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A nested ltr DirectionProvider inside an rtl root lays its stack out left to right again")
	@Test
	public nestedLtrRestores() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", stack())), (mounted) => {
			const stackFrame = guiNamed(mounted.host, "Stack");
			const [first, second, third] = items(mounted.host, ["First", "Second", "Third"]);

			assertOrderedLeftToRight([first, second, third], "nested ltr");
			assertAlignedLeft(first, stackFrame, 1, "first child at the left edge");
			Assert.equal(first.LayoutOrder, 0);
			Assert.equal(third.LayoutOrder, 0);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a wrapping stack fills each line from the right and still stacks lines top to bottom")
	@Test
	public wrapsFromRight() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", wrapping()), (mounted) => {
			const stackFrame = guiNamed(mounted.host, "Stack");
			const cells = items(mounted.host, ["A", "B", "C", "D", "E", "F", "G", "H"]);
			let top = math.huge;
			for (const cell of cells) top = math.min(top, cell.AbsolutePosition.Y);

			Assert.equal(cells[0].AbsolutePosition.Y, top, "A (the first child) must be on the top line");
			assertAlignedRight(cells[0], stackFrame, 1, "A starts the top line at the right edge");
			assertOrderedRightToLeft(cells.filter((cell) => cell.AbsolutePosition.Y === top), "top line");
			Assert.true(cells[7].AbsolutePosition.Y > top, "H (the last child) wraps below");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl Button and Text children that wrap one per line keep their top to bottom order")
	@Test
	public componentLinesKeepOrder() {
		const names = ["TitleItem", "Close", "Save", "Cancel", "Next"];
		const ltr = lineTops("ltr", names);
		const rtl = lineTops("rtl", names);

		Assert.true(ltr[0] < ltr[1], "ltr title line above the close button");
		Assert.true(ltr[2] < ltr[3] && ltr[3] < ltr[4], "ltr buttons one per line");
		names.forEach((name, index) => assertNear(rtl[index], ltr[index], 1, `${name} line under rtl`));
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl an HStack placed straight in a VStack keeps its children top to bottom instead of reversing them")
	@Test
	public sharedParentKeepsOrder() {
		const names = ["Save", "Cancel", "Next"];
		const ltr = lineTops("ltr", names, sharedParent);
		const rtl = lineTops("rtl", names, sharedParent);

		Assert.true(ltr[0] < ltr[1] && ltr[1] < ltr[2], "ltr Save, Cancel, Next top to bottom");
		Assert.true(rtl[0] < rtl[1] && rtl[1] < rtl[2], `rtl Save, Cancel, Next top to bottom (got ${rtl.join(", ")})`);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl every child of a VStack that holds HStacks and a Row lands exactly where it does under ltr")
	@Test
	public sharedParentMatchesLtr() {
		assertSharedParentMatchesLtr(true);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A non-wrapping header HStack straight in a VStack also leaves the whole column as it is under ltr")
	@Test
	public sharedParentNoWrapMatchesLtr() {
		assertSharedParentMatchesLtr(false);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Re-rendering under rtl never recreates an instance, whether the stack shares its parent or owns it")
	@Test
	public rtlKeepsInstances() {
		const tree = (title: string) => (
			<frame key="Trees" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, 900)}>
				<uilistlayout key="TreesLayout" SortOrder={Enum.SortOrder.Name} />
				<frame key="A" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, 700)}>
					{storyColumn(title)}
				</frame>
				<frame key="B" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, 100)}>
					{stack()}
				</frame>
				<frame key="C" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, 200)}>
					{wrapping()}
				</frame>
			</frame>
		);

		withMounted(WIDTH, 900, inProviders(tree("Settings"), "rtl"), (mounted) => {
			guiNamed(mounted.host, "Volume");
			settleFrames(6);

			const before = instancesUnder(mounted.host);

			for (const title of ["Settings again", "A much longer settings title", "Settings"]) {
				mounted.update(inProviders(tree(title), "rtl"));
				settleFrames(4);
				assertSameInstances(before, mounted.host, `after re-rendering with "${title}"`);
			}
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Switching owned single-line and wrapping stacks rtl and back keeps every child instance and its ltr spot")
	@Test
	public directionSwitchKeepsInstances() {
		const tree = () => (
			<frame key="Trees" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, 600)}>
				<uilistlayout key="TreesLayout" SortOrder={Enum.SortOrder.Name} />
				<frame key="B" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, 100)}>
					{stack()}
				</frame>
				<frame key="C" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, 200)}>
					{wrapping()}
				</frame>
			</frame>
		);

		const names = ["First", "Second", "Third", "A", "B", "C", "D", "E", "F", "G", "H"];

		withMounted(WIDTH, 600, withDirection("ltr", tree()), (mounted) => {
			guiNamed(mounted.host, "H");
			settleFrames(4);
			const before = instancesUnder(mounted.host);
			const positions = items(mounted.host, names).map((gui) => gui.AbsolutePosition);

			for (const direction of ["rtl", "ltr", "rtl", "ltr"] as Direction[]) {
				mounted.update(withDirection(direction, tree()));
				settleFrames(4);
				assertSameInstances(before, mounted.host, `after switching to ${direction}`);
			}

			items(mounted.host, names).forEach((gui, index) => {
				Assert.true(gui.AbsolutePosition === positions[index], `${gui.Name} back at its ltr position (was ${positions[index]}, got ${gui.AbsolutePosition})`);
			});
		});
	}
}

export = HStackRightToLeft;
