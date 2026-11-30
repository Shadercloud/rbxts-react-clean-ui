import React from "@rbxts/react";
import { Container, createTheme, HStack, Icon, Select as SelectComponent, Text, ThemeProvider, VStack } from "@rbxts/react-clean-ui";
import { ScreenshotFrame } from "../ScreenshotFrame";

const themeWithBackgroundImage = createTheme({
    components: {
        select: {
            backgroundImage: {
                image: 92016395170536,
                slice: "10 5 248 44",
                tintColor: Color3.fromHex("#295896"),
            },
        },
    },
});

const flatFieldTheme = createTheme({
    components: {
        select: {
            backgroundColor: Color3.fromHex("#295896"),
            backgroundTransparency: 0,
            borderColor: Color3.fromHex("#3D2712"),
            borderThickness: 3,
            cornerRadius: 0,
            textColor: Color3.fromHex("#FFF7CF"),
            iconColor: Color3.fromHex("#FFF7CF"),
        },
        input: {
            backgroundColor: Color3.fromHex("#295896"),
            backgroundTransparency: 0,
            borderColor: Color3.fromHex("#3D2712"),
            borderThickness: 3,
            cornerRadius: 0,
            typography: { color: Color3.fromHex("#FFF7CF") },
            placeholder: { color: Color3.fromHex("#8FA6C4") },
            iconColor: Color3.fromHex("#FFF7CF"),
        },
    },
});

function CountrySelect(props: { searchable?: boolean; grouped?: boolean; disabled?: boolean; width?: number }) {
    return (
        <SelectComponent max-height="200px" searchable={props.searchable} disabled={props.disabled} width={props.width}>
            {props.grouped ? (
                <>
                    <SelectComponent.OptGroup label="Europe">
                        <SelectComponent.Option text="United Kingdom" />
                        <SelectComponent.Option text="Germany" />
                        <SelectComponent.Option text="France" />
                    </SelectComponent.OptGroup>
                    <SelectComponent.OptGroup label="North America">
                        <SelectComponent.Option text="United States" />
                        <SelectComponent.Option text="Canada">
                            <HStack>
                                <Icon icon="leaf" color={Color3.fromHex("#000000")} />
                                <Text text="Canada" />
                            </HStack>
                        </SelectComponent.Option>
                    </SelectComponent.OptGroup>
                </>
            ) : (
                <>
                    <SelectComponent.Option text="United Kingdom" />
                    <SelectComponent.Option text="United States" />
                    <SelectComponent.Option text="Canada">
                        <HStack>
                            <Icon icon="leaf" color={Color3.fromHex("#000000")} />
                            <Text text="Canada" />
                        </HStack>
                    </SelectComponent.Option>
                    <SelectComponent.Option text="Germany" />
                    <SelectComponent.Option text="France" />
                </>
            )}
        </SelectComponent>
    );
}

function Select(props: { screenshot?: boolean; searchable?: boolean; grouped?: boolean; disabled?: boolean } = {}) {
    const searchable = props.searchable ?? false;
    const grouped = props.grouped ?? false;
    const disabled = props.disabled ?? false;

    const content = (
        <Container width={320}>
            <VStack>
                <Text text="Default Select" />
                <CountrySelect searchable={searchable} grouped={grouped} disabled={disabled} />
                <Text text="Select with theme.components.select.backgroundImage" />
                <ThemeProvider theme={themeWithBackgroundImage}>
                    <CountrySelect searchable={searchable} grouped={grouped} disabled={disabled} />
                </ThemeProvider>
                <Text text="Select with a flat themed background" />
                <ThemeProvider theme={flatFieldTheme}>
                    <CountrySelect searchable={searchable} grouped={grouped} disabled={disabled} />
                </ThemeProvider>
                <Text text="Select with width={200}" />
                <Container>
                    <CountrySelect searchable={searchable} grouped={grouped} disabled={disabled} width={200} />
                </Container>
                <Text text="Select with width={150} and a long selected option" />
                <Container>
                    <SelectComponent max-height="200px" searchable={searchable} disabled={disabled} width={150} selected={1}>
                        <SelectComponent.Option text="Short" />
                        <SelectComponent.Option text="An extremely long option label that cannot possibly fit" />
                        <SelectComponent.Option text="Medium length option" />
                    </SelectComponent>
                </Container>
                <Text text="Options with a custom BackgroundColor3" />
                <SelectComponent max-height="200px" searchable={searchable} disabled={disabled}>
                    <SelectComponent.Option text="Common" />
                    <SelectComponent.Option text="Uncommon" BackgroundColor3={Color3.fromHex("#CDEFD6")} />
                    <SelectComponent.Option text="Rare" BackgroundColor3={Color3.fromHex("#CFE0FA")} />
                    <SelectComponent.Option text="Epic" BackgroundColor3={Color3.fromHex("#E6D4F7")} />
                    <SelectComponent.Option text="Legendary" BackgroundColor3={Color3.fromHex("#FBE3B8")} />
                </SelectComponent>
            </VStack>
        </Container>
    );

    return props.screenshot ? <ScreenshotFrame>{content}</ScreenshotFrame> : content;
}

export = Select;
