import React from "@rbxts/react";
import { Boolean, Choose } from "@rbxts/ui-labs";
import { Container, createStory, Direction, DirectionProvider } from "@rbxts/react-clean-ui";
import Table from "./Table";

export = createStory(
	(props) => (
		<DirectionProvider direction={props.controls.Direction}>
			<Container center width={props.controls["Fixed Width"] ? "75%" : undefined}>
				<Table
					compact={props.controls.Compact}
					fixedWidth={props.controls["Fixed Width"]}
					customCells={props.controls["Custom Cells"]}
				/>
			</Container>
		</DirectionProvider>
	),
	{
		Compact: Boolean(false),
		"Fixed Width": Boolean(false),
		"Custom Cells": Boolean(false),
		Direction: Choose<Direction>(["ltr", "rtl"]),
	},
);
