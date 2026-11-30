import React from "@rbxts/react";
import {
    IntentElementProps,
    MirrorElementProps,
    ScalableElementProps,
    SizeElementProps,
    SpacedElementProps,
} from "../../Interfaces";
import { CleanThemeContext } from "../../Contexts/";
import { useDirection } from "../../Contexts/direction.context";
import { Container, FlexItem, HStack } from "../Layout";
import { Button } from "./Button";
import { resolveSteppedValue } from "./Increment.step";
import { Input } from "./Input";

export interface IncrementProps
    extends ScalableElementProps,
    SpacedElementProps,
    IntentElementProps,
    MirrorElementProps,
    Pick<SizeElementProps, "width">,
    React.InstanceProps<ImageLabel> {
    value: number;
    onChange?: (value: number) => void;
    step?: number;
    min?: number;
    max?: number;
    controlled?: boolean;
    name?: string;
}

export const Increment = React.forwardRef<ImageLabel, IncrementProps>(
    (props, ref) => {
        const theme = React.useContext(CleanThemeContext);
        const buttonStyleOverride = theme.components.increment?.button;
        const dir = useDirection(props.mirror);

        const [value, setValue] = React.useState(props.value);

        const current = props.controlled ? props.value : value;
        const step = props.step ?? 1;

        const decrementDisabled = resolveSteppedValue(
            current,
            "decrement",
            step,
            props.min,
            props.max,
        ) === undefined;

        const incrementDisabled = resolveSteppedValue(
            current,
            "increment",
            step,
            props.min,
            props.max,
        ) === undefined;

        const applyValue = (nextValue: number) => {
            if (!props.controlled) {
                setValue(nextValue);
            }

            props.onChange?.(nextValue);
        };

        return (
            <Container
                name={props.name ?? "Increment"}
                ref={ref}
                {...props}
                Size={props.width !== undefined ? undefined : UDim2.fromScale(1, 0)}
                AutomaticSize={Enum.AutomaticSize.Y}
            >
                <HStack Wraps={false} valign="Center" spacing={props.spacing} mirror={props.mirror}>
                    <Button
                        name="DecrementButton"
                        icon="minus"
                        intent={props.intent}
                        scale={props.scale}
                        spacing={props.spacing}
                        disabled={decrementDisabled}
                        styleOverride={buttonStyleOverride}
                        mirror={props.mirror}
                        LayoutOrder={dir.flipLayoutOrder(0)}
                        Event={{
                            Activated: () => {
                                const nextValue = resolveSteppedValue(
                                    current,
                                    "decrement",
                                    step,
                                    props.min,
                                    props.max,
                                );

                                if (nextValue === undefined) {
                                    return;
                                }

                                applyValue(nextValue);
                            },
                        }}
                    />

                    <FlexItem HorizontalFlex="Fill" LayoutOrder={dir.flipLayoutOrder(1)} mirror={props.mirror}>
                        <Input
                            name="IncrementInput"
                            Size={UDim2.fromScale(0, 0)}
                            scale={props.scale}
                            spacing={props.spacing}
                            controlled={true}
                            validation="Number"
                            min={props.min}
                            max={props.max}
                            value={tostring(current)}
                            TextXAlignment={Enum.TextXAlignment.Center}
                            mirror={props.mirror}
                            onChange={(text) => {
                                const parsed = tonumber(text);

                                if (parsed === undefined) {
                                    return;
                                }

                                applyValue(parsed);
                            }}
                        />
                    </FlexItem>

                    <Button
                        name="IncrementButton"
                        icon="plus"
                        intent={props.intent}
                        scale={props.scale}
                        spacing={props.spacing}
                        disabled={incrementDisabled}
                        styleOverride={buttonStyleOverride}
                        mirror={props.mirror}
                        LayoutOrder={dir.flipLayoutOrder(2)}
                        Event={{
                            Activated: () => {
                                const nextValue = resolveSteppedValue(
                                    current,
                                    "increment",
                                    step,
                                    props.min,
                                    props.max,
                                );

                                if (nextValue === undefined) {
                                    return;
                                }

                                applyValue(nextValue);
                            },
                        }}
                    />
                </HStack>
            </Container>
        );
    },
);
