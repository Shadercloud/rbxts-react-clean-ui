export declare const INPUT_CARET_MARGIN = 2;
export type InputTextAlignment = "Left" | "Right" | "Center";
export type InputTextDirection = "Auto" | "LeftToRight" | "RightToLeft";
export interface InputScroll {
    boxWidth: number;
    windowLeft: number;
}
export interface InputScrollMetrics {
    viewWidth: number;
    textWidth: number;
    margin: number;
    alignment: InputTextAlignment;
    anchor: "Left" | "Right";
    focused: boolean;
    caretWidth?: number;
    rightToLeft: boolean;
    previous?: number;
}
export declare function resolveInputCaretText(text: string, cursorPosition: number): string | undefined;
export declare function resolveInputRightToLeftRun(text: string, direction: InputTextDirection): boolean;
export declare function resolveInputScrollAnchor(rightToLeft: boolean): "Left" | "Right";
export declare function resolveInputCaretX(alignment: InputTextAlignment, boxWidth: number, textWidth: number, caretWidth: number, rightToLeft: boolean): number;
export declare function resolveInputScroll(metrics: InputScrollMetrics): InputScroll | undefined;
