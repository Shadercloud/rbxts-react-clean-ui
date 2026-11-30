import { TextHelper } from "../../Helpers/text.helper";

const utf8Length = utf8.len as unknown as (text: string) => number | undefined;

export const INPUT_CARET_MARGIN = 2;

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

function isLatinLetter(codepoint: number): boolean {
    return (codepoint >= 0x41 && codepoint <= 0x5a)
        || (codepoint >= 0x61 && codepoint <= 0x7a)
        || (codepoint >= 0xc0 && codepoint <= 0x24f && codepoint !== 0xd7 && codepoint !== 0xf7);
}

export function resolveInputCaretText(text: string, cursorPosition: number): string | undefined {
    if (cursorPosition < 1) {
        return undefined;
    }

    return text.sub(1, math.min(cursorPosition, text.size() + 1) - 1);
}

export function resolveInputRightToLeftRun(text: string, direction: InputTextDirection): boolean {
    if (direction !== "Auto") {
        return direction === "RightToLeft";
    }

    if (!typeIs(utf8Length(text), "number")) {
        return false;
    }

    for (const [, codepoint] of utf8.codes(text)) {
        if (isLatinLetter(codepoint)) {
            return false;
        }

        if (codepoint >= 0x80 && TextHelper.hasRightToLeftText(utf8.char(codepoint))) {
            return true;
        }
    }

    return false;
}

export function resolveInputScrollAnchor(rightToLeft: boolean): "Left" | "Right" {
    return rightToLeft ? "Right" : "Left";
}

export function resolveInputCaretX(
    alignment: InputTextAlignment,
    boxWidth: number,
    textWidth: number,
    caretWidth: number,
    rightToLeft: boolean,
): number {
    const free = boxWidth - textWidth;
    const runStart = alignment === "Left" ? 0 : alignment === "Right" ? free : free / 2;

    return runStart + (rightToLeft ? textWidth - caretWidth : caretWidth);
}

export function resolveInputScroll(metrics: InputScrollMetrics): InputScroll | undefined {
    const { viewWidth, textWidth, margin } = metrics;

    if (!(viewWidth > 0) || !(textWidth > 0)) {
        return undefined;
    }

    if (textWidth + (metrics.focused ? margin : 0) <= viewWidth) {
        return undefined;
    }

    const boxWidth = textWidth + margin;
    const maxLeft = math.max(0, boxWidth - viewWidth);
    const start = metrics.anchor === "Right" ? maxLeft : 0;

    if (!metrics.focused) {
        return { boxWidth, windowLeft: start };
    }

    let left = math.clamp(metrics.previous ?? start, 0, maxLeft);

    if (metrics.caretWidth !== undefined) {
        const caretX = resolveInputCaretX(metrics.alignment, boxWidth, textWidth, metrics.caretWidth, metrics.rightToLeft);

        if (caretX + margin > left + viewWidth) {
            left = caretX + margin - viewWidth;
        }

        if (caretX - margin < left) {
            left = caretX - margin;
        }
    }

    return { boxWidth, windowLeft: math.clamp(left, 0, maxLeft) };
}
