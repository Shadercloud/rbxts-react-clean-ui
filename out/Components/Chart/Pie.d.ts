import React from "@rbxts/react";
import { MirrorElementProps, ScaleSize } from "../../Interfaces";
export type PieLabel = {
    text?: string;
    spacing?: ScaleSize | "None";
    content?: React.ReactNode;
    BackgroundColor3?: Color3;
    BorderColor3?: Color3;
};
export type PieValue = {
    value: number;
    color?: Color3;
    label?: string | PieLabel;
};
export interface PieProps extends MirrorElementProps {
    key?: string;
    name?: string;
    values: PieValue[];
    ['label-distance']?: number;
    ['label-hover']?: boolean;
    ['label-hidden']?: boolean;
    ['Label-hidden']?: boolean;
    ['label-spacing']?: ScaleSize | "None";
    ['hover-darken']?: number;
    onChangeSelected?: (index: number, value?: PieValue) => void;
    onClick?: (index: number, value: PieValue) => void;
}
export declare function Pie(props: PieProps): React.JSX.Element;
