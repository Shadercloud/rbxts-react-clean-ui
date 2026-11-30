import React from "@rbxts/react";
import { Container, createTheme, Text as TextComponent, ThemeProvider, VStack } from "@rbxts/react-clean-ui";
import { ScreenshotFrame } from "../ScreenshotFrame";

const fontTheme = createTheme({
    typography: {
        font: new Font("rbxasset://fonts/families/Merriweather.json"),
    },
});

const styleFontFaceTheme = createTheme({
    typography: {
        font: new Font("rbxasset://fonts/families/Merriweather.json"),
        heading: {
            fontFace: new Font("rbxasset://fonts/families/Bangers.json"),
        },
    },
});

function TextFontFace(props: { screenshot?: boolean } = {}) {
    const content = (
        <Container width={420}>
            <VStack spacing="sm">
                <TextComponent text="typography.font = Merriweather" variant="label" />
                <ThemeProvider theme={fontTheme}>
                    <VStack spacing="sm">
                        <TextComponent text="Title in Merriweather" variant="title" />
                        <TextComponent text="Heading in Merriweather" variant="heading" />
                        <TextComponent text="Body text in Merriweather" />
                        <TextComponent text="Bold body text in Merriweather" weight="bold" />
                    </VStack>
                </ThemeProvider>
                <TextComponent text="typography.heading.fontFace = Bangers" variant="label" />
                <ThemeProvider theme={styleFontFaceTheme}>
                    <VStack spacing="sm">
                        <TextComponent text="Title in Merriweather" variant="title" />
                        <TextComponent text="Heading in Bangers" variant="heading" />
                        <TextComponent text="Body text in Merriweather" />
                    </VStack>
                </ThemeProvider>
            </VStack>
        </Container>
    );

    return props.screenshot ? <ScreenshotFrame>{content}</ScreenshotFrame> : content;
}

export = TextFontFace;
