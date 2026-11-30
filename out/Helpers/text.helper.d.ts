import type { Direction } from "../Interfaces/semantics";
export declare class TextHelper {
    static isValidUtf8(text: string): boolean;
    static lowercase(text: string): string;
    static isComplexScript(text: string): boolean;
    static hasRightToLeftText(text: string): boolean;
    static getTextDirection(text: string, direction: Direction): Enum.TextDirection | undefined;
    static splitGraphemes(text: string): string[] | undefined;
}
