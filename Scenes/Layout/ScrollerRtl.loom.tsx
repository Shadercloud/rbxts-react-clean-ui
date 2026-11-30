import React from "@rbxts/react";
import { Container } from "../../src/Components/Layout/Container";
import { HStack } from "../../src/Components/Layout/HStack";
import { Scroller } from "../../src/Components/Layout/Scroller";
import { VStack } from "../../src/Components/Layout/VStack";
import { Text } from "../../src/Components/Typography/Text";
import { Box } from "../../src/Components/Surface/Box";
import { CleanThemeContext } from "../../src/Contexts";
import { DirectionProvider } from "../../src/Providers/direction.provider";
import { ThemeProvider } from "../../src/Providers/theme.provider";
import { extendTheme } from "../../src/Theme/theme.factory";
import { Direction } from "../../src/Interfaces/semantics";
import { LoomScene } from "../LoomScene";

function DrawnBarTheme(props: { children?: React.ReactNode }) {
    const theme = React.useContext(CleanThemeContext);
    const drawnTheme = React.useMemo(
        () =>
            extendTheme(theme, {
                components: {
                    scroller: {
                        trackColor: Color3.fromHex("#888888"),
                        trackTransparency: 0.7,
                        thumbBorderThickness: 2,
                        thumbBorderColor: Color3.fromHex("#FFFFFF"),
                    },
                },
            }),
        [theme],
    );

    return <ThemeProvider theme={drawnTheme}>{props.children}</ThemeProvider>;
}

function Items(props: { prefix: string }) {
    const items: React.ReactElement[] = [];
    for (let i = 1; i <= 10; i++) {
        items.push(<Text key={`Item${i}`} text={`${props.prefix} ${i}`} LayoutOrder={i} />);
    }

    return <VStack spacing="sm">{items}</VStack>;
}

function DirectionScroller(props: { direction: Direction; heading: string; prefix: string; LayoutOrder: number }) {
    return (
        <Box width="190" LayoutOrder={props.LayoutOrder}>
            <DirectionProvider direction={props.direction}>
                <VStack spacing="sm">
                    <Text text={props.heading} weight="bold" LayoutOrder={1} />
                    <Container width="100%" height="160" LayoutOrder={2}>
                        <DrawnBarTheme>
                            <Scroller width="100%" height="160" spacing="sm">
                                <Items prefix={props.prefix} />
                            </Scroller>
                        </DrawnBarTheme>
                    </Container>
                </VStack>
            </DirectionProvider>
        </Box>
    );
}

export const preview = {
    render: () => (
        <LoomScene>
            <Container width="100%" height="260" center>
                <HStack HorizontalFlex={Enum.UIFlexAlignment.SpaceEvenly} valign="Center">
                    <DirectionScroller direction="ltr" heading="ltr" prefix="Item" LayoutOrder={1} />
                    <DirectionScroller direction="rtl" heading="rtl" prefix="عنصر" LayoutOrder={2} />
                </HStack>
            </Container>
        </LoomScene>
    ),
    title: "Layout/Scroller Right to Left",
} as const;
