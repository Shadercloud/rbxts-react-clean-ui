import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { FlexItem } from "../../../Components/Layout/FlexItem";
import { HStack } from "../../../Components/Layout/HStack";
import { STUDIO_SKIP_MESSAGE, assertAlignedLeft, assertAlignedRight, findDescendant, withMounted } from "../../Helpers/layout";
import { assertCenteredIn } from "../../Helpers/layout";
import { assertLtrUnchanged, guiNamed, withDirection } from "../../Helpers/direction";

const WIDTH = 400;
const HEIGHT = 200;

type Align = "Left" | "Right" | "Center";

function row(mirror?: boolean, align?: Align) {
	return (
		<frame key="Stack" BackgroundTransparency={1} Size={UDim2.fromOffset(WIDTH, 100)}>
			<HStack mirror={mirror}>
				<FlexItem name="Item" align={align} mirror={mirror} Size={new UDim2(0, 0, 0, 40)} LayoutOrder={1}>
					<frame key="Inner" BackgroundTransparency={1} Size={UDim2.fromOffset(60, 30)} />
				</FlexItem>
			</HStack>
		</frame>
	);
}

function layoutOf(host: Instance): UIListLayout {
	return findDescendant<UIListLayout>(host, "FlexItemLayout");
}

@Tag("Studio")
class FlexItemRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the flex item is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: WIDTH,
			height: HEIGHT,
			build: (mirror) => row(mirror),
			ready: (mounted) => guiNamed(mounted.host, "Inner"),
			verify: (host) => Assert.equal(layoutOf(host).HorizontalAlignment, Enum.HorizontalAlignment.Left),
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl with no align the content hugs the item's right edge")
	@Test
	public unsetHugsRight() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row()), (mounted) => {
			const item = guiNamed(mounted.host, "Item");

			Assert.equal(layoutOf(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Right);
			assertAlignedRight(guiNamed(mounted.host, "Inner"), item, 1, "content at the right edge");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl align Left is read as start and lands on the right while Right lands on the left")
	@Test
	public explicitFlips() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row(undefined, "Left")), (mounted) => {
			Assert.equal(layoutOf(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Right);
			assertAlignedRight(guiNamed(mounted.host, "Inner"), guiNamed(mounted.host, "Item"), 1, "Left reads as the right edge");
		});

		withMounted(WIDTH, HEIGHT, withDirection("rtl", row(undefined, "Right")), (mounted) => {
			Assert.equal(layoutOf(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Left);
			assertAlignedLeft(guiNamed(mounted.host, "Inner"), guiNamed(mounted.host, "Item"), 1, "Right reads as the left edge");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl align Center stays centred")
	@Test
	public centerStays() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row(undefined, "Center")), (mounted) => {
			Assert.equal(layoutOf(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Center);
			assertCenteredIn(guiNamed(mounted.host, "Inner"), guiNamed(mounted.host, "Item"), "x", 1, "centred content");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off under rtl the content stays on the left and an explicit Left stays Left")
	@Test
	public mirrorOffReverts() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row(false)), (mounted) => {
			assertAlignedLeft(guiNamed(mounted.host, "Inner"), guiNamed(mounted.host, "Item"), 1, "content at the left edge");
		});

		withMounted(WIDTH, HEIGHT, withDirection("rtl", row(false, "Left")), (mounted) => {
			Assert.equal(layoutOf(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Left);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A nested ltr provider inside an rtl root keeps the content on the left")
	@Test
	public nestedLtrRestores() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", row())), (mounted) => {
			assertAlignedLeft(guiNamed(mounted.host, "Inner"), guiNamed(mounted.host, "Item"), 1, "content at the left edge");
		});
	}
}

export = FlexItemRightToLeft;
