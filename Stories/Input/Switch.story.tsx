import React from "@rbxts/react";
import { Choose } from "@rbxts/ui-labs";
import { Box, Container, createStory, Direction, DirectionProvider, HStack, FlexItem, Text, VStack } from "@rbxts/react-clean-ui";
import Switch from "./Switch";

export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <Container
            width="90%"
            center
        >
            <Box>
                <VStack>
                    <Container>
                        <HStack>
                            <FlexItem>
                                <Text text="Switch Examples" variant="title" />
                            </FlexItem>
                        </HStack>
                    </Container>
                    <Switch />
                </VStack>
            </Box>
        </Container>
    </DirectionProvider>
), {
    Direction: Choose<Direction>(["ltr", "rtl"]),
});
