declare class InputRightToLeft {
    ltrUnchanged(): void;
    mirrored(): void;
    iconSwaps(): void;
    explicitAlignment(given: string, expected: string): void;
    textDirection(): void;
    mirrorOffReverts(): void;
    nestedLtrRestores(): void;
}
export = InputRightToLeft;
