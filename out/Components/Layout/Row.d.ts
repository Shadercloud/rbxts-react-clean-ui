import React from "@rbxts/react";
import { BreakPointElementProps, MirrorElementProps, SpacedElementProps } from "../../Interfaces/";
interface RowProps extends SpacedElementProps, BreakPointElementProps, MirrorElementProps {
    name?: string;
}
export declare const Row: React.ForwardRefExoticComponent<RowProps & React.RefAttributes<Frame>>;
export {};
