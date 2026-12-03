import React from "@rbxts/react";
import { ContainerProps, GroupContext } from "../Layout";
import { SliderInputContext } from "./Slider.drag";
import { isPointerPress } from "./Button.press";
import { CleanThemeContext } from "../../Contexts";
import { useDirection } from "../../Contexts/direction.context";
import { SizeHelper } from "../../Helpers";
import { BoxShadow } from "../Decorator";
import { MirrorElementProps } from "../../Interfaces";

type SliderValue = number | Vector2;
type SliderHandleIndex = 0 | 1;

type HighlightOption = "start" | "end" | "middle";

export interface SliderProps extends
    Omit<ContainerProps, keyof React.InstanceProps<ImageLabel>>,
    React.InstanceProps<Frame>,
    MirrorElementProps {
    "max-value": number;
    "min-value"?: number;

    value?: SliderValue;
    step?: number;
    tapToSeek?: boolean;
    trackPressHeight?: number;

    onDragged?: (value: SliderValue) => void;
    onChanged?: (value: SliderValue) => void;

    controlled?: boolean;
    range?: boolean;
    highlight?: HighlightOption;
}

export const Slider = React.forwardRef<Frame, SliderProps>(
    (props, ref) => {
        const rootTheme = React.useContext(CleanThemeContext);
        const theme = rootTheme.components.slider;
        const group = React.useContext(GroupContext);
        const groupWidth = props.group === true ? group?.size.X ?? 0 : 0;
        const dir = useDirection(props.mirror);

        const containerRef = React.useRef<Frame>();

        const inputService = React.useContext(SliderInputContext);
        const dragInput = React.useRef<InputObject>();
        const canDrag = () => (containerRef.current?.Parent as Frame | undefined)?.Interactable === true;

        const activeHandleRef =
            React.useRef<SliderHandleIndex>();

        const getInitialValue = (): SliderValue => {
            const minValue = props["min-value"] ?? 0;
            const maxValue = props["max-value"];

            if (props.range) {
                return typeIs(props.value, "Vector2")
                    ? props.value
                    : new Vector2(minValue, maxValue);
            }

            return typeIs(props.value, "number")
                ? props.value
                : minValue;
        };

        const [value, setValue] = React.useState<SliderValue>(getInitialValue);

        const [dragging, setDragging] = React.useState(false);

        const [hoveredHandle, setHoveredHandle] = React.useState<SliderHandleIndex>();

        const propsRef = React.useRef(props);
        propsRef.current = props;

        const mirroredRef = React.useRef(dir.mirrored);
        mirroredRef.current = dir.mirrored;

        const currentValue = React.useMemo((): SliderValue => {
            if (props.controlled) {
                if (props.range) {
                    return typeIs(props.value, "Vector2")
                        ? props.value
                        : new Vector2(props["min-value"] ?? 0, props["max-value"]);
                }

                return typeIs(props.value, "number") ? props.value : props["min-value"] ?? 0;
            }

            return value;
        }, [
            props.controlled,
            props.range,
            props.value,
            props["min-value"],
            props["max-value"],
            value,
        ]);

        const currentValueRef = React.useRef(currentValue);
        currentValueRef.current = currentValue;

        const updateValue = React.useCallback((nextValue: SliderValue) => {
            if (!propsRef.current.controlled) {
                currentValueRef.current = nextValue;
            }

            setValue(nextValue);
        }, []);

        const getNumberFromInput = React.useCallback(
            (input: InputObject, snap: boolean = true): number | undefined => {
                const container = containerRef.current;

                if (!container)
                    return undefined;

                const containerWidth = container.AbsoluteSize.X;

                if (containerWidth <= 0)
                    return undefined;

                const inputX = input.Position.X;

                const containerStart = container.AbsolutePosition.X;

                const fraction = math.clamp(
                    (inputX - containerStart) / containerWidth,
                    0,
                    1,
                );

                const percentage = mirroredRef.current ? 1 - fraction : fraction;

                const currentProps = propsRef.current;

                const minValue = currentProps["min-value"] ?? 0;
                const maxValue = currentProps["max-value"];

                let nextValue = minValue + percentage * (maxValue - minValue);

                const step = currentProps.step;

                if (snap && step !== undefined && step > 0) {
                    nextValue =
                        minValue +
                        math.round((nextValue - minValue) / step) * step;

                    const parts = tostring(step).split(".");

                    const decimals = parts.size() > 1 ? parts[1].size() : 0;

                    const scale = 10 ** decimals;

                    nextValue = math.round(nextValue * scale) / scale;
                }

                return math.clamp(nextValue, minValue, maxValue);
            },
            [],
        );

        const getValueFromInput = React.useCallback(
            (input: InputObject): SliderValue | undefined => {
                const inputValue = getNumberFromInput(input);

                if (inputValue === undefined)
                    return undefined;

                const currentProps = propsRef.current;

                if (!currentProps.range)
                    return inputValue;

                const rangeValue = typeIs(currentValueRef.current, "Vector2")
                    ? currentValueRef.current
                    : new Vector2(
                        currentProps["min-value"] ?? 0,
                        currentProps["max-value"],
                    );

                if (activeHandleRef.current === 0) {
                    return new Vector2(
                        math.min(inputValue, rangeValue.Y),
                        rangeValue.Y,
                    );
                }

                if (activeHandleRef.current === 1) {
                    return new Vector2(
                        rangeValue.X,
                        math.max(inputValue, rangeValue.X),
                    );
                }

                return rangeValue;
            },
            [getNumberFromInput],
        );

        const beginDragging = React.useCallback(
            (handle: SliderHandleIndex | undefined, input: InputObject): void => {
                if (dragInput.current !== undefined || !canDrag() || !isPointerPress(input))
                    return;

                if (handle === undefined) {
                    const pressed = getNumberFromInput(input, false);
                    if (pressed === undefined)
                        return;

                    const bounds = currentValueRef.current;
                    handle = typeIs(bounds, "Vector2") && math.abs(bounds.Y - pressed) < math.abs(bounds.X - pressed) ? 1 : 0;
                }

                activeHandleRef.current = handle;
                dragInput.current = input;

                const nextValue = getValueFromInput(input);

                setDragging(true);

                if (nextValue !== undefined) {
                    updateValue(nextValue);

                    propsRef.current.onDragged?.(nextValue);
                }
            },
            [getNumberFromInput, getValueFromInput, updateValue],
        );

        const stopDragging = React.useCallback(() => {
            dragInput.current = undefined;
            activeHandleRef.current = undefined;
            setDragging(false);
            setHoveredHandle(undefined);
        }, []);

        React.useEffect(() => {
            const matchesDrag = (input: InputObject, mouseType: Enum.UserInputType) => {
                const owner = dragInput.current;
                return owner !== undefined && canDrag() &&
                    (owner.UserInputType === Enum.UserInputType.Touch ? input === owner : input.UserInputType === mouseType);
            };

            const inputChangedListener =
                inputService.InputChanged.Connect(
                    (input: InputObject) => {
                        if (!matchesDrag(input, Enum.UserInputType.MouseMovement))
                            return;

                        const nextValue = getValueFromInput(input);

                        if (nextValue === undefined)
                            return;

                        updateValue(nextValue);

                        propsRef.current.onDragged?.(nextValue);
                    },
                );

            const inputEndedListener =
                inputService.InputEnded.Connect(
                    (input: InputObject) => {
                        if (!matchesDrag(input, Enum.UserInputType.MouseButton1))
                            return;

                        const nextValue = input.UserInputState === Enum.UserInputState.Cancel ? undefined : getValueFromInput(input);
                        stopDragging();

                        if (nextValue !== undefined) {
                            updateValue(nextValue);

                            propsRef.current.onChanged?.(nextValue);
                        }
                    },
                );

            return () => {
                dragInput.current = undefined;
                activeHandleRef.current = undefined;

                inputChangedListener.Disconnect();
                inputEndedListener.Disconnect();
            };
        }, [getValueFromInput, inputService, stopDragging, updateValue]);

        const minValue = props["min-value"] ?? 0;
        const maxValue = props["max-value"];

        const valueRange = maxValue - minValue;

        let firstValue: number;
        let secondValue: number | undefined;

        if (props.range && typeIs(currentValue, "Vector2")) {
            firstValue = currentValue.X;
            secondValue = currentValue.Y;
        } else {
            firstValue = typeIs(currentValue, "number")
                ? currentValue
                : currentValue.X;
        }

        const getPosition = (sliderValue: number): number => {
            if (valueRange <= 0)
                return 0;

            return math.clamp(
                (sliderValue - minValue) / valueRange,
                0,
                1,
            );
        };

        const firstPosition = getPosition(firstValue);

        const secondPosition =
            secondValue !== undefined
                ? getPosition(secondValue)
                : undefined;

        const padding = SizeHelper.toUDim(theme.bar.padding);
        const sizeConstraint = SizeHelper.GetSizeConstraint(props);

        const handles: Array<{ index: SliderHandleIndex; position: number; }> = [{
            index: 0,
            position: firstPosition,
        }];

        if (props.range && secondPosition !== undefined) {
            handles.push({
                index: 1,
                position: secondPosition,
            });
        }

        return (
            <frame
                key={props.name ?? "Slider"}
                ref={ref}
                Archivable={props.Archivable}
                Tag={props.Tag}
                Active={props.Active}
                AnchorPoint={SizeHelper.GetAnchor(props)}
                BackgroundColor3={props.BackgroundColor3}
                BackgroundTransparency={props.BackgroundTransparency ?? 1}
                BorderColor3={props.BorderColor3}
                BorderMode={props.BorderMode}
                BorderSizePixel={props.BorderSizePixel === undefined ? 0 : props.BorderSizePixel}
                ClipsDescendants={props.ClipsDescendants}
                Interactable={props.Interactable}
                LayoutOrder={props.LayoutOrder}
                NextSelectionDown={props.NextSelectionDown}
                NextSelectionLeft={props.NextSelectionLeft}
                NextSelectionRight={props.NextSelectionRight}
                NextSelectionUp={props.NextSelectionUp}
                Position={SizeHelper.GetPosition(props)}
                Rotation={props.Rotation}
                Selectable={props.Selectable}
                SelectionGroup={props.SelectionGroup}
                SelectionImageObject={props.SelectionImageObject}
                SelectionOrder={props.SelectionOrder}
                Size={SizeHelper.GetSize({ Size: props.Size, width: props.width ?? (groupWidth > 0 ? groupWidth : "100%"), height: props.height ?? theme.height })}
                SizeConstraint={props.SizeConstraint}
                Visible={props.Visible}
                ZIndex={props.ZIndex}

                AutoLocalize={props.AutoLocalize}
                RootLocalizationTable={props.RootLocalizationTable}

                Style={props.Style}

                Change={{
                    ...props.Change,
                    Interactable: (frame) => {
                        if (!frame.Interactable)
                            stopDragging();
                        props.Change?.Interactable?.(frame);
                    },
                }}
                Event={props.Event}
            >
                {sizeConstraint !== undefined && (
                    <uisizeconstraint
                        key="SizeConstraint"
                        MinSize={sizeConstraint.MinSize}
                        MaxSize={sizeConstraint.MaxSize}
                    />
                )}
                <frame
                    key="Bar"
                    Size={new UDim2(new UDim(1, 0), SizeHelper.toUDim(theme.bar.height))}
                    Position={UDim2.fromScale(0.5, 0.5)}
                    AnchorPoint={new Vector2(0.5, 0.5)}
                    BackgroundTransparency={theme.bar.backgroundTransparency}
                    BackgroundColor3={theme.bar.backgroundColor}
                    BorderSizePixel={0}
                >
                    <uistroke
                        key="Stroke"
                        Thickness={theme.bar.borderThickness}
                        Color={theme.bar.borderColor}
                    />

                    <uicorner
                        key="Corners"
                        CornerRadius={SizeHelper.toRadius(rootTheme, theme.bar.cornerRadius)}
                    />
                </frame>

                {props.tapToSeek && (
                    <frame
                        key="TrackPress"
                        Size={new UDim2(new UDim(1, 0), SizeHelper.toUDim(props.trackPressHeight ?? theme.bar.height))}
                        Position={UDim2.fromScale(0.5, 0.5)}
                        AnchorPoint={new Vector2(0.5, 0.5)}
                        BackgroundTransparency={1}
                        BorderSizePixel={0}
                        Event={{
                            InputBegan: (_, input) => beginDragging(undefined, input),
                        }}
                    />
                )}

                <frame
                    key="HandleContainer"
                    ref={containerRef}
                    Size={UDim2.fromScale(1, 1).sub(new UDim2(padding.add(padding), new UDim(0, 0)))}
                    BackgroundTransparency={1}
                    BorderSizePixel={0}
                    Position={UDim2.fromScale(0.5, 0.5)}
                    AnchorPoint={new Vector2(0.5, 0.5)}
                >
                    {props.highlight !== undefined && (
                        <frame
                            key="Highlight"
                            BackgroundColor3={theme.bar.highlight.backgroundColor}
                            BackgroundTransparency={theme.bar.highlight.backgroundTransparency}
                            BorderSizePixel={0}
                            Position={dir.flipPosition(
                                props.highlight === "start"
                                    ? UDim2.fromScale(0, 0.5).sub(new UDim2(padding, new UDim(0, 0)))
                                    : props.highlight === "end"
                                        ? UDim2.fromScale(1, 0.5).add(new UDim2(padding, new UDim(0, 0)))
                                        : UDim2.fromScale(firstPosition, 0.5)
                            )}
                            AnchorPoint={dir.flipAnchorPoint(props.highlight === "end" ? new Vector2(1, 0.5) : new Vector2(0, 0.5))}
                            Size={props.highlight === "start"
                                ? new UDim2(new UDim(firstPosition, 0), SizeHelper.toUDim(theme.bar.height)).add(new UDim2(padding, new UDim(0, 0)))
                                : props.highlight === "end"
                                    ? new UDim2(new UDim(1 - (secondPosition ?? firstPosition), 0), SizeHelper.toUDim(theme.bar.height)).add(new UDim2(padding, new UDim(0, 0)))
                                    : new UDim2(new UDim((secondPosition ?? 0) - firstPosition, 0), SizeHelper.toUDim(theme.bar.height))
                            }
                        >
                            <uistroke
                                key="Stroke"
                                Thickness={theme.bar.borderThickness}
                                Color={theme.bar.highlight.borderColor}
                            />

                            <uicorner key="Corners" CornerRadius={SizeHelper.toRadius(rootTheme, theme.bar.cornerRadius)} />
                        </frame>
                    )}

                    {handles.map(({ index, position }) => (
                        <frame
                            key={`Handle-${index}`}
                            Active={props.tapToSeek}
                            Position={dir.flipPosition(UDim2.fromScale(position, 0.5))}
                            AnchorPoint={new Vector2(0.5, 0.5)}
                            Size={UDim2.fromScale(0, 1)}
                            BackgroundTransparency={theme.handle.backgroundTransparency}
                            BackgroundColor3={theme.handle.backgroundColor}
                            BorderSizePixel={0}
                            Event={{
                                InputBegan: (_instance: Instance, input: InputObject) => {
                                    beginDragging(index, input);
                                },
                                MouseEnter: () => {
                                    setHoveredHandle(index);
                                },
                                MouseLeave: () => {
                                    setHoveredHandle((currentHoveredHandle) =>
                                        currentHoveredHandle === index
                                            ? undefined
                                            : currentHoveredHandle,
                                    );
                                },
                            }}
                        >
                            <uistroke
                                key="Stroke"
                                Thickness={theme.handle.borderThickness}
                                Color={theme.handle.borderColor}
                            />

                            <uicorner key="Corners" CornerRadius={SizeHelper.toRadius(rootTheme, theme.handle.cornerRadius)} />

                            {(hoveredHandle === index || (dragging && activeHandleRef.current === index)) && (
                                <BoxShadow box-shadow={theme.handle.boxShadow} mirror={props.mirror} />
                            )}

                            <uiaspectratioconstraint
                                key="AspectRatio"
                                AspectRatio={theme.handle.aspectRatio ?? 1}
                                DominantAxis={Enum.DominantAxis.Height}
                                AspectType={
                                    Enum.AspectType.ScaleWithParentSize
                                }
                            />
                        </frame>
                    ))}
                </frame>
            </frame>
        );
    });