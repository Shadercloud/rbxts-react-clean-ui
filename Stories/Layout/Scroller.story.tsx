import React from "@rbxts/react";
import { Boolean, Choose, Number } from "@rbxts/ui-labs";
import { Container, createStory, Direction, DirectionProvider } from "@rbxts/react-clean-ui";
import Scroller from "./Scroller";

export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <Container center>
            <Scroller maxHeight={props.controls.MaxHeight} decorated={props.controls.Decorated} />
        </Container>
    </DirectionProvider>
), {
    MaxHeight: Number(200, 60, 200),
    Decorated: Boolean(false),
    Direction: Choose<Direction>(["ltr", "rtl"]),
});
