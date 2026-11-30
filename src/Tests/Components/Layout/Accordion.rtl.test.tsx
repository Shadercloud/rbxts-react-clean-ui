import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Accordion } from "../../../Components/Layout/Accordion";
import { DefaultIconSet } from "../../../Theme";
import { STUDIO_SKIP_MESSAGE, findDescendant, withMounted } from "../../Helpers/layout";
import { assertLeftOf, assertLtrUnchanged, assertOrderedLeftToRight, guiNamed, withDirection } from "../../Helpers/direction";

const WIDTH = 500;
const HEIGHT = 400;

function accordion(mirror?: boolean, open = "one") {
	return (
		<Accordion defaultValue={open} animationDuration={0} mirror={mirror}>
			<Accordion.Item value="one">
				<Accordion.Header text="Section one" icon="star" />
				<Accordion.Content text="Content for section one." />
			</Accordion.Item>
			<Accordion.Item value="two">
				<Accordion.Header text="Section two" />
				<Accordion.Content text="Content for section two." />
			</Accordion.Item>
		</Accordion>
	);
}

function headerParts(host: Instance) {
	const header = guiNamed(host, "AccordionHeaderButton-one");

	return {
		icon: findDescendant<ImageLabel>(header, "AccordionHeaderIcon"),
		text: findDescendant<GuiObject>(header, "AccordionHeaderTextContainer"),
		chevron: findDescendant<GuiObject>(header, "AccordionChevronContainer"),
		chevronIcon: findDescendant<ImageLabel>(header, "AccordionChevronIcon"),
	};
}

@Tag("Studio")
class AccordionRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the accordion is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: WIDTH,
			height: HEIGHT,
			build: (mirror) => accordion(mirror),
			ready: (mounted) => guiNamed(mounted.host, "AccordionContentText"),
			verify: (host) => {
				const parts = headerParts(host);

				assertOrderedLeftToRight([parts.icon, parts.text, parts.chevron], "ltr header row");
				Assert.equal(parts.icon.LayoutOrder, 0);
				Assert.equal(parts.text.LayoutOrder, 0);
				Assert.equal(parts.chevron.LayoutOrder, 0);
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the header icon is on the right, then the text, and the chevron moves to the left edge")
	@Test
	public headerReversed() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", accordion()), (mounted) => {
			const parts = headerParts(mounted.host);

			assertLeftOf(parts.text, parts.icon, "text left of icon");
			assertLeftOf(parts.chevron, parts.text, "chevron left of text");
			Assert.equal(parts.icon.LayoutOrder, 0);
			Assert.equal(parts.text.LayoutOrder, -1);
			Assert.equal(parts.chevron.LayoutOrder, -2);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the chevron keeps chevron-down and the same open rotation as ltr")
	@Test
	public chevronUnchanged() {
		let ltrRotation = 0;

		withMounted(WIDTH, HEIGHT, accordion(), (mounted) => {
			guiNamed(mounted.host, "AccordionContentText");
			ltrRotation = headerParts(mounted.host).chevronIcon.Rotation;
		});

		withMounted(WIDTH, HEIGHT, withDirection("rtl", accordion()), (mounted) => {
			guiNamed(mounted.host, "AccordionContentText");
			const chevron = headerParts(mounted.host).chevronIcon;

			Assert.equal(chevron.Image, `rbxassetid://${DefaultIconSet["chevron-down"]}`);
			Assert.equal(chevron.Rotation, ltrRotation);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, the chevron stays on the right")
	@Test
	public mirrorOffReverts() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", accordion(false)), (mounted) => {
			const parts = headerParts(mounted.host);
			assertOrderedLeftToRight([parts.icon, parts.text, parts.chevron], "mirror off");
		});

		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", accordion())), (mounted) => {
			const parts = headerParts(mounted.host);
			assertOrderedLeftToRight([parts.icon, parts.text, parts.chevron], "nested ltr");
		});
	}
}

export = AccordionRightToLeft;
