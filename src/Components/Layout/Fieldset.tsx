import React from "@rbxts/react";
import { FlexItem } from "./FlexItem";
import { Container } from "./Container";
import { HStack } from "./HStack";
import { CleanThemeContext, useUiScale } from "../../Contexts";
import { Breakpoint, BreakPointElementProps, MirrorElementProps } from "../../Interfaces";
import { BreakpointHelper, toDesignPixels } from "../../Helpers";


export interface FieldsetContextValue {
    disabled: boolean;
    checkbox: boolean;
    labelActivated: BindableEvent;
    mirror?: boolean;
}

export const FieldsetContext = React.createContext<FieldsetContextValue | undefined>(
    undefined,
);

interface FieldsetProps extends BreakPointElementProps, MirrorElementProps {
    disabled?: boolean;
    checkbox?: boolean;
    wrap?: Breakpoint;
    name?: string;
}

interface FieldsetSlotProps {
    children?: React.ReactNode;
    LayoutOrder?: number;
}

function FieldsetLabel(props: FieldsetSlotProps) {
    const context = React.useContext(FieldsetContext);

    assert(
        context !== undefined,
        "Fieldset.Label must be used inside a Fieldset",
    );

    return (
        <FlexItem
            mode="Custom"
            ShrinkRatio={0}
            GrowRatio={0}
            LayoutOrder={props.LayoutOrder}
            mirror={context.mirror}
        >
            <imagebutton key="FieldsetLabelButton" Size={UDim2.fromOffset(0, 0)} BackgroundTransparency={1} BorderSizePixel={0} AutomaticSize={Enum.AutomaticSize.XY}
                Event={{
                    Activated: () => {
                        if (context.disabled) {
                            return;
                        }

                        context.labelActivated.Fire();
                    }
                }}>
                {props.children}
            </imagebutton>
        </FlexItem>
    );
}

function FieldsetControl(props: FieldsetSlotProps) {
    const context = React.useContext(FieldsetContext);

    assert(
        context !== undefined,
        "Fieldset.Control must be used inside a Fieldset",
    );

    return (
        <FlexItem
            mode="Custom"
            ShrinkRatio={context.checkbox ? 0 : 1}
            GrowRatio={context.checkbox ? 0 : 1}
            LayoutOrder={props.LayoutOrder}
            mirror={context.mirror}
        >
            {props.children}
        </FlexItem>
    );
}


type FieldsetComponent = React.ForwardRefExoticComponent<
    FieldsetProps & React.RefAttributes<ImageLabel>
> & {
    Label: typeof FieldsetLabel;
    Control: typeof FieldsetControl;
};

const Fieldset = React.forwardRef<ImageLabel, FieldsetProps>(
    (props, ref) => {

        const theme = React.useContext(CleanThemeContext);
        const uiScale = useUiScale();

        const [screenWidth, setScreenWidth] = React.useState<number>(0);
        const width = toDesignPixels(screenWidth, uiScale);

        const labelActivated = React.useRef(new Instance("BindableEvent")).current;

        React.useEffect(() => {
            return () => {
                labelActivated.Destroy();
            };
        }, []);

        const fieldsetContext = React.useMemo<FieldsetContextValue>(() => {
            return {
                disabled: props.disabled ?? false,
                checkbox: props.checkbox ?? false,
                labelActivated,
                mirror: props.mirror,
            };
        }, [props.disabled, props.checkbox, props.mirror]);

        const breakpoints = props.breakpoints ?? theme.breakpoints;
        const breakpoint = BreakpointHelper.getBreakpoint(width, breakpoints)
        const wrap = BreakpointHelper.compare(breakpoint, "<=", props.wrap ?? "lg");

        return (
            <FieldsetContext.Provider value={fieldsetContext}>
                <Container
                    name={props.name ?? "Fieldset"}
                    ref={ref}
                    mirror={props.mirror}
                    Change={{
                        AbsoluteSize: (instance) => {
                            setScreenWidth(instance.AbsoluteSize.X);
                        },
                    }}>
                    <HStack
                        Wraps={wrap}
                        valign="Center"
                        HorizontalFlex={Enum.UIFlexAlignment.Fill}
                        mirror={props.mirror}
                    >
                        {props.children}
                    </HStack>
                </Container>
            </FieldsetContext.Provider>
        );
    }) as FieldsetComponent;

Fieldset.Label = FieldsetLabel;
Fieldset.Control = FieldsetControl;

export { Fieldset };