import { Test, Assert, Decorators, Tag, DisplayName } from "@rbxts/lunit";
import { DirectionHelper } from "../../Helpers/direction.helper";
import type { CornerName, Direction, HorizontalSide } from "../../Interfaces/semantics";

const { Each } = Decorators;

const ICON_PAIRS = [
	["chevron-left", "chevron-right"],
	["chevron-circle-left", "chevron-circle-right"],
	["angle-left", "angle-right"],
	["angle-double-left", "angle-double-right"],
	["arrow-left", "arrow-right"],
	["arrow-circle-left", "arrow-circle-right"],
	["arrow-circle-o-left", "arrow-circle-o-right"],
	["long-arrow-left", "long-arrow-right"],
	["caret-left", "caret-right"],
	["caret-square-o-left", "caret-square-o-right"],
	["hand-o-left", "hand-o-right"],
];

function sentinel<T>(): T {
	return {} as unknown as T;
}

function isPositiveZero(value: number): boolean {
	return value === 0 && 1 / value === math.huge;
}

@Tag("Lune")
class DirectionHelperValidation {
	@Each([
		["ltr", "unset", "ltr"],
		["ltr", "true", "ltr"],
		["ltr", "false", "ltr"],
		["rtl", "unset", "rtl"],
		["rtl", "true", "rtl"],
		["rtl", "false", "ltr"],
	])
	@DisplayName("The layout direction is rtl only for an rtl direction whose mirror is not false")
	@Test
	public resolvesLayout(direction: Direction, mirrorName: "unset" | "true" | "false", expected: Direction) {
		const mirror = mirrorName === "unset" ? undefined : mirrorName === "true";

		Assert.equal(
			DirectionHelper.resolveLayoutDirection(direction, mirror),
			expected,
			`resolveLayoutDirection(${direction}, ${mirrorName})`,
		);
	}

	@Each([["Left"], ["Center"], ["Right"]])
	@DisplayName("Under ltr a horizontal side comes back exactly as given")
	@Test
	public sideIdentityLtr(side: HorizontalSide) {
		Assert.equal(DirectionHelper.flipSide(side, "ltr"), side);
	}

	@Each([
		["Left", "Right"],
		["Center", "Center"],
		["Right", "Left"],
	])
	@DisplayName("Under rtl Left and Right swap while Center stays put")
	@Test
	public sideFlipsRtl(side: HorizontalSide, expected: HorizontalSide) {
		Assert.equal(DirectionHelper.flipSide(side, "rtl"), expected);
	}

	@Each([[0], [0.25], [0.5], [1]])
	@DisplayName("Under ltr an anchor X comes back unchanged")
	@Test
	public anchorIdentityLtr(x: number) {
		Assert.equal(DirectionHelper.flipAnchorX(x, "ltr"), x);
	}

	@Each([
		[0, 1],
		[0.25, 0.75],
		[0.5, 0.5],
		[1, 0],
	])
	@DisplayName("Under rtl an anchor X maps to one minus itself")
	@Test
	public anchorFlipsRtl(x: number, expected: number) {
		Assert.equal(DirectionHelper.flipAnchorX(x, "rtl"), expected);
	}

	@Each([
		[0, 0],
		[0.25, 10],
		[1, -5],
	])
	@DisplayName("Under ltr a position X pair keeps both its scale and offset")
	@Test
	public positionIdentityLtr(scale: number, offset: number) {
		const [flippedScale, flippedOffset] = DirectionHelper.flipPositionX(scale, offset, "ltr");

		Assert.equal(flippedScale, scale);
		Assert.equal(flippedOffset, offset);
	}

	@Each([
		[0.25, 10, 0.75, -10],
		[1, -5, 0, 5],
		[0.5, 0, 0.5, 0],
	])
	@DisplayName("Under rtl a position X becomes one minus the scale with the offset negated")
	@Test
	public positionFlipsRtl(scale: number, offset: number, expectedScale: number, expectedOffset: number) {
		const [flippedScale, flippedOffset] = DirectionHelper.flipPositionX(scale, offset, "rtl");

		Assert.equal(flippedScale, expectedScale);
		Assert.equal(flippedOffset, expectedOffset);
	}

	@DisplayName("Under rtl a zero position offset stays positive zero instead of becoming negative zero")
	@Test
	public positionZeroOffset() {
		const [, offset] = DirectionHelper.flipPositionX(0, 0, "rtl");

		Assert.true(isPositiveZero(offset), `Expected +0, got ${offset} (1/x = ${1 / offset})`);
	}

