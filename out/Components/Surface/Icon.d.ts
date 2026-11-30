import React, { Binding } from "@rbxts/react";
import { IconElementProps, MirrorElementProps, ScalableElementProps } from "../../Interfaces/";
export interface IconProps extends IconElementProps, ScalableElementProps, MirrorElementProps, React.InstanceProps<ImageLabel> {
    color?: Color3;
    Size?: UDim2;
    spinning?: boolean;
    speed?: number;
    Rotation?: number | Binding<number>;
    name?: string;
}
export declare function Icon(props: IconProps): React.JSX.Element;
