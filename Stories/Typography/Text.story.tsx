import React from "@rbxts/react";
import { Boolean, Choose } from "@rbxts/ui-labs";
import { Card, createStory, Direction, DirectionProvider, Text as TextComponent } from "@rbxts/react-clean-ui";
import Text from "./Text";

export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <Card width="Auto" center>
            <Card.Header>
                <TextComponent text="Text" variant="heading" />
            </Card.Header>
            <Card.Body>
                <Text wrap={props.controls.Wrap} />
            </Card.Body>
        </Card>
    </DirectionProvider>
), {
    Wrap: Boolean(true),
    Direction: Choose<Direction>(["ltr", "rtl"]),
});
