import React from "@rbxts/react";
import { Boolean, Choose } from "@rbxts/ui-labs";
import { Box, Container, createStory, Direction, DirectionProvider, Text, VStack } from "@rbxts/react-clean-ui";
import Slider from "./Slider";

export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <Container
            width="90%"
            center
        >
            <Box>
                <VStack>
                    <Container>
                        <Text text="Slider Example" variant="heading" />
                    </Container>

                    <Slider tapToSeek={props.controls.TapToSeek} />
                </VStack>
            </Box>
        </Container>
    </DirectionProvider>
), {
    Direction: Choose<Direction>(["ltr", "rtl"]),
    TapToSeek: Boolean(true),
});
