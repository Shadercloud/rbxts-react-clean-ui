import React from "@rbxts/react";
import { CssBoxShadow, CssShadow, MirrorElementProps, ShadowElementProps } from "../../Interfaces/";
interface BoxShadowProps extends ShadowElementProps, MirrorElementProps {
    value?: CssShadow;
    completeShadow?: CssBoxShadow;
    color?: Color3;
    transparency?: number;
    zindex?: number;
    name?: string;
}
export declare function BoxShadow(props: BoxShadowProps): React.JSX.Element | undefined;
export {};
