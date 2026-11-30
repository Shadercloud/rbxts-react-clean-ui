import React from "@rbxts/react";
import { Box, Checkbox, DarkTheme, DefaultTheme, HStack, SandstoneTheme, Text, ThemeProvider, ThemeTemplate, VStack, WoodenTheme } from "@rbxts/react-clean-ui";
import { ScreenshotFrame } from "../ScreenshotFrame";

const themes: [string, ThemeTemplate][] = [
    ["Default", DefaultTheme],
    ["Dark", DarkTheme],
    ["Sandstone", SandstoneTheme],
    ["Wooden", WoodenTheme],
];

function CheckboxThemes(props: { screenshot?: boolean } = {}) {
    const content = (
        <HStack>
            {themes.map(([name, theme], index) => (
                <ThemeProvider key={name} theme={theme}>
                    <Box LayoutOrder={index}>
                        <VStack>
                            <Text text={name} variant="heading" />
                            <Checkbox label="Unchecked" />
                            <Checkbox label="Checked" defaultChecked />
                            <Checkbox label="Disabled" disabled />
                            <Checkbox label="Disabled checked" disabled defaultChecked />
                        </VStack>
                    </Box>
                </ThemeProvider>
            ))}
        </HStack>
    );

    return props.screenshot ? <ScreenshotFrame>{content}</ScreenshotFrame> : content;
}

export = CheckboxThemes;
