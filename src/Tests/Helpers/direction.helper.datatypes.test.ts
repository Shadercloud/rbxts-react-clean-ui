import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";
import { DirectionHelper } from "../../Helpers/direction.helper";
import { STUDIO_SKIP_MESSAGE } from "./layout";

const { Skip } = Decorators;

@Tag("Studio")
class DirectionHelperDatatypes {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl HorizontalAlignment Left and Right swap and Center is kept")
	@Test
	public horizontalAlignmentRtl() {
		Assert.equal(DirectionHelper.flipHorizontalAlignment(Enum.HorizontalAlignment.Left, "rtl"), Enum.HorizontalAlignment.Right);
		Assert.equal(DirectionHelper.flipHorizontalAlignment(Enum.HorizontalAlignment.Right, "rtl"), Enum.HorizontalAlignment.Left);
		Assert.equal(DirectionHelper.flipHorizontalAlignment(Enum.HorizontalAlignment.Center, "rtl"), Enum.HorizontalAlignment.Center);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl TextXAlignment Left and Right swap and Center is kept")
	@Test
	public textXAlignmentRtl() {
		Assert.equal(DirectionHelper.flipTextXAlignment(Enum.TextXAlignment.Left, "rtl"), Enum.TextXAlignment.Right);
		Assert.equal(DirectionHelper.flipTextXAlignment(Enum.TextXAlignment.Right, "rtl"), Enum.TextXAlignment.Left);
		Assert.equal(DirectionHelper.flipTextXAlignment(Enum.TextXAlignment.Center, "rtl"), Enum.TextXAlignment.Center);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl an AnchorPoint mirrors its X and keeps its Y")
	@Test
	public anchorPointRtl() {
		Assert.equal(DirectionHelper.flipAnchorPoint(new Vector2(0, 0.5), "rtl"), new Vector2(1, 0.5));
		Assert.equal(DirectionHelper.flipAnchorPoint(new Vector2(0.25, 1), "rtl"), new Vector2(0.75, 1));
		Assert.equal(DirectionHelper.flipAnchorPoint(new Vector2(0.5, 0), "rtl"), new Vector2(0.5, 0));
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a UDim2 mirrors its X to one minus the scale with a negated offset and keeps its Y")
	@Test
	public positionRtl() {
		Assert.equal(DirectionHelper.flipPosition(new UDim2(0.25, 10, 0.5, 4), "rtl"), new UDim2(0.75, -10, 0.5, 4));
		Assert.equal(DirectionHelper.flipPosition(UDim2.fromOffset(5, 5), "rtl"), new UDim2(1, -5, 0, 5));
		Assert.equal(DirectionHelper.flipPosition(UDim2.fromScale(1, 0), "rtl"), UDim2.fromScale(0, 0));
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl each StartCorner swaps left and right and keeps top and bottom")
	@Test
	public startCornerRtl() {
		Assert.equal(DirectionHelper.flipStartCorner(Enum.StartCorner.TopLeft, "rtl"), Enum.StartCorner.TopRight);
		Assert.equal(DirectionHelper.flipStartCorner(Enum.StartCorner.TopRight, "rtl"), Enum.StartCorner.TopLeft);
		Assert.equal(DirectionHelper.flipStartCorner(Enum.StartCorner.BottomLeft, "rtl"), Enum.StartCorner.BottomRight);
		Assert.equal(DirectionHelper.flipStartCorner(Enum.StartCorner.BottomRight, "rtl"), Enum.StartCorner.BottomLeft);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the scroll bar moves to the left, an unset position counting as the default right")
	@Test
	public scrollBarRtl() {
		Assert.equal(DirectionHelper.flipVerticalScrollBarPosition(undefined, "rtl"), Enum.VerticalScrollBarPosition.Left);
		Assert.equal(DirectionHelper.flipVerticalScrollBarPosition(Enum.VerticalScrollBarPosition.Right, "rtl"), Enum.VerticalScrollBarPosition.Left);
		Assert.equal(DirectionHelper.flipVerticalScrollBarPosition(Enum.VerticalScrollBarPosition.Left, "rtl"), Enum.VerticalScrollBarPosition.Right);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under ltr real enum, Vector2 and UDim2 values come back equal to the input")
	@Test
	public datatypesLtr() {
		const anchor = new Vector2(0.25, 1);
		const position = new UDim2(0.25, 10, 0.5, 4);

		Assert.equal(DirectionHelper.flipHorizontalAlignment(Enum.HorizontalAlignment.Left, "ltr"), Enum.HorizontalAlignment.Left);
		Assert.equal(DirectionHelper.flipTextXAlignment(Enum.TextXAlignment.Right, "ltr"), Enum.TextXAlignment.Right);
		Assert.equal(DirectionHelper.flipAnchorPoint(anchor, "ltr"), anchor);
		Assert.equal(DirectionHelper.flipPosition(position, "ltr"), position);
		Assert.equal(DirectionHelper.flipStartCorner(Enum.StartCorner.TopLeft, "ltr"), Enum.StartCorner.TopLeft);
		Assert.equal(DirectionHelper.flipVerticalScrollBarPosition(Enum.VerticalScrollBarPosition.Right, "ltr"), Enum.VerticalScrollBarPosition.Right);
	}
}

export = DirectionHelperDatatypes;
