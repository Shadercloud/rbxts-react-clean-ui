import React from "@rbxts/react";
import {
    BackgroundElementProps,
    ButtonFlag,
    CssPadding,
    IconElementProps,
    Intent,
    IntentElementProps,
    MirrorElementProps,
    ScalableElementProps,
    ShadowElementProps,
    SizeElementProps,
    SpacedElementProps,
    ZIndexElementProps,
} from "../../Interfaces/";
import { CleanThemeContext } from "../../Contexts/";
import { useDirection } from "../../Contexts/direction.context";
import { BoxShadow, Corners, Gradient, Padding } from "../Decorator";
import { Text } from "../Typography";
import { ColorHelper, CssHelper, SizeHelper, SpacingHelper, TypographyHelper } from "../../Helpers";
import { Icon, IconProps } from "../Surface";
import { HStack } from "../Layout";
import { Group, GroupContext } from "../Layout/";
import { ThemeTemplate } from "../../Theme/theme.template";
import { PressOn, PressReleaseCallback } from "./Button.press";
import { HoverButton, HoverButtonContext } from "./HoverButton";

export type ButtonStyleOverride = Partial<ThemeTemplate["components"]["button"]>;

function resolveOwnIntentTransparency(
    intent: Intent | undefined,
    state: ButtonFlag,
    intents: ButtonStyleOverride["intents"],
): number | undefined {
    if (intent === undefined || intent === "primary") {
        return undefined;
    }

    const entry = intents?.[intent];

    return entry?.[state]?.backgroundTransparency ?? entry?.default?.backgroundTransparency;
}

export interface ButtonProps extends
    SpacedElementProps,
    ShadowElementProps,
    ZIndexElementProps,
    BackgroundElementProps,
    IntentElementProps,
    ScalableElementProps,
    IconElementProps,
    MirrorElementProps,
    Pick<SizeElementProps, "width"> {
    text?: string;
    fontWeight?: Enum.FontWeight;
    Event?: React.InstanceEvent<ImageButton>;
    children?: React.ReactNode;
    group?: boolean;
    disabled?: boolean;
    spinning?: boolean;
    LayoutOrder?: number;
    styleOverride?: ButtonStyleOverride;
    name?: string;
    padding?: CssPadding;
    modal?: boolean;
    fill?: boolean;
    pressOn?: PressOn;
    onRelease?: PressReleaseCallback;
}

export interface ButtonTextProps extends ScalableElementProps, IntentElementProps, MirrorElementProps {
    children?: string;
    text: string;
    fontWeight?: Enum.FontWeight;
    disabled?: boolean;
    styleOverride?: ButtonStyleOverride;
    LayoutOrder?: number;
}

function ButtonText(props: ButtonTextProps) {
    const theme = React.useContext(CleanThemeContext);

    return (
        <Text
            name="ButtonText"
            text={props.text}
            typography={TypographyHelper.getTypography(
                theme,
                props.scale,
                { ...theme.components.button.typography, ...props.styleOverride?.typography }
            )}
            LayoutOrder={props.LayoutOrder}
            weight={props.fontWeight}
            mirror={props.mirror}
            TextColor3={
                ColorHelper.getIntentColors(
                    theme,
                    props.intent,
                    props.disabled ? "disabled" : "default",
                    theme.components.button.intents,
                    props.styleOverride?.intents,
                ).textColor
            } />
    );
}


export interface ButtonIconProps extends IconProps, IntentElementProps {
    disabled?: boolean;
    styleOverride?: ButtonStyleOverride;
}

function ButtonIcon(props: ButtonIconProps) {
    const theme = React.useContext(CleanThemeContext);
    return <Icon
        name={props.name ?? "ButtonIcon"}
        scale={props.scale}
        icon={props.icon}
        spinning={props.spinning}
        speed={props.speed}
        LayoutOrder={props.LayoutOrder}
        mirror={props.mirror}
        color={
            ColorHelper.getIntentColors(
                theme,
                props.intent,
                props.disabled ? "disabled" : "default",
                theme.components.button.intents,
                props.styleOverride?.intents,
            ).textColor

        } />
}

type ButtonComponent = React.ForwardRefExoticComponent<
    ButtonProps & React.RefAttributes<ImageButton>
> & {
    Text: typeof ButtonText;
    Icon: typeof ButtonIcon;
};

interface ButtonSurfaceProps extends IntentElementProps {
    disabled?: boolean;
    styleOverride?: ButtonStyleOverride;
}

function ButtonSurface(props: ButtonSurfaceProps) {
    const theme = React.useContext(CleanThemeContext);
    const hoverButton = React.useContext(HoverButtonContext);

    const intentColors = ColorHelper.getIntentColors(
        theme,
        props.intent,
        props.disabled ? "disabled" : hoverButton?.hover ? "hover" : "default",
        theme.components.button.intents,
        props.styleOverride?.intents,
    );

    return (
        <>
            <uistroke
                key="Stroke"
                Thickness={intentColors.borderThickness ?? props.styleOverride?.borderThickness ?? theme.components.button.borderThickness}
                BorderStrokePosition={Enum.BorderStrokePosition.Inner}
                Color={intentColors.borderColor}
            />
            <Gradient value={intentColors.backgroundGradient} />
        </>
    );
}

