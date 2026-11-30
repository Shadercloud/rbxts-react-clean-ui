declare class InputScrollValidation {
    fitsUnchanged(): void;
    unfocusedAnchors(): void;
    followsCaretRight(): void;
    keepsPreviousWindow(): void;
    rightToLeftRun(): void;
    anchors(rightToLeft: boolean, expected: string): void;
    caretText(): void;
    runDirection(): void;
}
export = InputScrollValidation;
