import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Checkbox } from "../../../Components/Input/Checkbox";
import { Input } from "../../../Components/Input/Input";
import { Select } from "../../../Components/Input/Select";
import { Switch } from "../../../Components/Input/Switch";
import { Textarea } from "../../../Components/Input/Textarea";
import { Fieldset, FieldsetContext } from "../../../Components/Layout/Fieldset";
import { VStack } from "../../../Components/Layout/VStack";
import { Text } from "../../../Components/Typography/Text";
import { OverlayProvider } from "../../../Providers/overlay.provider";
import { activateButton } from "../../Helpers/fiber";
import {
	MountedElement,
	STUDIO_SKIP_MESSAGE,
	findDescendant,
	settleFrames,
	waitForDescendant,
	waitForGuiObject,
	withMounted,
} from "../../Helpers/layout";

const probe = { fires: 0 };

function LabelProbe() {
	const context = React.useContext(FieldsetContext);

	React.useEffect(() => {
		const connection = context?.labelActivated.Event.Connect(() => {
			probe.fires += 1;
		});

		return () => connection?.Disconnect();
	}, [context]);

	return <frame key="Probe" BackgroundTransparency={1} Size={UDim2.fromOffset(20, 20)} />;
}

function recorder(values: boolean[]) {
	return (value: boolean) => {
		values.push(value);
	};
}

function fieldsetWith(disabled: boolean, control: React.ReactElement) {
	return (
		<OverlayProvider>
			<frame key="Form" BackgroundTransparency={1} Size={UDim2.fromScale(1, 1)}>
				<VStack>
					<Fieldset disabled={disabled}>
						<Fieldset.Label>
							<Text text="Label" />
						</Fieldset.Label>
						<Fieldset.Control>{control}</Fieldset.Control>
					</Fieldset>
				</VStack>
			</frame>
		</OverlayProvider>
	);
}

function clickLabel(mounted: MountedElement) {
	activateButton(mounted, waitForGuiObject<ImageButton>(mounted.host, "FieldsetLabelButton"));
}

function waitForTextBox(host: Instance, rootName: string): TextBox {
	const root = waitForGuiObject<GuiObject>(host, rootName);
	return waitForDescendant<TextBox>(root, "TextBox", (box) => box.IsA("TextBox"));
}

@Tag("Studio")
class FieldsetDisabledValidation {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A Checkbox inside a disabled Fieldset ignores its own click and the label, and is inactive")
	@Test
	public checkboxInert() {
		const values: boolean[] = [];

		withMounted(500, 200, fieldsetWith(true, <Checkbox onChange={recorder(values)} />), (mounted) => {
			const box = waitForGuiObject<ImageButton>(mounted.host, "Checkbox");

			activateButton(mounted, box);
			clickLabel(mounted);
			settleFrames(3);

			Assert.deepEqual(values, []);
			Assert.false(box.Active, "Expected Active=false on the Checkbox box");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A Switch inside a disabled Fieldset ignores its own click and the label, and is inactive")
	@Test
	public switchInert() {
		const values: boolean[] = [];

		withMounted(500, 200, fieldsetWith(true, <Switch onChange={recorder(values)} />), (mounted) => {
			const track = waitForGuiObject<ImageButton>(mounted.host, "Switch");

			activateButton(mounted, track);
			clickLabel(mounted);
			settleFrames(3);

			Assert.deepEqual(values, []);
			Assert.false(track.Active, "Expected Active=false on the Switch");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("An Input inside a disabled Fieldset has a non-editable, non-interactable TextBox")
	@Test
	public inputInert() {
		withMounted(500, 200, fieldsetWith(true, <Input value="Hello" />), (mounted) => {
			const box = waitForTextBox(mounted.host, "Input");

			Assert.false(box.TextEditable, "Expected TextEditable=false");
			Assert.false(box.Interactable, "Expected Interactable=false");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A Textarea inside a disabled Fieldset has a non-editable, non-interactable TextBox")
	@Test
	public textareaInert() {
		withMounted(500, 300, fieldsetWith(true, <Textarea value="Hello" />), (mounted) => {
			const box = waitForTextBox(mounted.host, "Textarea");

			Assert.false(box.TextEditable, "Expected TextEditable=false");
			Assert.false(box.Interactable, "Expected Interactable=false");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A Select inside a disabled Fieldset opens no dropdown from its button or from the label")
	@Test
	public selectInert() {
		withMounted(
			500,
			300,
			fieldsetWith(
				true,
				<Select>
					<Select.Option text="Alpha" />
					<Select.Option text="Beta" />
				</Select>,
			),
			(mounted) => {
				waitForGuiObject<Frame>(mounted.host, "OverlayProvider");
				const selectRoot = waitForGuiObject<ImageLabel>(mounted.host, "Select");

				activateButton(mounted, findDescendant<ImageButton>(selectRoot, "SelectButton"));
				clickLabel(mounted);
				settleFrames(3);

				Assert.undefined(mounted.host.FindFirstChild("SelectDropdown", true), "Expected no SelectDropdown");
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([
		["enabled", false, 1],
		["disabled", true, 0],
	])
	@DisplayName("Fieldset.Label fires labelActivated only while the Fieldset is enabled")
	@Test
	public labelGated(variant: string, disabled: boolean, expected: number) {
		probe.fires = 0;

		withMounted(500, 200, fieldsetWith(disabled, <LabelProbe />), (mounted) => {
			waitForGuiObject<Frame>(mounted.host, "Probe");
			settleFrames(1);

			clickLabel(mounted);
			settleFrames(3);

			Assert.equal(probe.fires, expected, `${variant}: labelActivated fires`);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([
		["neither", false, false, true],
		["own", true, false, false],
		["fieldset", false, true, false],
		["both", true, true, false],
	])
	@DisplayName("A control is disabled when its own disabled prop or the Fieldset's is set, and enabled only when neither is")
	@Test
	public eitherDisables(variant: string, own: boolean, fieldset: boolean, enabled: boolean) {
		const values: boolean[] = [];

		withMounted(
			500,
			200,
			fieldsetWith(fieldset, <Switch disabled={own} onChange={recorder(values)} />),
			(mounted) => {
				const track = waitForGuiObject<ImageButton>(mounted.host, "Switch");

				activateButton(mounted, track);
				settleFrames(2);

				Assert.equal(track.Active, enabled, `${variant}: Active`);
				Assert.deepEqual(values, enabled ? [true] : [], `${variant}: onChange calls`);
			},
		);
	}
}

export = FieldsetDisabledValidation;
