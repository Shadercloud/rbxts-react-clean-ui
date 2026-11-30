import React from "@rbxts/react";
import { Boolean, Choose, EnumList } from "@rbxts/ui-labs";
import { Container, createStory, Direction, DirectionProvider } from "@rbxts/react-clean-ui";
import Tabs from "./Tabs";

export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <Container center>
            <Tabs fill={props.controls.Fill} titles={props.controls.Titles} />
        </Container>
    </DirectionProvider>
), {
    Fill: Boolean(false),
    Titles: EnumList<"text" | "icon-text" | "icon">(
        {
            Text: "text",
            "Icon and text": "icon-text",
            "Icon only": "icon",
        },
        "Text",
    ),
    Direction: Choose<Direction>(["ltr", "rtl"]),
});
