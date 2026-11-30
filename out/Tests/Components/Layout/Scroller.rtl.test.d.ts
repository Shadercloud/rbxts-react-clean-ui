type Shape = "fill" | "percent";
declare class ScrollerRightToLeft {
    ltrUnchanged(): void;
    decoratedLtrUnchanged(): void;
    widthOverflowing(scale: number, shape: Shape): void;
    widthShort(scale: number, shape: Shape): void;
    widthStableGutter(scale: number, childHeight: number): void;
    autoWidthMatchesLtr(scale: number): void;
    trackAndThumbLeft(): void;
    mirrorOffReverts(): void;
    nestedLtrRestores(): void;
}
export = ScrollerRightToLeft;
