import React, { useRef, useState } from "@rbxts/react";
import { RunService, UserInputService } from "@rbxts/services";
import { CleanThemeContext, useUiScale } from "../../Contexts";
import { useDirection } from "../../Contexts/direction.context";
import { CssHelper, GuiHelper, TypographyHelper, toScreenPixels } from "../../Helpers";
import { IconName, MirrorElementProps, ScalableElementProps, SpacedElementProps } from "../../Interfaces";
import { TypographyStyle } from "../../Theme";
import { Corners, Gradient, Padding } from "../Decorator";
import { FieldsetContext, FlexItem, HStack } from "../Layout";
import { Icon } from "../Surface";
import { PreferredTextSizePin } from "../Typography/PinTextSize.preferred";
import { FieldBoxShadow, FieldInnerShadow, resolveFieldState, resolveFieldStateStyle } from "./Input.field";
import {
    INPUT_CARET_MARGIN,
    InputTextAlignment,
    InputTextDirection,
    resolveInputCaretText,
    resolveInputRightToLeftRun,
    resolveInputScroll,
    resolveInputScrollAnchor,
} from "./Input.scroll";
import { resolveClampedText, resolveValidatedText } from "./Input.validation";

const MEASURE_WIDTH = 100000;

const REMEASURE_FRAMES = 3;

const PreferredInput = (Enum as unknown as { PreferredInput?: typeof Enum.PreferredInput }).PreferredInput;

const isTouchPreferred = () => PreferredInput !== undefined && UserInputService.PreferredInput === PreferredInput.Touch;

interface InputTextLayout {
    size: number;
    position: number;
}

export interface InputProps extends ScalableElementProps, SpacedElementProps, MirrorElementProps, React.InstanceProps<TextBox> {
    value: string;
    placeholder?: string;
    validation?: "Number" | "String" | "None" | "Int" | "Telephone" | "Alphanumeric" | "Email";
    min?: number;
    max?: number;
    onChange?: (value: string) => void;
    Event?: React.InstanceEvent<TextBox>;
    controlled?: boolean;
    icon?: IconName;
    name?: string;
    disabled?: boolean;
}

