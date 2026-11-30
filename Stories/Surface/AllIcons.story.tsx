import React from "@rbxts/react";
import { Choose } from "@rbxts/ui-labs";
import { Container, createStory, Direction, DirectionProvider } from "@rbxts/react-clean-ui";
import AllIcons from "./AllIcons";

export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <Container center width="90%" height="300">
            <AllIcons />
        </Container>
    </DirectionProvider>
), {
    Direction: Choose<Direction>(["ltr", "rtl"]),
});
