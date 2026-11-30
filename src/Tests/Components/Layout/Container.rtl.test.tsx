import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Container } from "../../../Components/Layout/Container";
import { STUDIO_SKIP_MESSAGE, assertAlignedLeft, findDescendant, rect, settleFrames, withMounted } from "../../Helpers/layout";
import { assertLtrUnchanged, assertNear, guiNamed, withDirection } from "../../Helpers/direction";

const WIDTH = 400;
const HEIGHT = 200;

interface Placement {
	left?: number;
	right?: number;
	center?: boolean;
	Position?: UDim2;
	AnchorPoint?: Vector2;
	padding?: boolean;
}

function boxed(mirror?: boolean, placement: Placement = {}) {
	return (
		<frame key="Area" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, HEIGHT)}>
			<Container
				name="Box"
				mirror={mirror}
				Size={UDim2.fromOffset(100, 50)}
				left={placement.left}
				right={placement.right}
				top={4}
				center={placement.center}
				Position={placement.Position}
				AnchorPoint={placement.AnchorPoint}
				padding={placement.padding ? "2px 16px 2px 4px" : undefined}
			/>
		</frame>
	);
}

function autoSizedParent() {
	return (
		<frame key="Area" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, HEIGHT)}>
			<frame key="Outer" BackgroundTransparency={1} Position={UDim2.fromOffset(40, 10)} AutomaticSize={Enum.AutomaticSize.X} Size={UDim2.fromOffset(0, 80)}>
				<Container name="Inner" Size={UDim2.fromOffset(120, 40)} />
			</frame>
		</frame>
	);
}

function centredWrapper() {
	return (
		<frame key="Area" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, HEIGHT)}>
			<Container name="Outer" center>
				<Container name="Inner" width={150}>
					<Container name="Leaf" Size={UDim2.fromOffset(90, 30)} />
				</Container>
			</Container>
		</frame>
	);
}

function geometry(direction: "ltr" | "rtl", build: () => React.ReactElement): Vector3[] {
	let result: Vector3[] = [];

	withMounted(WIDTH, HEIGHT, withDirection(direction, build()), (mounted) => {
		const names = ["Outer", "Inner", "Leaf"].filter((name) => mounted.host.FindFirstChild(name, true) !== undefined);
		const items = names.map((name) => guiNamed(mounted.host, name));

		settleFrames(5);
		result = items.map((item) => new Vector3(item.AbsolutePosition.X, item.AbsolutePosition.Y, item.AbsoluteSize.X));
	});

	return result;
}

function box(host: Instance): ImageLabel {
	return guiNamed<ImageLabel>(host, "Box");
}

@Tag("Studio")
class ContainerRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off placement and padding are identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: WIDTH,
			height: HEIGHT,
			build: (mirror) => boxed(mirror, { left: 8, padding: true }),
			verify: (host) => {
				const container = box(host);
				const padding = findDescendant<UIPadding>(container, "Padding");

				Assert.equal(container.AnchorPoint, new Vector2(0, 0));
				Assert.equal(container.Position, new UDim2(0, 8, 0, 4));
				Assert.equal(padding.PaddingLeft, new UDim(0, 4));
				Assert.equal(padding.PaddingRight, new UDim(0, 16));
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl left is read as start, so left 8 places the box 8px from the right edge")
	@Test
	public leftIsStart() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", boxed(undefined, { left: 8 })), (mounted) => {
			const container = box(mounted.host);

			Assert.equal(container.AnchorPoint, new Vector2(1, 0));
			Assert.equal(container.Position, new UDim2(1, -8, 0, 4));
			assertNear(rect(container).right, rect(guiNamed(mounted.host, "Area")).right - 8, 1, "right edge 8px in");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl right is read as end, so right 8 places the box 8px from the left edge")
	@Test
	public rightIsEnd() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", boxed(undefined, { right: 8 })), (mounted) => {
			const container = box(mounted.host);

			assertNear(rect(container).left, rect(guiNamed(mounted.host, "Area")).left + 8, 1, "left edge 8px in");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a container with no horizontal placement keeps the default top-left position")
	@Test
	public defaultUnflipped() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", boxed()), (mounted) => {
			const container = box(mounted.host);

			Assert.equal(container.AnchorPoint, new Vector2(0, 0));
			Assert.equal(container.Position, new UDim2(0, 0, 0, 4));
			assertAlignedLeft(container, guiNamed(mounted.host, "Area"), 1, "default placement");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl unpositioned containers in an AutomaticSize X parent or a centred content-sized wrapper land exactly where ltr puts them")
	@Test
	public contentSizedParentsMatchLtr() {
		for (const build of [autoSizedParent, centredWrapper]) {
			const ltr = geometry("ltr", build);
			const rtl = geometry("rtl", build);

			ltr.forEach((expected, index) => {
				const actual = rtl[index];
				const label = `${build === autoSizedParent ? "AutomaticSize X parent" : "centred wrapper"} item ${index}`;

				assertNear(actual.X, expected.X, 1, `${label} AbsolutePosition.X`);
				assertNear(actual.Y, expected.Y, 1, `${label} AbsolutePosition.Y`);
				assertNear(actual.Z, expected.Z, 1, `${label} AbsoluteSize.X`);
			});
		}
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl an explicit Position with AnchorPoint, or center, is physical and not flipped")
	@Test
	public explicitNotFlipped() {
		withMounted(
			WIDTH,
			HEIGHT,
			withDirection("rtl", boxed(undefined, { Position: UDim2.fromOffset(20, 10), AnchorPoint: new Vector2(0, 0) })),
			(mounted) => {
				const container = box(mounted.host);

				Assert.equal(container.Position, UDim2.fromOffset(20, 10));
				Assert.equal(container.AnchorPoint, new Vector2(0, 0));
			},
		);

		withMounted(WIDTH, HEIGHT, withDirection("rtl", boxed(undefined, { center: true })), (mounted) => {
			const container = box(mounted.host);

			Assert.equal(container.AnchorPoint, new Vector2(0.5, 0.5));
			Assert.equal(container.Position, UDim2.fromScale(0.5, 0.5));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the padding prop swaps its left and right sides")
	@Test
	public paddingSwaps() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", boxed(undefined, { padding: true })), (mounted) => {
			const padding = findDescendant<UIPadding>(box(mounted.host), "Padding");

			Assert.equal(padding.PaddingLeft, new UDim(0, 16));
			Assert.equal(padding.PaddingRight, new UDim(0, 4));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off under rtl left 8 stays 8px from the left edge")
	@Test
	public mirrorOffReverts() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", boxed(false, { left: 8 })), (mounted) => {
			const container = box(mounted.host);

			Assert.equal(container.Position, new UDim2(0, 8, 0, 4));
			assertNear(rect(container).left, rect(guiNamed(mounted.host, "Area")).left + 8, 1, "left edge 8px in");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A nested ltr provider inside an rtl root keeps the default placement at the top left")
	@Test
	public nestedLtrRestores() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", boxed())), (mounted) => {
			assertAlignedLeft(box(mounted.host), guiNamed(mounted.host, "Area"), 1, "default placement");
		});
	}
}

export = ContainerRightToLeft;
