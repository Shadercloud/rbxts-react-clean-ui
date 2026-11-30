import React from "@rbxts/react";
import { Boolean, Choose, EnumList } from "@rbxts/ui-labs";
import { Container, createStory, Direction as DirectionValue, HStack, Text, VStack } from "@rbxts/react-clean-ui";
import Direction from "./Direction";

export = createStory((props) => (
    <Container center>
        <VStack>
            <HStack>
                <Container width={380}>
                    <Text text="ltr (outer DirectionProvider)" variant="label" />
                </Container>
                <Text text={`${props.controls.Direction} (nested DirectionProvider)`} variant="label" />
            </HStack>
            <Direction
                direction={props.controls.Direction}
                language={props.controls.Language}
                mirrorProgress={props.controls.MirrorProgress}
            />
        </VStack>
    </Container>
), {
    Direction: Choose<DirectionValue>(["rtl", "ltr"]),
    Language: EnumList<"arabic" | "latin">(
        {
            Arabic: "arabic",
            Latin: "latin",
        },
        "Arabic",
    ),
    MirrorProgress: Boolean(true),
});
