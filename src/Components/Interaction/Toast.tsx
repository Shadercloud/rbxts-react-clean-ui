import React from "@rbxts/react";
import { useTween } from "@rbxts/react-ripple";
import { MirrorElementProps, SizeElementProps } from "../../Interfaces";
import { Box, Icon } from "../Surface";
import { Container, FlexItem, HStack, VStack } from "../Layout";
import { Button } from "../Input/Button";
import { Text } from "../Typography";
import { CleanThemeContext, ToastOptions, useToast } from "../../Contexts";
import { useDirection } from "../../Contexts/direction.context";
import { ColorHelper, SizeHelper, TypographyHelper } from "../../Helpers";
import { Corners } from "../Decorator";

interface ToastProps extends ToastOptions, MirrorElementProps {
    onDismiss: () => void;
}

export function Toast({
    title = undefined,
    description = undefined,
    icon = undefined,
    intent = "primary",
    duration = 3,
    dismissible = true,
    children = undefined,
    name = undefined,
    mirror = undefined,
    onDismiss,
}: ToastProps) {
    const theme = React.useContext(CleanThemeContext);
    const dir = useDirection(mirror);
    const headerOrder = (order: number) => (dir.mirrored ? dir.flipLayoutOrder(order) : undefined);

    const dismissRef = React.useRef(onDismiss);
    const dismissingRef = React.useRef(false);
    const fadeThreadRef = React.useRef<thread>();

    const statusBarTheme = theme.components.toast.statusBar;

    const [progress, progressTween] = useTween(1, {
        duration,
        easing: "linear",
    });

    React.useEffect(() => {
        if (
            statusBarTheme === undefined ||
            duration === math.huge ||
            duration <= 0
        ) {
            return;
        }

        progressTween.setGoal(0);
    }, [duration, statusBarTheme]);

    const TOAST_FADE_DURATION = theme.components.toast.fadeDuration;

    const [groupTransparency, transparencyTween] = useTween(0, {
        duration: TOAST_FADE_DURATION,
        easing: "quadOut",
    });

    React.useEffect(() => {
        dismissRef.current = onDismiss;
    }, [onDismiss]);

    const beginDismiss = React.useCallback(() => {
        if (dismissingRef.current) {
            return;
        }

        dismissingRef.current = true;

        if (TOAST_FADE_DURATION <= 0) {
            dismissRef.current();
            return;
        }

        transparencyTween.setGoal(1);

        fadeThreadRef.current = task.delay(TOAST_FADE_DURATION, () => {
            fadeThreadRef.current = undefined;
            dismissRef.current();
        });
    }, [transparencyTween]);

    React.useEffect(() => {
        if (duration === math.huge || duration <= 0) {
            return;
        }

        const dismissThread = task.delay(duration, beginDismiss);

        return () => {
            task.cancel(dismissThread);
        };
    }, [duration, beginDismiss]);

    React.useEffect(() => {
        if (TOAST_FADE_DURATION <= 0) {
            return;
        }
        return () => {
            const fadeThread = fadeThreadRef.current;

            if (fadeThread !== undefined) {
                task.cancel(fadeThread);
            }
        };
    }, []);

    const boxStyles = ColorHelper.getIntentColors(theme, intent, "default", theme.components.toast.intents);

    return (
        <canvasgroup
            key={name ?? "Toast"}
            Size={UDim2.fromScale(0, 0)}
            AutomaticSize={Enum.AutomaticSize.XY}
            BackgroundTransparency={1}
            BorderSizePixel={0}
            GroupTransparency={groupTransparency}
        >

            <Box
                name="ToastBox"
                mirror={mirror}
                border-color={boxStyles.borderColor}
                BackgroundColor3={boxStyles.backgroundColor}
                BackgroundTransparency={boxStyles.backgroundTransparency}
            >
                {children !== undefined && children ||
                    <VStack spacing="None" mirror={mirror}>
                        <Container name="ToastHeader" mirror={mirror}>

                            <HStack valign="Center" mirror={mirror}>
                                {icon !== undefined &&
                                    <Icon name="ToastIcon" icon={icon} scale="sm" color={boxStyles.textColor} LayoutOrder={headerOrder(1)} mirror={mirror} />}
                                <Text
                                    name="ToastTitle"
                                    TextColor3={boxStyles.textColor}
                                    text={title ?? ""}
                                    LayoutOrder={headerOrder(2)}
                                    mirror={mirror}
                                    typography={TypographyHelper.getTypography(
                                        theme,
                                        undefined,
                                        theme.components.toast.header.typography,
                                    )}
                                />

                                {dismissible && (
                                    <FlexItem align="Right" LayoutOrder={headerOrder(3)} mirror={mirror}>
                                        <Button
                                            name="ToastDismissButton"
                                            intent={intent}
                                            spacing="xs"
                                            mirror={mirror}
                                            Event={{
                                                Activated: beginDismiss,
                                            }}
                                        >
                                            <Button.Icon name="ToastDismissIcon" intent={intent} icon="times" scale="sm" mirror={mirror} />
                                        </Button>
                                    </FlexItem>
                                )}
                            </HStack>

                        </Container>

                        {description !== undefined && (
                            <Container name="ToastDescriptionContainer" mirror={mirror}>
                                <Text name="ToastDescription" text={description} TextColor3={boxStyles.textColor} mirror={mirror} />
                            </Container>
                        )}
                    </VStack>
                }
            </Box>
            {statusBarTheme !== undefined &&
                <><frame
                    key="StatusBar"
                    Size={progress.map((value) => new UDim2(new UDim(value, 0), SizeHelper.toUDim(statusBarTheme.height)))}
                    BackgroundColor3={ColorHelper.getIntentColors(theme, intent, "default", statusBarTheme.intents).backgroundColor}
                    BackgroundTransparency={ColorHelper.getIntentColors(theme, intent, "default", statusBarTheme.intents).backgroundTransparency}
                    ZIndex={2}
                    BorderSizePixel={0}
                    Position={dir.flipPosition(UDim2.fromScale(0, statusBarTheme.position === "Top" ? 0 : 1))}
                    AnchorPoint={dir.flipAnchorPoint(new Vector2(0, statusBarTheme.position === "Top" ? 0 : 1))} />
                    <Corners radius={theme.components.box.cornerRadius} />
                </>
            }
        </canvasgroup>
    );
}

