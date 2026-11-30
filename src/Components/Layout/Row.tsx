import React from "@rbxts/react";
import { Column } from "./Column";
import { BreakPointElementProps, MirrorElementProps, SpacedElementProps } from "../../Interfaces/";
import { CleanThemeContext, RowContext, useUiScale } from "../../Contexts";
import { useDirection } from "../../Contexts/direction.context";
import { BreakpointHelper, SpacingHelper, toDesignPixels } from "../../Helpers/";
import { useMirroredChildOrder } from "./Layout.mirror";

interface RowProps extends SpacedElementProps, BreakPointElementProps, MirrorElementProps {
    name?: string;
}


export const Row = React.forwardRef<Frame, RowProps>(
    (props, ref) => {

        const theme = React.useContext(CleanThemeContext);
        const uiScale = useUiScale();
        const dir = useDirection(props.mirror);
        const [children, layoutRef] = useMirroredChildOrder(props.children, dir, true);

        const [screenWidth, setScreenWidth] = React.useState<number>(0);
        const width = toDesignPixels(screenWidth, uiScale);

        const breakpoints = props.breakpoints ?? theme.breakpoints;
        const padding = new UDim(0, SpacingHelper.GetPadding(theme, props.spacing))

        return (
            <frame
                key={props.name ?? "Row"}
                ref={ref}
                Size={UDim2.fromScale(1, 1)}
                AutomaticSize={Enum.AutomaticSize.Y}
                BackgroundTransparency={1}
                BorderSizePixel={0}
                Change={{
                    AbsoluteSize: (instance) => {
                        const nextWidth = instance.AbsoluteSize.X;

                        setScreenWidth((currentWidth) =>
                            currentWidth === nextWidth ? currentWidth : nextWidth
                        );
                    },
                }}
            >
                <uilistlayout
                    key="RowLayout"
                    ref={layoutRef}
                    FillDirection={Enum.FillDirection.Horizontal}
                    SortOrder={Enum.SortOrder.LayoutOrder}
                    Padding={padding}
                    Wraps={true}
                    HorizontalAlignment={dir.mirrored ? dir.flipHorizontalAlignment(Enum.HorizontalAlignment.Left) : undefined}
                />

                <RowContext.Provider
                    value={{
                        width: width,
                        children: React.Children.toArray(props.children).filter(
                            (child) =>
                                React.isValidElement(child) &&
                                child.type === Column,
                        ).size(),
                        padding: padding,
                        breakpoint: BreakpointHelper.getBreakpoint(width, breakpoints),
                    }}
                >
                    {children}
                </RowContext.Provider>
            </frame >
        );
    }
);