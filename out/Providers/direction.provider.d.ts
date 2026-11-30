import React from "@rbxts/react";
import { Direction } from "../Interfaces/semantics";
export interface DirectionProviderProps {
    direction: Direction;
    children?: React.ReactNode;
}
export declare function DirectionProvider(props: DirectionProviderProps): React.JSX.Element;
