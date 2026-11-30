import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { VStack } from "../../../Components/Layout/VStack";
import { STUDIO_SKIP_MESSAGE, assertAlignedLeft, assertAlignedRight, assertStackedVertically, findDescendant, withMounted } from "../../Helpers/layout";
import { assertLtrUnchanged, guiNamed, withDirection } from "../../Helpers/direction";

const WIDTH = 400;
const HEIGHT = 300;

function stack(mirror?: boolean, alignment?: Enum.HorizontalAlignment) {
	return (
		<frame key="Stack" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, HEIGHT)}>
			<VStack mirror={mirror} HorizontalAlignment={alignment} HorizontalFlex={Enum.UIFlexAlignment.None}>
				<frame key="First" BackgroundTransparency={1} Size={UDim2.fromOffset(60, 30)} />
				<frame key="Second" BackgroundTransparency={1} Size={UDim2.fromOffset(80, 30)} />
			</VStack>
		</frame>
	);
}

function layoutOf(host: Instance): UIListLayout {
	return findDescendant<UIListLayout>(host, "VStack");
}

@Tag("Studio")
class VStackRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the stack is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: WIDTH,
			height: HEIGHT,
			build: (mirror) => stack(mirror),
			verify: (host) => Assert.equal(layoutOf(host).HorizontalAlignment, Enum.HorizontalAlignment.Left),
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl narrow children hug the right edge while their vertical order is unchanged")
	@Test
	public hugsRight() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack()), (mounted) => {
			const stackFrame = guiNamed(mounted.host, "Stack");
			const first = guiNamed(mounted.host, "First");
			const second = guiNamed(mounted.host, "Second");

			Assert.equal(layoutOf(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Right);
			assertAlignedRight(first, stackFrame, 1, "First at the right edge");
			assertAlignedRight(second, stackFrame, 1, "Second at the right edge");
			assertStackedVertically([first, second], "vertical order kept");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl an explicit Left flips to Right, Right to Left, and Center stays Center")
	@Test
	public explicitFlips() {
		const cases: [Enum.HorizontalAlignment, Enum.HorizontalAlignment][] = [
			[Enum.HorizontalAlignment.Left, Enum.HorizontalAlignment.Right],
			[Enum.HorizontalAlignment.Right, Enum.HorizontalAlignment.Left],
			[Enum.HorizontalAlignment.Center, Enum.HorizontalAlignment.Center],
		];

		for (const [given, expected] of cases) {
			withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(undefined, given)), (mounted) => {
				Assert.equal(layoutOf(mounted.host).HorizontalAlignment, expected, `given ${given}`);
			});
		}
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off under rtl children stay on the left and an explicit alignment is kept")
	@Test
	public mirrorOffReverts() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(false)), (mounted) => {
			assertAlignedLeft(guiNamed(mounted.host, "First"), guiNamed(mounted.host, "Stack"), 1, "First at the left edge");
		});

		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(false, Enum.HorizontalAlignment.Left)), (mounted) => {
			Assert.equal(layoutOf(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Left);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A nested ltr provider inside an rtl root keeps children on the left")
	@Test
	public nestedLtrRestores() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", stack())), (mounted) => {
			assertAlignedLeft(guiNamed(mounted.host, "First"), guiNamed(mounted.host, "Stack"), 1, "First at the left edge");
		});
	}
}

export = VStackRightToLeft;
