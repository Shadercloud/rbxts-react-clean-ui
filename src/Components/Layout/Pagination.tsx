import React from "@rbxts/react";
import { CleanThemeContext } from "../../Contexts";
import { useDirection } from "../../Contexts/direction.context";
import { ColorHelper, CssHelper, SpacingHelper, TypographyHelper } from "../../Helpers";
import { MirrorElementProps, PaddingProps } from "../../Interfaces";
import { BoxShadow, Corners, Padding } from "../Decorator";
import { HoverButton, HoverButtonContext } from "../Input/HoverButton";
import { Icon } from "../Surface/Icon";
import { Text } from "../Typography";
import { Container } from "./Container";
import { HStack } from "./HStack";

type PaginationItemValue = number | "ellipsis";

function computePaginationItems(page: number, totalPages: number, siblingCount: number): PaginationItemValue[] {
    const pageCount = math.max(0, math.floor(totalPages));
    if (pageCount === 0) return [];

    const currentPage = math.clamp(math.floor(page), 1, pageCount);
    const siblings = math.max(0, math.floor(siblingCount));
    const visiblePageCount = siblings * 2 + 5;

    if (pageCount <= visiblePageCount) {
        const allPages: PaginationItemValue[] = [];
        for (let value = 1; value <= pageCount; value++) allPages.push(value);
        return allPages;
    }

    const leftSiblingIndex = math.max(currentPage - siblings, 1);
    const rightSiblingIndex = math.min(currentPage + siblings, pageCount);
    const showLeftEllipsis = leftSiblingIndex > 2;
    const showRightEllipsis = rightSiblingIndex < pageCount - 1;

    if (!showLeftEllipsis && showRightEllipsis) {
        const leftItemCount = siblings * 2 + 3;
        const items: PaginationItemValue[] = [];
        for (let value = 1; value <= leftItemCount; value++) items.push(value);
        items.push("ellipsis");
        items.push(pageCount);
        return items;
    }

    if (showLeftEllipsis && !showRightEllipsis) {
        const rightItemCount = siblings * 2 + 3;
        const items: PaginationItemValue[] = [1, "ellipsis"];
        for (let value = pageCount - rightItemCount + 1; value <= pageCount; value++) items.push(value);
        return items;
    }

    const items: PaginationItemValue[] = [1, "ellipsis"];
    for (let value = leftSiblingIndex; value <= rightSiblingIndex; value++) items.push(value);
    items.push("ellipsis");
    items.push(pageCount);
    return items;
}

interface PaginationContextValue {
    page: number;
    totalPages: number | undefined;
    items: PaginationItemValue[];
    setPage: (page: number) => void;
    canGoPrev: boolean;
    canGoNext: boolean;
    mirror?: boolean;
}

const PaginationContext = React.createContext<PaginationContextValue | undefined>(undefined);

function usePagination() {
    const context = React.useContext(PaginationContext);
    if (context === undefined) error("Pagination subparts must be rendered inside Pagination");
    return context;
}

interface PaginationItemVisualProps extends PaddingProps {
    text?: string;
    icon?: "chevron-left" | "chevron-right";
    disabled?: boolean;
}

function PaginationItemVisual(props: PaginationItemVisualProps) {
    const theme = React.useContext(CleanThemeContext);
    const hover = React.useContext(HoverButtonContext);
    const { mirror } = usePagination();
    const colors = ColorHelper.getIntentColors(
        theme,
        "primary",
        props.disabled ? "disabled" : hover?.isSelected ? "focus" : hover?.hover ? "hover" : "default",
        theme.components.pagination.item.intents,
    );
    const borderThickness = theme.components.pagination.item.borderThickness;

    return (
        <>
            {borderThickness > 0 && (
                <uistroke
                    key="Stroke"
                    ApplyStrokeMode={Enum.ApplyStrokeMode.Border}
                    Thickness={borderThickness}
                    Color={colors.borderColor}
                />
            )}
            <Corners radius={theme.components.pagination.item.cornerRadius} />
            <Padding
                resolvedPadding={SpacingHelper.GetResolvedPadding(
                    theme,
                    props,
                    theme.components.pagination.item.spacing,
                    theme.components.pagination.item.padding,
                )}
                mirror={mirror}
            />
            <BoxShadow value={colors.boxShadow ?? theme.components.pagination.item.boxShadow} mirror={mirror} />
            {props.text !== undefined ? (
                <Text
                    name="PaginationItemText"
                    text={props.text}
                    TextColor3={colors.textColor}
                    typography={TypographyHelper.getTypography(
                        theme,
                        undefined,
                        colors.typography ?? theme.components.pagination.item.typography,
                    )}
                    mirror={mirror}
                />
            ) : (
                <Container name="PaginationIconContainer" mirror={mirror}>
                    <Icon name="PaginationIcon" icon={props.icon} color={colors.textColor} mirror={mirror} />
                </Container>
            )}
        </>
    );
}

