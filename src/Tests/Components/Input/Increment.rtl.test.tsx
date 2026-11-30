import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Increment } from "../../../Components/Input/Increment";
import { STUDIO_SKIP_MESSAGE, findDescendant, withMounted } from "../../Helpers/layout";
import {
	assertLtrUnchanged,
	assertOrderedLeftToRight,
	assertOrderedRightToLeft,
	guiNamed,
	withDirection,
} from "../../Helpers/direction";

function increment(mirror?: boolean) {
	return <Increment value={5} width={240} mirror={mirror} />;
}

function parts(host: Instance): GuiObject[] {
	return [guiNamed(host, "DecrementButton"), guiNamed(host, "IncrementInput"), guiNamed(host, "IncrementButton")];
}

@Tag("Studio")
class IncrementRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the increment row is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 400,
			height: 200,
			build: (mirror) => increment(mirror),
			ready: (mounted) => guiNamed(mounted.host, "IncrementButton"),
			verify: (host) => {
				assertOrderedLeftToRight(parts(host), "minus, field, plus");
				Assert.equal(findDescendant<TextBox>(guiNamed(host, "IncrementInput"), "TextBox").TextXAlignment, Enum.TextXAlignment.Center);
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl plus is on the left, minus on the right and the value stays centred")
	@Test
	public reversed() {
		withMounted(400, 200, withDirection("rtl", increment()), (mounted) => {
			const [decrement, field, incrementButton] = parts(mounted.host);

			assertOrderedRightToLeft([decrement, field, incrementButton], "minus, field, plus from the right");
			Assert.equal(incrementButton.LayoutOrder, -2);
			Assert.equal(decrement.LayoutOrder, 0);
			Assert.equal(findDescendant<TextBox>(field, "TextBox").TextXAlignment, Enum.TextXAlignment.Center);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, minus stays on the left")
	@Test
	public mirrorOffReverts() {
		withMounted(400, 200, withDirection("rtl", increment(false)), (mounted) => {
			assertOrderedLeftToRight(parts(mounted.host), "mirror off");
		});

		withMounted(400, 200, withDirection("rtl", withDirection("ltr", increment())), (mounted) => {
			assertOrderedLeftToRight(parts(mounted.host), "nested ltr");
		});
	}
}

export = IncrementRightToLeft;
