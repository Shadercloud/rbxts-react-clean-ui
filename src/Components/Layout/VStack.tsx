import React, { Binding } from "@rbxts/react";
import { MirrorElementProps, SpacedElementProps } from "../../Interfaces";
import { CleanThemeContext } from "../../Contexts";
import { useDirection } from "../../Contexts/direction.context";
import { SpacingHelper } from "../../Helpers";
import { mirrorHorizontalAlignment } from "./Layout.mirror";

interface VStackProps extends SpacedElementProps, MirrorElementProps {
    valign?: Enum.VerticalAlignment | "Center" | "Top" | "Bottom" | React.Binding<Enum.VerticalAlignment> | undefined;
    children?: React.ReactNode;
    HorizontalFlex?: Enum.UIFlexAlignment;
    HorizontalAlignment?: Enum.HorizontalAlignment;
    VerticalFlex?: Enum.UIFlexAlignment;
    VerticalAlignment?: Enum.VerticalAlignment;
    Event?: React.InstanceEvent<UIListLayout>;
    Change?: React.InstanceChangeEvent<UIListLayout>;
    Padding?: UDim | Binding<UDim>;
    Wraps?: boolean;
    name?: string;
}

export function VStack(props: VStackProps) {
    const theme = React.useContext(CleanThemeContext);
    const dir = useDirection(props.mirror);

    return (
        <>
            <uilistlayout
                key={props.name ?? "VStack"}
                FillDirection={Enum.FillDirection.Vertical}
                HorizontalFlex={props.HorizontalFlex ?? Enum.UIFlexAlignment.Fill}
                VerticalFlex={props.VerticalFlex}
                VerticalAlignment={props.VerticalAlignment ?? props.valign}
                HorizontalAlignment={mirrorHorizontalAlignment(props.HorizontalAlignment, dir)}
                Padding={
                    props.Padding ??
                    new UDim(0, SpacingHelper.GetPadding(theme, props.spacing))
                }
                Wraps={props.Wraps}
                SortOrder={Enum.SortOrder.LayoutOrder}
                Change={props.Change}
                Event={props.Event}
            />
            {props.children}
        </>
    );
}