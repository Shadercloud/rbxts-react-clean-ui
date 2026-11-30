import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Tooltip } from "../../../Components/Interaction/Tooltip";
import { SpacingHelper } from "../../../Helpers";
import { SizeElementProps } from "../../../Interfaces";
import { OverlayProvider } from "../../../Providers/overlay.provider";
import { DefaultTheme } from "../../../Theme";
import {
	STUDIO_SKIP_MESSAGE,
	findDescendant,
	settleFrames,
	sizeConstraintsOf,
	waitForGuiObject,
	waitForLayout,
	withMounted,
} from "../../Helpers/layout";

const SHORT_TEXT = "Hint";
const LONG_TEXT = "This tooltip explains a setting in a sentence that is far too long for one narrow line";

const PADDING = SpacingHelper.ResolveNumberPadding(
	SpacingHelper.GetPadding(DefaultTheme, undefined, DefaultTheme.components.tooltip.spacing),
);
const PADDING_X = PADDING.left + PADDING.right;

function sizedTooltip(content: string, size: SizeElementProps) {
	return (
		<OverlayProvider>
			<Tooltip
				content={content}
				open={true}
				width={size.width}
				minWidth={size.minWidth}
				maxWidth={size.maxWidth}
			>
				<frame
					key="SizeTarget"
					BackgroundTransparency={1}
					Size={UDim2.fromOffset(100, 40)}
					Position={UDim2.fromOffset(100, 300)}
				/>
			</Tooltip>
		</OverlayProvider>
	);
}

interface Popup {
	content: Frame;
	text: TextLabel;
}

function waitForPopup(host: Instance): Popup {
	waitForGuiObject<Frame>(host, "OverlayProvider");
	const popup = waitForGuiObject<CanvasGroup>(host, "Tooltip");
	const content = waitForGuiObject<Frame>(popup, "Content");
	const text = waitForGuiObject<TextLabel>(content, "TooltipText", (label) => label.TextBounds.Y > 0);
	settleFrames(3);

	return { content, text };
}

@Tag("Studio")
class TooltipSizeValidation {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("maxWidth 120 keeps the surface within 120px and wraps long text over several lines")
	@Test
	public maxWidthWraps() {
		withMounted(600, 400, sizedTooltip(LONG_TEXT, { maxWidth: 120 }), (mounted) => {
			const popup = waitForPopup(mounted.host);

			Assert.true(
				popup.content.AbsoluteSize.X <= 120.5,
				`Expected the Content surface to be at most 120px wide, got ${popup.content.AbsoluteSize.X}`,
			);
			Assert.true(
				popup.text.AbsoluteSize.Y > popup.text.TextSize * 1.5,
				`Expected TooltipText to wrap onto several lines, got height ${popup.text.AbsoluteSize.Y} at TextSize ${popup.text.TextSize}`,
			);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("width 150 fixes the surface at 150px")
	@Test
	public fixedWidth() {
		withMounted(600, 400, sizedTooltip(LONG_TEXT, { width: 150 }), (mounted) => {
			const popup = waitForPopup(mounted.host);

			waitForLayout(
				() => (math.abs(popup.content.AbsoluteSize.X - 150) <= 0.5 ? true : undefined),
				`Timed out waiting for a 150px Content surface, got ${popup.content.AbsoluteSize.X}`,
			);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Without size props the surface has no SizeConstraint and hugs its text plus padding")
	@Test
	public unsizedUnchanged() {
		withMounted(600, 400, sizedTooltip(SHORT_TEXT, {}), (mounted) => {
			const popup = waitForPopup(mounted.host);

			Assert.equal(sizeConstraintsOf(popup.content).size(), 0, "Expected no UISizeConstraint on Content");
			Assert.equal(popup.content.Size, UDim2.fromOffset(0, 0));
			Assert.equal(popup.content.AutomaticSize, Enum.AutomaticSize.XY);
			Assert.true(
				math.abs(popup.content.AbsoluteSize.X - (popup.text.AbsoluteSize.X + PADDING_X)) <= 1,
				`Expected Content (${popup.content.AbsoluteSize.X}) to be the text width (${popup.text.AbsoluteSize.X}) plus ${PADDING_X}px padding`,
			);
			Assert.undefined(findDescendant(popup.content, "TooltipText").FindFirstChild("SizeConstraint"));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("minWidth 700 applies inside the padding, so the surface is 700px plus its left and right padding")
	@Test
	public minWidthPlusPadding() {
		withMounted(900, 400, sizedTooltip(SHORT_TEXT, { minWidth: 700 }), (mounted) => {
			const popup = waitForPopup(mounted.host);
			const expected = 700 + PADDING_X;

			waitForLayout(
				() => (math.abs(popup.content.AbsoluteSize.X - expected) <= 0.5 ? true : undefined),
				`Timed out waiting for a ${expected}px Content surface, got ${popup.content.AbsoluteSize.X}`,
			);
		});
	}
}

export = TooltipSizeValidation;
