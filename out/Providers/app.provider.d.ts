import React from "@rbxts/react";
import { ThemeTemplate } from "../Theme";
import { Direction } from "../Interfaces/semantics";
interface CleanUiProviderProps {
    children?: React.ReactNode;
    theme: ThemeTemplate;
    toasts?: boolean;
    ignorePreferredTextSize?: boolean;
    direction?: Direction;
}
export declare function CleanUiProvider({ children, theme, toasts, ignorePreferredTextSize, direction }: CleanUiProviderProps): React.JSX.Element;
export {};
