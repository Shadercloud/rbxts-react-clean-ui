import { Test, Assert, Decorators, Tag, DisplayName } from "@rbxts/lunit";
import {
	TooltipInsets,
	TooltipLayout,
	TooltipLayoutInput,
	TooltipPlacement,
	TooltipRect,
	computeTooltipLayout,
	getTooltipSafeArea,
	mirrorTooltipPlacement,
} from "../../../Components/Interaction/Tooltip.placement";
import type { Direction } from "../../../Interfaces/semantics";

const { Each } = Decorators;

const NO_SHADOW: TooltipInsets = { top: 0, bottom: 0, left: 0, right: 0 };
const OFFSET_SHADOW: TooltipInsets = { top: 2, bottom: 6, left: 3, right: 9 };
const BOUNDS = getTooltipSafeArea({ width: 400, height: 300 }, 8, 0);

function targetAt(left: number, top: number, width = 30, height = 20): TooltipRect {
	return { left, top, right: left + width, bottom: top + height };
}

function input(
	target: TooltipRect,
	placement: TooltipPlacement | undefined,
	direction: Direction | undefined,
	overrides: Partial<TooltipLayoutInput> = {},
): TooltipLayoutInput {
	return {
		target,
		content: { width: 80, height: 20 },
		bounds: BOUNDS,
		placement,
		pointerSize: 10,
		shadow: NO_SHADOW,
		cornerRadius: 8,
		direction,
		...overrides,
	};
}

function describeLayout(layout: TooltipLayout): string {
	const pointer = layout.pointer;
	const pointerText =
		pointer === undefined
			? "none"
			: `anchor(${pointer.anchor.x},${pointer.anchor.y}) scale(${pointer.scale.x},${pointer.scale.y}) offset(${pointer.offset.x},${pointer.offset.y}) rot ${pointer.rotation}`;

	return (
		`side ${layout.side} anchor(${layout.anchor.x},${layout.anchor.y}) position(${layout.position.x},${layout.position.y}) ` +
		`size(${layout.size.width}x${layout.size.height}) padding(${layout.padding.top},${layout.padding.bottom},${layout.padding.left},${layout.padding.right}) pointer ${pointerText}`
	);
}

function popupLeft(layout: TooltipLayout): number {
	return layout.position.x - layout.anchor.x * layout.size.width;
}

@Tag("Lune")
class TooltipPlacementRightToLeft {
	@Each([
		["Left", "Right"],
		["Right", "Left"],
		["Top", "Top"],
		["Bottom", "Bottom"],
		["Center", "Center"],
		["Auto", "Auto"],
	])
	@DisplayName("Under rtl only Left and Right placements swap")
	@Test
	public mirrorsPlacement(placement: TooltipPlacement, expected: TooltipPlacement) {
		Assert.equal(mirrorTooltipPlacement(placement, "rtl"), expected);
	}

	@Each([["Left"], ["Right"], ["Top"], ["Bottom"], ["Center"], ["Auto"]])
	@DisplayName("Under ltr or with no direction every placement is kept")
	@Test
	public keepsPlacementLtr(placement: TooltipPlacement) {
		Assert.equal(mirrorTooltipPlacement(placement, "ltr"), placement);
		Assert.equal(mirrorTooltipPlacement(placement, undefined), placement);
	}

	@Each([
		["Left", "Right"],
		["Right", "Left"],
	])
	@DisplayName("With room on both sides an rtl Left or Right tooltip is laid out exactly like the opposite ltr side")
	@Test
	public sideSwapsPhysical(placement: TooltipPlacement, physical: TooltipPlacement) {
		const rtl = computeTooltipLayout(input(targetAt(185, 140), placement, "rtl"));
		const ltr = computeTooltipLayout(input(targetAt(185, 140), physical, "ltr"));

		Assert.equal(rtl.side, physical);
		Assert.equal(describeLayout(rtl), describeLayout(ltr));
	}

