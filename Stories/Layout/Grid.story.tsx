import React from "@rbxts/react";
import { Choose, EnumList } from "@rbxts/ui-labs";
import { Box, Container, createStory, Direction, DirectionProvider, ScaleSize } from "@rbxts/react-clean-ui";
import Grid from "./Grid";

export = createStory(
    (props) => (
        <DirectionProvider direction={props.controls.Direction}>
            <Container center width="85%">
                <Box>
                    <Grid gap={props.controls.Gap} />
                </Box>
            </Container>
        </DirectionProvider>
    ),
    {
        Gap: EnumList<ScaleSize>(
            {
                XS: "xs",
                SM: "sm",
                MD: "md",
                LG: "lg",
                XL: "xl",
            },
            "SM",
        ),
        Direction: Choose<Direction>(["ltr", "rtl"]),
    },
);
