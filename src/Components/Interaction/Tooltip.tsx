import React from "@rbxts/react";
import { GuiService, UserInputService } from "@rbxts/services";
import { CleanThemeContext, DragStateContext, OverlayConsumer, useUiScale } from "../../Contexts";
import { TextWrapDefaultContext } from "../../Contexts/textwrap.context";
import { useDirection } from "../../Contexts/direction.context";
import { Text } from "../Typography";
import ReactRoblox from "@rbxts/react-roblox";
import { BoxShadow, Corners, Padding } from "../Decorator";
import { ColorHelper, CssHelper, ElementHelper, SizeHelper, SpacingHelper, toDesignPixels } from "../../Helpers";
import { IntentElementProps, MirrorElementProps, PaddingProps } from "../../Interfaces";
import { BoxProps } from "../Surface";
import { OverlayScaleFrame } from "../Layout/UiScaleRoot.frame";
import { useTween } from "@rbxts/react-ripple";
import { TooltipPlacement, computeTooltipLayout, getTooltipSafeArea } from "./Tooltip.placement";
import { TooltipLayer, TooltipLayerContext, isTooltipCovered, setTooltipHovered, subscribeTooltipHover } from "./Tooltip.layer";

interface TooltipTarget {
    position: Vector2;
    size: Vector2;
}

interface TooltipFrame {
    position: Vector2;
    size: Vector2;
    topbarBottom: number;
}

interface TooltipPopup extends BoxProps, IntentElementProps, MirrorElementProps {
    content: React.ReactNode | string;
    overlay: Frame;
    target: TooltipTarget;
    fadeDuration: number;
    placement?: TooltipPlacement;
    visible: boolean;
    layer: TooltipLayer;
    onHover?: (hovered: boolean) => void;
    onPress?: () => void;
}

function isPressInput(input: InputObject): boolean {
    return input.UserInputType === Enum.UserInputType.MouseButton1 || input.UserInputType === Enum.UserInputType.Touch;
}

function getTopbarBottom(overlay: Frame): number {
    const surface = overlay.FindFirstAncestorWhichIsA("ScreenGui");

    const topbarInset = GuiService.TopbarInset as Rect | undefined;

    if (surface === undefined || !topbarInset || surface.ScreenInsets === Enum.ScreenInsets.TopbarSafeInsets) {
        return 0;
    }

    const originY = surface.ScreenInsets === Enum.ScreenInsets.CoreUISafeInsets ? GuiService.GetGuiInset()[0].Y : 0;

    return topbarInset.Max.Y - originY - overlay.AbsolutePosition.Y;
}

function readFrame(overlay: Frame): TooltipFrame {
    return {
        position: overlay.AbsolutePosition,
        size: overlay.AbsoluteSize,
        topbarBottom: getTopbarBottom(overlay),
    };
}

