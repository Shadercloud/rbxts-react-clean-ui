declare class TextHelperRightToLeft {
    rtlScripts(text: string): void;
    presentationForms(text: string): void;
    mixedLines(text: string): void;
    ltrScripts(text: string): void;
    digitsOnly(text: string): void;
    controlsIgnored(text: string): void;
    emptyString(): void;
    invalidUtf8(): void;
    rangeBoundaries(codepoint: number, expected: boolean): void;
    ltrDirectionUnset(text: string): void;
}
export = TextHelperRightToLeft;
