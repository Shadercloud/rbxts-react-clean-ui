import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Toast, ToastContainer } from "../../../Components/Interaction/Toast";
import { useToast } from "../../../Contexts/toast.context";
import { ToastProvider } from "../../../Providers/toast.provider";
import { STUDIO_SKIP_MESSAGE, findDescendant, waitForDescendant, withMounted } from "../../Helpers/layout";
import { assertLeftOf, assertLtrUnchanged, assertOrderedRightToLeft, guiNamed, withDirection } from "../../Helpers/direction";

function toast(mirror?: boolean) {
	return (
		<Toast
			title="Saved"
			description="Your changes were written."
			icon="check"
			duration={math.huge}
			dismissible={true}
			onDismiss={() => {}}
			mirror={mirror}
		/>
	);
}

function ShowOnMount() {
	const controller = useToast();

	React.useEffect(() => {
		controller.show({ title: "Queued", duration: math.huge, dismissible: false });
	}, []);

	return undefined;
}

function container(mirror?: boolean) {
	return (
		<ToastProvider>
			<ShowOnMount />
			<ToastContainer mirror={mirror} />
		</ToastProvider>
	);
}

function headerLayout(host: Instance): UIListLayout {
	return findDescendant<UIListLayout>(guiNamed(host, "ToastHeader"), "HStack");
}

function dismissSlot(host: Instance): GuiObject {
	return guiNamed(host, "ToastDismissButton").Parent as GuiObject;
}

function containerFrame(host: Instance): GuiObject {
	return waitForDescendant<GuiObject>(host, "ToastContainer", () => true);
}

@Tag("Studio")
class ToastRightToLeft {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off a toast is identical")
	@Test
	public ltrUnchanged() {
		assertLtrUnchanged({
			width: 500,
			height: 300,
			build: (mirror) => toast(mirror),
			ready: (mounted) => guiNamed(mounted.host, "ToastDismissButton"),
			verify: (host) => {
				const bar = findDescendant<Frame>(host, "StatusBar");

				Assert.equal(headerLayout(host).HorizontalAlignment, Enum.HorizontalAlignment.Left);
				Assert.equal(guiNamed(host, "ToastIcon").LayoutOrder, 0);
				Assert.equal(guiNamed(host, "ToastTitle").LayoutOrder, 0);
				Assert.equal(dismissSlot(host).LayoutOrder, 0);
				Assert.equal(bar.AnchorPoint.X, 0);
				Assert.equal(bar.Position.X.Scale, 0);
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the toast container sits at the same corner")
	@Test
	public containerLtrUnchanged() {
		assertLtrUnchanged({
			width: 500,
			height: 300,
			build: (mirror) => container(mirror),
			ready: (mounted) => guiNamed(mounted.host, "ToastTitle"),
			options: { skip: (instance) => instance.Name === "Toast" },
			verify: (host) => {
				const frame = containerFrame(host);

				Assert.equal(frame.Position, new UDim2(1, -5, 0, 5));
				Assert.equal(frame.AnchorPoint, new Vector2(1, 0));
			},
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the header reads dismiss, title, icon from left to right")
	@Test
	public headerReversed() {
		withMounted(500, 300, withDirection("rtl", toast()), (mounted) => {
			const icon = guiNamed(mounted.host, "ToastIcon");
			const title = guiNamed(mounted.host, "ToastTitle");
			const dismiss = dismissSlot(mounted.host);

			Assert.equal(headerLayout(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Right);
			Assert.equal(icon.LayoutOrder, -1);
			Assert.equal(title.LayoutOrder, -2);
			Assert.equal(dismiss.LayoutOrder, -3);
			assertOrderedRightToLeft([icon, title, guiNamed(mounted.host, "ToastDismissButton")], "icon, title, dismiss from the right");
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the status bar is anchored at the right edge")
	@Test
	public statusBarRight() {
		withMounted(500, 300, withDirection("rtl", toast()), (mounted) => {
			guiNamed(mounted.host, "ToastTitle");
			const bar = findDescendant<Frame>(mounted.host, "StatusBar");

			Assert.equal(bar.AnchorPoint.X, 1);
			Assert.equal(bar.Position.X.Scale, 1);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Under rtl the theme top-right toast container moves to the top left corner")
	@Test
	public containerTopRight() {
		withMounted(500, 300, withDirection("rtl", container()), (mounted) => {
			guiNamed(mounted.host, "ToastTitle");
			const frame = containerFrame(mounted.host);

			Assert.equal(frame.Position, UDim2.fromOffset(5, 5));
			Assert.equal(frame.AnchorPoint, new Vector2(0, 0));
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With mirror off, or under a nested ltr provider, the icon leads the header and the container keeps its themed corner")
	@Test
	public mirrorOffReverts() {
		withMounted(500, 300, withDirection("rtl", toast(false)), (mounted) => {
			assertLeftOf(guiNamed(mounted.host, "ToastIcon"), guiNamed(mounted.host, "ToastTitle"), "mirror off");
		});

		withMounted(500, 300, withDirection("rtl", withDirection("ltr", container())), (mounted) => {
			guiNamed(mounted.host, "ToastTitle");
			Assert.equal(containerFrame(mounted.host).Position, new UDim2(1, -5, 0, 5));
		});
	}
}

export = ToastRightToLeft;