export function Input(props: InputProps) {
    const theme = React.useContext(CleanThemeContext);
    const fieldset = React.useContext(FieldsetContext);
    const disabled = props.disabled === true || fieldset?.disabled === true;
    const dir = useDirection(props.mirror);
    const uiScale = useUiScale();

    const labelActivated = fieldset?.labelActivated;

    const ref = useRef<TextBox>();

    const [value, setValue] = useState(props.value);
    const [focused, setFocused] = useState(false);
    const [hovered, setHovered] = useState(false);
    const [touchPreferred, setTouchPreferred] = useState(isTouchPreferred);
    const lastValidText = useRef(props.value);
    const focusedRef = useRef(false);
    const heldText = useRef<string>();
    const reportedTexts = useRef(new Set<string>());
    const clipRef = useRef<Frame>();
    const probeRef = useRef<TextLabel>();
    const windowLeft = useRef<number>();
    const [textLayout, setTextLayout] = useState<InputTextLayout>();
    const textLayoutRef = useRef<InputTextLayout>();
    const remeasure = useRef<RBXScriptConnection>();
    const remeasureFrames = useRef(0);

    const sourceText = props.controlled ? props.value : value;
    const displayText = heldText.current ?? sourceText;
    const writtenText = useRef<string>();

    if (!focusedRef.current && heldText.current === undefined) {
        writtenText.current = displayText;
    }

    const placeholderText = props.PlaceholderText ?? props.placeholder;
    const directionText = focused ? value : displayText;
    const textDirection = dir.getTextDirection(directionText !== "" ? directionText : typeIs(placeholderText, "string") ? placeholderText : "");

    const textXAlignment = props.TextXAlignment ?? Enum.TextXAlignment.Left;
    const resolvedTextXAlignment = !dir.mirrored
        ? textXAlignment
        : typeIs(textXAlignment, "string")
            ? dir.flipSide(textXAlignment)
            : typeIs(textXAlignment, "EnumItem")
                ? dir.flipTextXAlignment(textXAlignment)
                : textXAlignment.map(dir.flipTextXAlignment);

    const inputTheme = theme.components.input;
    const stateStyle = resolveFieldStateStyle(inputTheme.states, resolveFieldState(disabled, focused, hovered));
    const borderThickness = stateStyle.borderThickness ?? inputTheme.borderThickness;

    const typography: TypographyStyle = TypographyHelper.getTypography(
        theme,
        props.scale,
        theme.components.input.typography
    )

    const placeholderTypography: TypographyStyle = TypographyHelper.getTypography(
        theme,
        props.scale,
        theme.components.input.placeholder
    )

    const fontFace = TypographyHelper.toFontFace(typography.fontFace ?? typography.font, typography.weight ?? Enum.FontWeight.Regular);

    const backgroundImage = CssHelper.resolveBackgroundImage(theme.components.input.backgroundImage);

    const follows = props.ClipsDescendants !== false && props.TextScaled !== true && props.MultiLine !== true;

    const applyTextLayout = (layout: InputTextLayout | undefined) => {
        const current = textLayoutRef.current;

        if (current === layout || (current !== undefined && layout !== undefined && current.size === layout.size && current.position === layout.position)) {
            return;
        }

        textLayoutRef.current = layout;
        setTextLayout(layout);
    };

    const updateTextLayout = () => {
        const textBox = ref.current;
        const clip = clipRef.current;

        if (textBox === undefined || clip === undefined) {
            return;
        }

        const isFocused = textBox.IsFocused();

        if (!isFocused) {
            windowLeft.current = undefined;
        }

        const text = textBox.Text;
        const viewWidth = clip.AbsoluteSize.X;
        const cursorPosition = textBox.CursorPosition as number | undefined;

        if (!follows || text === "" || !(viewWidth > 0) || !typeIs(cursorPosition, "number")) {
            applyTextLayout(undefined);
            return;
        }

        let caretWidth: number | undefined;
        const probe = probeRef.current;

        if (isFocused && probe !== undefined) {
            const caretText = resolveInputCaretText(text, cursorPosition);

            if (caretText !== undefined) {
                if (probe.Text !== caretText) {
                    probe.Text = caretText;
                    scheduleRemeasure();
                }

                caretWidth = caretText === "" ? 0 : probe.TextBounds.X;
            }
        }

        const alignment = textBox.TextXAlignment.Name as InputTextAlignment;
        const rightToLeft = resolveInputRightToLeftRun(text, textBox.TextDirection.Name as InputTextDirection);
        const scroll = resolveInputScroll({
            viewWidth,
            textWidth: textBox.TextBounds.X,
            margin: toScreenPixels(INPUT_CARET_MARGIN, uiScale),
            alignment,
            anchor: resolveInputScrollAnchor(rightToLeft),
            focused: isFocused,
            caretWidth,
            rightToLeft,
            previous: windowLeft.current,
        });

        if (scroll === undefined) {
            windowLeft.current = undefined;
            applyTextLayout(undefined);
            return;
        }

        if (isFocused) {
            windowLeft.current = scroll.windowLeft;
        }

        applyTextLayout({ size: scroll.boxWidth / viewWidth, position: -scroll.windowLeft / viewWidth });
    };

    const updateTextLayoutRef = useRef(updateTextLayout);
    updateTextLayoutRef.current = updateTextLayout;

    function scheduleRemeasure() {
        remeasureFrames.current = REMEASURE_FRAMES;

        if (remeasure.current !== undefined) {
            return;
        }

        remeasure.current = RunService.Heartbeat.Connect(() => {
            remeasureFrames.current -= 1;

            if (remeasureFrames.current <= 0) {
                remeasure.current?.Disconnect();
                remeasure.current = undefined;
            }

            updateTextLayoutRef.current();
        });
    }

    React.useEffect(() => {
        return () => {
            remeasure.current?.Disconnect();
            remeasure.current = undefined;
        };
    }, []);

    React.useEffect(() => {
        updateTextLayoutRef.current();
    }, [follows, dir.mirrored, uiScale, resolvedTextXAlignment, textDirection]);

    React.useEffect(() => {
        if (!labelActivated) {
            return;
        }

        const connection = labelActivated.Event.Connect(() => {
            if (disabled) return;

            ref.current?.CaptureFocus();
        });

        return () => connection.Disconnect();
    }, [
        labelActivated,
        ref,
        disabled
    ]);

    React.useEffect(() => {
        if (disabled) {
            ref.current?.ReleaseFocus();
        }
    }, [disabled]);

    React.useEffect(() => {
        if (PreferredInput === undefined) {
            return;
        }

        const update = () => setTouchPreferred(isTouchPreferred());
        update();
        const connection = UserInputService.GetPropertyChangedSignal("PreferredInput").Connect(update);

        return () => connection.Disconnect();
    }, []);

    React.useEffect(() => {
        const textBox = ref.current;

        if (focusedRef.current || heldText.current === undefined || textBox === undefined) {
            return;
        }

        if (textBox.Text !== sourceText && reportedTexts.current.has(sourceText)) {
            return;
        }

        heldText.current = undefined;

        writtenText.current = sourceText;

        if (textBox.Text !== sourceText) {
            textBox.Text = sourceText;
        }
    }, [focused, sourceText]);

    const focusField = () => {
        const textBox = ref.current;
        if (!disabled && textBox !== undefined && textBox.TextEditable && !textBox.IsFocused()) {
            textBox.CaptureFocus();
        }
    };

    const textPress = touchPreferred && !disabled && !focused;

    const mousePress = (_: GuiObject, input: InputObject) => {
        if (input.UserInputType !== Enum.UserInputType.MouseButton1) return;

        const clip = clipRef.current;
        if (!textPress && clip !== undefined && GuiHelper.isPointInsideGuiObject(clip, new Vector2(input.Position.X, input.Position.Y))) {
            return;
        }

        focusField();
    };

    const content = (
        <>
            <Padding {...props} />
            <HStack valign="Center" Wraps={false} mirror={dir.mirrored ? false : props.mirror}>
                {props.icon !== undefined && (
                    <Icon name="InputIcon" icon={props.icon} mirror={props.mirror} color={theme.components.input.iconColor} LayoutOrder={dir.mirrored ? 1 : undefined} />
                )}
                <FlexItem mode="Fill" AutomaticSize={Enum.AutomaticSize.Y} mirror={props.mirror}>
                    <frame
                        key="TextClip"
                        ref={clipRef}
                        Size={UDim2.fromScale(1, 0)}
                        AutomaticSize={Enum.AutomaticSize.Y}
                        BackgroundTransparency={1}
                        BorderSizePixel={0}
                        ClipsDescendants={props.ClipsDescendants ?? true}
                        Change={{
                            AbsoluteSize: () => updateTextLayoutRef.current(),
                        }}
                    >
                        <textbox
                            key="TextBox"
                            ref={ref}
                            Size={textLayout !== undefined ? UDim2.fromScale(textLayout.size, 0) : UDim2.fromScale(1, 0)}
                            Position={textLayout !== undefined ? UDim2.fromScale(textLayout.position, 0) : UDim2.fromScale(0, 0)}
                            BackgroundTransparency={1}
                            AutomaticSize={Enum.AutomaticSize.Y}
                            TextXAlignment={resolvedTextXAlignment}
                            TextDirection={textDirection}
                            FontFace={fontFace}
                            FontSize={typography.size}
                            PlaceholderText={placeholderText}
                            PlaceholderColor3={props.PlaceholderColor3 ?? placeholderTypography.color}
                            TextScaled={props.TextScaled}
                            LineHeight={typography.lineHeight}
                            Text={displayText}
                            TextColor3={props.TextColor3 ?? typography.color ?? theme.colors.intents.primary.default.textColor}
                            TextTransparency={props.TextTransparency ?? typography.transparency}

                            Active={props.Active}
                            Archivable={props.Archivable}
                            BorderColor3={props.BorderColor3}
                            BorderMode={props.BorderMode}
                            BorderSizePixel={props.BorderSizePixel === undefined ? 0 : props.BorderSizePixel}
                            ClipsDescendants={props.ClipsDescendants}
                            Rotation={props.Rotation}
                            Selectable={props.Selectable}
                            SelectionImageObject={props.SelectionImageObject}
                            SizeConstraint={props.SizeConstraint}
                            Tag={props.Tag}
                            AutoLocalize={props.AutoLocalize}
                            RootLocalizationTable={props.RootLocalizationTable}
                            NextSelectionDown={props.NextSelectionDown}
                            NextSelectionLeft={props.NextSelectionLeft}
                            NextSelectionRight={props.NextSelectionRight}
                            NextSelectionUp={props.NextSelectionUp}
                            SelectionGroup={props.SelectionGroup}
                            SelectionOrder={props.SelectionOrder}

                            ClearTextOnFocus={props.ClearTextOnFocus ?? false}
                            CursorPosition={props.CursorPosition}
                            MultiLine={props.MultiLine}
                            SelectionStart={props.SelectionStart}
                            ShowNativeInput={props.ShowNativeInput}
                            TextEditable={disabled ? false : props.TextEditable}
                            Interactable={disabled ? false : undefined}
                            TextTruncate={props.TextTruncate}
                            RichText={props.RichText}

                            Event={{
                                ...props.Event,
                                Focused: (rbx) => {
                                    focusedRef.current = true;
                                    writtenText.current = undefined;
                                    heldText.current = displayText;
                                    reportedTexts.current.clear();
                                    setFocused(true);
                                    updateTextLayoutRef.current();

                                    props.Event?.Focused?.(rbx);
                                },
                                FocusLost: (rbx, enterPressed, inputThatCausedFocusLoss) => {
                                    const clampedText = resolveClampedText(props.validation, rbx.Text, props.min, props.max);

                                    if (clampedText !== undefined) {
                                        lastValidText.current = clampedText;
                                        writtenText.current = clampedText;
                                        ref.current!.Text = clampedText;
                                        reportedTexts.current.add(clampedText);
                                        setValue(clampedText);
                                        props.onChange?.(clampedText);
                                    }

                                    focusedRef.current = false;
                                    setFocused(false);
                                    updateTextLayoutRef.current();

                                    props.Event?.FocusLost?.(rbx, enterPressed, inputThatCausedFocusLoss);
                                },
                            }}
                            Change={{
                                ...props.Change,
                                Text: (rbx) => {

                                    const resolved = resolveValidatedText(props.validation, rbx.Text, lastValidText.current);

                                    if (resolved !== rbx.Text) {
                                        ref.current!.Text = resolved;
                                        return;
                                    }

                                    const userEdit = focusedRef.current
                                        ? rbx.Text !== lastValidText.current
                                        : rbx.Text !== writtenText.current;

                                    lastValidText.current = rbx.Text;
                                    setValue(rbx.Text)

                                    if (userEdit) {
                                        reportedTexts.current.add(rbx.Text);
                                        props.onChange?.(rbx.Text)
                                    }

                                    props.Change?.Text?.(rbx);
                                },
                                CursorPosition: (rbx) => {
                                    updateTextLayoutRef.current();

                                    props.Change?.CursorPosition?.(rbx);
                                },
                                TextBounds: (rbx) => {
                                    updateTextLayoutRef.current();

                                    props.Change?.TextBounds?.(rbx);
                                },
                            }}
                        >
                            <PreferredTextSizePin size={typography.size} scaled={props.TextScaled} />
                        </textbox>
                        <imagebutton
                            key="TextPress"
                            Size={UDim2.fromScale(1, 1)}
                            BackgroundTransparency={1}
                            ImageTransparency={1}
                            BorderSizePixel={0}
                            AutoButtonColor={false}
                            Selectable={false}
                            Visible={textPress}
                            ZIndex={2}
                            Event={{
                                InputBegan: mousePress,
                                TouchTap: focusField,
                            }}
                        />
                        {follows && (
                            <frame
                                key="CaretMeasure"
                                Size={UDim2.fromOffset(0, 0)}
                                BackgroundTransparency={1}
                                BorderSizePixel={0}
                                Visible={false}
                            >
                                <textlabel
                                    key="CaretProbe"
                                    ref={probeRef}
                                    Size={UDim2.fromOffset(MEASURE_WIDTH, 1000)}
                                    BackgroundTransparency={1}
                                    BorderSizePixel={0}
                                    TextTransparency={1}
                                    Active={false}
                                    Interactable={false}
                                    Selectable={false}
                                    AutoLocalize={false}
                                    FontFace={fontFace}
                                    FontSize={typography.size}
                                    LineHeight={typography.lineHeight}
                                    RichText={props.RichText}
                                    TextXAlignment={Enum.TextXAlignment.Left}
                                    Change={{
                                        TextBounds: () => updateTextLayoutRef.current(),
                                    }}
                                >
                                    <PreferredTextSizePin size={typography.size} scaled={props.TextScaled} />
                                </textlabel>
                            </frame>
                        )}
                    </frame>
                </FlexItem>
            </HStack>
        </>
    );

    return (
        <imagelabel
            key={props.name ?? "Input"}
            Size={props.Size ?? UDim2.fromScale(1, 0)}
            AutomaticSize={Enum.AutomaticSize.Y}
            BackgroundColor3={stateStyle.backgroundColor ?? inputTheme.backgroundColor}
            BackgroundTransparency={stateStyle.backgroundTransparency ?? inputTheme.backgroundTransparency ?? 1}
            AnchorPoint={props.AnchorPoint}
            Position={props.Position}
            LayoutOrder={props.LayoutOrder}
            Visible={props.Visible}
            ZIndex={props.ZIndex}
            BorderSizePixel={0}
            Image={backgroundImage.Image}
            ImageColor3={backgroundImage.ImageColor3}
            ImageTransparency={backgroundImage.ImageTransparency}
            ScaleType={backgroundImage.ScaleType}
            SliceCenter={backgroundImage.SliceCenter}
            SliceScale={backgroundImage.SliceScale}
            TileSize={backgroundImage.TileSize}
            Event={{
                InputBegan: mousePress,
                TouchTap: focusField,
                MouseEnter: () => setHovered(true),
                MouseLeave: () => setHovered(false),
            }}
        >
            <uistroke
                key="Stroke"
                Thickness={borderThickness}
                BorderStrokePosition={Enum.BorderStrokePosition.Inner}
                Color={stateStyle.borderColor ?? inputTheme.borderColor}
            />

            <Corners radius={inputTheme.cornerRadius} />
            <Gradient value={stateStyle.backgroundGradient ?? inputTheme.backgroundGradient} />
            <FieldBoxShadow value={inputTheme.boxShadow} mirror={props.mirror} />
            {inputTheme.innerShadow === undefined ? content : (
                <>
                    <FieldInnerShadow value={inputTheme.innerShadow} cornerRadius={inputTheme.cornerRadius} inset={borderThickness} />
                    <frame
                        key="Content"
                        Size={UDim2.fromScale(1, 1)}
                        AutomaticSize={Enum.AutomaticSize.Y}
                        BackgroundTransparency={1}
                        BorderSizePixel={0}
                        ZIndex={2}
                    >
                        {content}
                    </frame>
                </>
            )}
        </imagelabel>
    );
}