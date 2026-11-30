import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Button } from "../../../Components/Input/Button";
import { HoverButtonContext } from "../../../Components/Input/HoverButton";
import { ThemeProvider } from "../../../Providers/theme.provider";
import { DefaultTheme, extendTheme } from "../../../Theme";
import { fireHostEvent } from "../../Helpers/fiber";
import { STUDIO_SKIP_MESSAGE, findDescendant, settleFrames, waitForGuiObject, waitForLayout, withMounted } from "../../Helpers/layout";

const DEFAULT_FILL = Color3.fromRGB(20, 60, 120);
const HOVER_FILL = Color3.fromRGB(40, 140, 220);
const DISABLED_FILL = Color3.fromRGB(128, 128, 128);
const DEFAULT_BORDER = Color3.fromRGB(10, 10, 10);
const HOVER_BORDER = Color3.fromRGB(240, 200, 40);
const DISABLED_BORDER = Color3.fromRGB(200, 200, 200);

const STATE_THEME = extendTheme(DefaultTheme, {
	components: {
		button: {
			intents: {
				primary: {
					default: { backgroundColor: DEFAULT_FILL, borderColor: DEFAULT_BORDER },
					hover: { backgroundColor: HOVER_FILL, borderColor: HOVER_BORDER },
					disabled: { backgroundColor: DISABLED_FILL, borderColor: DISABLED_BORDER },
				},
			},
		},
	},
});

function HoverProbe() {
	const context = React.useContext(HoverButtonContext);
	const name = context === undefined ? "ProbeNoContext" : context.hover ? "ProbeHover" : "ProbeIdle";

	return <frame key={name} BackgroundTransparency={1} Size={UDim2.fromOffset(10, 10)} />;
}

function stateButton(disabled: boolean, log: string[]) {
	return (
		<ThemeProvider theme={STATE_THEME}>
			<Button text="Hover me" disabled={disabled} Event={{ MouseEnter: () => log.push("enter") }}>
				<HoverProbe />
			</Button>
		</ThemeProvider>
	);
}

function strokeOf(button: Instance): UIStroke {
	const stroke = button.FindFirstChild("Stroke") as UIStroke | undefined;
	Assert.notUndefined(stroke, "Expected a Stroke UIStroke directly under the Button");
	return stroke!;
}

function waitForLook(button: ImageButton, fill: Color3, border: Color3, label: string) {
	waitForLayout(
		() => (button.BackgroundColor3 === fill && strokeOf(button).Color === border ? true : undefined),
		`${label}: timed out waiting for fill ${fill} and border ${border}, got ${button.BackgroundColor3} and ${strokeOf(button).Color}`,
	);
}

@Tag("Studio")
class ButtonHoverValidation {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("fontWeight sets the weight of the automatic ButtonText label")
	@Test
	public labelWeight() {
		withMounted(400, 200, <Button text="Heavy" fontWeight={Enum.FontWeight.Heavy} />, (mounted) => {
			const label = waitForGuiObject<TextLabel>(mounted.host, "ButtonText");

			Assert.equal(label.FontFace.Weight, Enum.FontWeight.Heavy);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Button.Text in children takes its own fontWeight")
	@Test
	public childTextWeight() {
		withMounted(
			400,
			200,
			<Button>
				<Button.Text text="Custom" fontWeight={Enum.FontWeight.Heavy} />
			</Button>,
			(mounted) => {
				const label = waitForGuiObject<TextLabel>(mounted.host, "ButtonText");

				Assert.equal(label.FontFace.Weight, Enum.FontWeight.Heavy);
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("MouseEnter switches fill and border to the hover intent and still runs the caller handler, MouseLeave reverts")
	@Test
	public hoverColours() {
		const log: string[] = [];

		withMounted(400, 200, stateButton(false, log), (mounted) => {
			const button = waitForGuiObject<ImageButton>(mounted.host, "Button");
			waitForLook(button, DEFAULT_FILL, DEFAULT_BORDER, "resting");

			fireHostEvent(mounted, button, "MouseEnter", 0, 0);
			waitForLook(button, HOVER_FILL, HOVER_BORDER, "hovered");
			Assert.deepEqual(log, ["enter"]);

			fireHostEvent(mounted, button, "MouseLeave", 0, 0);
			waitForLook(button, DEFAULT_FILL, DEFAULT_BORDER, "after MouseLeave");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A disabled Button shows the disabled intent, ignores hover from MouseEnter but still forwards it")
	@Test
	public disabledColours() {
		const log: string[] = [];

		withMounted(400, 200, stateButton(true, log), (mounted) => {
			const button = waitForGuiObject<ImageButton>(mounted.host, "Button");
			waitForLook(button, DISABLED_FILL, DISABLED_BORDER, "disabled");

			fireHostEvent(mounted, button, "MouseEnter", 0, 0);
			settleFrames(3);

			Assert.deepEqual(log, ["enter"], "Expected the caller MouseEnter to run while disabled");
			Assert.equal(button.BackgroundColor3, DISABLED_FILL, "Expected no hover fill while disabled");
			Assert.equal(strokeOf(button).Color, DISABLED_BORDER, "Expected no hover border while disabled");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Disabling a hovered Button and re-enabling it shows the resting colours until a fresh MouseEnter")
	@Test
	public reenableNoStaleHover() {
		const log: string[] = [];

		withMounted(400, 200, stateButton(false, log), (mounted) => {
			const button = waitForGuiObject<ImageButton>(mounted.host, "Button");

			fireHostEvent(mounted, button, "MouseEnter", 0, 0);
			waitForLook(button, HOVER_FILL, HOVER_BORDER, "hovered");

			mounted.update(stateButton(true, log));
			waitForLook(button, DISABLED_FILL, DISABLED_BORDER, "disabled while hovered");

			mounted.update(stateButton(false, log));
			settleFrames(3);
			waitForLook(button, DEFAULT_FILL, DEFAULT_BORDER, "re-enabled");

			fireHostEvent(mounted, button, "MouseEnter", 0, 0);
			waitForLook(button, HOVER_FILL, HOVER_BORDER, "fresh hover");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Children of a Button read its hover flag through HoverButtonContext")
	@Test
	public contextReachesChildren() {
		const log: string[] = [];

		withMounted(400, 200, stateButton(false, log), (mounted) => {
			const button = waitForGuiObject<ImageButton>(mounted.host, "Button");
			findDescendant(button, "ProbeIdle");

			fireHostEvent(mounted, button, "MouseEnter", 0, 0);
			waitForLayout(() => button.FindFirstChild("ProbeHover", true), "Timed out waiting for the probe to report hover");

			fireHostEvent(mounted, button, "MouseLeave", 0, 0);
			waitForLayout(() => button.FindFirstChild("ProbeIdle", true), "Timed out waiting for the probe to report idle");
		});
	}
}

export = ButtonHoverValidation;
