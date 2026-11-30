import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Slider } from "../../../Components/Input/Slider";
import { Container } from "../../../Components/Layout/Container";
import { Group } from "../../../Components/Layout/Group";
import { VStack } from "../../../Components/Layout/VStack";
import { RegistryProvider } from "../../../Providers/registry.provider";
import { STUDIO_SKIP_MESSAGE, settleFrames, waitForGuiObject, withMounted } from "../../Helpers/layout";

const HOST_WIDTH = 400;
const HOST_HEIGHT = 200;
const MEMBER_WIDTH = 150;

function groupFixture(slider: React.ReactElement, withMember = true) {
	return (
		<RegistryProvider>
			<frame key="Stack" BackgroundTransparency={1} Size={UDim2.fromScale(1, 1)}>
				<VStack spacing="None" HorizontalFlex={Enum.UIFlexAlignment.None}>
					<Group>
						{withMember && (
							<Container name="Member" group={true} LayoutOrder={1}>
								<frame key="MemberContent" BackgroundTransparency={1} Size={UDim2.fromOffset(MEMBER_WIDTH, 20)} />
							</Container>
						)}
						{slider}
					</Group>
				</VStack>
			</frame>
		</RegistryProvider>
	);
}

function sliderFor(variant: string) {
	if (variant === "width") return <Slider max-value={100} value={50} group={true} width={90} LayoutOrder={2} />;
	return <Slider max-value={100} value={50} group={true} Size={UDim2.fromOffset(70, 20)} LayoutOrder={2} />;
}

function waitForSliderWidth(host: Instance, width: number, label: string): Frame {
	return waitForGuiObject<Frame>(
		host,
		"Slider",
		(gui) => math.abs(gui.AbsoluteSize.X - width) <= 1,
		`${label}: timed out waiting for the Slider to be ${width}px wide`,
	);
}

@Tag("Studio")
class SliderGroupValidation {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A group Slider next to a 150px grouped Container takes the Group's shared 150px width")
	@Test
	public adoptsGroupWidth() {
		withMounted(HOST_WIDTH, HOST_HEIGHT, groupFixture(<Slider max-value={100} value={50} group={true} LayoutOrder={2} />), (mounted) => {
			waitForSliderWidth(mounted.host, MEMBER_WIDTH, "grouped slider");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A group Slider alone in a Group, where the shared width stays 0, keeps the full 100% width")
	@Test
	public zeroFallsBack() {
		withMounted(HOST_WIDTH, HOST_HEIGHT, groupFixture(<Slider max-value={100} value={50} group={true} />, false), (mounted) => {
			const slider = waitForSliderWidth(mounted.host, HOST_WIDTH, "lone grouped slider");
			settleFrames(3);

			Assert.equal(slider.AbsoluteSize.X, HOST_WIDTH, "Expected the width to stay at 100% after settling");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([
		["width", 90],
		["Size", 70],
	])
	@DisplayName("An explicit width or Size on a group Slider wins over the Group's shared width")
	@Test
	public explicitWins(variant: string, expected: number) {
		withMounted(HOST_WIDTH, HOST_HEIGHT, groupFixture(sliderFor(variant)), (mounted) => {
			waitForGuiObject<ImageLabel>(
				mounted.host,
				"Member",
				(gui) => gui.AbsoluteSize.X === MEMBER_WIDTH,
				"Timed out waiting for the grouped Container to report its width",
			);
			settleFrames(3);

			const slider = waitForSliderWidth(mounted.host, expected, variant);
			Assert.equal(slider.AbsoluteSize.X, expected);
		});
	}
}

export = SliderGroupValidation;
