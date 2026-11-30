import type { CornerName, Direction, HorizontalSide } from "../Interfaces/semantics";

const MIRRORED_SIDES: { readonly [side in HorizontalSide]: HorizontalSide } = {
    Left: "Right",
    Center: "Center",
    Right: "Left",
};

const MIRRORED_CORNERS: { readonly [corner in CornerName]: CornerName } = {
    TopLeft: "TopRight",
    TopRight: "TopLeft",
    BottomLeft: "BottomRight",
    BottomRight: "BottomLeft",
};

const DIRECTIONAL_ICON_PAIRS: ReadonlyArray<readonly [string, string]> = [
    ["chevron-left", "chevron-right"],
    ["chevron-circle-left", "chevron-circle-right"],
    ["angle-left", "angle-right"],
    ["angle-double-left", "angle-double-right"],
    ["arrow-left", "arrow-right"],
    ["arrow-circle-left", "arrow-circle-right"],
    ["arrow-circle-o-left", "arrow-circle-o-right"],
    ["long-arrow-left", "long-arrow-right"],
    ["caret-left", "caret-right"],
    ["caret-square-o-left", "caret-square-o-right"],
    ["hand-o-left", "hand-o-right"],
];

const MIRRORED_ICONS = new Map<string, string>();

for (const [left, right] of DIRECTIONAL_ICON_PAIRS) {
    MIRRORED_ICONS.set(left, right);
    MIRRORED_ICONS.set(right, left);
}

export class DirectionHelper {
    public static resolveLayoutDirection(direction: Direction, mirror?: boolean): Direction {
        return direction === "rtl" && mirror !== false ? "rtl" : "ltr";
    }

    public static flipSide(side: HorizontalSide, direction: Direction): HorizontalSide {
        return direction === "rtl" ? MIRRORED_SIDES[side] : side;
    }

    public static flipHorizontalAlignment(alignment: Enum.HorizontalAlignment, direction: Direction): Enum.HorizontalAlignment {
        if (direction !== "rtl") {
            return alignment;
        }

        if (alignment === Enum.HorizontalAlignment.Left) {
            return Enum.HorizontalAlignment.Right;
        }

        if (alignment === Enum.HorizontalAlignment.Right) {
            return Enum.HorizontalAlignment.Left;
        }

        return alignment;
    }

    public static flipTextXAlignment(alignment: Enum.TextXAlignment, direction: Direction): Enum.TextXAlignment {
        if (direction !== "rtl") {
            return alignment;
        }

        if (alignment === Enum.TextXAlignment.Left) {
            return Enum.TextXAlignment.Right;
        }

        if (alignment === Enum.TextXAlignment.Right) {
            return Enum.TextXAlignment.Left;
        }

        return alignment;
    }

    public static flipAnchorX(x: number, direction: Direction): number {
        return direction === "rtl" ? 1 - x : x;
    }

    public static flipAnchorPoint(anchorPoint: Vector2, direction: Direction): Vector2 {
        return direction === "rtl" ? new Vector2(1 - anchorPoint.X, anchorPoint.Y) : anchorPoint;
    }

    public static flipPositionX(scale: number, offset: number, direction: Direction): [number, number] {
        return direction === "rtl" ? [1 - scale, 0 - offset] : [scale, offset];
    }

    public static flipPosition(position: UDim2, direction: Direction): UDim2 {
        if (direction !== "rtl") {
            return position;
        }

        return new UDim2(1 - position.X.Scale, 0 - position.X.Offset, position.Y.Scale, position.Y.Offset);
    }

    public static flipCorner(corner: CornerName, direction: Direction): CornerName {
        return direction === "rtl" ? MIRRORED_CORNERS[corner] : corner;
    }

    public static flipStartCorner(corner: Enum.StartCorner, direction: Direction): Enum.StartCorner {
        if (direction !== "rtl") {
            return corner;
        }

        if (corner === Enum.StartCorner.TopLeft) {
            return Enum.StartCorner.TopRight;
        }

        if (corner === Enum.StartCorner.TopRight) {
            return Enum.StartCorner.TopLeft;
        }

        if (corner === Enum.StartCorner.BottomLeft) {
            return Enum.StartCorner.BottomRight;
        }

        if (corner === Enum.StartCorner.BottomRight) {
            return Enum.StartCorner.BottomLeft;
        }

        return corner;
    }

    public static flipLayoutOrder(order: number, direction: Direction): number {
        return direction === "rtl" ? 0 - order : order;
    }

    public static flipIcon<N extends string>(name: N, direction: Direction): N {
        if (direction !== "rtl") {
            return name;
        }

        return (MIRRORED_ICONS.get(name) as N | undefined) ?? name;
    }

    public static flipVerticalScrollBarPosition(
        position: Enum.VerticalScrollBarPosition | undefined,
        direction: Direction,
    ): Enum.VerticalScrollBarPosition | undefined {
        if (direction !== "rtl") {
            return position;
        }

        return position === Enum.VerticalScrollBarPosition?.Left
            ? Enum.VerticalScrollBarPosition?.Right
            : Enum.VerticalScrollBarPosition?.Left;
    }
}