const Button = React.forwardRef<ImageButton, ButtonProps>(
    (props, ref) => {
        const theme = React.useContext(CleanThemeContext);

        const group = React.useContext(GroupContext)

        const dir = useDirection(props.mirror);

        const padding = SpacingHelper.GetResolvedPadding(theme, props);

        const resolveSurface = (state: ButtonFlag): React.InstanceProps<ImageButton> => {
            const intentColors = ColorHelper.getIntentColors(
                theme,
                props.intent,
                state,
                theme.components.button.intents,
                props.styleOverride?.intents,
            );

            const backgroundImage = CssHelper.resolveBackgroundImage(intentColors.backgroundImage);

            const intentBackgroundTransparency = resolveOwnIntentTransparency(
                props.intent,
                state,
                props.styleOverride?.intents,
            ) ?? resolveOwnIntentTransparency(
                props.intent,
                state,
                theme.components.button.intents,
            );

            return {
                BackgroundTransparency:
                    props.BackgroundTransparency ??
                    props.styleOverride?.backgroundTransparency ??
                    intentBackgroundTransparency ??
                    theme.components.button.backgroundTransparency,
                BackgroundColor3: intentColors.backgroundColor,
                Image: backgroundImage.Image,
                ImageColor3: backgroundImage.ImageColor3,
                ImageTransparency: backgroundImage.ImageTransparency,
                ScaleType: backgroundImage.ScaleType,
                SliceCenter: backgroundImage.SliceCenter,
                SliceScale: backgroundImage.SliceScale,
                TileSize: backgroundImage.TileSize,
            };
        };

        return (
            <HoverButton
                name={props.name ?? "Button"}
                ref={ref}
                disableHover={props.disabled}
                pressOn={props.pressOn}
                onRelease={props.onRelease}
                Event={{
                    ...props.Event,

                    Activated: (button, inputObject, clickCount) => {
                        if (props.disabled) {
                            return;
                        }

                        props.Event?.Activated?.(button, inputObject, clickCount);
                    },
                }}
                default={{
                    ...resolveSurface(props.disabled ? "disabled" : "default"),
                    Active: !props.disabled,
                    Modal: props.modal ?? false,
                    Size: props.width !== undefined
                        ? SizeHelper.GetSize({ width: props.width })
                        : UDim2.fromOffset(props.group ? group?.size?.X ?? 0 : 0, 0),
                    AutomaticSize: props.width !== undefined
                        ? SizeHelper.GetAutoSize({ width: props.width })
                        : props.fill ? Enum.AutomaticSize.Y : Enum.AutomaticSize.XY,
                    AutoButtonColor: false,
                    LayoutOrder: props.LayoutOrder,
                    ZIndex: props.ZIndex,
                    BorderSizePixel: 0,
                }}
                hover={props.disabled ? undefined : resolveSurface("hover")}
            >
                <Corners radius={props.styleOverride?.cornerRadius ?? theme.components.button.cornerRadius} />

                {props.fill && <uiflexitem key="FlexItem" FlexMode={Enum.UIFlexMode.Fill} />}

                <ButtonSurface intent={props.intent} disabled={props.disabled} styleOverride={props.styleOverride} />

                <BoxShadow {...props} value={props.styleOverride?.boxShadow ?? theme.components.button.boxShadow} />
                <Padding {...props} />
                <Group.Element enabled={props.group} padding={padding}>

                    {(props.icon !== undefined || props.text !== undefined) &&
                        <HStack
                            valign="Center"
                            spacing={props.spacing}
                            Wraps={false}
                            HorizontalAlignment={props.fill || props.width !== undefined ? Enum.HorizontalAlignment.Center : undefined}
                            mirror={props.mirror}>
                            {props.icon !== undefined &&
                                <ButtonIcon
                                    LayoutOrder={dir.flipLayoutOrder(1)}
                                    scale={props.scale}
                                    intent={props.intent}
                                    disabled={props.disabled}
                                    icon={props.icon}
                                    mirror={props.mirror}
                                    spinning={props.spinning}
                                    styleOverride={props.styleOverride} />
                            }
                            {props.text !== undefined &&
                                <ButtonText
                                    LayoutOrder={dir.flipLayoutOrder(2)}
                                    text={props.text}
                                    fontWeight={props.fontWeight}
                                    intent={props.intent}
                                    disabled={props.disabled}
                                    scale={props.scale}
                                    mirror={props.mirror}
                                    styleOverride={props.styleOverride} />
                            }
                        </HStack>
                    }

                    {props.children}
                </Group.Element>
            </HoverButton>
        );
    }) as ButtonComponent

Button.Text = ButtonText;
Button.Icon = ButtonIcon;

export { Button }