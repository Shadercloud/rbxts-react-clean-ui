import React from "@rbxts/react";
import {
    MirrorElementProps,
    PositionElementProps,
    SizeElementProps,
    ZIndexElementProps,
} from "../../Interfaces/";
import { SizeHelper } from "../../Helpers/";
import { useDirection } from "../../Contexts/direction.context";
import { mirrorPositionProps } from "./Layout.mirror";

export interface FadeGroupProps
    extends SizeElementProps,
    PositionElementProps,
    ZIndexElementProps,
    MirrorElementProps,
    React.InstanceProps<CanvasGroup> {
    name?: string;
}

export const FadeGroup = React.forwardRef<CanvasGroup, FadeGroupProps>(
    (props, ref) => {
        const sizeConstraint = SizeHelper.GetSizeConstraint(props);
        const dir = useDirection(props.mirror);
        const positionProps = mirrorPositionProps(props, dir);

        return (
            <canvasgroup
                key={props.name ?? "FadeGroup"}
                ref={ref}
                Archivable={props.Archivable}
                Tag={props.Tag}
                Active={props.Active}
                AnchorPoint={SizeHelper.GetAnchor(positionProps)}
                AutomaticSize={SizeHelper.GetAutoSize(props)}
                BackgroundColor3={props.BackgroundColor3}
                BackgroundTransparency={props.BackgroundTransparency ?? 1}
                BorderColor3={props.BorderColor3}
                BorderMode={props.BorderMode}
                BorderSizePixel={props.BorderSizePixel === undefined ? 0 : props.BorderSizePixel}
                ClipsDescendants={props.ClipsDescendants}
                GroupColor3={props.GroupColor3}
                GroupTransparency={props.GroupTransparency ?? 0}
                Interactable={props.Interactable}
                LayoutOrder={props.LayoutOrder}
                NextSelectionDown={props.NextSelectionDown}
                NextSelectionLeft={props.NextSelectionLeft}
                NextSelectionRight={props.NextSelectionRight}
                NextSelectionUp={props.NextSelectionUp}
                Position={SizeHelper.GetPosition(positionProps)}
                Rotation={props.Rotation}
                Selectable={props.Selectable}
                SelectionGroup={props.SelectionGroup}
                SelectionImageObject={props.SelectionImageObject}
                SelectionOrder={props.SelectionOrder}
                Size={SizeHelper.GetSize(props, UDim2.fromOffset(0, 0))}
                SizeConstraint={props.SizeConstraint}
                Visible={props.Visible}
                ZIndex={props.ZIndex}
                AutoLocalize={props.AutoLocalize}
                RootLocalizationTable={props.RootLocalizationTable}
                Change={props.Change}
                Event={props.Event}
            >
                {sizeConstraint !== undefined && (
                    <uisizeconstraint
                        key="SizeConstraint"
                        MinSize={sizeConstraint.MinSize}
                        MaxSize={sizeConstraint.MaxSize}
                    />
                )}
                {props.children}
            </canvasgroup>
        );
    },
);
