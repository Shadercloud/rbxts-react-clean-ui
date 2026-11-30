import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { DirectionValue, getDirectionValue, useDirection } from "../../Contexts/direction.context";
import { CleanUiProvider } from "../../Providers/app.provider";
import { DefaultTheme } from "../../Theme";
import { STUDIO_SKIP_MESSAGE, settleFrames, waitForLayout, withMounted } from "../Helpers/layout";
import { withDirection } from "../Helpers/direction";

const ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}";

const seen = new Map<string, DirectionValue>();

function Probe(props: { id: string; mirror?: boolean }) {
	seen.set(props.id, useDirection(props.mirror));
	return undefined;
}

function read(id: string): DirectionValue {
	return waitForLayout(() => seen.get(id), `Timed out waiting for probe ${id} to render`);
}

@Tag("Studio")
class DirectionContextValidation {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider useDirection reports ltr, not mirrored, and the default CleanUiProvider is ltr too")
	@Test
	public defaultsLtr() {
		seen.clear();

		withMounted(100, 100, <Probe id="bare" />, () => {
			const value = read("bare");

			Assert.equal(value.direction, "ltr");
			Assert.false(value.isRtl);
			Assert.false(value.mirrored);
			Assert.undefined(value.getTextDirection(ARABIC));
		});

		withMounted(100, 100, <CleanUiProvider theme={DefaultTheme} toasts={false}><Probe id="clean" /></CleanUiProvider>, () => {
			Assert.equal(read("clean").direction, "ltr");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("CleanUiProvider direction rtl reaches its children and mirror false keeps layout but not text direction")
	@Test
	public cleanUiRtl() {
		seen.clear();

		withMounted(
			100,
			100,
			<CleanUiProvider theme={DefaultTheme} toasts={false} direction="rtl">
				<Probe id="on" />
				<Probe id="off" mirror={false} />
			</CleanUiProvider>,
			() => {
				const on = read("on");
				const off = read("off");

				Assert.true(on.isRtl);
				Assert.true(on.mirrored);
				Assert.equal(on.layoutDirection, "rtl");
				Assert.true(off.isRtl);
				Assert.false(off.mirrored);
				Assert.equal(off.layoutDirection, "ltr");
				Assert.equal(off.flipLayoutOrder(2), 2);
				Assert.equal(off.getTextDirection(ARABIC), Enum.TextDirection.RightToLeft);
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A nested ltr DirectionProvider inside an rtl root restores ltr for its subtree only")
	@Test
	public nestedProviders() {
		seen.clear();

		withMounted(
			100,
			100,
			withDirection(
				"rtl",
				<>
					<Probe id="outer" />
					{withDirection("ltr", <Probe id="inner" />)}
				</>,
			),
			() => {
				Assert.equal(read("outer").direction, "rtl");
				Assert.equal(read("inner").direction, "ltr");
				Assert.false(read("inner").mirrored);
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("useDirection hands back the same cached object across renders and getDirectionValue treats anything but rtl as ltr")
	@Test
	public cachedValues() {
		seen.clear();

		withMounted(100, 100, withDirection("rtl", <Probe id="first" />), (mounted) => {
			const first = read("first");
			mounted.update(withDirection("rtl", <Probe id="first" />));
			settleFrames(2);

			Assert.true(read("first") === first, "Expected the same DirectionValue object after a re-render");
			Assert.true(getDirectionValue("rtl") === first);
			Assert.true(getDirectionValue("rtl", false) === getDirectionValue("rtl", false));
			Assert.equal(getDirectionValue("sideways" as never).direction, "ltr");
		});
	}
}

export = DirectionContextValidation;
