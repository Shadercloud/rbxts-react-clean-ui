import React from "@rbxts/react";
import ReactRoblox from "@rbxts/react-roblox";
import {
    CleanThemeContext,
    OverlayContext,
    useUiScale,
} from "../../Contexts";
import { TextWrapDefaultContext } from "../../Contexts/textwrap.context";
import { DirectionValue, useDirection } from "../../Contexts/direction.context";
import { ColorHelper, CssHelper, SizeHelper, SpacingHelper, TextHelper, TypographyHelper, toDesignPixels } from "../../Helpers";
import {
    CssBackgroundGradient,
    CssSize,
    MirrorElementProps,
    ScalableElementProps,
    ScaleSize,
    SizeElementProps,
    SpacedElementProps,
} from "../../Interfaces";
import { CssBackgroundImage, ThemeTemplate } from "../../Theme";
import { Corners, Gradient, Padding } from "../Decorator";
import { Container, FieldsetContext, FlexItem, HStack, Scroller, VStack } from "../Layout";
import { OverlayScaleFrame } from "../Layout/UiScaleRoot.frame";
import { Text } from "../Typography";
import { Icon } from "../Surface";
import { Input } from "./Input";
import { FieldBoxShadow, FieldInnerShadow, resolveFieldState, resolveFieldStateStyle } from "./Input.field";

export interface SelectProps
    extends ScalableElementProps,
    SpacedElementProps,
    MirrorElementProps,
    Pick<SizeElementProps, "width">,
    React.InstanceProps<ImageLabel> {
    selected?: number;
    'max-height'?: CssSize;
    backgroundImage?: CssBackgroundImage;
    backgroundGradient?: CssBackgroundGradient;
    onChange?: (selected: number, value?: string) => void;
    name?: string;
    searchable?: boolean;
    searchPlaceholder?: string;
    disabled?: boolean;
}


interface SelectContextValue {
    selected: number;
    open: boolean;
    dropdownSize: UDim2;
    dropdownPosition: UDim2;
    buttonRef: React.RefObject<ImageButton>;
    dir: DirectionValue;
    mirror?: boolean;
    setSelected: (selected: number, value?: string) => void;
    openDropdown: (size: UDim2, position: UDim2) => void;
    closeDropdown: () => void;
    toggleOpen: () => void;
}

const SelectContext =
    React.createContext<SelectContextValue | undefined>(
        undefined,
    );

interface SelectOptionProps {
    text?: string;
    children?: React.ReactNode;
    Event?: React.InstanceEvent<ImageButton>;
    index?: number;
    value?: string;
    BackgroundColor3?: Color3;
}

function SelectOption(props: SelectOptionProps) {
    const theme = React.useContext(CleanThemeContext);
    const [hover, setHover] = React.useState(false);
    const context = React.useContext(SelectContext);

    assert(
        context !== undefined,
        "Select.Option must be used inside a Select",
    );

    assert(props.index !== undefined, "Select.Option must be a direct child of Select or Select.OptGroup",);

    const state = context.selected === props.index ? "focus" : hover ? "hover" : "default";

    return (
        <imagebutton
            key="Option"
            Event={{
                ...props.Event,

                MouseEnter: (button, x, y) => {
                    setHover(true);

                    props.Event?.MouseEnter?.(button, x, y);
                },

                MouseLeave: (button, x, y) => {
                    setHover(false);

                    props.Event?.MouseLeave?.(button, x, y);
                },
                Activated: () => {
                    context.setSelected(props.index!, props.value);
                    context.closeDropdown();
                },

            }}

            Size={new UDim2(1, 0, 0, 0)}
            AutomaticSize={Enum.AutomaticSize.Y}
            BackgroundTransparency={0}
            BorderSizePixel={0}
            BackgroundColor3={state === "default" && props.BackgroundColor3 !== undefined
                ? props.BackgroundColor3
                : ColorHelper.getIntentColors(
                    theme,
                    "primary",
                    state,
                    theme.components.select.intents,
                ).backgroundColor}
            AutoButtonColor={false}
        >
            <Padding {...props} mirror={context.mirror} />
            {props.text !== undefined && props.children === undefined && <Text name="OptionText" text={props.text} mirror={context.mirror} AnchorPoint={context.dir.mirrored ? new Vector2(1, 0) : undefined} Position={context.dir.mirrored ? UDim2.fromScale(1, 0) : undefined} TextColor3={ColorHelper.getIntentColors(
                theme,
                "primary",
                state,
                theme.components.select.intents,
            ).textColor} />}
            {props.children}
        </imagebutton>

    );
}

