import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { HStack } from "../../../Components/Layout/HStack";
import { Container } from "../../../Components/Layout/Container";
import { STUDIO_SKIP_MESSAGE, assertAlignedLeft, assertAlignedRight, findDescendant, withMounted } from "../../Helpers/layout";
import {
	assertLtrUnchanged,
	assertOrderedLeftToRight,
	assertOrderedRightToLeft,
	guiNamed,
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
}

export = HStackRightToLeft;
