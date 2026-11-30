import { CssShadow, CssSize, CssRadius, ScaledCssPadding, Breakpoint, BreakpointValue, ScaleSizeValue, ScaleSize, Intent, IconSet, TextVariant, PositionElementProps, CssBoxShadow, CssBackgroundGradient, CssPadding } from "../Interfaces/";
import { ThemeFont, TypographyStyle, ScaledTypographyStyle, IntentScheme, IntentColors, InlineIntentColors, CssBackgroundImage, CssPosition, CssCornerRadius, FieldStateStyles, InnerShadowStyle } from "./theme.style";

export interface ThemeTemplate {
    colors: {
        intents: Record<Exclude<Intent, "secondary">, IntentColors> & Partial<Record<"secondary", IntentColors>>;
    };

    breakpoints: BreakpointValue<number>;

    default: {
        scale: ScaleSize;
        spacing: ScaleSize;
    },

    spacing: ScaleSizeValue<number>;

    radius: {
        sm: number;
        md: number;
        lg: number;
        default: Breakpoint;
    };

    typography: {
        font?: ThemeFont;
        display: TypographyStyle;
        title: TypographyStyle;
        heading: TypographyStyle;
        body: TypographyStyle;
        label: TypographyStyle;
        caption: TypographyStyle;
    };

    typeScaleMap: Record<ScaleSize, TextVariant>;

