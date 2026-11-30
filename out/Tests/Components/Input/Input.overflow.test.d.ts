type Layout = "ltr" | "rtl";
declare class InputOverflow {
    longTextClipped(layout: Layout): void;
    caretAtEndVisible(layout: Layout, alphabet: string, scale: number): void;
    shortTextUnchanged(layout: Layout): void;
    iconTypingStaysInside(layout: Layout, scale: number): void;
    iconGeometry(layout: Layout, scale: number): void;
    optOut(layout: Layout): void;
}
export = InputOverflow;
