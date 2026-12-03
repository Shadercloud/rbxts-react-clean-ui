import React from "@rbxts/react";
import { Container, createTheme, Input as InputComponent, Scroller, Text, ThemeProvider, VStack } from "@rbxts/react-clean-ui";
import { ScreenshotFrame } from "../ScreenshotFrame";

const LONG_LATIN = "https://www.roblox.com/games/123456789/a-very-long-experience-name";
const LONG_ARABIC = "هذا نص عربي طويل جدا يتجاوز عرض الحقل لاختبار القص وتتبع المؤشر";

const flatFieldTheme = createTheme({
    components: {
        input: {
            backgroundColor: Color3.fromHex("#295896"),
            backgroundTransparency: 0,
            backgroundImage: { image: "" },
            borderColor: Color3.fromHex("#3D2712"),
            borderThickness: 3,
            cornerRadius: 0,
            typography: { color: Color3.fromHex("#FFF7CF") },
            placeholder: { color: Color3.fromHex("#8FA6C4") },
            iconColor: Color3.fromHex("#FFF7CF"),
        },
    },
});

function Input(props: { screenshot?: boolean; disabled?: boolean } = {}) {
    const disabled = props.disabled ?? false;

    const content = (
        <Container width={360}>
            <VStack>
                <InputComponent placeholder="Type here..." value="" disabled={disabled} />
                <InputComponent placeholder="Small scale" value="" scale="sm" disabled={disabled} />
                <InputComponent placeholder="Large scale" value="" scale="xl" disabled={disabled} />
                <InputComponent value="Pre-filled value" disabled={disabled} />
                <InputComponent value={LONG_LATIN} disabled={disabled} />
                <InputComponent value={LONG_ARABIC} disabled={disabled} />
                <Text text="ClipsDescendants={false}: old, unclipped look" variant="caption" />
                <InputComponent value={LONG_LATIN} ClipsDescendants={false} disabled={disabled} />
                <ThemeProvider theme={flatFieldTheme}>
                    <VStack>
                        <InputComponent placeholder="Flat themed field" value="" icon="search" disabled={disabled} />
                        <InputComponent value="Flat themed value" icon="user" disabled={disabled} />
                    </VStack>
                </ThemeProvider>
                <Text text="Inside a Scroller: drag a field to scroll, tap to focus" variant="caption" />
                <Scroller width="100%" height="140" spacing="sm">
                    <VStack spacing="sm">
                        {[1, 2, 3, 4, 5, 6].map((index) => (
                            <InputComponent placeholder={`Scrolled field ${index}`} value="" disabled={disabled} />
                        ))}
                    </VStack>
                </Scroller>
            </VStack>
        </Container>
    );

    return props.screenshot ? <ScreenshotFrame>{content}</ScreenshotFrame> : content;
}

export = Input;