interface SelectOptGroupProps {
    label: string;
    children?: React.ReactNode;
}

function SelectOptGroup(_props: SelectOptGroupProps) {
    return undefined;
}

interface ParsedOption {
    index: number;
    element: React.ReactElement<SelectOptionProps>;
    text?: string;
}

interface ParsedGroup {
    key: string;
    label: string;
    options: ParsedOption[];
}

type ParsedSection =
    | { kind: "option"; option: ParsedOption }
    | { kind: "group"; group: ParsedGroup }
    | { kind: "node"; key: string; node: React.ReactNode };

interface ParsedSelectChildren {
    sections: ParsedSection[];
    flatOptions: ParsedOption[];
}

function parseSelectChildren(children: React.ReactNode): ParsedSelectChildren {
    const sections = new Array<ParsedSection>();
    const flatOptions = new Array<ParsedOption>();

    let index = 0;
    let nodeCount = 0;
    let groupCount = 0;

    const collectGroupOptions = (node: React.ReactNode, options: ParsedOption[]) => {
        React.Children.forEach(node, (groupChild) => {
            if (React.isValidElement(groupChild) && groupChild.type === React.Fragment) {
                collectGroupOptions((groupChild.props as { children?: React.ReactNode }).children, options);
                return;
            }

            if (!React.isValidElement<SelectOptionProps>(groupChild) || groupChild.type !== SelectOption) {
                return;
            }

            const option: ParsedOption = { index: index++, element: groupChild, text: groupChild.props.text };
            options.push(option);
            flatOptions.push(option);
        });
    };

    const visit = (child: React.ReactNode) => {
        if (React.isValidElement(child) && child.type === React.Fragment) {
            React.Children.forEach((child.props as { children?: React.ReactNode }).children, visit);
            return;
        }

        if (React.isValidElement<SelectOptionProps>(child) && child.type === SelectOption) {
            const option: ParsedOption = { index: index++, element: child, text: child.props.text };
            sections.push({ kind: "option", option });
            flatOptions.push(option);
            return;
        }

        if (React.isValidElement<SelectOptGroupProps>(child) && child.type === SelectOptGroup) {
            const options = new Array<ParsedOption>();

            collectGroupOptions(child.props.children, options);

            sections.push({ kind: "group", group: { key: `group-${groupCount++}`, label: child.props.label, options } });
            return;
        }

        sections.push({ kind: "node", key: `node-${nodeCount++}`, node: child });
    };

    React.Children.forEach(children, visit);

    return { sections, flatOptions };
}

function optionMatchesQuery(option: ParsedOption, normalizedQuery: string): boolean {
    if (normalizedQuery === "") return true;
    if (option.text === undefined) return true;

    return TextHelper.lowercase(option.text).find(normalizedQuery, 1, true)[0] !== undefined;
}

interface SelectSearchInputProps {
    value: string;
    onChange: (value: string) => void;
    placeholder?: string;
    scale?: ScaleSize;
    mirror?: boolean;
}

function SelectSearchInput(props: SelectSearchInputProps) {
    const theme = React.useContext(CleanThemeContext);

    return (
        <frame key="SearchInput" Size={UDim2.fromScale(1, 0)} AutomaticSize={Enum.AutomaticSize.Y} BackgroundTransparency={1} BorderSizePixel={0}>
            <Padding resolvedPadding={SpacingHelper.GetResolvedPadding(theme, {}, theme.components.select.search.spacing, theme.components.select.search.padding)} mirror={props.mirror} />
            <Input
                icon="search"
                controlled
                value={props.value}
                onChange={props.onChange}
                placeholder={props.placeholder ?? "Search"}
                scale={props.scale}
                mirror={props.mirror}
            />
        </frame>
    );
}

