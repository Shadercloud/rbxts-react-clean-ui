import React from "@rbxts/react";
import { TextService } from "@rbxts/services";
import { CleanThemeContext, useUiScale } from "../../Contexts";
import { TextWrapDefaultContext } from "../../Contexts/textwrap.context";
import { useDirection } from "../../Contexts/direction.context";
import { ElementHelper, SizeHelper, TextHelper, TypographyHelper, toDesignPixels, toScreenTextSizeRange } from "../../Helpers";
import { TypographyOutline, TypographyStyle } from "../../Theme";
import { MirrorElementProps, SizeElementProps, TextVariant } from "../../Interfaces/";
import { PreferredTextSizePin, usePreferredTextSizePin } from "./PinTextSize.preferred";

interface TextProps extends React.InstanceProps<TextLabel>, MirrorElementProps, Pick<SizeElementProps, "minWidth" | "maxWidth" | "minHeight" | "maxHeight"> {
    text: string;
    variant?: TextVariant;
    typography?: TypographyStyle;
    weight?: Enum.FontWeight | "bold";
    align?: "Left" | "Right" | "Center";
    TextWrap?: boolean
    letterSpacing?: number;
    name?: string;
    outline?: TypographyOutline | boolean;
    shrinkToFit?: boolean;
    shrinkMinScale?: number;
    minTextSize?: number;
    maxTextSize?: number;
}

const SHRINK_MEASURE_WIDTH = 100000;
const SHRINK_MAX_CORRECTIONS = 4;
const SHRINK_MAX_ROUNDS = 4;
const SHRINK_MAX_VERIFICATIONS = 2;
const SHRINK_FILL_TOLERANCE = 0.5;
const SHRINK_SCALE_PRECISION = 0.001;
const SHRINK_SCALE_EPSILON = 0.000001;

function measureTextWidth(text: string, fontFace: Font, font: Enum.Font, size: number, richText: boolean): number | undefined {
    const [measured, bounds] = pcall(() => {
        const params = new Instance("GetTextBoundsParams");
        params.Text = text;
        params.Font = fontFace;
        params.Size = size;
        params.Width = SHRINK_MEASURE_WIDTH;
        params.RichText = richText;

        return TextService.GetTextBoundsAsync(params);
    });

    if (measured && typeIs(bounds, "Vector2"))
        return bounds.X;

    const [fallback, fallbackBounds] = pcall(() => TextService.GetTextSize(text, size, font, new Vector2(SHRINK_MEASURE_WIDTH, SHRINK_MEASURE_WIDTH)));

    return fallback && typeIs(fallbackBounds, "Vector2") ? fallbackBounds.X : undefined;
}

function getShrinkEstimate(natural: number | undefined, available: number, minScale: number, current: number): number {
    if (natural === undefined || natural <= 0)
        return current;

    return math.clamp(available / natural, minScale, 1);
}

function getContentWidth(parent: GuiBase2d, uiScale: number): number {
    const width = toDesignPixels(parent.AbsoluteSize.X, uiScale);
    const padding = parent.FindFirstChildOfClass("UIPadding");

    if (padding === undefined)
        return width;

    return width
        - padding.PaddingLeft.Scale * width - padding.PaddingLeft.Offset
        - padding.PaddingRight.Scale * width - padding.PaddingRight.Offset;
}

