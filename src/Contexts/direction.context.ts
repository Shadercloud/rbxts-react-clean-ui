import React from "@rbxts/react";
import { DirectionHelper } from "../Helpers/direction.helper";
import { TextHelper } from "../Helpers/text.helper";
import { CornerName, Direction, HorizontalSide } from "../Interfaces/semantics";

export const DirectionContext = React.createContext<Direction>("ltr");

export interface DirectionValue {
    direction: Direction;
    isRtl: boolean;
    mirrored: boolean;
    layoutDirection: Direction;
    flipSide: (side: HorizontalSide) => HorizontalSide;
    flipHorizontalAlignment: (alignment: Enum.HorizontalAlignment) => Enum.HorizontalAlignment;
    flipTextXAlignment: (alignment: Enum.TextXAlignment) => Enum.TextXAlignment;
    flipAnchorX: (x: number) => number;
    flipAnchorPoint: (anchorPoint: Vector2) => Vector2;
    flipPositionX: (scale: number, offset: number) => [number, number];
    flipPosition: (position: UDim2) => UDim2;
    flipCorner: (corner: CornerName) => CornerName;
    flipStartCorner: (corner: Enum.StartCorner) => Enum.StartCorner;
    flipLayoutOrder: (order: number) => number;
    flipIcon: <N extends string>(name: N) => N;
    flipVerticalScrollBarPosition: (
        position: Enum.VerticalScrollBarPosition | undefined,
    ) => Enum.VerticalScrollBarPosition | undefined;
    getTextDirection: (text: string) => Enum.TextDirection | undefined;
}

const directionValues = new Map<string, DirectionValue>();

function createDirectionValue(direction: Direction, layoutDirection: Direction): DirectionValue {
    return {
        direction,
        isRtl: direction === "rtl",
        mirrored: layoutDirection === "rtl",
        layoutDirection,
        flipSide: (side) => DirectionHelper.flipSide(side, layoutDirection),
        flipHorizontalAlignment: (alignment) => DirectionHelper.flipHorizontalAlignment(alignment, layoutDirection),
        flipTextXAlignment: (alignment) => DirectionHelper.flipTextXAlignment(alignment, layoutDirection),
        flipAnchorX: (x) => DirectionHelper.flipAnchorX(x, layoutDirection),
        flipAnchorPoint: (anchorPoint) => DirectionHelper.flipAnchorPoint(anchorPoint, layoutDirection),
        flipPositionX: (scale, offset) => DirectionHelper.flipPositionX(scale, offset, layoutDirection),
        flipPosition: (position) => DirectionHelper.flipPosition(position, layoutDirection),
        flipCorner: (corner) => DirectionHelper.flipCorner(corner, layoutDirection),
        flipStartCorner: (corner) => DirectionHelper.flipStartCorner(corner, layoutDirection),
        flipLayoutOrder: (order) => DirectionHelper.flipLayoutOrder(order, layoutDirection),
        flipIcon: (name) => DirectionHelper.flipIcon(name, layoutDirection),
        flipVerticalScrollBarPosition: (position) =>
            DirectionHelper.flipVerticalScrollBarPosition(position, layoutDirection),
        getTextDirection: (text) => TextHelper.getTextDirection(text, direction),
    };
}

export function getDirectionValue(direction: Direction, mirror?: boolean): DirectionValue {
    const resolved: Direction = direction === "rtl" ? "rtl" : "ltr";
    const layoutDirection = DirectionHelper.resolveLayoutDirection(resolved, mirror);
    const key = `${resolved}:${layoutDirection}`;
    const existing = directionValues.get(key);

    if (existing !== undefined) {
        return existing;
    }

    const created = createDirectionValue(resolved, layoutDirection);

    directionValues.set(key, created);

    return created;
}

export function useDirection(mirror?: boolean): DirectionValue {
    const direction = React.useContext(DirectionContext);

    return getDirectionValue(direction, mirror);
}
