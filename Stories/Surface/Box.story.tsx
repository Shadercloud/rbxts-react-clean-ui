import React from "@rbxts/react";
import { Choose } from "@rbxts/ui-labs";
import { createStory, Container, Direction, DirectionProvider } from "@rbxts/react-clean-ui";
import Box from "./Box";


// backgroundImage lives on theme.components.box.backgroundImage rather than as a Box
// prop, so it's demonstrated inside Box.tsx via a themed subtree instead of a control here.
export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <Container width="300" height="300" center>
            <Box />
        </Container>
    </DirectionProvider>
), {
    Direction: Choose<Direction>(["ltr", "rtl"]),
});
