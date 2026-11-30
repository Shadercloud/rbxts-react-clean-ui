import { ScaleSize } from "../Interfaces";
import { ThemeFont, TypographyStyle, ScaledTypographyStyle, ThemeTemplate } from "../Theme";
export declare class TypographyHelper {
    static getTypography(theme: ThemeTemplate, scale?: ScaleSize, component?: Partial<TypographyStyle> | ScaledTypographyStyle): TypographyStyle;
    private static getClosestTypography;
    private static isScaledTypographyStyle;
    static toTextSize(size: Enum.FontSize): number | undefined;
    static toFontFace(font: ThemeFont, weight?: Enum.FontWeight, style?: Enum.FontStyle): Font;
}