function TooltipPopup(props: TooltipPopup) {
    const theme = React.useContext(CleanThemeContext);
    const uiScale = useUiScale();
    const dir = useDirection(props.mirror);

    const contentRef = React.useRef<Frame>();
    const [contentSize, setContentSize] = React.useState<Vector2>();
    const [frame, setFrame] = React.useState(() => readFrame(props.overlay));

    const [groupTransparency, transparencyTween] = useTween(1, {
        duration: props.fadeDuration,
        easing: "quadOut",
    });

    const measured = contentSize !== undefined;

    React.useEffect(() => {
        transparencyTween.setGoal(props.visible && measured ? 0 : 1);
    }, [props.visible, measured, transparencyTween]);

    React.useEffect(() => {
        const overlay = props.overlay;
        const update = () => {
            const latest = readFrame(overlay);
            setFrame((current) =>
                current.position === latest.position && current.size === latest.size && current.topbarBottom === latest.topbarBottom
                    ? current
                    : latest,
            );
        };

        update();

        const connections = [
            overlay.GetPropertyChangedSignal("AbsoluteSize").Connect(update),
            overlay.GetPropertyChangedSignal("AbsolutePosition").Connect(update),
            GuiService.GetPropertyChangedSignal("TopbarInset").Connect(update),
        ];

        return () => {
            for (const connection of connections) {
                connection.Disconnect();
            }
        };
    }, [props.overlay]);

    React.useEffect(() => {
        const content = contentRef.current;

        if (content === undefined) {
            return;
        }

        const update = () => {
            const size = content.AbsoluteSize;

            if (size.X > 0 || size.Y > 0) {
                setContentSize(size);
            }
        };

        update();

        const sizeChanged = content.GetPropertyChangedSignal("AbsoluteSize").Connect(update);

        return () => {
            sizeChanged.Disconnect();
        };
    }, []);

    const shadowPadding = {
        top: 0,
        bottom: 0,
        left: 0,
        right: 0
    }

    const shadow = theme.components.tooltip.boxShadow !== undefined && theme.components.tooltip.boxShadow !== 0 ? CssHelper.parseCssShadow(theme.components.tooltip.boxShadow) : undefined;
    if (shadow !== undefined) {
        shadowPadding.top += shadow.blurRadius.Offset + shadow.spread.Y.Offset - shadow.offset.Y.Offset;
        shadowPadding.bottom += shadow.blurRadius.Offset + shadow.spread.Y.Offset + shadow.offset.Y.Offset;
        const shadowOffsetX = dir.mirrored ? 0 - shadow.offset.X.Offset : shadow.offset.X.Offset;
        shadowPadding.left += shadow.blurRadius.Offset + shadow.spread.X.Offset - shadowOffsetX;
        shadowPadding.right += shadow.blurRadius.Offset + shadow.spread.X.Offset + shadowOffsetX;
    }

    const contentWidth = toDesignPixels(contentSize?.X ?? 0, uiScale);
    const contentHeight = toDesignPixels(contentSize?.Y ?? 0, uiScale);
    const cornerRadius = SizeHelper.toRadius(theme, theme.components.button.cornerRadius);
    const targetPosition = toDesignPixels(props.target.position.sub(frame.position), uiScale);
    const targetSize = toDesignPixels(props.target.size, uiScale);
    const frameSize = toDesignPixels(frame.size, uiScale);

    const layout = computeTooltipLayout({
        target: {
            left: targetPosition.X,
            top: targetPosition.Y,
            right: targetPosition.X + targetSize.X,
            bottom: targetPosition.Y + targetSize.Y,
        },
        content: { width: contentWidth, height: contentHeight },
        bounds: getTooltipSafeArea(
            { width: frameSize.X, height: frameSize.Y },
            theme.components.tooltip.edgeMargin,
            toDesignPixels(frame.topbarBottom, uiScale),
        ),
        placement: props.placement,
        pointerSize: theme.components.tooltip.pointerSize,
        shadow: shadowPadding,
        cornerRadius: cornerRadius.Offset + cornerRadius.Scale * math.min(contentWidth, contentHeight),
        direction: dir.layoutDirection,
    });

    const resolvedPadding = layout.padding;
    const pointer = layout.pointer;
    const pointerSize = pointer !== undefined ? theme.components.tooltip.pointerSize : 0;

    const intent = ColorHelper.getIntentColors(theme, props.intent, "default", theme.components.tooltip.intents);

    const padding = SpacingHelper.ResolveNumberPadding(SpacingHelper.GetPadding(theme, props.spacing, theme.components.tooltip.spacing));

    const sizeConstraint = SizeHelper.GetSizeConstraint(props);
    const textMaxWidth = sizeConstraint !== undefined && sizeConstraint.MaxSize.X !== math.huge
        ? math.max(sizeConstraint.MaxSize.X - padding.left - padding.right, 0)
        : undefined;

    return (
        <canvasgroup
            key={props.name ?? "Tooltip"}
            Position={UDim2.fromOffset(layout.position.x, layout.position.y)}
            AnchorPoint={new Vector2(layout.anchor.x, layout.anchor.y)}
            Size={UDim2.fromOffset(0, 0)}
            AutomaticSize={Enum.AutomaticSize.XY}
            GroupTransparency={measured ? groupTransparency : 1}
            BackgroundTransparency={1}
            BorderSizePixel={0}
            Active={props.onHover !== undefined || props.onPress !== undefined ? true : undefined}
            Event={{
                MouseEnter: () => {
                    if (props.visible) {
                        props.onHover?.(true);
                    }
                },
                MouseLeave: () => {
                    props.onHover?.(false);
                },
                InputBegan: (_rbx, input) => {
                    if (props.visible && isPressInput(input)) {
                        props.onPress?.();
                    }
                },
            }}
        >
            <frame key="ShadowPadding" Size={UDim2.fromOffset(0, 0)} AutomaticSize={Enum.AutomaticSize.XY} BackgroundTransparency={1} BorderSizePixel={0}>
                <Padding resolvedPadding={resolvedPadding} mirror={false} />
                <frame
                    key="Content"
                    ref={contentRef}
                    Size={SizeHelper.GetSize(props, UDim2.fromOffset(0, 0))}
                    AutomaticSize={SizeHelper.GetAutoSize(props)}
                    BackgroundColor3={intent.backgroundColor}
                    BackgroundTransparency={intent.backgroundTransparency}
                    BorderSizePixel={0}
                >
                    <BoxShadow {...props} value={theme.components.tooltip.boxShadow} />
                    <Corners radius={theme.components.button.cornerRadius} />
                    {sizeConstraint !== undefined && (
                        <uisizeconstraint
                            key="SizeConstraint"
                            MinSize={sizeConstraint.MinSize}
                            MaxSize={sizeConstraint.MaxSize}
                        />
                    )}
                    <Padding {...props as PaddingProps} resolvedPadding={padding} />
                    <uistroke
                        key="Stroke"
                        Thickness={props['border-thickness'] ?? theme.components.box.borderThickness}
                        BorderStrokePosition={Enum.BorderStrokePosition.Inner}
                        Color={props['border-color'] ?? intent.borderColor}
                    />

                    <TooltipLayerContext.Provider value={props.layer}>
                        {typeIs(props.content, "string")
                            ? <Text name="TooltipText" text={props.content} TextColor3={intent.textColor} maxWidth={textMaxWidth} mirror={props.mirror} />
                            : props.content}
                    </TooltipLayerContext.Provider>
                </frame>
            </frame>
            {pointer !== undefined && <frame key="Pointer" Size={UDim2.fromOffset(pointerSize, pointerSize)}
                AnchorPoint={new Vector2(pointer.anchor.x, pointer.anchor.y)}
                Position={new UDim2(pointer.scale.x, pointer.offset.x, pointer.scale.y, pointer.offset.y)}
                BorderSizePixel={1}
                BackgroundColor3={intent.backgroundColor}
                BorderColor3={props['border-color'] ?? intent.borderColor}
                BackgroundTransparency={intent.backgroundTransparency}
                Rotation={45}
            >
                <uigradient
                    key="Gradient"
                    Transparency={
                        new NumberSequence([
                            new NumberSequenceKeypoint(0, 1),
                            new NumberSequenceKeypoint(0.4999, 1),
                            new NumberSequenceKeypoint(0.5, 0),
                            new NumberSequenceKeypoint(1, 0),
                        ])
                    }
                    Rotation={pointer.rotation}

                >

                </uigradient>

            </frame>}
        </canvasgroup>
    );
}