function getButtonState(theme: React.ContextType<typeof CleanThemeContext>) {
    const itemTheme = theme.components.pagination.item;
    const defaultColors = ColorHelper.getIntentColors(theme, "primary", "default", itemTheme.intents);
    const hoverColors = ColorHelper.getIntentColors(theme, "primary", "hover", itemTheme.intents);
    const focusColors = ColorHelper.getIntentColors(theme, "primary", "focus", itemTheme.intents);
    const disabledColors = ColorHelper.getIntentColors(theme, "primary", "disabled", itemTheme.intents);

    return {
        defaultColors,
        hoverColors,
        focusColors,
        disabledColors,
        defaultImage: CssHelper.resolveBackgroundImage(defaultColors.backgroundImage),
        hoverImage: CssHelper.resolveBackgroundImage(hoverColors.backgroundImage),
        focusImage: CssHelper.resolveBackgroundImage(focusColors.backgroundImage),
    };
}

function PaginationButton(props: {
    selected?: boolean;
    disabled?: boolean;
    name: string;
    layoutOrder?: number;
    onActivate: () => void;
    children: React.ReactNode;
}) {
    const theme = React.useContext(CleanThemeContext);
    const state = getButtonState(theme);

    return (
        <HoverButton
            name={props.name}
            isSelected={props.selected}
            default={{
                Active: !props.disabled,
                Selectable: !props.disabled,
                LayoutOrder: props.layoutOrder,
                Size: UDim2.fromScale(0, 0),
                AutomaticSize: Enum.AutomaticSize.XY,
                BackgroundColor3: props.disabled
                    ? state.disabledColors.backgroundColor
                    : state.defaultColors.backgroundColor,
                BackgroundTransparency: props.disabled
                    ? state.disabledColors.backgroundTransparency
                    : state.defaultColors.backgroundTransparency,
                BorderSizePixel: 0,
                AutoButtonColor: false,
                Image: state.defaultImage.Image,
                ImageColor3: state.defaultImage.ImageColor3,
                ImageTransparency: props.disabled ? 0.7 : state.defaultImage.ImageTransparency,
                ScaleType: state.defaultImage.ScaleType,
                SliceCenter: state.defaultImage.SliceCenter,
                SliceScale: state.defaultImage.SliceScale,
                TileSize: state.defaultImage.TileSize,
                Event: {
                    Activated: () => {
                        if (!props.disabled) props.onActivate();
                    },
                },
            }}
            hover={
                props.disabled
                    ? undefined
                    : {
                          BackgroundColor3: state.hoverColors.backgroundColor,
                          BackgroundTransparency: state.hoverColors.backgroundTransparency,
                          Image: state.hoverImage.Image,
                          ImageColor3: state.hoverImage.ImageColor3,
                          ImageTransparency: state.hoverImage.ImageTransparency,
                          ScaleType: state.hoverImage.ScaleType,
                          SliceCenter: state.hoverImage.SliceCenter,
                          SliceScale: state.hoverImage.SliceScale,
                          TileSize: state.hoverImage.TileSize,
                      }
            }
            focus={{
                BackgroundColor3: state.focusColors.backgroundColor,
                BackgroundTransparency: state.focusColors.backgroundTransparency,
                Image: state.focusImage.Image,
                ImageColor3: state.focusImage.ImageColor3,
                ImageTransparency: state.focusImage.ImageTransparency,
                ScaleType: state.focusImage.ScaleType,
                SliceCenter: state.focusImage.SliceCenter,
                SliceScale: state.focusImage.SliceScale,
                TileSize: state.focusImage.TileSize,
            }}
        >
            {props.children}
        </HoverButton>
    );
}

export interface PaginationItemProps extends PaddingProps {
    value: number;
    layoutOrder?: number;
}

function PaginationItem(props: PaginationItemProps) {
    const { page, setPage } = usePagination();
    return (
        <PaginationButton
            name={`PaginationItem-${props.value}`}
            selected={page === props.value}
            layoutOrder={props.layoutOrder}
            onActivate={() => setPage(props.value)}
        >
            <PaginationItemVisual {...props} text={`${props.value}`} />
        </PaginationButton>
    );
}

export interface PaginationStepProps {
    LayoutOrder?: number;
}

function PaginationPrev(props: PaginationStepProps) {
    const { page, setPage, canGoPrev } = usePagination();
    return (
        <PaginationButton name="PaginationPrev" disabled={!canGoPrev} layoutOrder={props.LayoutOrder} onActivate={() => setPage(page - 1)}>
            <PaginationItemVisual icon="chevron-left" disabled={!canGoPrev} />
        </PaginationButton>
    );
}

function PaginationNext(props: PaginationStepProps) {
    const { page, setPage, canGoNext } = usePagination();
    return (
        <PaginationButton name="PaginationNext" disabled={!canGoNext} layoutOrder={props.LayoutOrder} onActivate={() => setPage(page + 1)}>
            <PaginationItemVisual icon="chevron-right" disabled={!canGoNext} />
        </PaginationButton>
    );
}

