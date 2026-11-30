import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Pagination } from "../../../Components/Layout/Pagination";
import { DefaultIconSet } from "../../../Theme";
import { STUDIO_SKIP_MESSAGE, findDescendant, withMounted } from "../../Helpers/layout";
import {
	assertLtrUnchanged,
	assertOrderedLeftToRight,
	assertOrderedRightToLeft,
	guiNamed,
	withDirection,
} from "../../Helpers/direction";

const WIDTH = 600;
const HEIGHT = 200;

function pagination(mirror?: boolean) {
	return (
		<frame key="Area" BackgroundTransparency={1} Size={UDim2.fromScale(1, 1)}>
			<Pagination page={3} totalPages={5} mirror={mirror} onPageChange={() => {}} />
		</frame>
	);
}

function iconImage(name: string): string {
	return `rbxassetid://${DefaultIconSet[name as keyof typeof DefaultIconSet]}`;
}

function arrowOf(host: Instance, button: string): ImageLabel {
	return findDescendant<ImageLabel>(guiNamed(host, button), "PaginationIcon");
}

function pages(host: Instance): GuiObject[] {
	return [1, 2, 3, 4, 5].map((page) => guiNamed(host, `PaginationItem-${page}`));
}

@Tag("Studio")
class PaginationRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the pagination is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: WIDTH,
			height: HEIGHT,
			build: (mirror) => pagination(mirror),
			ready: (mounted) => guiNamed(mounted.host, "PaginationItem-5"),
			verify: (host) => {
				Assert.equal(arrowOf(host, "PaginationPrev").Image, iconImage("chevron-left"));
				Assert.equal(arrowOf(host, "PaginationNext").Image, iconImage("chevron-right"));
				assertOrderedLeftToRight(
					[guiNamed(host, "PaginationPrev"), ...pages(host), guiNamed(host, "PaginationNext")],
					"ltr pagination",
				);
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl Prev is on the right, Next on the left and page 1 is the rightmost page")
	@Test
	public mirroredOrder() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", pagination()), (mounted) => {
			const prev = guiNamed(mounted.host, "PaginationPrev");
			const nextButton = guiNamed(mounted.host, "PaginationNext");
			const list = guiNamed(mounted.host, "PaginationList");

			assertOrderedRightToLeft([prev, ...pages(mounted.host), nextButton], "rtl pagination");
			Assert.equal(prev.LayoutOrder, 0);
			Assert.equal(list.LayoutOrder, -1);
			Assert.equal(nextButton.LayoutOrder, -2);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl Prev shows chevron-right and Next chevron-left so each arrow points outward")
	@Test
	public arrowsSwap() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", pagination()), (mounted) => {
			Assert.equal(arrowOf(mounted.host, "PaginationPrev").Image, iconImage("chevron-right"));
			Assert.equal(arrowOf(mounted.host, "PaginationNext").Image, iconImage("chevron-left"));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, pages run left to right with chevron-left on Prev")
	@Test
	public mirrorOffReverts() {
		withMounted(WIDTH, HEIGHT, withDirection("rtl", pagination(false)), (mounted) => {
			assertOrderedLeftToRight(
				[guiNamed(mounted.host, "PaginationPrev"), ...pages(mounted.host), guiNamed(mounted.host, "PaginationNext")],
				"mirror off",
			);
			Assert.equal(arrowOf(mounted.host, "PaginationPrev").Image, iconImage("chevron-left"));
		});

		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", pagination())), (mounted) => {
			assertOrderedLeftToRight(pages(mounted.host), "nested ltr");
		});
	}
}

export = PaginationRightToLeft;
