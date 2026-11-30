import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Pie, PieLabel, PieProps, PieValue } from "../../../Components/Chart/Pie";
import {
	STUDIO_SKIP_MESSAGE,
	assertContained,
	assertNonZeroSize,
	findDescendant,
	settleFrames,
	waitForGuiObject,
	waitForLayout,
	withMounted,
} from "../../Helpers/layout";

const VALUES = [
	{ value: 25, label: "Alpha" },
	{ value: 25, label: "Beta" },
	{ value: 50, label: "Gamma" },
];

function getWedges(hitArea: Instance): Frame[] {
	const wedges: Frame[] = [];
	for (const child of hitArea.GetChildren()) {
		if (child.IsA("Frame") && child.Name === "SegmentWedge") wedges.push(child);
	}
	return wedges;
}

function waitForHitArea(host: Instance): Frame {
	return waitForGuiObject<Frame>(host, "HitArea");
}

function waitForWedges(host: Instance, count: number): Frame {
	const hitArea = waitForHitArea(host);
	waitForLayout(
		() => (getWedges(hitArea).size() === count ? true : undefined),
		`Timed out waiting for ${count} SegmentWedge frames`,
	);
	return hitArea;
}

function labelCount(pie: Instance): number {
	let count = 0;
	for (const descendant of pie.GetDescendants()) {
		if (descendant.Name.sub(1, 9) === "PieLabel-") count += 1;
	}
	return count;
}

function hiddenPie(variant: string) {
	if (variant === "lowercase") return <Pie values={VALUES} label-hidden={true} />;
	return <Pie values={VALUES} Label-hidden={true} />;
}

function emptyValues(variant: string): PieValue[] {
	return variant === "empty" ? [] : [{ value: 0, label: "Zero" }, { value: 0, label: "Nil" }];
}

@Tag("Studio")
class PieMountValidation {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Mounts a Pie root with a non-zero size and exactly one SegmentWedge (with a SegmentFill) per value")
	@Test
	public slicePerDataPoint() {
		withMounted(300, 300, <Pie values={VALUES} />, (mounted) => {
			const pie = waitForGuiObject<Frame>(mounted.host, "Pie");
			assertNonZeroSize(pie, "mounted pie");

			const wedges = getWedges(waitForHitArea(pie));
			Assert.equal(wedges.size(), VALUES.size(), `Expected one SegmentWedge per value, got ${wedges.size()} for ${VALUES.size()} values`);

			for (const wedge of wedges) {
				findDescendant<Frame>(wedge, "SegmentFill");
			}
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("The Pie root renders as a plain Frame rather than an off-screen CanvasGroup")
	@Test
	public rootIsFrame() {
		withMounted(300, 300, <Pie values={VALUES} />, (mounted) => {
			const pie = waitForGuiObject<GuiObject>(mounted.host, "Pie");
			Assert.equal(pie.ClassName, "Frame", `Expected the Pie root to be a Frame, got ${pie.ClassName}`);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("The HitArea stays inside the Pie root and every SegmentWedge stays inside the HitArea")
	@Test
	public slicesContained() {
		withMounted(300, 300, <Pie values={VALUES} />, (mounted) => {
			const pie = waitForGuiObject<Frame>(mounted.host, "Pie");
			const hitArea = waitForHitArea(pie);

			assertContained(hitArea, pie, "hit area");

			const wedges = getWedges(hitArea);
			for (let index = 0; index < wedges.size(); index++) {
				assertContained(wedges[index], hitArea, `wedge ${index}`);
			}
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("String labels render one PieLabel-N frame per value, each with text and inside the Pie root")
	@Test
	public labelPerValue() {
		withMounted(300, 300, <Pie values={VALUES} />, (mounted) => {
			const pie = waitForGuiObject<Frame>(mounted.host, "Pie");

			for (let index = 0; index < VALUES.size(); index++) {
				const label = waitForGuiObject<Frame>(pie, `PieLabel-${index}`);
				const text = findDescendant<TextLabel>(label, "PieLabelText");

				Assert.equal(text.Text, VALUES[index].label, `Expected PieLabel-${index} to show "${VALUES[index].label}"`);
				assertContained(label, pie, `pie label ${index}`);
			}
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([["lowercase"], ["legacy"]])
	@DisplayName("label-hidden, and the deprecated Label-hidden, render the slices with no PieLabel frames")
	@Test
	public labelsHidden(variant: string) {
		withMounted(300, 300, hiddenPie(variant), (mounted) => {
			const pie = waitForGuiObject<Frame>(mounted.host, "Pie");
			waitForWedges(pie, VALUES.size());
			settleFrames(2);

			Assert.equal(labelCount(pie), 0, `${variant}: expected no PieLabel-N frames`);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("label-hidden={false} wins over Label-hidden, so every label is shown")
	@Test
	public lowercaseWins() {
		withMounted(300, 300, <Pie values={VALUES} label-hidden={false} Label-hidden={true} />, (mounted) => {
			const pie = waitForGuiObject<Frame>(mounted.host, "Pie");

			for (let index = 0; index < VALUES.size(); index++) {
				waitForGuiObject<Frame>(pie, `PieLabel-${index}`);
			}
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@Each([["empty"], ["zero"]])
	@DisplayName("Empty or all-zero values mount an empty Pie with no slices or labels and no error")
	@Test
	public zeroTotalEmpty(variant: string) {
		withMounted(300, 300, <Pie values={emptyValues(variant)} />, (mounted) => {
			const pie = waitForGuiObject<Frame>(mounted.host, "Pie");
			const hitArea = waitForHitArea(pie);
			settleFrames(2);

			Assert.equal(getWedges(hitArea).size(), 0, `${variant}: expected no SegmentWedge`);
			Assert.equal(labelCount(pie), 0, `${variant}: expected no PieLabel-N`);
			Assert.notUndefined(mounted.host.FindFirstChild("Pie", true), `${variant}: expected the Pie to stay mounted`);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Props typed with the exported PieProps, PieValue and PieLabel render a labelled slice")
	@Test
	public exportedTypes() {
		const label: PieLabel = { text: "Typed" };
		const values: PieValue[] = [{ value: 1, label }];
		const props: PieProps = { values };

		withMounted(300, 300, <Pie {...props} />, (mounted) => {
			const pieLabel = waitForGuiObject<Frame>(mounted.host, "PieLabel-0");

			Assert.equal(findDescendant<TextLabel>(pieLabel, "PieLabelText").Text, "Typed");
		});
	}
}

export = PieMountValidation;
