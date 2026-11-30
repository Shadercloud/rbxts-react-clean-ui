import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { BoxShadow } from "../../../Components/Decorator/BoxShadow";
import { STUDIO_SKIP_MESSAGE, findDescendant, withMounted } from "../../Helpers/layout";
import { assertLtrUnchanged, withDirection } from "../../Helpers/direction";

function shadowed(mirror?: boolean, complete = false) {
	return (
		<frame key="Target" BackgroundTransparency={1} Size={UDim2.fromOffset(100, 60)}>
			{complete
				? <BoxShadow completeShadow={{ shadow: "6px 4px 8px 2px", color: new Color3(0, 0, 0), transparency: 0.5 }} mirror={mirror} />
				: <BoxShadow value="6px 4px 8px 2px" mirror={mirror} />}
		</frame>
	);
}

function shadowOf(host: Instance): UIShadow {
	return findDescendant<UIShadow>(host, "BoxShadow");
}

@Tag("Studio")
class BoxShadowRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the shadow is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 300,
			height: 200,
			build: (mirror) => shadowed(mirror),
			verify: (host) => Assert.equal(shadowOf(host).Offset, UDim2.fromOffset(6, 4)),
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the horizontal shadow offset is negated and the vertical one kept, for both value forms")
	@Test
	public negatesX() {
		withMounted(300, 200, withDirection("rtl", shadowed()), (mounted) => {
			Assert.equal(shadowOf(mounted.host).Offset, UDim2.fromOffset(-6, 4));
		});

		withMounted(300, 200, withDirection("rtl", shadowed(undefined, true)), (mounted) => {
			Assert.equal(shadowOf(mounted.host).Offset, UDim2.fromOffset(-6, 4));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl with mirror off the shadow still falls to the right")
	@Test
	public mirrorOffReverts() {
		withMounted(300, 200, withDirection("rtl", shadowed(false)), (mounted) => {
			Assert.equal(shadowOf(mounted.host).Offset, UDim2.fromOffset(6, 4));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A nested ltr provider inside an rtl root keeps the shadow offset as given")
	@Test
	public nestedLtrRestores() {
		withMounted(300, 200, withDirection("rtl", withDirection("ltr", shadowed())), (mounted) => {
			Assert.equal(shadowOf(mounted.host).Offset, UDim2.fromOffset(6, 4));
		});
	}
}

export = BoxShadowRightToLeft;
