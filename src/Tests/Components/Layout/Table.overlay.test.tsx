import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip } = Decorators;
import { Select } from "../../../Components/Input/Select";
import { Modal } from "../../../Components/Interaction/Modal";
import { Tooltip } from "../../../Components/Interaction/Tooltip";
import { Table } from "../../../Components/Layout/Table";
import { Text } from "../../../Components/Typography/Text";
import { ModalProvider } from "../../../Providers/modal.provider";
import { OverlayProvider } from "../../../Providers/overlay.provider";
import { RegistryProvider } from "../../../Providers/registry.provider";
import { activateButton } from "../../Helpers/fiber";
import { STUDIO_SKIP_MESSAGE, waitForGuiObject, withMounted } from "../../Helpers/layout";

const HOST_WIDTH = 800;
const HOST_HEIGHT = 600;
const LONG_SENTENCE = "This is a long sentence that would happily wrap onto several lines if it were allowed to";

function overlayApp(cellContent: React.ReactElement) {
	return (
		<RegistryProvider>
			<OverlayProvider>
				<ModalProvider>
					<Table>
						<Table.Body>
							<Table.Row>
								<Table.Cell>
									<Text name="CellText" text="Cell" />
									{cellContent}
								</Table.Cell>
							</Table.Row>
						</Table.Body>
					</Table>
				</ModalProvider>
			</OverlayProvider>
		</RegistryProvider>
	);
}

@Tag("Studio")
class TableOverlayTextWrap {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A Modal opened from inside a cell renders its Text with wrapping back on")
	@Test
	public modalResetsWrap() {
		withMounted(
			HOST_WIDTH,
			HOST_HEIGHT,
			overlayApp(
				<Modal open={true}>
					<Text name="ModalText" text={LONG_SENTENCE} />
				</Modal>,
			),
			(mounted) => {
				Assert.false(waitForGuiObject<TextLabel>(mounted.host, "CellText").TextWrapped, "Expected the control Text in the cell to be unwrapped");
				Assert.true(
					waitForGuiObject<TextLabel>(mounted.host, "ModalText").TextWrapped,
					"Expected Text in a Modal portalled from a cell to wrap by default",
				);
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("An open Tooltip on a cell's child shows its string content wrapped")
	@Test
	public tooltipResetsWrap() {
		withMounted(
			HOST_WIDTH,
			HOST_HEIGHT,
			overlayApp(
				<Tooltip open={true} content={LONG_SENTENCE}>
					<frame key="Trigger" BackgroundTransparency={1} Size={UDim2.fromOffset(100, 40)} />
				</Tooltip>,
			),
			(mounted) => {
				Assert.true(
					waitForGuiObject<TextLabel>(mounted.host, "TooltipText").TextWrapped,
					"Expected the Tooltip text portalled from a cell to wrap by default",
				);
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Custom Tooltip content rendered from a cell gets the wrapping default back")
	@Test
	public tooltipCustomWraps() {
		withMounted(
			HOST_WIDTH,
			HOST_HEIGHT,
			overlayApp(
				<Tooltip open={true} content={<Text name="TipText" text={LONG_SENTENCE} />}>
					<frame key="Trigger" BackgroundTransparency={1} Size={UDim2.fromOffset(100, 40)} />
				</Tooltip>,
			),
			(mounted) => {
				Assert.true(
					waitForGuiObject<TextLabel>(mounted.host, "TipText").TextWrapped,
					"Expected custom Text inside a Tooltip portalled from a cell to wrap by default",
				);
			},
		);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("A Select dropdown opened from a cell renders custom option Text wrapped")
	@Test
	public selectResetsWrap() {
		withMounted(
			HOST_WIDTH,
			HOST_HEIGHT,
			overlayApp(
				<Select>
					<Select.Option key="Long" value="long">
						<Text name="OptionChildText" text={LONG_SENTENCE} />
					</Select.Option>
				</Select>,
			),
			(mounted) => {
				const selectRoot = waitForGuiObject<ImageLabel>(mounted.host, "Select");
				waitForGuiObject<Frame>(mounted.host, "OverlayProvider");
				activateButton(mounted, waitForGuiObject<ImageButton>(selectRoot, "SelectButton"));
				const dropdown = waitForGuiObject<Frame>(mounted.host, "SelectDropdown");

				Assert.true(
					waitForGuiObject<TextLabel>(dropdown, "OptionChildText").TextWrapped,
					"Expected option Text in a Select dropdown portalled from a cell to wrap by default",
				);
			},
		);
	}
}

export = TableOverlayTextWrap;
