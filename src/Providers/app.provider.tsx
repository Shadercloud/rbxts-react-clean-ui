import React from "@rbxts/react";
import { ThemeTemplate } from "../Theme";
import { ToastContainer } from "../Components/Interaction/Toast";
import { IgnorePreferredTextSizeContext } from "../Contexts/textsize.context";
import { Direction } from "../Interfaces/semantics";
import { DirectionProvider } from "./direction.provider";
import { RegistryProvider } from "./registry.provider";
import { ThemeProvider } from "./theme.provider";
import { OverlayProvider } from "./overlay.provider";
import { ModalProvider } from "./modal.provider";
import { ToastProvider } from "./toast.provider";

interface CleanUiProviderProps {
    children?: React.ReactNode;
    theme: ThemeTemplate;
    toasts?: boolean;
    ignorePreferredTextSize?: boolean;
    direction?: Direction;
}

export function CleanUiProvider({ children, theme, toasts = true, ignorePreferredTextSize = false, direction = "ltr" }: CleanUiProviderProps) {
    return (
        <DirectionProvider direction={direction}>
            <IgnorePreferredTextSizeContext.Provider value={ignorePreferredTextSize}>
                <RegistryProvider>
                    <ThemeProvider theme={theme}>
                        <OverlayProvider>
                            <ModalProvider>
                                <ToastProvider>
                                    {children}
                                    {toasts && <ToastContainer />}
                                </ToastProvider>
                            </ModalProvider>
                        </OverlayProvider>
                    </ThemeProvider>
                </RegistryProvider>
            </IgnorePreferredTextSizeContext.Provider>
        </DirectionProvider>
    );
}