interface SelectGroupHeaderProps {
    label: string;
    scale?: ScaleSize;
    dir: DirectionValue;
    mirror?: boolean;
}

function SelectGroupHeader(props: SelectGroupHeaderProps) {
    const theme = React.useContext(CleanThemeContext);

    const typography = TypographyHelper.getTypography(
        theme,
        props.scale,
        theme.components.select.optGroup.typography,
    );

    return (
        <frame
            key="OptGroupHeader"
            Size={UDim2.fromScale(1, 0)}
            AutomaticSize={Enum.AutomaticSize.Y}
            BackgroundColor3={theme.components.select.optGroup.backgroundColor}
            BackgroundTransparency={theme.components.select.optGroup.backgroundTransparency ?? 1}
            BorderSizePixel={0}
        >
            <Padding resolvedPadding={SpacingHelper.GetResolvedPadding(theme, {}, theme.components.select.optGroup.spacing, theme.components.select.optGroup.padding)} mirror={props.mirror} />
            <Text name="OptGroupLabel" text={props.label} mirror={props.mirror} AnchorPoint={props.dir.mirrored ? new Vector2(1, 0) : undefined} Position={props.dir.mirrored ? UDim2.fromScale(1, 0) : undefined} TextColor3={theme.components.select.optGroup.textColor} typography={typography} />
        </frame>
    );
}

interface SelectCaretCapProps {
    caret: NonNullable<ThemeTemplate["components"]["select"]["caret"]>;
    color: Color3;
    inset: number;
    dir: DirectionValue;
    mirror?: boolean;
    LayoutOrder?: number;
}

function SelectCaretCap(props: SelectCaretCapProps) {
    const theme = React.useContext(CleanThemeContext);

    const caret = props.caret;
    const size = caret.size !== undefined ? SizeHelper.toUDim(caret.size).Offset : theme.iconSize[theme.default.scale] ?? 0;
    const margin = caret.margin !== undefined ? CssHelper.parseCssQuad(caret.margin) : SpacingHelper.ResolveNumberPadding(0);
    const borderThickness = caret.borderThickness ?? 0;
    const filled = caret.backgroundColor !== undefined || caret.backgroundGradient !== undefined;

    return (
        <frame
            key="SelectCaretCap"
            LayoutOrder={props.LayoutOrder}
            Size={UDim2.fromOffset(math.max(0, size + margin.left + margin.right), math.max(0, size + margin.top + margin.bottom - props.inset))}
            BackgroundTransparency={1}
            BorderSizePixel={0}
        >
            <uiflexitem key="SelectCaretCapFlex" ItemLineAlignment={Enum.ItemLineAlignment?.Center} />
            <frame
                key="Cap"
                AnchorPoint={props.dir.flipAnchorPoint(new Vector2(0, 0.5))}
                Position={props.dir.flipPosition(new UDim2(0, margin.left, 0.5, (margin.top - margin.bottom) / 2))}
                Size={UDim2.fromOffset(size, size)}
                BackgroundColor3={caret.backgroundColor ?? new Color3(1, 1, 1)}
                BackgroundTransparency={caret.backgroundTransparency ?? (filled ? 0 : 1)}
                BorderSizePixel={0}
            >
                {borderThickness > 0 && (
                    <uistroke key="Stroke" Thickness={borderThickness} BorderStrokePosition={Enum.BorderStrokePosition.Inner} Color={caret.borderColor} />
                )}
                <Corners radius={caret.cornerRadius} />
                <Gradient value={caret.backgroundGradient} />
                <Icon name="SelectCaret" icon="caret-down" color={props.color} AnchorPoint={new Vector2(0.5, 0.5)} Position={UDim2.fromScale(0.5, 0.5)} mirror={props.mirror} />
            </frame>
        </frame>
    );
}

