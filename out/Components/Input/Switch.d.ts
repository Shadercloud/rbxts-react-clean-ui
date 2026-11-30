import React from "@rbxts/react";
import { BackgroundElementProps, IntentElementProps, MirrorElementProps, ZIndexElementProps } from "../../Interfaces";
export interface SwitchProps extends IntentElementProps, BackgroundElementProps, ZIndexElementProps, MirrorElementProps {
    checked?: boolean;
    defaultChecked?: boolean;
    onChange?: (value: boolean) => void;
    disabled?: boolean;
    name?: string;
    LayoutOrder?: number;
}
export declare function Switch(props: SwitchProps): React.JSX.Element;