interface ToastContainerProps extends SizeElementProps, MirrorElementProps {
    name?: string;
}

export function ToastContainer(props: ToastContainerProps) {
    const { toasts, dismiss } = useToast();
    const theme = React.useContext(CleanThemeContext);
    const dir = useDirection(props.mirror);

    if (toasts.isEmpty()) {
        return undefined;
    }

    const basePosition = theme.components.toast.position
        ? SizeHelper.GetPosition(theme.components.toast.position)
        : UDim2.fromOffset(5, 5);

    const baseAnchor = theme.components.toast.position
        ? SizeHelper.GetAnchor(theme.components.toast.position)
        : new Vector2(0, 0);

    const position = typeIs(basePosition, "UDim2")
        ? dir.flipPosition(basePosition)
        : dir.mirrored ? basePosition.map(dir.flipPosition) : basePosition;

    const anchor = typeIs(baseAnchor, "Vector2")
        ? dir.flipAnchorPoint(baseAnchor)
        : dir.mirrored ? baseAnchor.map(dir.flipAnchorPoint) : baseAnchor;

    return (
        <Container
            name={props.name ?? "ToastContainer"}
            Size={SizeHelper.GetSize(
                props,
                new UDim2(
                    SizeHelper.toUDim(theme.components.toast.width),
                    new UDim(0, 0),
                ),
            )}
            Position={position}
            AnchorPoint={anchor}
            minWidth={props.minWidth}
            maxWidth={props.maxWidth}
            minHeight={props.minHeight}
            maxHeight={props.maxHeight}
            mirror={props.mirror}
        >
            <VStack spacing="xs" mirror={props.mirror}>
                {toasts.map((toast) => (
                    <Toast
                        key={toast.id}
                        {...toast}
                        mirror={props.mirror}
                        onDismiss={() => dismiss(toast.id)}
                    />
                ))}
            </VStack>
        </Container>
    );
}