import React from "@rbxts/react";
import { Choose } from "@rbxts/ui-labs";
import { Container, createStory, Direction, DirectionProvider } from "@rbxts/react-clean-ui";
import Menu from "./Menu";

export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <Container>
            <Menu />
        </Container>
        <Container right="0px">
            <Menu title="Really Long Menu Name" />
        </Container>
    </DirectionProvider>
), {
    Direction: Choose<Direction>(["ltr", "rtl"]),
});
