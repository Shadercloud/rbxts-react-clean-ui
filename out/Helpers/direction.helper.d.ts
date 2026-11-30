import type { CornerName, Direction, HorizontalSide } from "../Interfaces/semantics";
export declare class DirectionHelper {
    static resolveLayoutDirection(direction: Direction, mirror?: boolean): Direction;
    static flipSide(side: HorizontalSide, direction: Direction): HorizontalSide;
    static flipHorizontalAlignment(alignment: Enum.HorizontalAlignment, direction: Direction): Enum.HorizontalAlignment;
    static flipTextXAlignment(alignment: Enum.TextXAlignment, direction: Direction): Enum.TextXAlignment;
    static flipAnchorX(x: number, direction: Direction): number;
    static flipAnchorPoint(anchorPoint: Vector2, direction: Direction): Vector2;
    static flipPositionX(scale: number, offset: number, direction: Direction): [number, number];
    static flipPosition(position: UDim2, direction: Direction): UDim2;
    static flipCorner(corner: CornerName, direction: Direction): CornerName;
    static flipStartCorner(corner: Enum.StartCorner, direction: Direction): Enum.StartCorner;
    static flipLayoutOrder(order: number, direction: Direction): number;
    static flipIcon<N extends string>(name: N, direction: Direction): N;
    static flipVerticalScrollBarPosition(position: Enum.VerticalScrollBarPosition | undefined, direction: Direction): Enum.VerticalScrollBarPosition | undefined;
}