export const Text = React.forwardRef<TextLabel, TextProps>(
    (props, ref) => {
        const theme = React.useContext(CleanThemeContext);
        const uiScale = useUiScale();
        const defaultTextWrap = React.useContext(TextWrapDefaultContext);
        const dir = useDirection(props.mirror);

        const baseTextXAlignment = props.align ?? (props.TextXAlignment ?? Enum.TextXAlignment.Left);
        const textXAlignment = !dir.mirrored
            ? baseTextXAlignment
            : typeIs(baseTextXAlignment, "string")
                ? dir.flipSide(baseTextXAlignment)
                : typeIs(baseTextXAlignment, "EnumItem")
                    ? dir.flipTextXAlignment(baseTextXAlignment)
                    : baseTextXAlignment.map((alignment) => dir.flipTextXAlignment(alignment));


        const style = props.typography ?? theme.typography[props.variant ?? "body"]

        const weight =
            props.weight === "bold"
                ? Enum.FontWeight.Bold
                : props.weight ?? style.weight ?? Enum.FontWeight.Regular;

        const textwrapped = props.TextWrap === false || props.TextWrapped === false
            ? false
            : props.TextWrap === true || props.TextWrapped === true || defaultTextWrap;

        const letterSpacing = props.letterSpacing ?? style.letterSpacing;
        const characters = letterSpacing !== undefined && letterSpacing !== 0 && props.text !== ""
            ? TextHelper.splitGraphemes(props.text)
            : undefined;
        const letterSpaced = characters !== undefined;

        const rootRef = React.useRef<GuiObject>();
        const [shrinkScale, setShrinkScale] = React.useBinding(1);

        const setLabel = React.useCallback(
            (instance: TextLabel | undefined) => {
                rootRef.current = instance;

                ElementHelper.assignRef(ref, instance);
            },
            [ref],
        );

        const setFrame = React.useCallback(
            (instance: Frame | undefined) => {
                rootRef.current = instance;

                ElementHelper.assignRef(ref as React.ForwardedRef<GuiObject>, instance);
            },
            [ref],
        );

        const shrinkToFit = props.shrinkToFit === true;
        const shrinkMinScale = math.clamp(props.shrinkMinScale ?? 0, 0, 1);
        const shrinkWidth = shrinkToFit && props.maxWidth !== undefined ? SizeHelper.toUDim(props.maxWidth).Offset : undefined;

        const hasTextSizeConstraint = props.minTextSize !== undefined || props.maxTextSize !== undefined;
        const minTextSize = math.clamp(props.minTextSize ?? 1, 1, 100);
        const maxTextSize = math.clamp(props.maxTextSize ?? 100, minTextSize, 100);

        const baseTextSize = TypographyHelper.toTextSize(style.size);
        const designTextSize = baseTextSize !== undefined && hasTextSizeConstraint
            ? math.clamp(baseTextSize, minTextSize, maxTextSize)
            : baseTextSize;
        const richText = props.RichText !== false;

        React.useEffect(() => {
            const root = rootRef.current;

            if (!shrinkToFit || root === undefined) {
                setShrinkScale(1);
                return;
            }

            let active = true;
            let measured = false;
            let natural: number | undefined;
            let searchedAvailable: number | undefined;
            let searching = false;
            let restart = false;
            let verification = 0;
            let parentConnection: RBXScriptConnection | undefined;

            const quantum = designTextSize !== undefined && designTextSize > 0 ? 1 / (designTextSize * uiScale) : 0;

            const writeScale = (scale: number) => {
                if (math.abs(scale - shrinkScale.getValue()) > SHRINK_SCALE_EPSILON)
                    setShrinkScale(scale);
            };

            const search = (available: number) => {
                const padding = root.FindFirstChildOfClass("UIPadding");
                const extra = padding !== undefined ? padding.PaddingLeft.Offset + padding.PaddingRight.Offset : 0;
                let scale = getShrinkEstimate(natural !== undefined ? natural + extra : undefined, available, shrinkMinScale, shrinkScale.getValue());
                let fitScale: number | undefined;
                let overflowScale: number | undefined;
                let fits = true;

                for (let step = 0; step <= SHRINK_MAX_CORRECTIONS; step++) {
                    writeScale(scale);

                    const width = toDesignPixels(root.AbsoluteSize.X, uiScale);

                    if (restart || !active || width <= 0)
                        return;

                    fits = width <= available;

                    if (fits) {
                        fitScale = fitScale === undefined ? scale : math.max(fitScale, scale);

                        if (scale >= 1 || available - width <= SHRINK_FILL_TOLERANCE)
                            break;
                    } else {
                        overflowScale = overflowScale === undefined ? scale : math.min(overflowScale, scale);

                        if (scale <= shrinkMinScale)
                            break;
                    }

                    if (fitScale !== undefined && overflowScale !== undefined && overflowScale - fitScale <= SHRINK_SCALE_PRECISION)
                        break;

                    let nextScale = scale * available / width;

                    if (!fits)
                        nextScale = math.min(nextScale, scale - quantum / 2);

                    nextScale = math.clamp(nextScale, shrinkMinScale, 1);

                    if ((fitScale !== undefined && nextScale <= fitScale) || (overflowScale !== undefined && nextScale >= overflowScale))
                        nextScale = ((fitScale ?? shrinkMinScale) + (overflowScale ?? 1)) / 2;

                    if (math.abs(nextScale - scale) <= SHRINK_SCALE_PRECISION / 10)
                        break;

                    scale = nextScale;
                }

                if (!fits && fitScale !== undefined)
                    writeScale(fitScale);
            };

            const verify = (available: number) => {
                verification += 1;
                const id = verification;

                task.spawn(() => {
                    for (let check = 0; check < SHRINK_MAX_VERIFICATIONS; check++) {
                        task.wait();

                        if (!active || id !== verification || !root.IsDescendantOf(game))
                            return;

                        const scale = shrinkScale.getValue();
                        const width = toDesignPixels(root.AbsoluteSize.X, uiScale);

                        if (!active || id !== verification || width <= 0 || width <= available || scale <= shrinkMinScale)
                            return;

                        writeScale(math.clamp(math.min(scale * available / width, scale - math.max(quantum / 2, SHRINK_SCALE_PRECISION)), shrinkMinScale, 1));
                    }
                });
            };

            const update = () => {
                if (!active || !measured)
                    return;

                if (!root.IsDescendantOf(game))
                    return;

                const parent = root.Parent;
                const available = shrinkWidth ?? (parent !== undefined && parent.IsA("GuiBase2d") ? getContentWidth(parent, uiScale) : undefined);

                if (available === undefined || available <= 0 || available === searchedAvailable)
                    return;

                searchedAvailable = available;

                if (searching) {
                    restart = true;
                    return;
                }

                searching = true;

                for (let round = 0; round < SHRINK_MAX_ROUNDS; round++) {
                    restart = false;
                    search(searchedAvailable);

                    if (!restart || !active)
                        break;
                }

                restart = false;
                searching = false;
                verify(searchedAvailable);
            };

            const bindParent = () => {
                parentConnection?.Disconnect();
                parentConnection = undefined;

                const parent = root.Parent;
                if (shrinkWidth === undefined && parent !== undefined && parent.IsA("GuiBase2d"))
                    parentConnection = parent.GetPropertyChangedSignal("AbsoluteSize").Connect(update);

                update();
            };

            bindParent();

            const ancestryConnection = root.AncestryChanged.Connect(bindParent);

            const fontFace = TypographyHelper.toFontFace(style.fontFace ?? style.font, weight);

            task.spawn(() => {
                let width: number | undefined;

                if (designTextSize === undefined) {
                    width = undefined;
                } else if (characters !== undefined && letterSpacing !== undefined) {
                    const widths = new Map<string, number | undefined>();
                    width = letterSpacing * (characters.size() - 1);

                    for (const character of characters) {
                        if (!widths.has(character))
                            widths.set(character, measureTextWidth(character, fontFace, style.font, designTextSize, false));

                        const characterWidth = widths.get(character);

                        if (characterWidth === undefined || !active) {
                            width = undefined;
                            break;
                        }

                        width += characterWidth;
                    }
                } else {
                    width = measureTextWidth(props.text, fontFace, style.font, designTextSize, richText);
                }

                if (!active)
                    return;

                natural = width;
                measured = true;
                update();
            });

            return () => {
                active = false;
                ancestryConnection.Disconnect();
                parentConnection?.Disconnect();
            };
        }, [shrinkToFit, letterSpaced, shrinkWidth, shrinkMinScale, uiScale, props.text, style.font, style.fontFace, weight, designTextSize, richText, letterSpacing]);

        const sizeConstraint = SizeHelper.GetSizeConstraint({
            minWidth: props.minWidth,
            maxWidth: shrinkToFit ? undefined : props.maxWidth,
            minHeight: props.minHeight,
            maxHeight: props.maxHeight,
        });

        const outlineProp = typeIs(props.outline, "table") ? props.outline as TypographyOutline : undefined;
        const hasOutline = props.outline !== false && (props.outline !== undefined || style.outline !== undefined);

        const pinsTextSize = usePreferredTextSizePin(
            style.size,
            props.TextScaled,
            hasTextSizeConstraint ? minTextSize : undefined,
            hasTextSizeConstraint ? maxTextSize : undefined,
        ) !== undefined;
        const textSizeRange = toScreenTextSizeRange(minTextSize, maxTextSize, uiScale);
        const shrunkTextSizeRange = shrinkToFit
            ? shrinkScale.map((scale) => toScreenTextSizeRange(minTextSize, maxTextSize, uiScale * scale))
            : undefined;

        const renderTextDecorations = () => (
            <>
                {hasOutline && (
                    <uistroke
                        key="Outline"
                        ApplyStrokeMode={Enum.ApplyStrokeMode.Contextual}
                        Color={outlineProp?.color ?? style.outline?.color ?? new Color3(0, 0, 0)}
                        Thickness={outlineProp?.thickness ?? style.outline?.thickness ?? 1}
                        Transparency={outlineProp?.transparency ?? style.outline?.transparency ?? 0}
                    />
                )}
                {hasTextSizeConstraint && !pinsTextSize && (
                    <uitextsizeconstraint
                        key="TextSizeConstraint"
                        MinTextSize={shrunkTextSizeRange?.map((range) => range[0]) ?? textSizeRange[0]}
                        MaxTextSize={shrunkTextSizeRange?.map((range) => range[1]) ?? textSizeRange[1]}
                    />
                )}
                <PreferredTextSizePin
                    size={style.size}
                    scaled={props.TextScaled}
                    minTextSize={hasTextSizeConstraint ? minTextSize : undefined}
                    maxTextSize={hasTextSizeConstraint ? maxTextSize : undefined}
                    shrinkScale={shrinkToFit ? shrinkScale : undefined}
                />
            </>
        );

        const renderBoxDecorations = () => (
            <>
                {sizeConstraint !== undefined && (
                    <uisizeconstraint
                        key="SizeConstraint"
                        MinSize={sizeConstraint.MinSize}
                        MaxSize={sizeConstraint.MaxSize}
                    />
                )}
                {shrinkToFit && (
                    <uiscale
                        key="ShrinkScale"
                        Scale={shrinkScale}
                    />
                )}
            </>
        );

        if (letterSpacing !== undefined && characters !== undefined) {
            return <frame
                key={props.name ?? "Text"}
                ref={setFrame}
                Size={UDim2.fromScale(0, 0)}
                AutomaticSize={Enum.AutomaticSize.XY}
                AnchorPoint={props.AnchorPoint}
                BackgroundTransparency={1}
                BorderSizePixel={0}
                Position={props.Position}
                ZIndex={props.ZIndex}
                LayoutOrder={props.LayoutOrder}
                Visible={props.Visible}
                Rotation={props.Rotation}
            >
                <uilistlayout
                    key="LetterSpacing"
                    FillDirection={Enum.FillDirection.Horizontal}
                    SortOrder={Enum.SortOrder.LayoutOrder}
                    Padding={new UDim(0, letterSpacing)}
                    VerticalAlignment={Enum.VerticalAlignment.Center}
                    HorizontalAlignment={props.align !== undefined ? dir.flipSide(props.align) : dir.flipHorizontalAlignment(Enum.HorizontalAlignment.Left)}
                />
                {characters.map((character, index) => (
                    <textlabel
                        key={index}
                        LayoutOrder={index}
                        Size={UDim2.fromScale(0, 0)}
                        AutomaticSize={Enum.AutomaticSize.XY}
                        BackgroundTransparency={1}
                        BorderSizePixel={0}
                        TextColor3={props.TextColor3 ?? theme.colors.intents.primary.default.textColor}
                        Text={character}
                        LineHeight={props.LineHeight ?? style.lineHeight}
                        FontFace={TypographyHelper.toFontFace(style.fontFace ?? style.font, weight)}
                        FontSize={style.size}
                        RichText={false}
                        TextScaled={props.TextScaled ?? false}
                        TextStrokeColor3={props.TextStrokeColor3}
                        TextStrokeTransparency={props.TextStrokeTransparency}
                        TextTransparency={props.TextTransparency}
                    >
                        {renderTextDecorations()}
                    </textlabel>
                ))}
                {renderBoxDecorations()}
            </frame>
        }

        return <textlabel
            key={props.name ?? "Text"}
            ref={setLabel}
            Size={props.Size ?? UDim2.fromScale(0, 0)}
            AutomaticSize={props.AutomaticSize ?? Enum.AutomaticSize.XY}
            AnchorPoint={props.AnchorPoint}
            LineHeight={props.LineHeight ?? style.lineHeight}
            BackgroundTransparency={props.BackgroundTransparency ?? 1}
            TextXAlignment={textXAlignment}
            TextDirection={dir.getTextDirection(props.text)}
            TextColor3={props.TextColor3 ?? theme.colors.intents.primary.default.textColor}
            Text={props.text}
            Position={props.Position}
            TextWrap={textwrapped}
            TextWrapped={textwrapped}
            FontFace={TypographyHelper.toFontFace(style.fontFace ?? style.font, weight)}
            FontSize={style.size}
            RichText={props.RichText ?? true}
            TextScaled={props.TextScaled ?? false}

            ZIndex={props.ZIndex}
            LayoutOrder={props.LayoutOrder}
            Visible={props.Visible}
            Rotation={props.Rotation}
            Active={props.Active}
            Archivable={props.Archivable}
            BackgroundColor3={props.BackgroundColor3}
            BorderColor3={props.BorderColor3}
            BorderMode={props.BorderMode}
            BorderSizePixel={props.BorderSizePixel === undefined ? 0 : props.BorderSizePixel}
            ClipsDescendants={props.ClipsDescendants}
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

            TextStrokeColor3={props.TextStrokeColor3}
            TextStrokeTransparency={props.TextStrokeTransparency}
            TextTransparency={props.TextTransparency}
            TextTruncate={props.TextTruncate}

            Change={props.Change}
            Event={props.Event} >
            {renderTextDecorations()}
            {renderBoxDecorations()}
            {props.children}
        </textlabel>
    }
);
