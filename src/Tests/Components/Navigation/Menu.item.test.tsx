import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Menu } from "../../../Components/Navigation/Menu";
import { ColorHelper } from "../../../Helpers";
import { Intent } from "../../../Interfaces";
import { RegistryProvider } from "../../../Providers/registry.provider";
import { DefaultTheme } from "../../../Theme";
import { STUDIO_SKIP_MESSAGE, waitForGuiObject, waitForLayout, withMounted } from "../../Helpers/layout";

const LONG_TITLE = "Delete every saved game";

function menuWith(items: React.ReactElement[]) {
	return (
		<RegistryProvider>
			<Menu title="Main">{items}</Menu>
		</RegistryProvider>
	);
}

function intentFill(intent: Intent, state: "default" | "disabled"): Color3 {
	return ColorHelper.getIntentColors(DefaultTheme, intent, state, DefaultTheme.components.button.intents).backgroundColor;
}

function itemTitled(menu: Instance, title: string): ImageButton | undefined {
	for (const descendant of menu.GetDescendants()) {
		if (!descendant.IsA("ImageButton")) continue;

		const label = descendant.FindFirstChild("ButtonText", true) as TextLabel | undefined;
		if (label !== undefined && label.Text === title && label.FindFirstAncestorWhichIsA("ImageButton") === descendant) {
			return descendant;
		}
	}

	return undefined;
}

function waitForItem(menu: Instance, title: string): ImageButton {
	return waitForLayout(() => {
		const item = itemTitled(menu, title);
		return item !== undefined && item.AbsoluteSize.X > 0 ? item : undefined;
	}, `Timed out waiting for a laid-out Menu.Item titled "${title}"`);
}

function waitForSameWidth(items: ImageButton[], label: string) {
	waitForLayout(() => {
		const width = items[0].AbsoluteSize.X;
		return items.every((item) => math.abs(item.AbsoluteSize.X - width) <= 1) ? true : undefined;
	}, `${label}: timed out waiting for the grouped items to share one width (${items.map((item) => item.AbsoluteSize.X).join(", ")})`);
}

@Tag("Studio")
class MenuItemPropsValidation {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("intent=danger reaches the item's ImageButton as the danger fill")
	@Test
	public dangerIntent() {
		withMounted(400, 400, menuWith([<Menu.Item key="Danger" title="Delete" intent="danger" />]), (mounted) => {
			const item = waitForItem(waitForGuiObject<ImageLabel>(mounted.host, "Menu"), "Delete");
			const danger = intentFill("danger", "default");

			Assert.true(danger !== intentFill("primary", "default"), "Expected the danger fill to differ from primary");
			Assert.equal(item.BackgroundColor3, danger);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("disabled reaches the item's ImageButton as Active=false with the disabled fill")
	@Test
	public disabledItem() {
		withMounted(400, 400, menuWith([<Menu.Item key="Off" title="Locked" disabled={true} />]), (mounted) => {
			const item = waitForItem(waitForGuiObject<ImageLabel>(mounted.host, "Menu"), "Locked");

			Assert.false(item.Active, "Expected a disabled Menu.Item to be inactive");
			Assert.equal(item.BackgroundColor3, intentFill("primary", "disabled"));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A plain item is still named MenuItem and shares the group width with a longer item")
	@Test
	public plainGrouped() {
		withMounted(
			400,
			400,
			menuWith([<Menu.Item key="Long" title={LONG_TITLE} />, <Menu.Item key="Short" title="Home" />]),
			(mounted) => {
				const menu = waitForGuiObject<ImageLabel>(mounted.host, "Menu");
				const long = waitForItem(menu, LONG_TITLE);
				const short = waitForItem(menu, "Home");

				Assert.equal(short.Name, "MenuItem");
				Assert.equal(long.Name, "MenuItem");
				waitForSameWidth([long, short], "plain items");
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("name renames the item's ImageButton and group={false} keeps it at its own content width")
	@Test
	public overridesApply() {
		withMounted(
			400,
			400,
			menuWith([
				<Menu.Item key="Long" title={LONG_TITLE} />,
				<Menu.Item key="Named" title="Named" name="CustomItem" />,
				<Menu.Item key="Solo" title="Solo" group={false} />,
			]),
			(mounted) => {
				const menu = waitForGuiObject<ImageLabel>(mounted.host, "Menu");
				const long = waitForItem(menu, LONG_TITLE);
				const named = waitForItem(menu, "Named");
				const solo = waitForItem(menu, "Solo");

				Assert.equal(named.Name, "CustomItem");
				waitForSameWidth([long, named], "named grouped item");
				Assert.true(
					solo.AbsoluteSize.X < long.AbsoluteSize.X - 1,
					`Expected the group={false} item (${solo.AbsoluteSize.X}px) to stay narrower than the grouped width (${long.AbsoluteSize.X}px)`,
				);
			},
		);
	}
}

export = MenuItemPropsValidation;
