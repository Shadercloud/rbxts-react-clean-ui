import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Modal } from "../../../Components/Interaction/Modal";
import { Button } from "../../../Components/Input/Button";
import { FlexItem } from "../../../Components/Layout/FlexItem";
import { HStack } from "../../../Components/Layout/HStack";
import { Card } from "../../../Components/Surface/Card";
import { Text } from "../../../Components/Typography/Text";
import { STUDIO_SKIP_MESSAGE, assertAlignedLeft, assertAlignedRight, withMounted } from "../../Helpers/layout";
import { assertLeftOf, assertLtrUnchanged, guiNamed, inProviders, withDirection } from "../../Helpers/direction";

const WIDTH = 800;
const HEIGHT = 600;

function modal(mirror?: boolean) {
	return (
		<Modal open={true} width={360} mirror={mirror}>
			<Card.Header>
				<HStack valign="Center" Wraps={false} mirror={mirror}>
					<Text name="ModalTitle" text="Settings" mirror={mirror} />
					<FlexItem name="ModalCloseSlot" align="Right" mirror={mirror}>
						<Button name="ModalClose" icon="times" mirror={mirror} />
					</FlexItem>
				</HStack>
			</Card.Header>
			<Card.Body>
				<Text name="ModalBody" text="Body" mirror={mirror} />
			</Card.Body>
		</Modal>
	);
}

@Tag("Studio")
class ModalRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the modal header row is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: WIDTH,
			height: HEIGHT,
			build: (mirror) => modal(mirror),
			ready: (mounted) => guiNamed(mounted.host, "ModalClose"),
			settle: 10,
			verify: (host) => {
				assertLeftOf(guiNamed(host, "ModalTitle"), guiNamed(host, "ModalClose"), "ltr title first");
				Assert.equal(guiNamed(host, "ModalTitle").LayoutOrder, 0);
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a Card.Header HStack row puts the title at the right and the close button at the left")
	@Test
	public headerMirrored() {
		withMounted(WIDTH, HEIGHT, inProviders(modal(), "rtl"), (mounted) => {
			const title = guiNamed(mounted.host, "ModalTitle");
			const close = guiNamed(mounted.host, "ModalClose");
			const header = guiNamed(mounted.host, "CardHeader");

			assertLeftOf(close, title, "close left of title");
			Assert.equal(title.LayoutOrder, 0);
			Assert.equal(guiNamed(mounted.host, "ModalCloseSlot").LayoutOrder, -1);
			assertAlignedRight(title, header, 24, "title near the header's right edge");
			assertAlignedLeft(close, header, 24, "close near the header's left edge");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, the title stays on the left")
	@Test
	public mirrorOffReverts() {
		withMounted(WIDTH, HEIGHT, inProviders(modal(false), "rtl"), (mounted) => {
			assertLeftOf(guiNamed(mounted.host, "ModalTitle"), guiNamed(mounted.host, "ModalClose"), "mirror off");
		});

		withMounted(WIDTH, HEIGHT, inProviders(withDirection("ltr", modal()), "rtl"), (mounted) => {
			assertLeftOf(guiNamed(mounted.host, "ModalTitle"), guiNamed(mounted.host, "ModalClose"), "nested ltr");
		});
	}
}

export = ModalRightToLeft;
