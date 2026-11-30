import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Card } from "../../../Components/Surface/Card";
import { Text } from "../../../Components/Typography/Text";
import { ThemeProvider } from "../../../Providers/theme.provider";
import { DefaultTheme, extendTheme } from "../../../Theme";
import { STUDIO_SKIP_MESSAGE, findDescendant, withMounted } from "../../Helpers/layout";
import { assertLtrUnchanged, guiNamed, withDirection } from "../../Helpers/direction";

const CORNER_THEME = extendTheme(DefaultTheme, {
	components: {
		card: {
			header: { cornerRadius: { topLeft: "4px", topRight: "12px", bottomLeft: "0px", bottomRight: "6px" } },
		},
	},
});

function card(mirror?: boolean) {
	return (
		<ThemeProvider theme={CORNER_THEME}>
			<frame key="Area" BackgroundTransparency={1} Size={UDim2.fromOffset(400, 300)}>
				<Card mirror={mirror} width="100%">
					<Card.Header>
						<Text name="HeaderText" text="Header" mirror={mirror} />
					</Card.Header>
					<Card.Body>
						<Text name="BodyText" text="Body" mirror={mirror} />
					</Card.Body>
				</Card>
			</frame>
		</ThemeProvider>
	);
}

function headerCorners(host: Instance): UICorner {
	return findDescendant<UICorner>(guiNamed(host, "CardHeader"), "Corners");
}

@Tag("Studio")
class CardRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the card is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 500,
			height: 400,
			build: (mirror) => card(mirror),
			ready: (mounted) => guiNamed(mounted.host, "BodyText"),
			verify: (host) => {
				const corners = headerCorners(host);

				Assert.equal(corners.TopLeftRadius, new UDim(0, 4));
				Assert.equal(corners.TopRightRadius, new UDim(0, 12));
				Assert.equal(corners.BottomRightRadius, new UDim(0, 6));
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl an asymmetric header swaps its left and right corner radii")
	@Test
	public cornersSwap() {
		withMounted(500, 400, withDirection("rtl", card()), (mounted) => {
			const corners = headerCorners(mounted.host);

			Assert.equal(corners.TopLeftRadius, new UDim(0, 12));
			Assert.equal(corners.TopRightRadius, new UDim(0, 4));
			Assert.equal(corners.BottomLeftRadius, new UDim(0, 6));
			Assert.equal(corners.BottomRightRadius, new UDim(0, 0));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, header corners stay as themed")
	@Test
	public mirrorOffReverts() {
		withMounted(500, 400, withDirection("rtl", card(false)), (mounted) => {
			Assert.equal(headerCorners(mounted.host).TopLeftRadius, new UDim(0, 4));
		});

		withMounted(500, 400, withDirection("rtl", withDirection("ltr", card())), (mounted) => {
			Assert.equal(headerCorners(mounted.host).TopLeftRadius, new UDim(0, 4));
		});
	}
}

export = CardRightToLeft;
