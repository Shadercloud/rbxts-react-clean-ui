import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { FlexItem } from "../../../Components/Layout/FlexItem";
import { Group } from "../../../Components/Layout/Group";
import { HStack } from "../../../Components/Layout/HStack";
import { RegistryProvider } from "../../../Providers/registry.provider";
import {
	STUDIO_SKIP_MESSAGE,
	assertAlignedLeft,
	assertAlignedRight,
	assertAlignedTop,
	assertCenteredIn,
	waitForGuiObject,
	withMounted,
} from "../../Helpers/layout";

const STACK_WIDTH = 400;
const STACK_HEIGHT = 100;
const FIXED_WIDTH = 100;
const REMAINING_WIDTH = STACK_WIDTH - FIXED_WIDTH;

type FlexAlign = "Left" | "Center" | "Right";

function groupedStack(align?: FlexAlign) {
	return (
		<RegistryProvider>
			<frame key="Stack" BackgroundTransparency={1} Size={UDim2.fromScale(1, 1)}>
				<HStack spacing="None" Wraps={false}>
					<frame key="Fixed" BackgroundTransparency={1} Size={UDim2.fromOffset(FIXED_WIDTH, 40)} LayoutOrder={1} />
					<Group>
						<FlexItem group={true} align={align} LayoutOrder={2}>
							<frame key="Child" BackgroundTransparency={1} Size={UDim2.fromOffset(50, 20)} />
						</FlexItem>
					</Group>
				</HStack>
			</frame>
		</RegistryProvider>
	);
}

function waitForGrown(host: Instance): ImageLabel {
	return waitForGuiObject<ImageLabel>(
		host,
		"FlexItem",
		(gui) => math.abs(gui.AbsoluteSize.X - REMAINING_WIDTH) <= 1,
		`Timed out waiting for the grouped FlexItem to grow to the remaining ${REMAINING_WIDTH}px`,
	);
}

@Tag("Studio")
class FlexItemGroupValidation {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A group FlexItem in an HStack grows into the free space and keeps its UIFlexItem on the root")
	@Test
	public growsInGroup() {
		withMounted(STACK_WIDTH, STACK_HEIGHT, groupedStack(), (mounted) => {
			const flexItem = waitForGrown(mounted.host);
			const constraint = flexItem.FindFirstChild("FlexItemConstraint");

			Assert.notUndefined(constraint, "Expected FlexItemConstraint as a direct child of the FlexItem");
			Assert.true(constraint!.IsA("UIFlexItem"), "Expected FlexItemConstraint to be a UIFlexItem");
			assertAlignedRight(flexItem, waitForGuiObject<Frame>(mounted.host, "Stack"), 1, "grown flex item");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([["Left"], ["Center"], ["Right"]])
	@DisplayName("align still places the grouped content at the matching edge or centre of the grown item")
	@Test
	public alignInGroup(align: FlexAlign) {
		withMounted(STACK_WIDTH, STACK_HEIGHT, groupedStack(align), (mounted) => {
			const flexItem = waitForGrown(mounted.host);
			const inner = waitForGuiObject<Frame>(flexItem, "Child");

			assertAlignedTop(inner, flexItem, 1, `align=${align}`);
			if (align === "Left") {
				assertAlignedLeft(inner, flexItem, 1, "align=Left");
			} else if (align === "Right") {
				assertAlignedRight(inner, flexItem, 1, "align=Right");
			} else {
				assertCenteredIn(inner, flexItem, "x", 1, "align=Center");
			}
		});
	}
}

export = FlexItemGroupValidation;
