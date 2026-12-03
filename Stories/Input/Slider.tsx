import React from "@rbxts/react";
import { Button, Container, Fieldset, Group, Input, Slider as SliderComponent, Text, VStack } from "@rbxts/react-clean-ui";
import { ScreenshotFrame } from "../ScreenshotFrame";

function Slider(props: { screenshot?: boolean; tapToSeek?: boolean } = {}) {
    const startingValue = 10
    const [value, setValue] = React.useState<number>(startingValue);
    const [realtimeValue, setRealtimeValue] = React.useState<number>(startingValue);

    const [controlledValue, setControlledValue] = React.useState<number>(startingValue);

    const [step, setStep] = React.useState<number>(0.1);

    const [rangeValue, setRangeValue] = React.useState<Vector2>(new Vector2(2, 8));

    const content = (
        <Container width={420}>
            <VStack>
                <Fieldset>
                    <Fieldset.Label>
                        <Text text={`Slider (value: ${string.format("%.2f", realtimeValue)}):`} />
                    </Fieldset.Label>
                    <Fieldset.Control>
                        <SliderComponent tapToSeek={props.tapToSeek} trackPressHeight={44} highlight="start" min-value={5} max-value={20} value={value} onChanged={(val: number | Vector2) => {
                            if (typeIs(val, "number")) {
                                setValue(val);
                                setRealtimeValue(val);
                            }
                        }}
                            onDragged={(val: number | Vector2) => {
                                if (typeIs(val, "number"))
                                    setRealtimeValue(val);
                            }} />
                    </Fieldset.Control>
                </Fieldset>

                <Fieldset>
                    <Fieldset.Label>
                        <Text text={`Controlled Slider A (${controlledValue}):`} />
                    </Fieldset.Label>
                    <Fieldset.Control>
                        <SliderComponent controlled min-value={5} max-value={20} step={step} value={controlledValue}
                            onDragged={(val: number | Vector2) => {
                                if (typeIs(val, "number"))
                                    setControlledValue(val);
                            }} />
                    </Fieldset.Control>
                </Fieldset>
                <Fieldset>
                    <Fieldset.Label>
                        <Text text={`Controlled Slider B (${controlledValue}):`} />
                    </Fieldset.Label>
                    <Fieldset.Control>
                        <SliderComponent controlled min-value={5} max-value={20} step={step} value={controlledValue}
                            highlight="end"
                            onDragged={(val: number | Vector2) => {
                                if (typeIs(val, "number"))
                                    setControlledValue(val);
                            }} />
                    </Fieldset.Control>
                </Fieldset>
                <Fieldset>
                    <Fieldset.Label>
                        <Text text="Step size:" />
                    </Fieldset.Label>
                    <Fieldset.Control>
                        <Input controlled value={`${step}`} validation="Number" onChange={(val) => {
                            const v = tonumber(val);
                            if (v !== undefined)
                                setStep(v)
                        }} />
                    </Fieldset.Control>
                </Fieldset>
                <Fieldset>
                    <Fieldset.Label>
                        <Text text={`Range (${rangeValue}):`} />
                    </Fieldset.Label>
                    <Fieldset.Control>
                        <SliderComponent
                            tapToSeek={props.tapToSeek}
                            highlight="middle"
                            range
                            min-value={0}
                            max-value={10}
                            step={1}
                            controlled
                            value={rangeValue}
                            onDragged={(value) => {
                                if (typeIs(value, "Vector2")) {
                                    setRangeValue(value);
                                }
                            }}
                        />
                    </Fieldset.Control>
                </Fieldset>
                <Text text="Grouped with buttons (slider takes the group's width):" />
                <Group>
                    <VStack>
                        <Button group text="Play" icon="play" />
                        <Button group text="Settings and Controls" icon="cog" />
                        <SliderComponent group min-value={0} max-value={100} value={50} />
                    </VStack>
                </Group>
            </VStack>
        </Container>
    );

    return props.screenshot ? <ScreenshotFrame>{content}</ScreenshotFrame> : content;
}

export = Slider;
