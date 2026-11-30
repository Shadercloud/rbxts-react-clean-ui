import React from "@rbxts/react";
import { BackgroundElementProps, CssPadding, IconElementProps, IntentElementProps, MirrorElementProps, ScalableElementProps, ShadowElementProps, SizeElementProps, SpacedElementProps, ZIndexElementProps } from "../../Interfaces/";
import { IconProps } from "../Surface";
import { ThemeTemplate } from "../../Theme/theme.template";
import { PressOn, PressReleaseCallback } from "./Button.press";
export type ButtonStyleOverride = Partial<ThemeTemplate["components"]["button"]>;
export interface ButtonProps extends SpacedElementProps, ShadowElementProps, ZIndexElementProps, BackgroundElementProps, IntentElementProps, ScalableElementProps, IconElementProps, MirrorElementProps, Pick<SizeElementProps, "width"> {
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
declare function ButtonText(props: ButtonTextProps): React.JSX.Element;
export interface ButtonIconProps extends IconProps, IntentElementProps {
    disabled?: boolean;
    styleOverride?: ButtonStyleOverride;
}
declare function ButtonIcon(props: ButtonIconProps): React.JSX.Element;
type ButtonComponent = React.ForwardRefExoticComponent<ButtonProps & React.RefAttributes<ImageButton>> & {
    Text: typeof ButtonText;
    Icon: typeof ButtonIcon;
};
declare const Button: ButtonComponent;
export { Button };