    components: {
        draggable: {
            placeholder: {
                backgroundColor: Color3;
                backgroundTransparency: number;
                borderColor: Color3;
                borderThickness: number;
                cornerRadius: CssRadius;
            }
        },
        scroller: {
            barColor: Color3;
            thickness?: number;
            gutter?: number;
            trackColor?: Color3;
            trackTransparency?: number;
            thumbBorderColor?: Color3;
            thumbBorderThickness?: number;
        },
        boxShadow: {
            color: Color3;
            transparency: number
        },
        box: {
            backgroundColor: Color3;
            backgroundTransparency: number;
            borderColor: Color3;
            borderThickness: number;
            cornerRadius: CssRadius;
            spacing?: ScaleSizeValue<number>;
            padding?: ScaledCssPadding;
            boxShadow?: CssShadow;
            backgroundImage?: CssBackgroundImage;
            backgroundGradient?: CssBackgroundGradient;
            intents?: Partial<Record<Intent, InlineIntentColors>>;
        };

        badge: {
            cornerRadius: CssRadius;
            borderThickness: number;
            spacing?: ScaleSizeValue<number>;
            padding?: ScaledCssPadding;
            typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
            intents?: Partial<Record<Intent, InlineIntentColors>>;
            hoverDarken?: number;
            pressDarken?: number;
        };

        button: {
            backgroundTransparency: number;
            cornerRadius: CssRadius;
            boxShadow?: CssShadow;
            borderThickness: number;
            typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
            intents?: Partial<Record<Intent, InlineIntentColors>>;
        };

        increment: {
            button?: Partial<ThemeTemplate["components"]["button"]>;
        };

        input: {
            borderColor: Color3;
            borderThickness: number;
            cornerRadius: CssRadius;
            backgroundColor?: Color3;
            backgroundTransparency?: number;
            typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
            backgroundImage?: CssBackgroundImage;
            backgroundGradient?: CssBackgroundGradient;
            placeholder?: Partial<TypographyStyle> | ScaledTypographyStyle;
            iconColor?: Color3;
            boxShadow?: CssShadow | CssBoxShadow;
            innerShadow?: InnerShadowStyle;
            states?: FieldStateStyles;
        };
        textarea?: {
            rows?: number;
            counter?: Partial<TypographyStyle> | ScaledTypographyStyle;
        };
        select: {
            borderColor: Color3;
            borderThickness: number;
            cornerRadius: CssRadius;
            backgroundColor?: Color3;
            backgroundTransparency?: number;
            textColor?: Color3;
            iconColor?: Color3;
            backgroundImage?: CssBackgroundImage;
            backgroundGradient?: CssBackgroundGradient;
            dropDownBackgroundColor: Color3;
            typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
            intents?: Partial<Record<Intent, InlineIntentColors>>;
            maxDropDownHeight: number;
            optGroup: {
                textColor: Color3;
                typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
                backgroundColor?: Color3;
                backgroundTransparency?: number;
                spacing?: ScaleSizeValue<number>;
                padding?: ScaledCssPadding;
            };
            search: {
                spacing?: ScaleSizeValue<number>;
                padding?: ScaledCssPadding;
            };
            boxShadow?: CssShadow | CssBoxShadow;
            innerShadow?: InnerShadowStyle;
            states?: FieldStateStyles;
            caret?: {
                size?: CssSize;
                backgroundColor?: Color3;
                backgroundTransparency?: number;
                backgroundGradient?: CssBackgroundGradient;
                borderColor?: Color3;
                borderThickness?: number;
                cornerRadius?: CssRadius;
                iconColor?: Color3;
                margin?: CssPadding;
            };
            dropDown?: {
                cornerRadius?: CssRadius;
                borderColor?: Color3;
                borderThickness?: number;
                boxShadow?: CssShadow | CssBoxShadow;
                gap?: number;
            };
        };
        checkbox: {
            borderColor: Color3;
            borderThickness: number;
            borderTransparency?: number;
            backgroundTransparency?: number;
            disabledTransparency?: number;
            cornerRadius: CssRadius;
            intents?: Partial<Record<Intent, InlineIntentColors>>;
            spacing?: ScaleSizeValue<number>;
            padding?: ScaledCssPadding;
            backgroundImage?: CssBackgroundImage;
            backgroundGradient?: CssBackgroundGradient;
            label?: {
                typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
                textColor?: Color3;
                gap?: number;
            };
        };
        switch: {
            width: CssSize;
            height: CssSize;
            cornerRadius: CssRadius;
            borderThickness: number;
            disabledTransparency: number;
            animation: {
                duration: number;
            };
            track: {
                backgroundColor: Color3;
                backgroundTransparency: number;
                borderColor: Color3;
                intents?: Partial<Record<Intent, InlineIntentColors>>;
            };
            thumb: {
                inset: CssSize;
                cornerRadius: CssRadius;
                backgroundColor: Color3;
                backgroundTransparency: number;
                borderColor: Color3;
                borderThickness: number;
                boxShadow?: CssShadow;
            };
        };
        tabs: {
            borderColor: Color3;
            backgroundColor: Color3;
            backgroundImage?: CssBackgroundImage;
            backgroundGradient?: CssBackgroundGradient;
            borderThickness: number;
            cornerRadius: CssRadius;
            spacing?: ScaleSizeValue<number>;
            padding?: ScaledCssPadding;
            gap?: number;
            list: {
                gap?: number;
                borderColor?: Color3;
                backgroundColor?: Color3;
                backgroundTransparency?: number;
                borderThickness: number;
                cornerRadius: CssRadius;
                spacing?: ScaleSizeValue<number>;
                padding?: ScaledCssPadding;
                backgroundImage?: CssBackgroundImage;
                backgroundGradient?: CssBackgroundGradient;
            },
            button: {
                borderThickness: number;
                cornerRadius: CssRadius | CssCornerRadius;
                spacing?: ScaleSizeValue<number>;
                padding?: ScaledCssPadding;
                boxShadow?: CssShadow;
                typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
                intents?: Partial<Record<Intent, InlineIntentColors>>;
                iconColor?: Color3;
            },

        };
        pagination: {
            backgroundColor: Color3;
            backgroundTransparency: number;
            borderColor: Color3;
            borderThickness: number;
            cornerRadius: CssRadius;
            spacing?: ScaleSizeValue<number>;
            padding?: ScaledCssPadding;
            item: {
                borderThickness: number;
                cornerRadius: CssRadius;
                spacing?: ScaleSizeValue<number>;
                padding?: ScaledCssPadding;
                boxShadow?: CssShadow;
                typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
                intents?: Partial<Record<Intent, InlineIntentColors>>;
            };
        };
        accordion: {
            borderColor: Color3;
            borderThickness: number;
            cornerRadius: CssRadius;
            spacing?: ScaleSizeValue<number>;
            header: {
                spacing?: ScaleSizeValue<number>;
                padding?: ScaledCssPadding;
                typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
                intents?: Partial<Record<Intent, InlineIntentColors>>;
                indicatorSize: number;
                indicatorColor: Color3;
            };
            content: {
                spacing?: ScaleSizeValue<number>;
                padding?: ScaledCssPadding;
                backgroundColor: Color3;
                backgroundTransparency: number;
            };
            animation: {
                duration: number;
            };
        };
        table: {
            backgroundColor: Color3;
            backgroundTransparency: number;
            borderColor: Color3;
            borderThickness: number;
            cornerRadius: CssRadius;
            rowDividerColor: Color3;
            rowDividerThickness: number;
            header: {
                backgroundColor: Color3;
                backgroundTransparency: number;
                typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
            };
            cell: {
                spacing?: ScaleSizeValue<number>;
                padding?: ScaledCssPadding;
                typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
            };
        };
        card: {
            borderThickness: number;
            cornerRadius: CssRadius;
            header: {
                borderThickness?: number;
                cornerRadius?: CssCornerRadius;
                spacing?: ScaleSizeValue<number>;
                padding?: ScaledCssPadding;
                intents?: Partial<Record<Intent, InlineIntentColors>>;
                position?: CssPosition;
            },
            footer: {
                borderThickness?: number;
                cornerRadius?: CssCornerRadius;
                spacing?: ScaleSizeValue<number>;
                padding?: ScaledCssPadding;
                intents?: Partial<Record<Intent, InlineIntentColors>>;
                position?: CssPosition;
            },
            body?: {
                spacing?: ScaleSizeValue<number>;
                padding?: ScaledCssPadding;
            }

        };
        slider: {
            height: CssSize;

            bar: {
                height: CssSize;
                padding: CssSize;
                borderColor: Color3;
                borderThickness: number;
                cornerRadius: CssRadius;
                backgroundColor: Color3;
                backgroundTransparency: number;
                highlight: {
                    borderColor: Color3;
                    backgroundColor: Color3;
                    backgroundTransparency: number;
                }
            },
            handle: {
                boxShadow?: CssShadow;
                borderColor: Color3;
                borderThickness: number;
                cornerRadius: CssRadius;
                backgroundColor: Color3;
                backgroundTransparency: number;
                aspectRatio?: number;
            }
        };
        progressBar: {
            height: ScaleSizeValue<CssSize>;
            animation: {
                duration: number;
            };
            header: {
                spacing?: ScaleSizeValue<number>;
                label: {
                    typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
                };
                value: {
                    typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
                };
            };
            track: {
                backgroundColor: Color3;
                backgroundTransparency: number;
                borderColor: Color3;
                borderThickness: number;
                cornerRadius: CssRadius;
                backgroundImage?: CssBackgroundImage;
                backgroundGradient?: CssBackgroundGradient;
            };
            fill: {
                cornerRadius: CssRadius;
                intents?: Partial<Record<Intent, InlineIntentColors>>;
                stripe?: {
                    enabled: boolean;
                    image?: Omit<Partial<CssBackgroundImage>, "size">;
                    duration?: number;
                    direction?: number;
                };
            };
        };
        toast: {
            width: CssSize;
            fadeDuration: number;
            position?: PositionElementProps,
            intents?: Partial<Record<Intent, Partial<IntentScheme>>>;
            header: {
                typography?: Partial<TypographyStyle>;
            },
            body: {
                typography?: Partial<TypographyStyle>;
            },
            statusBar?: {
                position: "Top" | "Bottom",
                height: CssSize;
                intents?: Partial<Record<Intent, Partial<IntentScheme>>>;
            }

        };
        tooltip: {
            fadeDuration: number;
            pointerSize: number;
            edgeMargin: number;
            closeDelay?: number;
            longPressDelay?: number;
            spacing?: ScaleSizeValue<number>;
            boxShadow?: CssShadow;
            cornerRadius: CssRadius;
            intents?: Partial<Record<Intent, Partial<IntentScheme>>>;
        };
        modal: {
            fadeDuration: number;
            baseZIndex: number;
            zIndexStep: number;
            width?: CssSize;
            backdrop: {
                backgroundColor: Color3;
                backgroundTransparency: number;
            };
        };
        radialMenu: {
            size: CssSize;
            thickness: CssSize;
            iconScale?: ScaleSize;
            intents?: Partial<Record<Intent, InlineIntentColors>>;
            labels: {
                typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
            };
            center: {
                backgroundColor: Color3;
                backgroundTransparency: number;
                iconSize: number;
                iconColor?: Color3;
                gap?: number;
                title: {
                    typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
                };
                description: {
                    typography?: Partial<TypographyStyle> | ScaledTypographyStyle;
                };
            };
            animation: {
                duration: number;
            };
        };
        charts: {
            colors: Color3[];
            pie: {
                boxShadow?: CssBoxShadow;
                hoverDarken: number;
                labels: {
                    spacing?: ScaleSizeValue<number>;
                    backgroundColor?: Color3;
                    backgroundTransparency?: number;
                    typography?: Partial<TypographyStyle>;
                    borderColor?: Color3;
                    borderThickness?: number;
                    cornerRadius?: CssRadius;
                }
            };
            bar: {
                spacing?: ScaleSizeValue<number>;
                unstackedTransparency: number;
                borderColor: Color3;
                borderThickness: number;
                cornerRadius: CssRadius;
                tweenTime: number;
                axis: {
                    color: Color3;
                    transparency: number;
                    thickness: number;
                };
                xAxis: {
                    size: number;
                    spacing: number;
                    tickColor: Color3;
                    tickTransparency: number;
                    tickThickness: number;
                    tickSize: number;
                };
                yAxis: {
                    size: number;
                    spacing: number;
                    tickColor: Color3;
                    tickTransparency: number;
                    tickThickness: number;
                    tickSize: number;
                };
                gridLines: {
                    color: Color3;
                    transparency: number;
                    thickness: number;
                };
            };
        };
    };

    icons: Partial<IconSet>;
    iconSize: ScaleSizeValue<number>;
}
