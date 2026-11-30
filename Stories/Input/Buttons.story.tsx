import React from "@rbxts/react";
import { Boolean, Choose } from "@rbxts/ui-labs";
import { Container, createStory, Direction, DirectionProvider } from "@rbxts/react-clean-ui";
import Buttons from "./Buttons";



export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <Container center>
            <Buttons disabled={props.controls.Disabled} />
        </Container>
    </DirectionProvider>
), {
    Disabled: Boolean(false),
    Direction: Choose<Direction>(["ltr", "rtl"]),
});
