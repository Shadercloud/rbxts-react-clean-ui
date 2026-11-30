import React from "@rbxts/react";
import { Button } from "../src/Components/Input/Button";
import { Container } from "../src/Components/Layout/Container";
import { HStack } from "../src/Components/Layout/HStack";
import { VStack } from "../src/Components/Layout/VStack";
import { Card } from "../src/Components/Surface/Card";
import { ProgressBar } from "../src/Components/Surface/ProgressBar";
import { Text } from "../src/Components/Typography/Text";
import { DirectionProvider } from "../src/Providers/direction.provider";
import { LoomScene } from "./LoomScene";

export const preview = {
    render: () => (
        <LoomScene>
            <Container width="80%" height="380" center>
                <DirectionProvider direction="rtl">
                    <Card width="100%">
                        <Card.Header>
                            <HStack valign="Center" HorizontalFlex={Enum.UIFlexAlignment.SpaceBetween}>
                                <Text variant="heading" text="الخريطة" />
                                <Button name="CloseButton" icon="close" scale="xs" />
                            </HStack>
                        </Card.Header>
                        <Card.Body width="100%">
                            <VStack spacing="sm">
                                <Container
                                    name="Map"
                                    width="100%"
                                    height="120"
                                    BackgroundColor3={Color3.fromHex("#7FA88A")}
                                    BackgroundTransparency={0}
                                    LayoutOrder={1}>
                                    <Container name="Compass" left="8" top="8" mirror={false}>
                                        <Text text="N ↑   E →" weight="bold" mirror={false} />
                                    </Container>
                                    <Container name="MapLabel" left="8" bottom="8">
                                        <Text text="أنت هنا" />
                                    </Container>
                                </Container>
                                <Container name="DownloadRow" width="100%" LayoutOrder={2}>
                                    <ProgressBar value={60} label="التنزيل" showValue width="100%" />
                                </Container>
                                <Container name="MapProgressRow" width="100%" LayoutOrder={3}>
                                    <ProgressBar value={60} label="الاستكشاف" showValue mirror={false} width="100%" />
                                </Container>
                                <Container name="HudStrip" width="100%" LayoutOrder={4}>
                                    <DirectionProvider direction="ltr">
                                        <HStack valign="Center">
                                            <Text text="HP" weight="bold" />
                                            <ProgressBar value={75} intent="danger" width="120" />
                                            <Text text="75 / 100" />
                                            <Button icon="arrow-right" text="Next" scale="xs" />
                                        </HStack>
                                    </DirectionProvider>
                                </Container>
                            </VStack>
                        </Card.Body>
                    </Card>
                </DirectionProvider>
            </Container>
        </LoomScene>
    ),
    title: "Right to Left Opt-Out",
} as const;
