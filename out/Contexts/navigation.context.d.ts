import React from "@rbxts/react";
export interface NavigationContextValue {
    collapsed: boolean;
    mirror?: boolean;
}
export declare const NavigationContext: React.Context<NavigationContextValue>;