type SelectComponent = React.ForwardRefExoticComponent<
    SelectProps & React.RefAttributes<ImageLabel>
> & {
    Option: typeof SelectOption;
    OptGroup: typeof SelectOptGroup;
};


const Select = React.forwardRef<ImageLabel, SelectProps>((props, ref) => {
    const theme = React.useContext(CleanThemeContext);
    const overlay = React.useContext(OverlayContext);
    const fieldset = React.useContext(FieldsetContext);
    const disabled = props.disabled === true || fieldset?.disabled === true;
    const uiScale = useUiScale();
    const dir = useDirection(props.mirror);

    const [selected, setSelected] = React.useState(props.selected ?? 0);
    const [open, setOpen] = React.useState(false);
    const [dropdownSize, setDropdownSize] = React.useState(
        UDim2.fromOffset(0, 0),
    );
    const [dropdownPosition, setDropdownPosition] = React.useState(
        UDim2.fromOffset(0, 0),
    );
    const [contentHeight, setContentHeight] = React.useState(0);
    const [query, setQuery] = React.useState("");
    const [hovered, setHovered] = React.useState(false);

    const selectTheme = theme.components.select;
    const stateStyle = resolveFieldStateStyle(selectTheme.states, resolveFieldState(disabled, open, hovered));
    const borderThickness = stateStyle.borderThickness ?? selectTheme.borderThickness;
    const dropDownGap = selectTheme.dropDown?.gap ?? 0;

    const buttonRef = React.useRef<ImageButton>();

    const context = React.useMemo<SelectContextValue>(() => ({
        selected,
        open,
        dropdownSize,
        dropdownPosition,
        buttonRef,
        dir,
        mirror: props.mirror,

        setSelected: (index, value) => {
            props.onChange?.(index, value);
            setSelected(index);
        },

        openDropdown: (size, position) => {
            setDropdownPosition(position);
            setDropdownSize(size);
            setOpen(true);
        },

        closeDropdown: () => {
            setOpen(false);
        },

        toggleOpen: () => {
            setOpen(current => !current);
        },
    }), [
        props.onChange,
        selected,
        open,
        dropdownSize,
        dropdownPosition,
        dir,
        props.mirror,
    ]);

    const typography = TypographyHelper.getTypography(
        theme,
        props.scale,
        theme.components.select.typography,
    );

    const { sections, flatOptions } = React.useMemo(() => parseSelectChildren(props.children), [props.children]);

    const selectedOption = flatOptions[selected]?.element ?? flatOptions[0]?.element;

    React.useEffect(() => {
        if (!open) setQuery("");
    }, [open]);

    const normalizedQuery = props.searchable ? TextHelper.lowercase(query) : "";

    const renderOption = (option: ParsedOption) =>
        React.cloneElement(option.element, { index: option.index, key: `option-${option.index}` });

    const renderSections = () => sections.map((section) => {
        if (section.kind === "node") {
            return section.node;
        }

        if (section.kind === "option") {
            if (props.searchable && !optionMatchesQuery(section.option, normalizedQuery)) {
                return undefined;
            }

            return renderOption(section.option);
        }

        if (section.group.options.size() === 0) {
            return undefined;
        }

        const visibleOptions = props.searchable
            ? section.group.options.filter((option) => optionMatchesQuery(option, normalizedQuery))
            : section.group.options;

        if (props.searchable && query !== "" && visibleOptions.size() === 0) {
            return undefined;
        }

        return (
            <React.Fragment key={section.group.key}>
                <SelectGroupHeader label={section.group.label} scale={props.scale} dir={dir} mirror={props.mirror} />
                {visibleOptions.map(renderOption)}
            </React.Fragment>
        );
    });

    const hasVisibleOptions = !props.searchable || query === "" || flatOptions.some((option) => optionMatchesQuery(option, normalizedQuery));

    const dropdownHeight = math.min(
        toDesignPixels(contentHeight, uiScale),
        props["max-height"] !== undefined
            ? SizeHelper.toUDim(props["max-height"]).Offset
            : theme.components.select.maxDropDownHeight,
    );

    const activateSelect = React.useCallback(() => {
        const button = buttonRef.current;
        const overlayInstance = overlay.overlay;

        if (!button || !overlayInstance || disabled) {
            return;
        }

        if (open) {
            setOpen(false);
            return;
        }

        const localPosition = toDesignPixels(
            button.AbsolutePosition.sub(overlayInstance.AbsolutePosition),
            uiScale,
        );
        const buttonSize = toDesignPixels(button.AbsoluteSize, uiScale);

        setDropdownPosition(UDim2.fromOffset(
            localPosition.X,
            localPosition.Y,
        ));

        setDropdownSize(UDim2.fromOffset(
            buttonSize.X,
            buttonSize.Y,
        ));

        setOpen(true);
    }, [open, overlay.overlay, disabled, uiScale]);

    React.useEffect(() => {
        if (disabled) setOpen(false);
    }, [disabled]);

    React.useEffect(() => {
        const labelActivated = fieldset?.labelActivated;

        if (!labelActivated) {
            return;
        }

        const connection = labelActivated.Event.Connect(activateSelect);
        return () => connection.Disconnect();
    }, [fieldset?.labelActivated, activateSelect]);

    const themeBackgroundTransparency = stateStyle.backgroundTransparency ?? selectTheme.backgroundTransparency ?? 1;
    const caretColor = selectTheme.caret?.iconColor ?? selectTheme.iconColor ?? theme.colors.intents.primary.default.textColor;
    const fieldPadding = SpacingHelper.GetResolvedPadding(theme, props);
    const capInset = fieldPadding.top + fieldPadding.bottom - 2 * selectTheme.borderThickness;

    if (open && overlay.overlay === undefined) {
        warn(
            "You have used a Select component without using the Overlay Provider",
        );
    }

    return (
        <Container
            name={props.name ?? "Select"}
            ref={ref}
            {...props}
            Size={props.width !== undefined ? undefined : UDim2.fromScale(1, 0)}
            AutomaticSize={Enum.AutomaticSize.Y}
            BackgroundColor3={props.BackgroundColor3 ?? stateStyle.backgroundColor ?? selectTheme.backgroundColor}
            BackgroundTransparency={props.BackgroundTransparency ?? themeBackgroundTransparency}
            backgroundImage={props.backgroundImage ?? theme.components.select.backgroundImage}
        >
            {themeBackgroundTransparency < 1 && <Corners radius={theme.components.select.cornerRadius} />}
            <Gradient value={props.backgroundGradient ?? stateStyle.backgroundGradient ?? selectTheme.backgroundGradient} />
            <FieldBoxShadow value={selectTheme.boxShadow} mirror={props.mirror} />
            {selectTheme.innerShadow !== undefined && (
                <FieldInnerShadow value={selectTheme.innerShadow} cornerRadius={selectTheme.cornerRadius} inset={borderThickness} />
            )}
            <SelectContext.Provider value={context}>
                <imagebutton
                    key="SelectButton"
                    ref={buttonRef}
                    Size={UDim2.fromScale(1, 0)}
                    AutomaticSize={Enum.AutomaticSize.Y}
                    BackgroundTransparency={1}
                    BorderSizePixel={0}
                    ZIndex={selectTheme.innerShadow !== undefined ? 2 : undefined}
                    Event={{
                        Activated: activateSelect,
                        MouseEnter: () => setHovered(true),
                        MouseLeave: () => setHovered(false),
                    }}
                >
                    <uistroke key="Stroke" Thickness={borderThickness} BorderStrokePosition={Enum.BorderStrokePosition.Inner} Color={stateStyle.borderColor ?? selectTheme.borderColor} />

                    <Corners radius={theme.components.select.cornerRadius} />

                    <Padding {...props} />
                    <HStack Wraps={false} mirror={props.mirror}>
                        <FlexItem
                            mode="Fill"
                            mirror={props.mirror}
                            Size={UDim2.fromScale(0, 0)}
                            AutomaticSize={Enum.AutomaticSize.Y}
                            ItemLineAlignment={Enum.ItemLineAlignment?.Center}
                        >
                            <Text
                                name="SelectedText"
                                text={selectedOption?.props.text ?? "No Options"}
                                typography={typography}
                                TextColor3={theme.components.select.textColor}
                                Size={UDim2.fromScale(1, 0)}
                                AutomaticSize={Enum.AutomaticSize.Y}
                                TextWrapped={false}
                                TextTruncate={Enum.TextTruncate.AtEnd}
                                mirror={props.mirror}
                            />
                        </FlexItem>
                        {selectTheme.caret === undefined
                            ? <Icon name="SelectCaret" icon="caret-down" color={caretColor} LayoutOrder={dir.mirrored ? -1 : undefined} mirror={props.mirror} />
                            : <SelectCaretCap caret={selectTheme.caret} color={caretColor} inset={capInset} dir={dir} mirror={props.mirror} LayoutOrder={dir.mirrored ? -1 : undefined} />}
                    </HStack>

                    {open &&
                        overlay.overlay !== undefined &&
                        ReactRoblox.createPortal(
                            <TextWrapDefaultContext.Provider value={true}>
                                <OverlayScaleFrame>
                                    <frame
                                        key="SelectDropdown"
                                        BackgroundTransparency={0}
                                        BorderSizePixel={0}
                                        BackgroundColor3={
                                            theme.components.select.dropDownBackgroundColor
                                        }
                                        AnchorPoint={Vector2.zero}
                                        Position={dropdownPosition.add(new UDim2(0, 0, 0, dropdownSize.Y.Offset + dropDownGap))}
                                        Size={UDim2.fromOffset(dropdownSize.X.Offset, 0)}
                                        AutomaticSize={Enum.AutomaticSize.Y}
                                        ClipsDescendants={true}
                                    >
                                        <uistroke key="Stroke" Thickness={selectTheme.dropDown?.borderThickness ?? selectTheme.borderThickness} BorderStrokePosition={Enum.BorderStrokePosition.Outer} Color={selectTheme.dropDown?.borderColor ?? selectTheme.borderColor} />

                                        <Corners radius={selectTheme.dropDown?.cornerRadius ?? selectTheme.cornerRadius} />
                                        <FieldBoxShadow value={selectTheme.dropDown?.boxShadow} mirror={props.mirror} />

                                        <VStack spacing="None" mirror={props.mirror}>
                                            {props.searchable && (
                                                <SelectSearchInput
                                                    value={query}
                                                    onChange={setQuery}
                                                    placeholder={props.searchPlaceholder}
                                                    scale={props.scale}
                                                    mirror={props.mirror}
                                                />
                                            )}
                                            <Scroller Size={new UDim2(1, 0, 0, dropdownHeight)} spacing="None" mirror={props.mirror}>
                                                <VStack
                                                    spacing="None"
                                                    mirror={props.mirror}
                                                    Change={{
                                                        AbsoluteContentSize: (layout) => {
                                                            setContentHeight(layout.AbsoluteContentSize.Y);
                                                        },
                                                    }}>
                                                    {hasVisibleOptions
                                                        ? renderSections()
                                                        : <Text name="NoResultsText" text="No Results" typography={typography} mirror={props.mirror} AnchorPoint={dir.mirrored ? new Vector2(1, 0) : undefined} Position={dir.mirrored ? UDim2.fromScale(1, 0) : undefined} />}
                                                </VStack>
                                            </Scroller>
                                        </VStack>
                                    </frame>
                                </OverlayScaleFrame>
                            </TextWrapDefaultContext.Provider>,
                            overlay.overlay,
                        )}
                </imagebutton>
            </SelectContext.Provider>
        </Container>
    );
}) as SelectComponent;

Select.Option = SelectOption;
Select.OptGroup = SelectOptGroup;
export { Select }
