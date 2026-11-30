import React from "@rbxts/react";
import { Choose } from "@rbxts/ui-labs";
import { Card, Container, createStory, Direction, DirectionProvider, HStack, Intent, Text, ToastContainer, ToastProvider } from "@rbxts/react-clean-ui";
import Toast from "./Toast";

// createStory's CleanUiProvider renders its own ToastContainer outside this DirectionProvider, so the story
// gets a nested ToastProvider + ToastContainer that read the Direction control (toast corner and header order).
export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <ToastProvider>
            <Container center>
                <Card>
                    <Card.Header>
                        <HStack valign="Center">
                            <Text text="Toast Demo" variant="heading" />
                        </HStack>
                    </Card.Header>
                    <Card.Body>
                        <Toast intent={props.controls.Intent as Intent} />
                    </Card.Body>
                </Card>
            </Container>
            <ToastContainer />
        </ToastProvider>
    </DirectionProvider>
), {
    Intent: Choose(["primary", "success", "info", "warning", "danger"]),
    Direction: Choose<Direction>(["ltr", "rtl"]),
});
