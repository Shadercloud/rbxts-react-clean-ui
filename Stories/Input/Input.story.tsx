import React from "@rbxts/react";
import { Boolean, Choose } from "@rbxts/ui-labs";
import { Box, Container, createStory, Direction, DirectionProvider } from "@rbxts/react-clean-ui";
import Input from "./Input";

export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <Container center>
            <Box>
                <Input disabled={props.controls.Disabled} />
            </Box>
        </Container>
    </DirectionProvider>
), {
    Disabled: Boolean(false),
    Direction: Choose<Direction>(["ltr", "rtl"]),
});
