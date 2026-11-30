import { TextVariant } from "../Interfaces/";
import { ThemeFont } from "./theme.style";
import { ThemeTemplate } from "./theme.template";
import { DefaultTheme } from "./themes/default.theme";

const TEXT_VARIANTS: TextVariant[] = ["display", "title", "heading", "body", "label", "caption"];

export type DeepPartial<T> = {
    [K in keyof T]?: T[K] extends object
    ? DeepPartial<T[K]>
    : T[K];
};

type UnknownRecord = Record<string, unknown>;

function isRecord(value: unknown): value is UnknownRecord {
    return typeIs(value, "table");
}

function deepMerge<T extends object>(
    base: T,
    overrides: DeepPartial<T>,
): T {
    const result = { ...base } as UnknownRecord;
    const overrideRecord = overrides as UnknownRecord;

    for (const [key, overrideValue] of pairs(overrideRecord)) {
        const baseValue = result[key];

        if (isRecord(baseValue) && isRecord(overrideValue)) {
            result[key] = deepMerge(
                baseValue,
                overrideValue,
            );
        } else if (overrideValue !== undefined) {
            result[key] = overrideValue;
        }
    }

    return result as T;
}

function resolveTypographyFonts(
    theme: ThemeTemplate,
    overrides: DeepPartial<ThemeTemplate>,
): ThemeTemplate {
    const overrideTypography = overrides.typography;

    if (overrideTypography === undefined) {
        return theme;
    }

    const font = overrideTypography.font as ThemeFont | undefined;
    const typography = { ...theme.typography };

    for (const variant of TEXT_VARIANTS) {
        const style = overrideTypography[variant];

        if (style?.fontFace !== undefined) {
            continue;
        }

        if (style?.font !== undefined) {
            typography[variant] = { ...typography[variant], fontFace: undefined };
        } else if (font !== undefined) {
            typography[variant] = typeIs(font, "Font")
                ? { ...typography[variant], fontFace: font }
                : { ...typography[variant], font, fontFace: undefined };
        }
    }

    return { ...theme, typography };
}

export function createTheme(
    overrides: DeepPartial<ThemeTemplate> = {},
): ThemeTemplate {
    return resolveTypographyFonts(deepMerge(DefaultTheme, overrides), overrides);
}

export function extendTheme(
    baseTheme: ThemeTemplate,
    overrides: DeepPartial<ThemeTemplate>,
): ThemeTemplate {
    return resolveTypographyFonts(deepMerge(baseTheme, overrides), overrides);
}