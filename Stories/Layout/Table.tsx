import React from "@rbxts/react";
import { Container, Table as TableComponent, Text, Tooltip } from "@rbxts/react-clean-ui";
import { ScreenshotFrame } from "../ScreenshotFrame";

interface TableProps {
	compact?: boolean;
	fixedWidth?: boolean;
	customCells?: boolean;
	screenshot?: boolean;
}

function Table(props: TableProps = {}) {
	const verticalSpacing = props.compact ? "xs" : "sm";
	const content = (
		<Container width={props.fixedWidth ? "100%" : undefined} height={props.customCells ? 260 : 180}>
			<TableComponent width={props.fixedWidth ? "100%" : undefined}>
				<TableComponent.Header>
					<TableComponent.Row>
						<TableComponent.Head text="Invoice" top={verticalSpacing} bottom={verticalSpacing} />
						<TableComponent.Head text="Status" top={verticalSpacing} bottom={verticalSpacing} />
						<TableComponent.Head text="Method" top={verticalSpacing} bottom={verticalSpacing} />
						<TableComponent.Head
							text="Amount"
							top={verticalSpacing}
							bottom={verticalSpacing}
							align="Right"
						/>
					</TableComponent.Row>
				</TableComponent.Header>
				<TableComponent.Body>
					<TableComponent.Row>
						<TableComponent.Cell text="INV001" top={verticalSpacing} bottom={verticalSpacing} />
						<TableComponent.Cell text="Paid" top={verticalSpacing} bottom={verticalSpacing} />
						<TableComponent.Cell text="Credit Card" top={verticalSpacing} bottom={verticalSpacing} />
						<TableComponent.Cell
							text="$250.00"
							top={verticalSpacing}
							bottom={verticalSpacing}
							align="Right"
						/>
					</TableComponent.Row>
					<TableComponent.Row>
						<TableComponent.Cell text="INV-2026-002" top={verticalSpacing} bottom={verticalSpacing} />
						<TableComponent.Cell text="Awaiting approval" top={verticalSpacing} bottom={verticalSpacing} />
						<TableComponent.Cell text="PayPal" top={verticalSpacing} bottom={verticalSpacing} />
						<TableComponent.Cell
							text="$150.00"
							top={verticalSpacing}
							bottom={verticalSpacing}
							align="Right"
						/>
					</TableComponent.Row>
					<TableComponent.Row>
						<TableComponent.Cell text="INV003" top={verticalSpacing} bottom={verticalSpacing} />
						<TableComponent.Cell text="Unpaid" top={verticalSpacing} bottom={verticalSpacing} />
						<TableComponent.Cell text="Bank Transfer" top={verticalSpacing} bottom={verticalSpacing} />
						<TableComponent.Cell
							text="$350.00"
							top={verticalSpacing}
							bottom={verticalSpacing}
							align="Right"
						/>
					</TableComponent.Row>
					{props.customCells && (
						<TableComponent.Row>
							<TableComponent.Cell top={verticalSpacing} bottom={verticalSpacing}>
								<Tooltip
									content="Refund requested by the customer after a disputed charge; awaiting review by the billing team."
									placement="Top"
								>
									<Text text="INV004" />
								</Tooltip>
							</TableComponent.Cell>
							<TableComponent.Cell top={verticalSpacing} bottom={verticalSpacing}>
								<Text text="Partially refunded after dispute" />
							</TableComponent.Cell>
							<TableComponent.Cell top={verticalSpacing} bottom={verticalSpacing}>
								<Text
									text="Split between gift card and store credit"
									TextWrap={true}
									Size={UDim2.fromOffset(140, 0)}
									AutomaticSize={Enum.AutomaticSize.Y}
								/>
							</TableComponent.Cell>
							<TableComponent.Cell
								text="$75.00"
								top={verticalSpacing}
								bottom={verticalSpacing}
								align="Right"
							/>
						</TableComponent.Row>
					)}
				</TableComponent.Body>
			</TableComponent>
		</Container>
	);

	return props.screenshot ? <ScreenshotFrame>{content}</ScreenshotFrame> : content;
}

export = Table;
