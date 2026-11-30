import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Tabs } from "../../../Components/Layout/Tabs";
import { STUDIO_SKIP_MESSAGE, assertAlignedRight, findDescendant, withMounted } from "../../Helpers/layout";
import {
	assertLeftOf,
	assertLtrUnchanged,
	assertOrderedLeftToRight,
	assertOrderedRightToLeft,
	guiNamed,
	withDirection,
} from "../../Helpers/direction";

const WIDTH = 600;
const HEIGHT = 300;

function tabs(mirror?: boolean) {
	return (
		<Tabs defaultValue="one" mirror={mirror}>
			<Tabs.List>
				<Tabs.Title value="one" text="One" icon="star" />
				<Tabs.Title value="two" text="Two" />
				<Tabs.Title value="three" text="Three" />
			</Tabs.List>
			<Tabs.Body>
				<Tabs.Content value="one">
					<frame key="OneContent" BackgroundTransparency={1} Size={UDim2.fromOffset(100, 40)} />
				</Tabs.Content>
			</Tabs.Body>
		</Tabs>
	);
}

function titles(host: Instance): GuiObject[] {
	return ["one", "two", "three"].map((value) => guiNamed(host, `TabButton-${value}`));
}

@Tag("Studio")
class TabsRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the tabs are identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: WIDTH,
			height: HEIGHT,
			build: (mirror) => tabs(mirror),
			ready: (mounted) => guiNamed(mounted.host, "TabButton-three"),
			verify: (host) => {
				const one = guiNamed(host, "TabButton-one");

				assertOrderedLeftToRight(titles(host), "ltr titles");
				Assert.equal(findDescendant<ImageLabel>(one, "TabTitleIcon").LayoutOrder, 1);
				Assert.equal(findDescendant<TextLabel>(one, "TabTitleText").LayoutOrder, 2);
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the first title is rightmost and the list hugs the right edge")
	@Test
	public titlesFromRight() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", tabs()), (mounted) => {
			const [one, two, three] = titles(mounted.host);

			assertOrderedRightToLeft([one, two, three], "rtl titles");
			Assert.equal(one.LayoutOrder, 0);
			Assert.equal(two.LayoutOrder, -1);
			Assert.equal(three.LayoutOrder, -2);
			assertAlignedRight(one, guiNamed(mounted.host, "TabsList"), 16, "titles start at the list's right edge");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a title's icon comes after its text in reading order, so it sits on the right of the text")
	@Test
	public iconAfterText() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", tabs()), (mounted) => {
			const one = guiNamed(mounted.host, "TabButton-one");
			const icon = findDescendant<ImageLabel>(one, "TabTitleIcon");
			const text = findDescendant<TextLabel>(one, "TabTitleText");

			Assert.equal(icon.LayoutOrder, -1);
			Assert.equal(text.LayoutOrder, -2);
			assertLeftOf(text, icon, "text left of icon");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, titles run left to right with the icon before the text")
	@Test
	public mirrorOffReverts() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", tabs(false)), (mounted) => {
			const one = guiNamed(mounted.host, "TabButton-one");

			assertOrderedLeftToRight(titles(mounted.host), "mirror off");
			assertLeftOf(findDescendant<ImageLabel>(one, "TabTitleIcon"), findDescendant<TextLabel>(one, "TabTitleText"), "icon first");
		});

		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", tabs())), (mounted) => {
			assertOrderedLeftToRight(titles(mounted.host), "nested ltr");
		});
	}
}

export = TabsRightToLeft;
