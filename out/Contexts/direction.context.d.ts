import React from "@rbxts/react";
import { CornerName, Direction, HorizontalSide } from "../Interfaces/semantics";
export declare const DirectionContext: React.Context<Direction>;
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
    flipVerticalScrollBarPosition: (position: Enum.VerticalScrollBarPosition | undefined) => Enum.VerticalScrollBarPosition | undefined;
    getTextDirection: (text: string) => Enum.TextDirection | undefined;
}
export declare function getDirectionValue(direction: Direction, mirror?: boolean): DirectionValue;
export declare function useDirection(mirror?: boolean): DirectionValue;
