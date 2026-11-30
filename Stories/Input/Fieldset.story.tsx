import React from "@rbxts/react";
import { Boolean, Choose, Number } from "@rbxts/ui-labs";
import { Box, Container, createStory, Direction, DirectionProvider } from "@rbxts/react-clean-ui";
import Fieldset from "./Fieldset";

export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <Container center>
            <Box>
                <Fieldset width={props.controls.Width} disabled={props.controls.Disabled} />
            </Box>
        </Container>
    </DirectionProvider>
), {
    Width: Number(500, 280, 700),
    Disabled: Boolean(false),
    Direction: Choose<Direction>(["ltr", "rtl"]),
});
