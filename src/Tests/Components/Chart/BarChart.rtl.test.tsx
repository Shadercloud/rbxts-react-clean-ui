import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { BarChart, BarChartData } from "../../../Components/Chart/BarChart";
import { DefaultTheme } from "../../../Theme";
import { STUDIO_SKIP_MESSAGE, findDescendant, rect, waitForGuiObject, withMounted } from "../../Helpers/layout";
import {
	assertLeftOf,
	assertLtrUnchanged,
	assertNear,
	assertOrderedLeftToRight,
	assertOrderedRightToLeft,
	withDirection,
} from "../../Helpers/direction";

const VALUES = [10, 30, 20];

const DATA: BarChartData = {
	labels: ["A", "B", "C"],
	datasets: [{ values: VALUES }],
};

function chart(mirror?: boolean) {
	return <BarChart data={DATA} mirror={mirror} />;
}

function settle(host: Instance): ImageLabel {
	const barsContainer = waitForGuiObject<ImageLabel>(host, "BarsContainer");

	task.wait(DefaultTheme.components.charts.bar.tweenTime + 0.25);
	waitForGuiObject<ImageLabel>(
		findDescendant(barsContainer, "BarGroup-1"),
		"Segment-0",
		(segment) => math.abs(segment.AbsoluteSize.Y - barsContainer.AbsoluteSize.Y) <= 1,
		"Timed out waiting for the bars to finish their mount animation",
	);

	return barsContainer;
}

function groups(barsContainer: Instance): GuiObject[] {
	return [0, 1, 2].map((index) => findDescendant<GuiObject>(barsContainer, `BarGroup-${index}`));
}

function ticks(host: Instance): GuiObject[] {
	return [0, 1, 2].map((index) => findDescendant<GuiObject>(host, `XAxisTick-${index}`));
}

@Tag("Studio")
class BarChartRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the chart is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 400,
			height: 300,
			build: (mirror) => chart(mirror),
			ready: (mounted) => settle(mounted.host),
			verify: (host) => {
				const barsContainer = findDescendant<GuiObject>(host, "BarsContainer");

				assertOrderedLeftToRight(groups(barsContainer), "ltr bars");
				assertLeftOf(findDescendant<GuiObject>(host, "YAxisContainer"), barsContainer, "ltr y-axis on the left");
				Assert.equal(groups(barsContainer)[0].LayoutOrder, 0);
				Assert.equal(findDescendant<GuiObject>(host, "YAxisContainer").LayoutOrder, 0);
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the first category is the rightmost bar and each x-axis label stays under its bar")
	@Test
	public categoriesFromRight() {
		withMounted(400, 300, withDirection("rtl", chart()), (mounted) => {
			const barsContainer = settle(mounted.host);
			const bars = groups(barsContainer);
			const xTicks = ticks(mounted.host);

			assertOrderedRightToLeft(bars, "rtl bars");
			assertOrderedRightToLeft(xTicks, "rtl ticks");
			for (let index = 0; index < 3; index++) {
				assertNear(rect(xTicks[index]).centerX, rect(bars[index]).centerX, 2, `tick ${index} under its bar`);
			}
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the y-axis moves to the right of the plot and bars still grow upwards")
	@Test
	public axisOnRight() {
		withMounted(400, 300, withDirection("rtl", chart()), (mounted) => {
			const barsContainer = settle(mounted.host);
			const segment = findDescendant<GuiObject>(groups(barsContainer)[1], "Segment-0");

			assertLeftOf(barsContainer, findDescendant<GuiObject>(mounted.host, "YAxisContainer"), "y-axis right of the bars");
			assertNear(rect(segment).bottom, rect(barsContainer).bottom, 1, "bar grows from the bottom");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, categories run left to right with the axis on the left")
	@Test
	public mirrorOffReverts() {
		withMounted(400, 300, withDirection("rtl", chart(false)), (mounted) => {
			const barsContainer = settle(mounted.host);

			assertOrderedLeftToRight(groups(barsContainer), "mirror off");
			assertLeftOf(findDescendant<GuiObject>(mounted.host, "YAxisContainer"), barsContainer, "mirror off axis");
		});

		withMounted(400, 300, withDirection("rtl", withDirection("ltr", chart())), (mounted) => {
			assertOrderedLeftToRight(groups(settle(mounted.host)), "nested ltr");
		});
	}
}

export = BarChartRightToLeft;
