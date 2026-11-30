import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Checkbox } from "../../../Components/Input/Checkbox";
import { Fieldset } from "../../../Components/Layout/Fieldset";
import { ThemeProvider } from "../../../Providers/theme.provider";
import { DefaultTheme, ThemeTemplate, extendTheme } from "../../../Theme";
import { activateButton } from "../../Helpers/fiber";
import { STUDIO_SKIP_MESSAGE, findDescendant, settleFrames, waitForGuiObject, withMounted } from "../../Helpers/layout";

const LABEL = "Accept";

const NO_DIM_THEME = extendTheme(DefaultTheme, { components: { checkbox: { disabledTransparency: 0 } } });

interface Look {
	fill: number;
	stroke: number;
	icon: number;
	label: number;
}

function recorder(values: boolean[]) {
	return (value: boolean) => {
		values.push(value);
	};
}

function labelled(disabled: boolean | undefined, values: boolean[], theme: ThemeTemplate = DefaultTheme) {
	return (
		<ThemeProvider theme={theme}>
			<Checkbox label={LABEL} defaultChecked={true} disabled={disabled} onChange={recorder(values)} />
		</ThemeProvider>
	);
}

function inFieldset(values: boolean[]) {
	return (
		<frame key="Form" BackgroundTransparency={1} Size={UDim2.fromScale(1, 1)}>
			<Fieldset disabled={true} checkbox={true}>
				<Fieldset.Control>
					<Checkbox label={LABEL} defaultChecked={true} onChange={recorder(values)} />
				</Fieldset.Control>
			</Fieldset>
		</frame>
	);
}

function fixtureFor(source: string, values: boolean[]) {
	return source === "fieldset" ? inFieldset(values) : labelled(true, values);
}

function readLook(host: Instance): Look {
	const box = waitForGuiObject<ImageButton>(host, "CheckboxBox");
	const stroke = box.FindFirstChild("Stroke") as UIStroke | undefined;
	Assert.notUndefined(stroke, "Expected a Stroke UIStroke directly under CheckboxBox");

	return {
		fill: box.BackgroundTransparency,
		stroke: stroke!.Transparency,
		icon: findDescendant<ImageLabel>(box, "CheckboxIcon").ImageTransparency,
		label: findDescendant<TextLabel>(host, "CheckboxLabelText").TextTransparency,
	};
}

function assertLook(look: Look, expected: Look, label: string) {
	Assert.equal(look.fill, expected.fill, `${label}: fill transparency`);
	Assert.equal(look.stroke, expected.stroke, `${label}: stroke transparency`);
	Assert.equal(look.icon, expected.icon, `${label}: icon transparency`);
	Assert.equal(look.label, expected.label, `${label}: label transparency`);
}

function baseFill(theme: ThemeTemplate): number {
	return (theme.components.checkbox.backgroundTransparency ?? theme.components.button.backgroundTransparency) as number;
}

function dimmed(transparency: number, amount: number): number {
	return 1 - (1 - transparency) * (1 - amount);
}

@Tag("Studio")
class CheckboxDisabledValidation {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A disabled Checkbox ignores box and label clicks, keeps its state and reports nothing")
	@Test
	public blocksToggles() {
		const values: boolean[] = [];

		withMounted(300, 200, labelled(true, values), (mounted) => {
			const box = waitForGuiObject<ImageButton>(mounted.host, "CheckboxBox");
			const label = waitForGuiObject<ImageButton>(mounted.host, "CheckboxLabel");

			activateButton(mounted, box);
			activateButton(mounted, label);
			settleFrames(3);

			Assert.deepEqual(values, [], "Expected no onChange from a disabled Checkbox");
			Assert.true(findDescendant<ImageLabel>(box, "CheckboxIcon").Image !== "", "Expected the box to stay checked");
			Assert.false(box.Active, "Expected the disabled box to have Active=false");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Re-enabling a disabled Checkbox restores Active and lets a click report the flipped value")
	@Test
	public reenableToggles() {
		const values: boolean[] = [];

		withMounted(300, 200, labelled(true, values), (mounted) => {
			const box = waitForGuiObject<ImageButton>(mounted.host, "CheckboxBox");

			mounted.update(labelled(false, values));
			settleFrames(2);
			activateButton(mounted, box);

			Assert.true(box.Active, "Expected the enabled box to be Active");
			Assert.deepEqual(values, [false]);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([["prop"], ["fieldset"]])
	@DisplayName("Disabled by its own prop or by a disabled Fieldset, the fill, stroke, icon and label fade to 0.5 under DefaultTheme")
	@Test
	public dimsDisabled(source: string) {
		const values: boolean[] = [];

		withMounted(400, 200, fixtureFor(source, values), (mounted) => {
			const amount = DefaultTheme.components.checkbox.disabledTransparency ?? 0.5;

			assertLook(
				readLook(mounted.host),
				{ fill: dimmed(baseFill(DefaultTheme), amount), stroke: 0.5, icon: 0.5, label: 0.5 },
				source,
			);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("An enabled Checkbox keeps the undimmed theme transparencies")
	@Test
	public enabledUndimmed() {
		const values: boolean[] = [];

		withMounted(300, 200, labelled(undefined, values), (mounted) => {
			assertLook(
				readLook(mounted.host),
				{
					fill: baseFill(DefaultTheme),
					stroke: DefaultTheme.components.checkbox.borderTransparency ?? 0,
					icon: 0,
					label: 0,
				},
				"enabled",
			);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A theme with checkbox.disabledTransparency 0 leaves a disabled Checkbox undimmed")
	@Test
	public zeroNoDim() {
		const values: boolean[] = [];

		withMounted(300, 200, labelled(true, values, NO_DIM_THEME), (mounted) => {
			assertLook(
				readLook(mounted.host),
				{
					fill: baseFill(NO_DIM_THEME),
					stroke: NO_DIM_THEME.components.checkbox.borderTransparency ?? 0,
					icon: 0,
					label: 0,
				},
				"disabledTransparency 0",
			);
		});
	}
}

export = CheckboxDisabledValidation;
