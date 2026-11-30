import React from "@rbxts/react";
import { MirrorElementProps, PaddingProps } from "../../Interfaces/";
import { CleanThemeContext } from "../../Contexts/";
import { useDirection } from "../../Contexts/direction.context";
import { SpacingHelper } from "../../Helpers";


export function Padding(props: PaddingProps & MirrorElementProps & { name?: string }) {
    const theme = React.useContext(CleanThemeContext);
    const dir = useDirection(props.mirror);

    const padding = SpacingHelper.GetResolvedPadding(theme, props);

    return (
        <uipadding
            key={props.name ?? "Padding"}
            PaddingTop={new UDim(0, padding.top)}
            PaddingBottom={new UDim(0, padding.bottom)}
            PaddingLeft={new UDim(0, dir.mirrored ? padding.right : padding.left)}
            PaddingRight={new UDim(0, dir.mirrored ? padding.left : padding.right)}
        />
    );
}