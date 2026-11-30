import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Icon } from "../../../Components/Surface/Icon";
import { DefaultIconSet } from "../../../Theme";
import { IconName } from "../../../Interfaces/";
import { STUDIO_SKIP_MESSAGE, findDescendant, waitForDescendant, withMounted } from "../../Helpers/layout";
import { assertLtrUnchanged, withDirection } from "../../Helpers/direction";

function image(name: string): string {
	return `rbxassetid://${DefaultIconSet[name as keyof typeof DefaultIconSet]}`;
}

function icons(mirror?: boolean) {
	return (
		<frame key="Icons" BackgroundTransparency={1} Size={UDim2.fromOffset(300, 100)}>
			<uilistlayout key="IconsLayout" FillDirection={Enum.FillDirection.Horizontal} SortOrder={Enum.SortOrder.LayoutOrder} />
			<Icon name="Left" icon="chevron-left" mirror={mirror} LayoutOrder={1} />
			<Icon name="Rotated" icon="chevron-right" Rotation={90} mirror={mirror} LayoutOrder={2} />
			<Icon name="Star" icon="star" Rotation={30} mirror={mirror} LayoutOrder={3} />
			<Icon name="Up" icon="chevron-up" mirror={mirror} LayoutOrder={4} />
		</frame>
	);
}

function single(icon: IconName, mirror?: boolean, rotation?: number) {
	return <Icon name="Subject" icon={icon} Rotation={rotation} mirror={mirror} />;
}

function subject(host: Instance): ImageLabel {
	return waitForDescendant<ImageLabel>(host, "Subject", () => true);
}

@Tag("Studio")
class IconRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off icons and rotations are identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 400,
			height: 200,
			build: (mirror) => icons(mirror),
			verify: (host) => {
				Assert.equal(findDescendant<ImageLabel>(host, "Left").Image, image("chevron-left"));
				Assert.equal(findDescendant<ImageLabel>(host, "Rotated").Rotation, 90);
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([
		["chevron-left", "chevron-right"],
		["chevron-right", "chevron-left"],
		["arrow-right", "arrow-left"],
	])
	@DisplayName("Under rtl a directional icon is drawn with its partner's image")
	@Test
	public pairSwaps(icon: IconName, partner: string) {
		withMounted(200, 100, withDirection("rtl", single(icon)), (mounted) => {
			Assert.equal(subject(mounted.host).Image, image(partner));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a swapped icon's rotation is negated so it still points the same way vertically")
	@Test
	public rotationNegated() {
		withMounted(200, 100, withDirection("rtl", single("chevron-right", undefined, 90)), (mounted) => {
			const icon = subject(mounted.host);

			Assert.equal(icon.Image, image("chevron-left"));
			Assert.equal(icon.Rotation, -90);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a non-directional or vertical icon keeps its image and rotation")
	@Test
	public unpairedKept() {
		withMounted(200, 100, withDirection("rtl", single("star", undefined, 30)), (mounted) => {
			Assert.equal(subject(mounted.host).Image, image("star"));
			Assert.equal(subject(mounted.host).Rotation, 30);
		});

		withMounted(200, 100, withDirection("rtl", single("chevron-up")), (mounted) => {
			Assert.equal(subject(mounted.host).Image, image("chevron-up"));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, a directional icon keeps its own image and rotation")
	@Test
	public mirrorOffReverts() {
		withMounted(200, 100, withDirection("rtl", single("chevron-right", false, 90)), (mounted) => {
			Assert.equal(subject(mounted.host).Image, image("chevron-right"));
			Assert.equal(subject(mounted.host).Rotation, 90);
		});

		withMounted(200, 100, withDirection("rtl", withDirection("ltr", single("chevron-left"))), (mounted) => {
			Assert.equal(subject(mounted.host).Image, image("chevron-left"));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a spinning directional icon is swapped exactly once")
	@Test
	public spinningSwapsOnce() {
		withMounted(
			200,
			100,
			withDirection("rtl", <Icon name="Subject" icon="arrow-right" spinning={true} />),
			(mounted) => {
				const wrapper = waitForDescendant<Frame>(mounted.host, "Subject", () => true);
				const inner = waitForDescendant<ImageLabel>(wrapper, "Icon", () => true);

				Assert.equal(inner.Image, image("arrow-left"));
			},
		);
	}
}

export = IconRightToLeft;
