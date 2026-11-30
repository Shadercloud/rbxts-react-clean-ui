import React from "@rbxts/react";
import { IntentElementProps, MirrorElementProps, ScalableElementProps, SizeElementProps, SpacedElementProps } from "../../Interfaces";
export interface IncrementProps extends ScalableElementProps, SpacedElementProps, IntentElementProps, MirrorElementProps, Pick<SizeElementProps, "width">, React.InstanceProps<ImageLabel> {
    value: number;
    onChange?: (value: number) => void;
    step?: number;
    min?: number;
    max?: number;
    controlled?: boolean;
    name?: string;
}
export declare const Increment: React.ForwardRefExoticComponent<Omit<IncrementProps, "ref"> & React.RefAttributes<ImageLabel>>;
