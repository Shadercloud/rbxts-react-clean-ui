import { createTheme } from "../theme.factory";

const font = Enum.Font.SourceSans;

export const SandstoneTheme = createTheme({
    colors: {
        intents: {
            primary: {
                default: {
                    textColor: Color3.fromHex("#244F4A"),
                    borderColor: Color3.fromHex("#4E8179"),
                    backgroundColor: Color3.fromHex("#D9E9E5"),
                },
                hover: {
                    textColor: Color3.fromHex("#183B37"),
                    borderColor: Color3.fromHex("#376A63"),
                    backgroundColor: Color3.fromHex("#C4DDD7"),
                },
            },

            secondary: {
                default: {
                    textColor: Color3.fromHex("#5E5446"),
                    borderColor: Color3.fromHex("#A89A84"),
                    backgroundColor: Color3.fromHex("#EAE2D4"),
                },
                hover: {
                    textColor: Color3.fromHex("#4A4034"),
                    borderColor: Color3.fromHex("#928470"),
                    backgroundColor: Color3.fromHex("#DFD5C3"),
                },
            },

            success: {
                default: {
                    textColor: Color3.fromHex("#2E6245"),
                    borderColor: Color3.fromHex("#5B8A6A"),
                    backgroundColor: Color3.fromHex("#DDEBDD"),
                },
                hover: {
                    textColor: Color3.fromHex("#214E35"),
                    borderColor: Color3.fromHex("#467554"),
                    backgroundColor: Color3.fromHex("#C9E0CB"),
                },
            },

            danger: {
                default: {
                    textColor: Color3.fromHex("#8A3D3A"),
                    borderColor: Color3.fromHex("#B46861"),
                    backgroundColor: Color3.fromHex("#F2D9D5"),
                },
                hover: {
                    textColor: Color3.fromHex("#6F2D2B"),
                    borderColor: Color3.fromHex("#9F504A"),
                    backgroundColor: Color3.fromHex("#EBC5C0"),
                },
            },

            warning: {
                default: {
                    textColor: Color3.fromHex("#7A5721"),
                    borderColor: Color3.fromHex("#C3994C"),
                    backgroundColor: Color3.fromHex("#F5E8C8"),
                },
                hover: {
                    textColor: Color3.fromHex("#644515"),
                    borderColor: Color3.fromHex("#AA7E34"),
                    backgroundColor: Color3.fromHex("#EED9A7"),
                },
            },

            info: {
                default: {
                    textColor: Color3.fromHex("#365F78"),
                    borderColor: Color3.fromHex("#6F98AE"),
                    backgroundColor: Color3.fromHex("#DDEAF0"),
                },
                hover: {
                    textColor: Color3.fromHex("#294A5D"),
                    borderColor: Color3.fromHex("#578097"),
                    backgroundColor: Color3.fromHex("#C8DDE7"),
                },
            },
        },
    },

    default: {
        scale: "md",
        spacing: "md",
    },

    breakpoints: {
        xs: 100,
        sm: 200,
        md: 300,
        lg: 400,
        xl: 500,
    },

    spacing: {
        xs: 4,
        sm: 8,
        md: 12,
        lg: 16,
        xl: 24,
    },

    radius: {
        sm: 2,
        md: 4,
        lg: 8,
        default: "md",
    },

    typography: {
        display: {
            font,
            weight: Enum.FontWeight.Bold,
            size: Enum.FontSize.Size48,
            lineHeight: 1.05,
        },
        title: {
            font,
            weight: Enum.FontWeight.SemiBold,
            size: Enum.FontSize.Size32,
            lineHeight: 1.15,
        },
        heading: {
            font,
            weight: Enum.FontWeight.SemiBold,
            size: Enum.FontSize.Size24,
            lineHeight: 1.2,
        },
        body: {
            font,
            size: Enum.FontSize.Size18,
            lineHeight: 1.45,
        },
        label: {
            font,
            weight: Enum.FontWeight.SemiBold,
            size: Enum.FontSize.Size14,
            lineHeight: 1.2,
        },
        caption: {
            font,
            size: Enum.FontSize.Size10,
            lineHeight: 1.3,
        },
    },

    typeScaleMap: {
        xs: "caption",
        sm: "label",
        md: "body",
        lg: "heading",
        xl: "title",
    },

    components: {
        scroller: {
            barColor: Color3.fromHex("#9B8B73"),
        },

        boxShadow: {
            color: Color3.fromHex("#4F4538"),
            transparency: 0.82,
        },

        box: {
            backgroundColor: Color3.fromHex("#FFF9ED"),
            backgroundTransparency: 0,
            borderColor: Color3.fromHex("#D8CDBA"),
            borderThickness: 1,
            cornerRadius: 4,
            boxShadow: "0px 3px 8px 0px",
        },

        badge: {
            cornerRadius: 4,
            borderThickness: 1,
            hoverDarken: 0.08,
            pressDarken: 0.16,
            intents: {
                primary: {
                    default: {
                        textColor: Color3.fromHex("#244F4A"),
                        backgroundColor: Color3.fromHex("#D9E9E5"),
                        borderColor: Color3.fromHex("#4E8179"),
                        backgroundTransparency: 0,
                    },
                },
                secondary: {
                    default: {
                        textColor: Color3.fromHex("#5E5446"),
                        backgroundColor: Color3.fromHex("#EAE2D4"),
                        borderColor: Color3.fromHex("#A89A84"),
                    },
                },
                success: {
                    default: {
                        textColor: Color3.fromHex("#2E6245"),
                        backgroundColor: Color3.fromHex("#DDEBDD"),
                        borderColor: Color3.fromHex("#5B8A6A"),
                    },
                },
                info: {
                    default: {
                        textColor: Color3.fromHex("#365F78"),
                        backgroundColor: Color3.fromHex("#DDEAF0"),
                        borderColor: Color3.fromHex("#6F98AE"),
                    },
                },
                warning: {
                    default: {
                        textColor: Color3.fromHex("#7A5721"),
                        backgroundColor: Color3.fromHex("#F5E8C8"),
                        borderColor: Color3.fromHex("#C3994C"),
                    },
                },
                danger: {
                    default: {
                        textColor: Color3.fromHex("#8A3D3A"),
                        backgroundColor: Color3.fromHex("#F2D9D5"),
                        borderColor: Color3.fromHex("#B46861"),
                    },
                },
            },
        },

        button: {
            backgroundTransparency: 0,
            borderThickness: 1,
            cornerRadius: 4,
            intents: {
                primary: {
                    default: {
                        textColor: Color3.fromHex("#244F4A"),
                    },
                    disabled: {
                        backgroundColor: Color3.fromHex("#E8DFCF"),
                        borderColor: Color3.fromHex("#D8CDBA"),
                        textColor: Color3.fromHex("#9B8B73"),
                    },
                },
                secondary: {
                    default: {
                        textColor: Color3.fromHex("#5E5446"),
                    },
                    disabled: {
                        backgroundColor: Color3.fromHex("#E8DFCF"),
                        borderColor: Color3.fromHex("#D8CDBA"),
                        textColor: Color3.fromHex("#9B8B73"),
                    },
                },
                success: {
                    default: {
                        textColor: Color3.fromHex("#2E6245"),
                    },
                    disabled: {
                        backgroundColor: Color3.fromHex("#E8DFCF"),
                        borderColor: Color3.fromHex("#D8CDBA"),
                        textColor: Color3.fromHex("#9B8B73"),
                    },
                },
                info: {
                    default: {
                        textColor: Color3.fromHex("#365F78"),
                    },
                    disabled: {
                        backgroundColor: Color3.fromHex("#E8DFCF"),
                        borderColor: Color3.fromHex("#D8CDBA"),
                        textColor: Color3.fromHex("#9B8B73"),
                    },
                },
                warning: {
                    default: {
                        textColor: Color3.fromHex("#7A5721"),
                    },
                    disabled: {
                        backgroundColor: Color3.fromHex("#E8DFCF"),
                        borderColor: Color3.fromHex("#D8CDBA"),
                        textColor: Color3.fromHex("#9B8B73"),
                    },
                },
                danger: {
                    default: {
                        textColor: Color3.fromHex("#8A3D3A"),
                    },
                    disabled: {
                        backgroundColor: Color3.fromHex("#E8DFCF"),
                        borderColor: Color3.fromHex("#D8CDBA"),
                        textColor: Color3.fromHex("#9B8B73"),
                    },
                },
            },
        },

        input: {
            borderColor: Color3.fromHex("#CDBFA8"),
            borderThickness: 1,
            cornerRadius: 4,
            iconColor: Color3.fromHex("#8A7A61"),
        },
        textarea: {
            rows: 4,
            counter: {
                color: Color3.fromHex("#8A7A61"),
            },
        },

        select: {
            dropDownBackgroundColor: Color3.fromHex("#FFF9ED"),
            maxDropDownHeight: 200,
            borderColor: Color3.fromHex("#CDBFA8"),
            borderThickness: 1,
            cornerRadius: 4,
            intents: {
                primary: {
                    default: {
                        textColor: Color3.fromHex("#4A4034"),
                        backgroundColor: Color3.fromHex("#FFF9ED"),
                    },
                    hover: {
                        textColor: Color3.fromHex("#244F4A"),
                        backgroundColor: Color3.fromHex("#E7F0EB"),
                    },
                    focus: {
                        textColor: Color3.fromHex("#FFFFFF"),
                        borderColor: Color3.fromHex("#376A63"),
                        backgroundColor: Color3.fromHex("#4E8179"),
                    },
                },
            },
            optGroup: {
                textColor: Color3.fromHex("#8A7A61"),
                spacing: {
                    xs: 4,
                    sm: 6,
                    md: 8,
                    lg: 10,
                    xl: 12,
                },
            },
            search: {
                spacing: {
                    xs: 4,
                    sm: 6,
                    md: 8,
                    lg: 10,
                    xl: 12,
                },
            },
        },

        checkbox: {
            borderColor: Color3.fromHex("#CDBFA8"),
            borderThickness: 1,
            cornerRadius: 4,
            disabledTransparency: 0.5,
            spacing: {
                xs: 1,
                sm: 2,
                md: 4,
                lg: 6,
                xl: 8,
            },
        },

        switch: {
            width: 40,
            height: 22,
            cornerRadius: 4,
            borderThickness: 1,
            disabledTransparency: 0.5,
            animation: {
                duration: 0.15,
            },
            track: {
                backgroundColor: Color3.fromHex("#EFE5D3"),
                backgroundTransparency: 0,
                borderColor: Color3.fromHex("#CDBFA8"),
            },
            thumb: {
                inset: 2,
                cornerRadius: 4,
                backgroundColor: Color3.fromHex("#FFF9ED"),
                backgroundTransparency: 0,
                borderColor: Color3.fromHex("#CDBFA8"),
                borderThickness: 1,
                boxShadow: "0px 0px 2px 1px",
            },
        },

        tabs: {
            borderColor: Color3.fromHex("#D8CDBA"),
            backgroundColor: Color3.fromHex("#FFF9ED"),
            borderThickness: 1,
            cornerRadius: 4,

            list: {
                backgroundColor: Color3.fromHex("#EFE5D3"),
                borderThickness: 0,
                cornerRadius: 2,
                spacing: {
                    xs: 2,
                    sm: 4,
                    md: 6,
                    lg: 8,
                    xl: 12,
                },
            },

            button: {
                borderThickness: 0,
                cornerRadius: 2,
                spacing: {
                    xs: 1,
                    sm: 2,
                    md: 4,
                    lg: 6,
                    xl: 8,
                },
                intents: {
                    primary: {
                        default: {
                            backgroundTransparency: 1,
                            textColor: Color3.fromHex("#746754"),
                        },
                        hover: {
                            backgroundTransparency: 1,
                            textColor: Color3.fromHex("#244F4A"),
                        },
                        focus: {
                            textColor: Color3.fromHex("#244F4A"),
                            backgroundColor: Color3.fromHex("#FFF9ED"),
                            backgroundTransparency: 0,
                            boxShadow: "0px 2px 5px 0px",
                            typography: {
                                weight: Enum.FontWeight.SemiBold,
                            },
                        },
                    },
                },
            },
        },
        pagination: {
            backgroundColor: Color3.fromHex("#EFE5D3"), backgroundTransparency: 0,
            borderColor: Color3.fromHex("#D8CDBA"), borderThickness: 1, cornerRadius: 2,
            spacing: { xs: 2, sm: 4, md: 6, lg: 8, xl: 12 },
            item: {
                borderThickness: 0, cornerRadius: 2,
                spacing: { xs: 1, sm: 2, md: 4, lg: 6, xl: 8 },
                intents: { primary: {
                    default: { backgroundTransparency: 1, textColor: Color3.fromHex("#746754") },
                    hover: { backgroundTransparency: 1, textColor: Color3.fromHex("#244F4A") },
                    focus: { textColor: Color3.fromHex("#244F4A"), backgroundColor: Color3.fromHex("#FFF9ED"), backgroundTransparency: 0, boxShadow: "0px 2px 5px 0px", typography: { weight: Enum.FontWeight.SemiBold } },
                    disabled: { backgroundTransparency: 1, borderColor: Color3.fromHex("#D8CDBA"), textColor: Color3.fromHex("#9B8B73") },
                } },
            },
        },
        accordion: {
            borderColor: Color3.fromHex("#B9A98F"),
            header: {
                indicatorColor: Color3.fromHex("#496E68"),
                intents: {
                    primary: {
                        default: {
                            backgroundColor: Color3.fromHex("#EFE5D3"),
                            textColor: Color3.fromHex("#4A4034"),
                        },
                        hover: {
                            backgroundColor: Color3.fromHex("#DFE8DC"),
                            textColor: Color3.fromHex("#244F4A"),
                        },
                        focus: {
                            backgroundColor: Color3.fromHex("#CFE1DC"),
                            textColor: Color3.fromHex("#183B37"),
                        },
                        disabled: {
                            backgroundColor: Color3.fromHex("#E8DFCF"),
                            textColor: Color3.fromHex("#9B8B73"),
                        },
                    },
                },
            },
            content: {
                backgroundColor: Color3.fromHex("#FFF9ED"),
            },
        },
        table: {
            backgroundColor: Color3.fromHex("#FFF9ED"),
            borderColor: Color3.fromHex("#B9A98F"),
            rowDividerColor: Color3.fromHex("#D8CBB5"),
            header: {
                backgroundColor: Color3.fromHex("#EFE5D3"),
            },
        },
        draggable: {
            placeholder: {
                backgroundColor: Color3.fromHex("#EFE5D3"),
                backgroundTransparency: 0.35,
                borderColor: Color3.fromHex("#CDBFA8"),
                borderThickness: 1,
                cornerRadius: 4,
            },
        },

        card: {
            borderThickness: 1,
            cornerRadius: 4,
            header: {
                intents: {
                    primary: {
                        default: {
                            backgroundColor: Color3.fromHex("#EFE5D3"),
                            backgroundTransparency: 0,
                        },
                    },
                    secondary: {
                        default: {
                            backgroundColor: Color3.fromHex("#E3D9C6"),
                            backgroundTransparency: 0,
                            borderColor: Color3.fromHex("#A89A84"),
                        },
                    },
                },
            },
            footer: {
                intents: {
                    primary: {
                        default: {
                            backgroundColor: Color3.fromHex("#EFE5D3"),
                            backgroundTransparency: 0,
                        },
                    },
                    secondary: {
                        default: {
                            backgroundColor: Color3.fromHex("#E3D9C6"),
                            backgroundTransparency: 0,
                            borderColor: Color3.fromHex("#A89A84"),
                        },
                    },
                },
            },
        },

        slider: {
            height: 20,
            bar: {
                height: "50%",
                padding: 10,
                backgroundColor: Color3.fromHex("#EFE5D3"),
                borderThickness: 1,
                backgroundTransparency: 0,
                borderColor: Color3.fromHex("#CDBFA8"),
                cornerRadius: 4,
                highlight: {
                    backgroundColor: Color3.fromHex("#CDBFA8"),
                    backgroundTransparency: 0.3,
                    borderColor: Color3.fromHex("#CDBFA8")
                }
            },
            handle: {
                backgroundColor: Color3.fromHex("#D9E9E5"),
                borderThickness: 1,
                backgroundTransparency: 0,
                borderColor: Color3.fromHex("#4E8179"),
                cornerRadius: 4,
            },
        },
        progressBar: {
            header: {
                spacing: {
                    xs: 2,
                    sm: 4,
                    md: 6,
                    lg: 8,
                    xl: 10,
                },
                label: {
                    typography: {
                        size: Enum.FontSize.Size18,
                        color: Color3.fromHex("#244F4A"),
                    },
                },
                value: {
                    typography: {
                        size: Enum.FontSize.Size18,
                        color: Color3.fromHex("#9B8B73"),
                    },
                },
            },
            track: {
                backgroundColor: Color3.fromHex("#EFE5D3"),
                backgroundTransparency: 0,
                borderColor: Color3.fromHex("#CDBFA8"),
                borderThickness: 1,
                cornerRadius: 4,
            },
            fill: {
                cornerRadius: 4,
                intents: {
                    primary: {
                        default: {
                            backgroundColor: Color3.fromHex("#4E8179"),

                        },
                    },
                    secondary: {
                        default: {
                            backgroundColor: Color3.fromHex("#A89A84"),
                        },
                    },
                    success: {
                        default: {
                            backgroundColor: Color3.fromHex("#5B8A6A"),

                        },
                    },
                    info: {
                        default: {
                            backgroundColor: Color3.fromHex("#6F98AE"),

                        },
                    },
                    warning: {
                        default: {
                            backgroundColor: Color3.fromHex("#C3994C"),

                        },
                    },
                    danger: {
                        default: {
                            backgroundColor: Color3.fromHex("#B46861"),

                        },
                    },
                },
                stripe: {
                    enabled: false,
                    image: {
                        image: 86644568183933,
                        tileSize: "16px",
                        transparency: 0.85,
                    },
                    duration: 0.75,
                    direction: 1,
                },
            },
        },
        toast: {
            width: 300,
            fadeDuration: 0.5,
            header: {

            },
            body: {}
        },
        radialMenu: {
            size: 280,
            thickness: "36%",
            iconScale: "lg",
            intents: {
                primary: {
                    default: {
                        textColor: Color3.fromHex("#4A4034"),
                        backgroundColor: Color3.fromHex("#EAE2D4"),
                        backgroundTransparency: 0,
                    },
                    hover: {
                        textColor: Color3.fromHex("#244F4A"),
                        backgroundColor: Color3.fromHex("#DFD5C3"),
                        backgroundTransparency: 0,
                    },
                    focus: {
                        textColor: Color3.fromHex("#FFFFFF"),
                        backgroundColor: Color3.fromHex("#4E8179"),
                        backgroundTransparency: 0,
                    },
                },
            },
            labels: {},
            center: {
                backgroundColor: Color3.fromHex("#FFF9ED"),
                backgroundTransparency: 0,
                iconSize: 48,
                iconColor: Color3.fromHex("#244F4A"),
                gap: 4,
                title: {
                    typography: {
                        weight: Enum.FontWeight.Bold,
                    },
                },
                description: {
                    typography: {
                        weight: Enum.FontWeight.Regular,
                        color: Color3.fromHex("#8A7A61"),
                    },
                },
            },
            animation: {
                duration: 0.15,
            },
        },
        charts: {
            colors: [
                Color3.fromHex("#7A9E7E"), // Sage (Green)
                Color3.fromHex("#A66C5D"), // Clay Rose (Red)
                Color3.fromHex("#B89A5A"), // Sandstone Gold (Amber)
                Color3.fromHex("#6E97A8"), // Dusty Blue (Blue)

                Color3.fromHex("#8A729E"), // Dusty Lavender (Purple)
                Color3.fromHex("#6F9A90"), // Desert Teal (Teal)
                Color3.fromHex("#C97A4A"), // Terracotta (Orange)
                Color3.fromHex("#C58A9A"), // Desert Pink (Pink)
                Color3.fromHex("#8F7B5E"), // Taupe (Slate)
                Color3.fromHex("#8C9B5E"), // Olive (Lime)
            ],
            pie: {
                boxShadow: {
                    shadow: "0px 0px",
                    color: Color3.fromHex("#FFFFFF"),
                    transparency: 1,
                },

                labels: {
                    backgroundColor: Color3.fromHex("#FFF9ED"),
                    backgroundTransparency: 0,
                    borderColor: Color3.fromHex("#D8CDBA"),
                }
            },
            bar: {
                borderColor: Color3.fromHex("#5F5547"),
                axis: {
                    color: Color3.fromHex("#5F5547"),
                },
                xAxis: {
                    tickColor: Color3.fromHex("#786B59"),
                },
                yAxis: {
                    tickColor: Color3.fromHex("#786B59"),
                },
                gridLines: {
                    color: Color3.fromHex("#8F7B5E"),
                },
            },
        }
    },

    icons: {
        "shopping-cart": 112388431913339,
    },

    iconSize: {
        xs: 10,
        sm: 16,
        md: 20,
        lg: 24,
        xl: 30,
    },
});
