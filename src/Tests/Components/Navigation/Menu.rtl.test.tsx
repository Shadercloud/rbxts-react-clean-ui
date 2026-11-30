import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Menu } from "../../../Components/Navigation/Menu";
import { DefaultIconSet } from "../../../Theme";
import { STUDIO_SKIP_MESSAGE, findDescendant, settleFrames, withMounted } from "../../Helpers/layout";
import { assertLeftOf, assertLtrUnchanged, guiNamed, inProviders, withDirection } from "../../Helpers/direction";

function menu(mirror?: boolean) {
	return (
		<frame key="Area" BackgroundTransparency={1} Size={UDim2.fromOffset(300, 400)}>
			<Menu title="Main" mirror={mirror}>
				<Menu.Item name="HomeItem" title="Home" icon="arrow-right" mirror={mirror} />
				<Menu.Item name="ToolsItem" title="Tools" icon="star" mirror={mirror} />
			</Menu>
		</frame>
	);
}

function ready(host: Instance) {
	guiNamed(host, "MenuTitle");
	guiNamed(host, "HomeItem");
	settleFrames(10);
}

function itemParts(host: Instance) {
	const item = guiNamed(host, "HomeItem");

	return { item, icon: findDescendant<ImageLabel>(item, "ButtonIcon"), text: findDescendant<TextLabel>(item, "ButtonText") };
}

@Tag("Studio")
class MenuRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the menu is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 400,
			height: 500,
			build: (mirror) => menu(mirror),
			ready: (mounted) => ready(mounted.host),
			verify: (host) => {
				Assert.equal(guiNamed(host, "MenuToggleButton").LayoutOrder, 1);
				Assert.equal(guiNamed(host, "MenuTitle").LayoutOrder, 2);
				assertLeftOf(guiNamed(host, "MenuToggleButton"), guiNamed(host, "MenuTitle"), "ltr toggle first");
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the bars toggle is at the right of the header with the title to its left")
	@Test
	public headerMirrored() {
		withMounted(400, 500, inProviders(menu(), "rtl"), (mounted) => {
			ready(mounted.host);
			const toggle = guiNamed(mounted.host, "MenuToggleButton");
			const title = guiNamed(mounted.host, "MenuTitle");

			Assert.equal(toggle.LayoutOrder, -1);
			Assert.equal(title.LayoutOrder, -2);
			assertLeftOf(title, toggle, "title left of toggle");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl each item shows its icon after the text and a directional icon points the other way")
	@Test
	public itemsMirrored() {
		withMounted(400, 500, inProviders(menu(), "rtl"), (mounted) => {
			ready(mounted.host);
			const { icon, text } = itemParts(mounted.host);

			assertLeftOf(text, icon, "text left of icon");
			Assert.equal(icon.Image, `rbxassetid://${DefaultIconSet["arrow-left"]}`);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, the toggle and item icons lead")
	@Test
	public mirrorOffReverts() {
		withMounted(400, 500, inProviders(menu(false), "rtl"), (mounted) => {
			ready(mounted.host);
			const { icon, text } = itemParts(mounted.host);

			assertLeftOf(guiNamed(mounted.host, "MenuToggleButton"), guiNamed(mounted.host, "MenuTitle"), "mirror off header");
			assertLeftOf(icon, text, "mirror off item");
		});

		withMounted(400, 500, inProviders(withDirection("ltr", menu()), "rtl"), (mounted) => {
			ready(mounted.host);
			assertLeftOf(guiNamed(mounted.host, "MenuToggleButton"), guiNamed(mounted.host, "MenuTitle"), "nested ltr");
		});
	}
}

export = MenuRightToLeft;
