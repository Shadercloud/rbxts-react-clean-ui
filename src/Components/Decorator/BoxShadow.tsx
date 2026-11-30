import React from "@rbxts/react";
import { CssBoxShadow, CssShadow, MirrorElementProps, ShadowElementProps } from "../../Interfaces/";
import { CssHelper } from "../../Helpers/";
import { CleanThemeContext } from "../../Contexts/";
import { useDirection } from "../../Contexts/direction.context";

interface BoxShadowProps extends ShadowElementProps, MirrorElementProps {
    value?: CssShadow;
    completeShadow?: CssBoxShadow;
    color?: Color3;
    transparency?: number;
    zindex?: number;
    name?: string;
}

export function BoxShadow(props: BoxShadowProps) {
    const dir = useDirection(props.mirror);
    let shadowProps: React.InstanceProps<UIShadow>;

    if (props.completeShadow) {
        shadowProps = CssHelper.ResolveShadow(props.completeShadow);
    } else {
        const theme = React.useContext(CleanThemeContext);

        const shadowTheme = theme.components.boxShadow;
        const shadowValue = props["box-shadow"] ?? props.value;

        if (shadowValue === undefined) {
            return undefined;
        }

        const shadow = CssHelper.parseCssShadow(shadowValue);

        if (shadow === undefined) {
            return undefined;
        }

        shadowProps = {
            Offset: shadow?.offset,
            BlurRadius: shadow?.blurRadius,
            Spread: shadow?.spread,
            Color: props.color ?? shadowTheme.color,
            Transparency: props.transparency ?? shadowTheme.transparency
        }
    }

    if (dir.mirrored && typeIs(shadowProps.Offset, "UDim2")) {
        const offset = shadowProps.Offset;

        shadowProps = {
            ...shadowProps,
            Offset: new UDim2(0 - offset.X.Scale, 0 - offset.X.Offset, offset.Y.Scale, offset.Y.Offset),
        };
    }

    return (
        <uishadow
            key={props.name ?? "BoxShadow"}
            {...shadowProps}
            ZIndex={props.zindex ?? -1}
        />
    );
}