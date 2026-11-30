import React, { Binding } from "@rbxts/react";
import { Container, ContainerProps } from "./Container";
import { Group, GroupContext } from "./Group";
import { SizeHelper } from "../../Helpers/";
import { useDirection } from "../../Contexts/direction.context";
import { mirrorHorizontalAlignment } from "./Layout.mirror";

interface FlexItemProps extends ContainerProps {
    children?: React.ReactNode;
    align?: Enum.HorizontalAlignment | "Right" | "Left" | "Center" | React.Binding<Enum.HorizontalAlignment>
    mode?: Enum.UIFlexMode | "Grow" | "None" | "Shrink" | "Fill" | "Custom" | Binding<Enum.UIFlexMode>
    GrowRatio?: number;
    ShrinkRatio?: number;
    ItemLineAlignment?: Enum.ItemLineAlignment;
    HorizontalFlex?: Enum.UIFlexAlignment | "None" | "SpaceAround" | "Fill" | Binding<Enum.UIFlexAlignment>
    direction?: "horizontal" | "vertical";
    layout?: boolean;

}
export const FlexItem = React.forwardRef<ImageLabel, FlexItemProps>(
    (props, ref) => {
        const group = React.useContext(GroupContext);
        const dir = useDirection(props.mirror);
        const align = mirrorHorizontalAlignment(props.align, dir);

        const flexItem = (
            <uiflexitem
                key="FlexItemConstraint"
                FlexMode={props.mode ?? "Grow"}
                GrowRatio={props.GrowRatio}
                ShrinkRatio={props.ShrinkRatio}
                ItemLineAlignment={props.ItemLineAlignment}
            />
        );

        const fillDirection = props.direction === "vertical" ? Enum.FillDirection.Vertical : Enum.FillDirection.Horizontal;

        if (props.group !== true || group === undefined) {
            return (
                <Container {...props} ref={ref} name={props.name ?? "FlexItem"}>
                    {flexItem}
                    {props.layout !== false && (
                        <uilistlayout
                            key="FlexItemLayout"
                            HorizontalFlex={props.HorizontalFlex}
                            FillDirection={fillDirection}
                            HorizontalAlignment={align} />
                    )}
                    {props.children}
                </Container>
            );
        }

        const usesGroupWidth = props.Size === undefined && props.width === undefined && props.height === undefined;

        return (
            <Container
                {...props}
                ref={ref}
                name={props.name ?? "FlexItem"}
                group={false}
                Size={usesGroupWidth ? UDim2.fromOffset(group.size.X, 0) : props.Size}
                AutomaticSize={usesGroupWidth ? SizeHelper.GetAutoSize(props) : props.AutomaticSize}
            >
                {flexItem}
                {props.layout !== false && (
                    <uilistlayout
                        key="FlexItemLayout"
                        FillDirection={fillDirection}
                        HorizontalAlignment={align} />
                )}
                <Group.Element enabled={true}>
                    {props.layout !== false && (
                        <uilistlayout
                            key="FlexItemContentLayout"
                            HorizontalFlex={props.HorizontalFlex}
                            FillDirection={fillDirection} />
                    )}
                    {props.children}
                </Group.Element>
            </Container>
        );
    })
