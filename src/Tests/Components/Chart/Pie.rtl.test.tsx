import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Pie } from "../../../Components/Chart/Pie";
import { ThemeProvider } from "../../../Providers/theme.provider";
import { DefaultTheme, extendTheme } from "../../../Theme";
import { STUDIO_SKIP_MESSAGE, findDescendant, waitForGuiObject, waitForLayout, withMounted } from "../../Helpers/layout";
import {
	LtrUnchangedSpec,
	assertLtrUnchanged,
	assertSnapshotsEqual,
	captureVariant,
	withDirection,
} from "../../Helpers/direction";

const VALUES = [
	{ value: 25, label: "Alpha" },
	{ value: 25, label: "Beta" },
	{ value: 50, label: "Gamma" },
];

const OFFSET_THEME = extendTheme(DefaultTheme, {
	components: {
		charts: { pie: { boxShadow: { shadow: "6px 2px 8px 3px", color: Color3.fromRGB(0, 0, 0), transparency: 0.5 } } },
	},
});

function pie(mirror?: boolean) {
	return <Pie values={VALUES} mirror={mirror} />;
}

function ready(host: Instance) {
	const hitArea = waitForGuiObject<Frame>(host, "HitArea");

	waitForLayout(() => {
		let count = 0;
		for (const child of hitArea.GetChildren()) {
			if (child.Name === "SegmentWedge") count++;
		}
		return count === VALUES.size() ? true : undefined;
	}, "Timed out waiting for the pie wedges");
}

const SPEC: LtrUnchangedSpec = {
	width: 300,
	height: 300,
	build: (mirror) => pie(mirror),
	ready: (mounted) => ready(mounted.host),
	settle: 10,
};

@Tag("Studio")
class PieRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the pie is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({ ...SPEC, rtlDiffers: false });
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the wedges, their angles and the label positions are exactly the same as under ltr")
	@Test
	public geometryNotMirrored() {
		const ignore = { ignore: ["TextXAlignment", "TextDirection", "PaddingLeft", "PaddingRight", "Offset"] };
		const ltr = captureVariant("none", { ...SPEC, options: ignore });
		const rtl = captureVariant("rtl", { ...SPEC, options: ignore });

		assertSnapshotsEqual(ltr, rtl, "rtl pie");
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl a themed shadow with a horizontal offset is cast the other way, and mirror off keeps it")
	@Test
	public shadowMirrors() {
		withMounted(300, 300, withDirection("rtl", <ThemeProvider theme={OFFSET_THEME}>{pie()}</ThemeProvider>), (mounted) => {
			ready(mounted.host);
			Assert.equal(findDescendant<UIShadow>(mounted.host, "BoxShadow").Offset, UDim2.fromOffset(-6, 2));
		});

		withMounted(300, 300, withDirection("rtl", <ThemeProvider theme={OFFSET_THEME}>{pie(false)}</ThemeProvider>), (mounted) => {
			ready(mounted.host);
			Assert.equal(findDescendant<UIShadow>(mounted.host, "BoxShadow").Offset, UDim2.fromOffset(6, 2));
		});
	}
}

export = PieRightToLeft;
