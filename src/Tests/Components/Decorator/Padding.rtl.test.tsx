import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Padding } from "../../../Components/Decorator/Padding";
import { STUDIO_SKIP_MESSAGE, findDescendant, withMounted } from "../../Helpers/layout";
import { assertLtrUnchanged, withDirection } from "../../Helpers/direction";

function padded(mirror?: boolean) {
	return (
		<frame key="Box" BackgroundTransparency={1} Size={UDim2.fromOffset(200, 100)}>
			<Padding resolvedPadding={{ left: 4, right: 16, top: 2, bottom: 3 }} mirror={mirror} />
			<frame key="Inner" BackgroundTransparency={1} Size={UDim2.fromScale(1, 1)} />
		</frame>
	);
}

function paddingOf(host: Instance): UIPadding {
	return findDescendant<UIPadding>(host, "Padding");
}

@Tag("Studio")
class PaddingRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the padding is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 300,
			height: 200,
			build: (mirror) => padded(mirror),
			verify: (host) => {
				const padding = paddingOf(host);
				Assert.equal(padding.PaddingLeft, new UDim(0, 4));
				Assert.equal(padding.PaddingRight, new UDim(0, 16));
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the left value is applied on the right and the right value on the left, top and bottom unchanged")
	@Test
	public swapsSides() {
		withMounted(300, 200, withDirection("rtl", padded()), (mounted) => {
			const padding = paddingOf(mounted.host);

			Assert.equal(padding.PaddingLeft, new UDim(0, 16));
			Assert.equal(padding.PaddingRight, new UDim(0, 4));
			Assert.equal(padding.PaddingTop, new UDim(0, 2));
			Assert.equal(padding.PaddingBottom, new UDim(0, 3));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl with mirror off the padding keeps left on the left")
	@Test
	public mirrorOffReverts() {
		withMounted(300, 200, withDirection("rtl", padded(false)), (mounted) => {
			const padding = paddingOf(mounted.host);

			Assert.equal(padding.PaddingLeft, new UDim(0, 4));
			Assert.equal(padding.PaddingRight, new UDim(0, 16));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A nested ltr provider inside an rtl root keeps the padding unswapped")
	@Test
	public nestedLtrRestores() {
		withMounted(300, 200, withDirection("rtl", withDirection("ltr", padded())), (mounted) => {
			Assert.equal(paddingOf(mounted.host).PaddingLeft, new UDim(0, 4));
		});
	}
}

export = PaddingRightToLeft;
