import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Box } from "../../../Components/Surface/Box";
import { ThemeProvider } from "../../../Providers/theme.provider";
import { DefaultTheme, extendTheme } from "../../../Theme";
import { STUDIO_SKIP_MESSAGE, findDescendant, withMounted } from "../../Helpers/layout";
import { assertLtrUnchanged, guiNamed, withDirection } from "../../Helpers/direction";

const PADDED_THEME = extendTheme(DefaultTheme, { components: { box: { padding: "2px 16px 2px 4px" } } });

function box(mirror?: boolean) {
	return (
		<ThemeProvider theme={PADDED_THEME}>
			<Box mirror={mirror} box-shadow="6px 4px 8px 2px" Size={UDim2.fromOffset(200, 100)} />
		</ThemeProvider>
	);
}

function parts(host: Instance) {
	const root = guiNamed(host, "Box");

	return { padding: findDescendant<UIPadding>(root, "Padding"), shadow: findDescendant<UIShadow>(root, "BoxBoxShadow") };
}

@Tag("Studio")
class BoxRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the box is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 400,
			height: 200,
			build: (mirror) => box(mirror),
			verify: (host) => {
				const { padding, shadow } = parts(host);

				Assert.equal(padding.PaddingLeft, new UDim(0, 4));
				Assert.equal(padding.PaddingRight, new UDim(0, 16));
				Assert.equal(shadow.Offset, UDim2.fromOffset(6, 4));
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the box swaps its left and right padding and casts its shadow to the left")
	@Test
	public decoratorsMirror() {
		let ltrLeft = 0;
		let ltrRight = 0;

		withMounted(400, 200, box(), (mounted) => {
			const { padding } = parts(mounted.host);
			ltrLeft = padding.PaddingLeft.Offset;
			ltrRight = padding.PaddingRight.Offset;
		});

		withMounted(400, 200, withDirection("rtl", box()), (mounted) => {
			const { padding, shadow } = parts(mounted.host);

			Assert.equal(padding.PaddingLeft.Offset, ltrRight);
			Assert.equal(padding.PaddingRight.Offset, ltrLeft);
			Assert.equal(shadow.Offset, UDim2.fromOffset(-6, 4));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, the shadow stays on the right")
	@Test
	public mirrorOffReverts() {
		withMounted(400, 200, withDirection("rtl", box(false)), (mounted) => {
			Assert.equal(parts(mounted.host).shadow.Offset, UDim2.fromOffset(6, 4));
		});

		withMounted(400, 200, withDirection("rtl", withDirection("ltr", box())), (mounted) => {
			Assert.equal(parts(mounted.host).shadow.Offset, UDim2.fromOffset(6, 4));
		});
	}
}

export = BoxRightToLeft;
