import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Fieldset } from "../../../Components/Layout/Fieldset";
import { VStack } from "../../../Components/Layout/VStack";
import { Text } from "../../../Components/Typography/Text";
import { Breakpoint } from "../../../Interfaces/";
import { STUDIO_SKIP_MESSAGE, assertAlignedRight, withMounted } from "../../Helpers/layout";
import { assertLeftOf, assertLtrUnchanged, guiNamed, withDirection } from "../../Helpers/direction";

const WIDTH = 600;
const HEIGHT = 200;

function fieldset(mirror?: boolean, options: { checkbox?: boolean; wrap?: Breakpoint } = {}) {
	const label = (
		<Fieldset.Label>
			<Text name="LabelText" text="Label" mirror={mirror} />
		</Fieldset.Label>
	);
	const control = (
		<Fieldset.Control>
			<frame key="ControlContent" BackgroundTransparency={1} Size={UDim2.fromOffset(120, 32)} />
		</Fieldset.Control>
	);

	return (
		<frame key="Form" BackgroundTransparency={1} Size={UDim2.fromScale(1, 1)}>
			<VStack mirror={mirror}>
				<Fieldset mirror={mirror} checkbox={options.checkbox} wrap={options.wrap ?? "sm"}>
					{options.checkbox ? control : label}
					{options.checkbox ? label : control}
				</Fieldset>
			</VStack>
		</frame>
	);
}

@Tag("Studio")
class FieldsetRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the fieldset row is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: WIDTH,
			height: HEIGHT,
			build: (mirror) => fieldset(mirror),
			ready: (mounted) => guiNamed(mounted.host, "ControlContent"),
			verify: (host) => assertLeftOf(guiNamed(host, "LabelText"), guiNamed(host, "ControlContent"), "ltr label first"),
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the label sits on the right with the control to its left, and the row hugs the right edge")
	@Test
	public labelOnRight() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", fieldset()), (mounted) => {
			const label = guiNamed(mounted.host, "LabelText");
			const control = guiNamed(mounted.host, "ControlContent");

			assertLeftOf(control, label, "control left of label");
			assertAlignedRight(label.Parent!.Parent as GuiObject, guiNamed(mounted.host, "Fieldset"), 1, "label slot at the right edge");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the checkbox variant puts the box on the right and its label to the left")
	@Test
	public checkboxVariant() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", fieldset(undefined, { checkbox: true })), (mounted) => {
			assertLeftOf(guiNamed(mounted.host, "LabelText"), guiNamed(mounted.host, "ControlContent"), "label left of box");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a fieldset that wraps at a narrow width still puts the label above the control")
	@Test
	public wrapsTopToBottom() {
		withMounted(150, 300, withDirection("rtl", fieldset(undefined, { wrap: "lg" })), (mounted) => {
			const label = guiNamed(mounted.host, "LabelText");
			const control = guiNamed(mounted.host, "ControlContent");

			Assert.true(
				label.AbsolutePosition.Y + label.AbsoluteSize.Y <= control.AbsolutePosition.Y + 0.5,
				`expected the label (y=${label.AbsolutePosition.Y}) above the control (y=${control.AbsolutePosition.Y})`,
			);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, the label stays on the left")
	@Test
	public mirrorOffReverts() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", fieldset(false)), (mounted) => {
			assertLeftOf(guiNamed(mounted.host, "LabelText"), guiNamed(mounted.host, "ControlContent"), "mirror off");
		});

		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", fieldset())), (mounted) => {
			assertLeftOf(guiNamed(mounted.host, "LabelText"), guiNamed(mounted.host, "ControlContent"), "nested ltr");
		});
	}
}

export = FieldsetRightToLeft;
