import React from "@rbxts/react";
import { Boolean, Choose } from "@rbxts/ui-labs";
import { Box, Container, createStory, Direction, DirectionProvider } from "@rbxts/react-clean-ui";
import Select from "./Select";

export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <Container center>
            <Box>
                <Select searchable={props.controls.Searchable} grouped={props.controls.Grouped} disabled={props.controls.Disabled} />
            </Box>
        </Container>
    </DirectionProvider>
), {
    Searchable: Boolean(false),
    Grouped: Boolean(false),
    Disabled: Boolean(false),
    Direction: Choose<Direction>(["ltr", "rtl"]),
});
