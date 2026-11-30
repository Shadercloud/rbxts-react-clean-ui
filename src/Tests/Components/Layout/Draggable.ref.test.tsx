import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Draggable } from "../../../Components/Layout/Draggable";
import { RegistryProvider } from "../../../Providers/registry.provider";
import { STUDIO_SKIP_MESSAGE, settleFrames, waitForGuiObject, waitForLayout, withMounted } from "../../Helpers/layout";

function draggableWith(ref: React.Ref<Frame>) {
	return (
		<RegistryProvider>
			<Draggable id="item" ref={ref}>
				<frame key="DragItem" Size={UDim2.fromOffset(120, 60)} BackgroundTransparency={1} />
			</Draggable>
		</RegistryProvider>
	);
}

@Tag("Studio")
class DraggableRefValidation {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A ref object passed to Draggable resolves to the rendered child Frame")
	@Test
	public refObjectResolves() {
		const ref = React.createRef<Frame>();

		withMounted(300, 200, draggableWith(ref), (mounted) => {
			const dragItem = waitForGuiObject<Frame>(mounted.host, "DragItem");

			waitForLayout(() => ref.current, "Timed out waiting for the Draggable ref to be set");
			Assert.equal(ref.current, dragItem);
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A callback ref passed to Draggable receives the child instance and is cleared on unmount")
	@Test
	public callbackRefResolves() {
		const state: { current?: Frame; log: string[] } = { log: [] };
		const callback = (instance: Frame | undefined) => {
			state.current = instance;
			state.log.push(instance === undefined ? "nil" : instance.Name);
		};

		withMounted(300, 200, draggableWith(callback), (mounted) => {
			const dragItem = waitForGuiObject<Frame>(mounted.host, "DragItem");
			settleFrames(2);

			Assert.equal(state.current, dragItem, `Expected the callback ref to hold the DragItem frame, log: ${state.log.join(",")}`);

			mounted.update(<RegistryProvider>{undefined}</RegistryProvider>);
			settleFrames(2);

			Assert.undefined(state.current, `Expected the callback ref to be cleared after unmount, log: ${state.log.join(",")}`);
		});
	}
}

export = DraggableRefValidation;
