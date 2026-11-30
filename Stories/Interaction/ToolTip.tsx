import React from "@rbxts/react";
import { Button, Container, HStack, Icon, Text, Tooltip as TooltipComponent, VStack } from "@rbxts/react-clean-ui";
import { ScreenshotFrame } from "../ScreenshotFrame";

function ToolTip(props: { screenshot?: boolean } = {}) {
    const content = (
        <VStack>
            <TooltipComponent
                content="Tooltip text goes here"
                intent="primary"
                spacing="md"
                placement="Top"
            >
                <Button text="Tooltip Above" />

            </TooltipComponent>
            <TooltipComponent
                content="Tooltip text goes here"
                intent="success"
                spacing="md"
                placement="Bottom"
            >
                <Button intent="success" text="Tooltip Below (success intent)" />

            </TooltipComponent>
            <TooltipComponent
                content={
                    <Container>
                        <VStack spacing="None">
                            <Container>
                                <HStack>
                                    <Icon icon="hand-peace-o" />
                                    <Text text="With an Icon!" variant="heading" />
                                </HStack>
                            </Container>
                            <Text text="Far far away, behind the word mountains, far from the countries Vokalia and Consonantia, there live the blind texts. " />

                        </VStack>
                    </Container>
                }
                intent="warning"
                spacing="md"
                placement="Right"
            >
                <Button intent="primary" text="Tooltip to Right (warning intent / custom content)" />

            </TooltipComponent>
            <TooltipComponent content="Hello World" placement="Left">
                <Text text="Testing" />
            </TooltipComponent>
            <TooltipComponent content="Centered over the trigger" placement="Center">
                <Button text="Tooltip Centered" />
            </TooltipComponent>
            <TooltipComponent content="Opens on the side with the most room" placement="Auto">
                <Button text="Tooltip Auto" />
            </TooltipComponent>
            <HStack>
                <TooltipComponent
                    content="This long sentence wraps because the tooltip has a maxWidth of 180 pixels instead of growing wider."
                    placement="Bottom"
                    maxWidth={180}
                >
                    <Button text="maxWidth={180}" />
                </TooltipComponent>
                <TooltipComponent
                    content="Fixed width, the height follows the text."
                    placement="Bottom"
                    width={150}
                >
                    <Button text="width={150}" />
                </TooltipComponent>
                <TooltipComponent
                    content="Unsized, the tooltip hugs its text."
                    placement="Bottom"
                >
                    <Button text="Unsized" />
                </TooltipComponent>
            </HStack>
        </VStack>
    );

    return props.screenshot ? <ScreenshotFrame>{content}</ScreenshotFrame> : content;
}

export = ToolTip;