	@Each([["TopLeft"], ["TopRight"], ["BottomLeft"], ["BottomRight"]])
	@DisplayName("Under ltr a corner name comes back unchanged")
	@Test
	public cornerIdentityLtr(corner: CornerName) {
		Assert.equal(DirectionHelper.flipCorner(corner, "ltr"), corner);
	}

	@Each([
		["TopLeft", "TopRight"],
		["TopRight", "TopLeft"],
		["BottomLeft", "BottomRight"],
		["BottomRight", "BottomLeft"],
	])
	@DisplayName("Under rtl a corner swaps left and right but keeps top and bottom")
	@Test
	public cornerFlipsRtl(corner: CornerName, expected: CornerName) {
		Assert.equal(DirectionHelper.flipCorner(corner, "rtl"), expected);
	}

	@Each([[0], [1], [2], [-3], [7]])
	@DisplayName("Under ltr a LayoutOrder comes back unchanged")
	@Test
	public orderIdentityLtr(order: number) {
		Assert.equal(DirectionHelper.flipLayoutOrder(order, "ltr"), order);
	}

	@Each([
		[1, -1],
		[2, -2],
		[-3, 3],
	])
	@DisplayName("Under rtl a LayoutOrder is negated so a horizontal list reverses")
	@Test
	public orderFlipsRtl(order: number, expected: number) {
		Assert.equal(DirectionHelper.flipLayoutOrder(order, "rtl"), expected);
	}

	@DisplayName("Under rtl a LayoutOrder of zero stays positive zero")
	@Test
	public orderZeroStaysZero() {
		const flipped = DirectionHelper.flipLayoutOrder(0, "rtl");

		Assert.true(isPositiveZero(flipped), `Expected +0, got ${flipped} (1/x = ${1 / flipped})`);
	}

	@Each(ICON_PAIRS)
	@DisplayName("Under rtl each directional icon swaps with its partner in both directions")
	@Test
	public iconPairsSwap(left: string, right: string) {
		Assert.equal(DirectionHelper.flipIcon(left, "rtl"), right);
		Assert.equal(DirectionHelper.flipIcon(right, "rtl"), left);
	}

	@Each(ICON_PAIRS)
	@DisplayName("Under ltr directional icons keep their own name")
	@Test
	public iconPairsLtr(left: string, right: string) {
		Assert.equal(DirectionHelper.flipIcon(left, "ltr"), left);
		Assert.equal(DirectionHelper.flipIcon(right, "ltr"), right);
	}

	@Each([
		["chevron-up"],
		["chevron-down"],
		["arrow-up"],
		["caret-down"],
		["rotate-left"],
		["rotate-right"],
		["undo"],
		["refresh"],
		["step-forward"],
		["fast-backward"],
		["align-left"],
		["align-right"],
		["quote-left"],
		["quote-right"],
		["toggle-left"],
		["toggle-right"],
		["check"],
		["bars"],
		[""],
	])
	@DisplayName("Under rtl non-directional, vertical and deliberately unpaired icons come back unchanged")
	@Test
	public iconUnpairedKept(name: string) {
		Assert.equal(DirectionHelper.flipIcon(name, "rtl"), name);
	}

	@DisplayName("Under ltr the enum, Vector2 and UDim2 helpers return the very value they were given")
	@Test
	public datatypeIdentityLtr() {
		const alignment = sentinel<Enum.HorizontalAlignment>();
		const textAlignment = sentinel<Enum.TextXAlignment>();
		const anchor = sentinel<Vector2>();
		const position = sentinel<UDim2>();
		const corner = sentinel<Enum.StartCorner>();
		const scrollBar = sentinel<Enum.VerticalScrollBarPosition>();

		Assert.true(DirectionHelper.flipHorizontalAlignment(alignment, "ltr") === alignment, "flipHorizontalAlignment");
		Assert.true(DirectionHelper.flipTextXAlignment(textAlignment, "ltr") === textAlignment, "flipTextXAlignment");
		Assert.true(DirectionHelper.flipAnchorPoint(anchor, "ltr") === anchor, "flipAnchorPoint");
		Assert.true(DirectionHelper.flipPosition(position, "ltr") === position, "flipPosition");
		Assert.true(DirectionHelper.flipStartCorner(corner, "ltr") === corner, "flipStartCorner");
		Assert.true(DirectionHelper.flipVerticalScrollBarPosition(scrollBar, "ltr") === scrollBar, "flipVerticalScrollBarPosition");
	}

	@DisplayName("Under ltr an unset scroll bar position stays unset so the engine default applies")
	@Test
	public scrollBarUnsetLtr() {
		Assert.undefined(DirectionHelper.flipVerticalScrollBarPosition(undefined, "ltr"));
	}
}

export = DirectionHelperValidation;