	@DisplayName("An rtl Left tooltip opens on the right with its anchor and pointer on the left edge")
	@Test
	public leftOpensRight() {
		const layout = computeTooltipLayout(input(targetAt(185, 140), "Left", "rtl"));

		Assert.equal(layout.side, "Right");
		Assert.equal(layout.anchor.x, 0);
		Assert.equal(layout.anchor.y, 0.5);
		Assert.equal(layout.position.x, 215);
		Assert.notUndefined(layout.pointer);
		Assert.equal(layout.pointer!.anchor.x, 0);
		Assert.equal(layout.pointer!.rotation, 135);
	}

	@Each([["Top"], ["Bottom"], ["Center"]])
	@DisplayName("Top, Bottom and Center tooltips that fit are identical under rtl and ltr")
	@Test
	public verticalUnchanged(placement: TooltipPlacement) {
		const rtl = computeTooltipLayout(input(targetAt(185, 140), placement, "rtl"));
		const ltr = computeTooltipLayout(input(targetAt(185, 140), placement, "ltr"));

		Assert.equal(describeLayout(rtl), describeLayout(ltr));
	}

	@DisplayName("An rtl Left tooltip with no room on the right falls back to the left side")
	@Test
	public leftFallsBack() {
		const layout = computeTooltipLayout(input(targetAt(355, 140), "Left", "rtl"));

		Assert.equal(layout.side, "Left");
		Assert.equal(layout.anchor.x, 1);
	}

	@DisplayName("An rtl Right tooltip with no room on the left falls back to the right side")
	@Test
	public rightFallsBack() {
		const layout = computeTooltipLayout(input(targetAt(15, 140), "Right", "rtl"));

		Assert.equal(layout.side, "Right");
		Assert.equal(layout.anchor.x, 0);
	}

	@DisplayName("When Left and Right tie for Auto, ltr picks Right and rtl picks Left")
	@Test
	public autoTieBreak() {
		const tallTarget = targetAt(185, 10, 30, 280);
		const ltr = computeTooltipLayout(input(tallTarget, "Auto", "ltr"));
		const rtl = computeTooltipLayout(input(tallTarget, "Auto", "rtl"));

		Assert.equal(ltr.side, "Right");
		Assert.equal(rtl.side, "Left");
	}

	@DisplayName("A popup wider than the safe area aligns to the left edge under ltr and the right edge under rtl")
	@Test
	public oversizeAlignsEnd() {
		const wide = { content: { width: 500, height: 20 } };
		const ltr = computeTooltipLayout(input(targetAt(185, 140), "Top", "ltr", wide));
		const rtl = computeTooltipLayout(input(targetAt(185, 140), "Top", "rtl", wide));

		Assert.equal(popupLeft(ltr), BOUNDS.left);
		Assert.equal(popupLeft(rtl) + rtl.size.width, BOUNDS.right);
	}

	@Each([[10], [360]])
	@DisplayName("A popup that fits but needs clamping near an edge is clamped exactly as under ltr")
	@Test
	public clampUnchanged(left: number) {
		const rtl = computeTooltipLayout(input(targetAt(left, 140), "Top", "rtl"));
		const ltr = computeTooltipLayout(input(targetAt(left, 140), "Top", "ltr"));

		Assert.equal(describeLayout(rtl), describeLayout(ltr));
	}

	@DisplayName("Omitting the direction gives the same layout as ltr for every placement")
	@Test
	public omittedIsLtr() {
		for (const placement of ["Top", "Bottom", "Left", "Right", "Center", "Auto"] as TooltipPlacement[]) {
			const omitted = computeTooltipLayout(input(targetAt(185, 140), placement, undefined, { shadow: OFFSET_SHADOW }));
			const ltr = computeTooltipLayout(input(targetAt(185, 140), placement, "ltr", { shadow: OFFSET_SHADOW }));

			Assert.equal(describeLayout(omitted), describeLayout(ltr), `placement ${placement}`);
		}
	}
}

export = TooltipPlacementRightToLeft;