function PaginationEllipsis(props: { layoutOrder?: number }) {
    const theme = React.useContext(CleanThemeContext);
    const { mirror } = usePagination();
    return (
        <Text
            name="PaginationEllipsis"
            text="…"
            LayoutOrder={props.layoutOrder}
            typography={TypographyHelper.getTypography(theme, undefined, theme.components.pagination.item.typography)}
            mirror={mirror}
        />
    );
}

export interface PaginationListProps {
    children?: React.ReactNode;
    LayoutOrder?: number;
}

function PaginationList(props: PaginationListProps) {
    const { items, mirror } = usePagination();
    const dir = useDirection(mirror);
    return (
        <Container name="PaginationList" LayoutOrder={props.LayoutOrder} mirror={mirror}>
            <HStack Wraps={false} valign="Center" mirror={mirror}>
                {props.children ??
                    items.map((item, index) =>
                        item === "ellipsis" ? (
                            <PaginationEllipsis key={`ellipsis-${index}`} layoutOrder={dir.flipLayoutOrder(index)} />
                        ) : (
                            <PaginationItem key={item} value={item} layoutOrder={dir.flipLayoutOrder(index)} />
                        ),
                    )}
            </HStack>
        </Container>
    );
}

function PaginationDefaultLayout() {
    const theme = React.useContext(CleanThemeContext);
    const { totalPages, mirror } = usePagination();
    const paginationTheme = theme.components.pagination;
    return (
        <HStack
            Wraps={false}
            valign="Center"
            spacing="None"
            Padding={new UDim(0, SpacingHelper.GetPadding(theme, undefined, paginationTheme.spacing))}
            mirror={mirror}
        >
            <PaginationPrev />
            {totalPages !== undefined && <PaginationList />}
            <PaginationNext />
        </HStack>
    );
}

export interface PaginationProps extends MirrorElementProps {
    page: number;
    totalPages?: number;
    hasNextPage?: boolean;
    siblingCount?: number;
    onPageChange: (page: number) => void;
    children?: React.ReactNode;
}

type PaginationComponent = React.ForwardRefExoticComponent<PaginationProps & React.RefAttributes<Frame>> & {
    Prev: typeof PaginationPrev;
    Next: typeof PaginationNext;
    Item: typeof PaginationItem;
    Ellipsis: typeof PaginationEllipsis;
    List: typeof PaginationList;
};

const Pagination = React.forwardRef<Frame, PaginationProps>((props, _ref) => {
    const theme = React.useContext(CleanThemeContext);
    const unbounded = props.totalPages === undefined;
    const pageCount = props.totalPages === undefined ? 0 : math.max(0, math.floor(props.totalPages));
    const currentPage = unbounded
        ? math.max(1, math.floor(props.page))
        : pageCount === 0
          ? 0
          : math.clamp(math.floor(props.page), 1, pageCount);
    const siblingCount = math.max(0, math.floor(props.siblingCount ?? 1));
    const items = React.useMemo(
        () => computePaginationItems(currentPage, pageCount, siblingCount),
        [currentPage, pageCount, siblingCount],
    );
    const canGoNext = unbounded ? props.hasNextPage === true : currentPage < pageCount;
    const setPage = (page: number) => {
        if (unbounded) {
            props.onPageChange(math.max(1, math.floor(page)));
            return;
        }
        if (pageCount === 0) return;
        props.onPageChange(math.clamp(math.floor(page), 1, pageCount));
    };
    const contextValue = React.useMemo<PaginationContextValue>(
        () => ({
            page: currentPage,
            totalPages: unbounded ? undefined : pageCount,
            items,
            setPage,
            canGoPrev: currentPage > 1,
            canGoNext,
            mirror: props.mirror,
        }),
        [currentPage, pageCount, unbounded, canGoNext, items, props.onPageChange, props.mirror],
    );
    const paginationTheme = theme.components.pagination;

    return (
        <PaginationContext.Provider value={contextValue}>
            <Container
                name="Pagination"
                BackgroundColor3={paginationTheme.backgroundColor}
                BackgroundTransparency={paginationTheme.backgroundTransparency}
                BorderSizePixel={0}
                mirror={props.mirror}
            >
                <uistroke
                    key="PaginationBorder"
                    Thickness={paginationTheme.borderThickness}
                    BorderStrokePosition={Enum.BorderStrokePosition.Inner}
                    Color={paginationTheme.borderColor}
                />
                <Corners radius={paginationTheme.cornerRadius} />
                <Padding
                    resolvedPadding={SpacingHelper.GetResolvedPadding(
                        theme,
                        {},
                        paginationTheme.spacing,
                        paginationTheme.padding,
                    )}
                    mirror={props.mirror}
                />
                {props.children !== undefined ? props.children : <PaginationDefaultLayout />}
            </Container>
        </PaginationContext.Provider>
    );
}) as PaginationComponent;

Pagination.Prev = PaginationPrev;
Pagination.Next = PaginationNext;
Pagination.Item = PaginationItem;
Pagination.Ellipsis = PaginationEllipsis;
Pagination.List = PaginationList;

export { Pagination };
