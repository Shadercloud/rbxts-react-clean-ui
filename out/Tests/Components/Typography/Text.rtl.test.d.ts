type Align = "Left" | "Right" | "Center";
declare class TextRightToLeft {
    ltrUnchanged(): void;
    ltrArabicUnset(): void;
    alignmentSwaps(align: Align, expected: string): void;
    defaultAndEnum(): void;
    rtlTextDirection(text: string): void;
    latinAuto(): void;
    mirrorOffKeepsDirection(): void;
    nestedLtrRestores(): void;
    spacedArabicWhole(text: string): void;
    spacedLatinRight(): void;
}
export = TextRightToLeft;
