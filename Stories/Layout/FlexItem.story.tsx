import React from "@rbxts/react";
import { Choose, EnumList } from "@rbxts/ui-labs";
import { Box, Container, createStory, Direction, DirectionProvider } from "@rbxts/react-clean-ui";
import FlexItem from "./FlexItem";

export = createStory((props) => (
    <DirectionProvider direction={props.controls["Reading Direction"]}>
        <Container center>
            <Box>
                <FlexItem direction={props.controls.Direction} />
            </Box>
        </Container>
    </DirectionProvider>
), {
    Direction: EnumList<"horizontal" | "vertical">(
        {
            Vertical: "vertical",
            Horizontal: "horizontal",
        },
        "Vertical",
    ),
    "Reading Direction": Choose<Direction>(["ltr", "rtl"]),
});
