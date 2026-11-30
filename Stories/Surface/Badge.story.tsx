import React from "@rbxts/react";
import { Choose } from "@rbxts/ui-labs";
import { Box, Container, createStory, Direction, DirectionProvider } from "@rbxts/react-clean-ui";
import Badge from "./Badge";

export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <Container center>
            <Box>
                <Badge />
            </Box>
        </Container>
    </DirectionProvider>
), {
    Direction: Choose<Direction>(["ltr", "rtl"]),
});