interface TooltipProps extends BoxProps, IntentElementProps, MirrorElementProps {
    content: React.ReactNode | string;
    children: React.ReactElement<React.InstanceProps<GuiObject>>;
    placement?: TooltipPlacement;
    disabled?: boolean;
    open?: boolean;
    interactive?: boolean;
    pinOnPress?: boolean;
    longPress?: boolean;
}

interface TooltipActions {
    update: () => void;
    close: () => void;
    togglePin: () => void;
}


export function Tooltip(props: TooltipProps) {
    const targetRef = React.useRef<GuiObject>();
    const owner = React.useRef({}).current;

    const hideRequest = React.useRef(0);
    const closeRequest = React.useRef(0);
    const closingRef = React.useRef(false);
    const longPressRequest = React.useRef(0);
    const touchConnection = React.useRef<RBXScriptConnection>();

    const hoveredRef = React.useRef(false);
    const popupHoveredRef = React.useRef(false);
    const pinnedRef = React.useRef(false);
    const longPressedRef = React.useRef(false);
    const holdsRef = React.useRef(0);
    const releaseRef = React.useRef<() => void>();
    const shownRef = React.useRef(false);
    const actionsRef = React.useRef<TooltipActions>();

    const [target, setTarget] = React.useState<TooltipTarget>();
    const [visible, setVisible] = React.useState(false);

    const theme = React.useContext(CleanThemeContext);
    const dragState = React.useContext(DragStateContext);
    const layer = React.useContext(TooltipLayerContext);
    const fadeDuration = theme.components.tooltip.fadeDuration;
    const closeDelay = theme.components.tooltip.closeDelay ?? 0.15;
    const longPressDelay = theme.components.tooltip.longPressDelay ?? 0.5;

    const suppressed = props.disabled === true || dragState.preview || dragState.dragging;
    const suppressedRef = React.useRef(suppressed);
    suppressedRef.current = suppressed;

    const controlled = props.open !== undefined;
    const controlledRef = React.useRef(controlled);
    controlledRef.current = controlled;

    const interactive = props.interactive === true && !controlled;
    const pinOnPress = props.pinOnPress === true && !controlled;
    const longPress = props.longPress === true && !controlled;
    const holdable = interactive || pinOnPress;

    const captureTarget = () => {
        if (targetRef.current?.AbsolutePosition)
            setTarget({
                position: targetRef.current?.AbsolutePosition,
                size: targetRef.current?.AbsoluteSize,
            })
    };

    const release = () => {
        const releaseHold = releaseRef.current;
        releaseRef.current = undefined;
        releaseHold?.();
    };

    const endTouch = () => {
        longPressRequest.current += 1;
        touchConnection.current?.Disconnect();
        touchConnection.current = undefined;
    };

    const show = () => {
        shownRef.current = true;
        hideRequest.current += 1;

        captureTarget();
        setVisible(true);

        if (releaseRef.current === undefined && layer.retain !== undefined) {
            releaseRef.current = layer.retain();
        }
    };

    const hide = () => {
        shownRef.current = false;
        closingRef.current = false;
        closeRequest.current += 1;
        popupHoveredRef.current = false;
        setTooltipHovered(owner, undefined);
        setVisible(false);

        const request = hideRequest.current + 1;
        hideRequest.current = request;

        if (fadeDuration <= 0) {
            setTarget(undefined);
        } else {
            task.delay(fadeDuration, () => {
                if (hideRequest.current === request) {
                    setTarget(undefined);
                }
            });
        }

        release();
    };

    const isWanted = () => {
        if (suppressedRef.current) {
            return false;
        }

        if (props.open !== undefined) {
            return props.open;
        }

        return (hoveredRef.current && !isTooltipCovered(layer.depth, owner))
            || popupHoveredRef.current
            || pinnedRef.current
            || longPressedRef.current
            || (holdable && holdsRef.current > 0);
    };

    const close = () => {
        if (shownRef.current && !isWanted()) {
            hide();
        }
    };

    const update = () => {
        if (isWanted()) {
            closeRequest.current += 1;
            closingRef.current = false;

            if (!shownRef.current) {
                show();
            }
            return;
        }

        if (!shownRef.current || closingRef.current) {
            return;
        }

        if (!interactive || controlledRef.current || suppressedRef.current) {
            hide();
            return;
        }

        closingRef.current = true;
        const request = closeRequest.current + 1;
        closeRequest.current = request;

        task.delay(closeDelay, () => {
            if (closeRequest.current === request) {
                closingRef.current = false;
                actionsRef.current?.close();
            }
        });
    };

    const togglePin = () => {
        if (suppressedRef.current || controlledRef.current) {
            return;
        }

        pinnedRef.current = !pinnedRef.current;
        update();
    };

    actionsRef.current = { update, close, togglePin };

    const childLayer = React.useMemo<TooltipLayer>(() => ({
        depth: layer.depth + 1,
        retain: () => {
            let released = false;
            holdsRef.current += 1;
            actionsRef.current?.update();

            return () => {
                if (released) {
                    return;
                }
                released = true;
                holdsRef.current -= 1;
                actionsRef.current?.update();
            };
        },
    }), [layer.depth]);

    const beginLongPress = (input: InputObject) => {
        endTouch();

        const request = longPressRequest.current;

        task.delay(longPressDelay, () => {
            if (longPressRequest.current === request && !suppressedRef.current && !controlledRef.current) {
                longPressedRef.current = true;
                actionsRef.current?.update();
            }
        });

        touchConnection.current = input.GetPropertyChangedSignal("UserInputState").Connect(() => {
            if (input.UserInputState !== Enum.UserInputState.End && input.UserInputState !== Enum.UserInputState.Cancel) {
                return;
            }

            endTouch();

            if (longPressedRef.current) {
                longPressedRef.current = false;
                actionsRef.current?.update();
            } else if (input.UserInputState === Enum.UserInputState.End && pinOnPress) {
                actionsRef.current?.togglePin();
            }
        });
    };

    const setPopupHovered = (hovered: boolean) => {
        popupHoveredRef.current = hovered;
        setTooltipHovered(owner, hovered ? layer.depth : undefined);
        update();
    };

    const unpin = () => {
        if (pinnedRef.current) {
            pinnedRef.current = false;
            update();
        }
    };

    React.useEffect(() => {
        if (suppressed) {
            hoveredRef.current = false;
            pinnedRef.current = false;
            longPressedRef.current = false;
            endTouch();
        }

        update();
    }, [suppressed, props.open]);

    React.useEffect(() => subscribeTooltipHover(() => actionsRef.current?.update()), []);

    React.useEffect(() => {
        return () => {
            hideRequest.current += 1;
            closeRequest.current += 1;
            endTouch();
            setTooltipHovered(owner, undefined);
            release();
        };
    }, []);

    React.useEffect(() => {
        const instance = targetRef.current;

        if (!visible || instance === undefined) {
            return;
        }

        const positionChanged = instance.GetPropertyChangedSignal("AbsolutePosition").Connect(captureTarget);
        const sizeChanged = instance.GetPropertyChangedSignal("AbsoluteSize").Connect(captureTarget);

        return () => {
            positionChanged.Disconnect();
            sizeChanged.Disconnect();
        };
    }, [visible]);

    const child = ElementHelper.cloneWithEvents(props.children, { ref: targetRef }, {
        MouseEnter: () => {
            if ((pinOnPress || longPress) && UserInputService.GetLastInputType() === Enum.UserInputType.Touch) {
                return;
            }

            hoveredRef.current = true;

            if (!controlledRef.current && !suppressedRef.current) {
                update();
            }
        },

        MouseLeave: () => {
            hoveredRef.current = false;

            if (!controlledRef.current) {
                update();
            }
        },

        InputBegan: (_rbx: GuiObject, input: InputObject) => {
            if ((!pinOnPress && !longPress) || controlledRef.current || suppressedRef.current) {
                return;
            }

            if (isTooltipCovered(layer.depth, owner)) {
                return;
            }

            if (longPress && input.UserInputType === Enum.UserInputType.Touch) {
                beginLongPress(input);
            } else if (pinOnPress && isPressInput(input)) {
                togglePin();
            }
        },
    });

    return (
        <>
            {child}

            {target !== undefined && (
                <OverlayConsumer
                    render={(overlay) => {
                        if (overlay === undefined) {
                            return undefined;
                        }
                        return ReactRoblox.createPortal(
                            <TextWrapDefaultContext.Provider value={true}>
                                <OverlayScaleFrame>
                                    <TooltipPopup
                                        fadeDuration={fadeDuration}
                                        {...props}
                                        overlay={overlay}
                                        target={target}
                                        visible={visible}
                                        layer={childLayer}
                                        onHover={interactive ? setPopupHovered : undefined}
                                        onPress={pinOnPress ? unpin : undefined}
                                    />
                                </OverlayScaleFrame>
                            </TextWrapDefaultContext.Provider>,
                            overlay,
                        );
                    }}
                />
            )}
        </>
    );
}
