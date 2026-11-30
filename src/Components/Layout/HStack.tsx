import React, { Binding } from "@rbxts/react";
import { MirrorElementProps, SpacedElementProps } from "../../Interfaces";
import { CleanThemeContext } from "../../Contexts";
import { useDirection } from "../../Contexts/direction.context";
import { SpacingHelper } from "../../Helpers";
import { mirrorHorizontalAlignment, useMirroredChildOrder } from "./Layout.mirror";

interface HStackProps extends SpacedElementProps, MirrorElementProps {
    children?: React.ReactNode;
    valign?: Enum.VerticalAlignment | "Center" | "Top" | "Bottom" | React.Binding<Enum.VerticalAlignment> | undefined;
    VerticalAlignment?: Enum.VerticalAlignment;
    Wraps?: boolean;
    HorizontalAlignment?: Enum.HorizontalAlignment;
    HorizontalFlex?: Enum.UIFlexAlignment;
    VerticalFlex?: Enum.UIFlexAlignment;
    Event?: React.InstanceEvent<UIListLayout>;
    Change?: React.InstanceChangeEvent<UIListLayout>;
    Padding?: UDim | Binding<UDim>;
    name?: string;
}

export function HStack(props: HStackProps) {
    const theme = React.useContext(CleanThemeContext);
    const dir = useDirection(props.mirror);
    const wraps = props.Wraps === undefined ? true : props.Wraps;
    const [children, layoutRef] = useMirroredChildOrder(props.children, dir, wraps);

    return (
        <>
            <uilistlayout
                key={props.name ?? "HStack"}
                ref={layoutRef}
                FillDirection={Enum.FillDirection.Horizontal}
                HorizontalFlex={props.HorizontalFlex}
                HorizontalAlignment={mirrorHorizontalAlignment(props.HorizontalAlignment, dir)}
                VerticalAlignment={props.valign ?? props.VerticalAlignment}
                VerticalFlex={props.VerticalFlex}
                Padding={
                    props.Padding ??
                    new UDim(0, math.ceil(SpacingHelper.GetPadding(theme, props.spacing) / 2))
                }
                Wraps={wraps}
                SortOrder={Enum.SortOrder.LayoutOrder}
                Change={props.Change}
                Event={props.Event}
            />
            {children}
        </>
    );
}