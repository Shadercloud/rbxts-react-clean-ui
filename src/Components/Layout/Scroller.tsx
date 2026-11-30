import React from "@rbxts/react";
import { CleanThemeContext, useUiScale } from "../../Contexts";
import { useDirection } from "../../Contexts/direction.context";
import { MirrorElementProps, PositionElementProps, SizeElementProps, SpacedElementProps } from "../../Interfaces";
import { ElementHelper, SizeHelper, SpacingHelper, toDesignPixels } from "../../Helpers";
import { mirrorPositionProps } from "./Layout.mirror";

export interface ScrollerProps extends SizeElementProps, SpacedElementProps, PositionElementProps, MirrorElementProps {
    children?: React.ReactNode;
    AutomaticSizeParent?: boolean;
    name?: string;
    stableGutter?: boolean;
    onScroll?: (canvasPosition: Vector2, scroller: ScrollingFrame) => void;
    onNearEnd?: () => void;
    nearEndThreshold?: number;
}

export const Scroller = React.forwardRef<ScrollingFrame, ScrollerProps>((props, forwardedRef) => {
    const theme = React.useContext(CleanThemeContext);
    const scrollerTheme = theme.components.scroller;
    const uiScale = useUiScale();
    const dir = useDirection(props.mirror);
    const positionProps = mirrorPositionProps(props, dir);

    const thickness = math.max(0, scrollerTheme.thickness ?? 12);
    const [isScrolling, setIsScrolling] = React.useState(false);

    const ref = React.useRef<ScrollingFrame>();
    const thumbRef = React.useRef<Frame>();
    const propsRef = React.useRef(props);
    propsRef.current = props;

    const hasTrack = scrollerTheme.trackColor !== undefined;
    const thumbBorderThickness = scrollerTheme.thumbBorderThickness ?? 0;
    const hasCustomThumb = thumbBorderThickness > 0;
    const sizeConstraint = SizeHelper.GetSizeConstraint(props);
    const decorated = hasTrack || hasCustomThumb || sizeConstraint !== undefined;

    const setFrame = React.useCallback(
        (instance: ScrollingFrame | undefined) => {
            ref.current = instance;

            ElementHelper.assignRef(forwardedRef, instance);
        },
        [forwardedRef],
    );

    React.useEffect(() => {
        const frame = ref.current;
        if (!frame) return;

        let nearEndArmed = true;
        let lastCanvasHeight = 0;

        const updateThumb = () => {
            const thumb = thumbRef.current;
            if (!thumb) return;

            const windowHeight = toDesignPixels(frame.AbsoluteWindowSize.Y, uiScale);
            const canvasHeight = toDesignPixels(frame.AbsoluteCanvasSize.Y, uiScale);
            const maxScroll = canvasHeight - windowHeight;

            if (maxScroll <= 0 || windowHeight <= 0) {
                thumb.Visible = false;
                return;
            }

            const length = math.min(windowHeight, math.max(thickness, (windowHeight * windowHeight) / canvasHeight));
            const progress = math.clamp(toDesignPixels(frame.CanvasPosition.Y, uiScale) / maxScroll, 0, 1);

            const [thumbScale, thumbOffset] = dir.flipPositionX(1, -thickness);

            thumb.Size = new UDim2(0, thickness, 0, length);
            thumb.Position = new UDim2(thumbScale, thumbOffset, 0, progress * (windowHeight - length));
            thumb.Visible = true;
        };

        const updateNearEnd = () => {
            const onNearEnd = propsRef.current.onNearEnd;
            if (onNearEnd === undefined) return;

            const canvasHeight = toDesignPixels(frame.AbsoluteCanvasSize.Y, uiScale);
            if (canvasHeight > lastCanvasHeight) nearEndArmed = true;
            lastCanvasHeight = canvasHeight;

            const distance = canvasHeight - toDesignPixels(frame.AbsoluteWindowSize.Y, uiScale) - toDesignPixels(frame.CanvasPosition.Y, uiScale);
            const threshold = math.max(0, propsRef.current.nearEndThreshold ?? 0);

            if (distance <= threshold) {
                if (nearEndArmed) {
                    nearEndArmed = false;
                    onNearEnd();
                }
            } else {
                nearEndArmed = true;
            }
        };

        const updateScrolling = () => {
            setIsScrolling(
                frame.AbsoluteCanvasSize.Y > frame.AbsoluteWindowSize.Y,
            );
            updateThumb();
            updateNearEnd();
        };

        const updatePosition = () => {
            updateThumb();
            propsRef.current.onScroll?.(frame.CanvasPosition, frame);
            updateNearEnd();
        };

        updateScrolling();

        const canvasConn = frame
            .GetPropertyChangedSignal("AbsoluteCanvasSize")
            .Connect(updateScrolling);

        const windowConn = frame
            .GetPropertyChangedSignal("AbsoluteWindowSize")
            .Connect(updateScrolling);

        const positionConn = frame
            .GetPropertyChangedSignal("CanvasPosition")
            .Connect(updatePosition);

        return () => {
            canvasConn.Disconnect();
            windowConn.Disconnect();
            positionConn.Disconnect();
        };
    }, [decorated, hasCustomThumb, thickness, uiScale, dir]);

    const gutter = math.max(0, scrollerTheme.gutter ?? thickness + SpacingHelper.GetPadding(theme, props.spacing));
    const reserveGutter = props.stableGutter === true || isScrolling;

    const scrollingFrame = (
        <scrollingframe
            key={decorated ? "ScrollingFrame" : props.name ?? "Scroller"}
            ref={setFrame}
            AnchorPoint={decorated ? undefined : SizeHelper.GetAnchor(positionProps)}
            AutomaticSize={decorated ? undefined : SizeHelper.GetAutoSize(props, Enum.AutomaticSize.None)}
            Position={decorated ? undefined : SizeHelper.GetPosition(positionProps)}
            Size={decorated ? UDim2.fromScale(1, 1) : SizeHelper.GetSize(props, UDim2.fromScale(1, 1))}
            ZIndex={decorated ? 2 : undefined}
            BorderSizePixel={0}
            ScrollingDirection={Enum.ScrollingDirection.Y}
            ScrollBarImageColor3={scrollerTheme.barColor}
            ScrollBarImageTransparency={hasCustomThumb ? 1 : undefined}
            CanvasSize={UDim2.fromScale(1, 0)}
            BackgroundTransparency={1}
            ScrollBarThickness={thickness}
            VerticalScrollBarInset={Enum.ScrollBarInset.None}
            VerticalScrollBarPosition={dir.flipVerticalScrollBarPosition(undefined)}
            AutomaticCanvasSize={Enum.AutomaticSize.Y}
        >
            {props.AutomaticSizeParent && <uilistlayout
                key="AutomaticSizeLayout"
                FillDirection={Enum.FillDirection.Horizontal}
            />}
            {dir.mirrored && <uipadding
                key="ScrollerGutter"
                PaddingLeft={new UDim(0, reserveGutter ? gutter : 0)}
                PaddingRight={new UDim(0, reserveGutter ? -gutter : 0)}
            />}
            <frame
                key="ScrollerContent"
                Size={new UDim2(1, reserveGutter ? -gutter : 0, 0, 0)}
                AutomaticSize={Enum.AutomaticSize.Y}
                BackgroundTransparency={1}
                BorderSizePixel={0}
            >
                {props.children}
            </frame>
        </scrollingframe>
    );

    if (!decorated) return scrollingFrame;

    return (
        <frame
            key={props.name ?? "Scroller"}
            AnchorPoint={SizeHelper.GetAnchor(positionProps)}
            AutomaticSize={SizeHelper.GetAutoSize(props, Enum.AutomaticSize.None)}
            Position={SizeHelper.GetPosition(positionProps)}
            Size={SizeHelper.GetSize(props, UDim2.fromScale(1, 1))}
            BackgroundTransparency={1}
            BorderSizePixel={0}
        >
            {sizeConstraint !== undefined && (
                <uisizeconstraint
                    key="SizeConstraint"
                    MinSize={sizeConstraint.MinSize}
                    MaxSize={sizeConstraint.MaxSize}
                />
            )}
            {hasTrack && (
                <frame
                    key="ScrollerTrack"
                    AnchorPoint={dir.flipAnchorPoint(new Vector2(1, 0))}
                    Position={dir.flipPosition(UDim2.fromScale(1, 0))}
                    Size={new UDim2(0, thickness, 1, 0)}
                    ZIndex={1}
                    Visible={isScrolling}
                    Active={false}
                    BackgroundColor3={scrollerTheme.trackColor}
                    BackgroundTransparency={scrollerTheme.trackTransparency ?? 0}
                    BorderSizePixel={0}
                />
            )}
            {scrollingFrame}
            {hasCustomThumb && (
                <frame
                    key="ScrollerThumb"
                    ref={thumbRef}
                    AnchorPoint={dir.mirrored ? dir.flipAnchorPoint(Vector2.zero) : undefined}
                    ZIndex={3}
                    Active={false}
                    BackgroundColor3={scrollerTheme.barColor}
                    BorderSizePixel={0}
                >
                    <uistroke
                        key="ThumbBorder"
                        ApplyStrokeMode={Enum.ApplyStrokeMode.Border}
                        BorderStrokePosition={Enum.BorderStrokePosition.Inner}
                        Thickness={thumbBorderThickness}
                        Color={scrollerTheme.thumbBorderColor}
                    />
                </frame>
            )}
        </frame>
    );
});
