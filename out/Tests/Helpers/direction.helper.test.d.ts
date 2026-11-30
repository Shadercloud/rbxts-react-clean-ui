import type { CornerName, Direction, HorizontalSide } from "../../Interfaces/semantics";
declare class DirectionHelperValidation {
    resolvesLayout(direction: Direction, mirrorName: "unset" | "true" | "false", expected: Direction): void;
    sideIdentityLtr(side: HorizontalSide): void;
    sideFlipsRtl(side: HorizontalSide, expected: HorizontalSide): void;
    anchorIdentityLtr(x: number): void;
    anchorFlipsRtl(x: number, expected: number): void;
    positionIdentityLtr(scale: number, offset: number): void;
    positionFlipsRtl(scale: number, offset: number, expectedScale: number, expectedOffset: number): void;
    positionZeroOffset(): void;
    cornerIdentityLtr(corner: CornerName): void;
    cornerFlipsRtl(corner: CornerName, expected: CornerName): void;
    orderIdentityLtr(order: number): void;
    orderFlipsRtl(order: number, expected: number): void;
    orderZeroStaysZero(): void;
    iconPairsSwap(left: string, right: string): void;
    iconPairsLtr(left: string, right: string): void;
    iconUnpairedKept(name: string): void;
    datatypeIdentityLtr(): void;
    scrollBarUnsetLtr(): void;
}
export = DirectionHelperValidation;
