import React from "@rbxts/react";
import { DirectionContext } from "../Contexts/direction.context";
import { Direction } from "../Interfaces/semantics";

export interface DirectionProviderProps {
    direction: Direction;
    children?: React.ReactNode;
}

export function DirectionProvider(props: DirectionProviderProps) {
    return (
        <DirectionContext.Provider value={props.direction}>
            {props.children}
        </DirectionContext.Provider>
    );
}
