import React from "@rbxts/react";

export interface NavigationContextValue {
    collapsed: boolean
    mirror?: boolean
}

export const NavigationContext = React.createContext<NavigationContextValue>({
    collapsed: false
});