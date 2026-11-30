import React from "@rbxts/react";
import type { DirectionValue } from "../../Contexts/direction.context";
import { PositionElementProps } from "../../Interfaces";
import type { HorizontalSide } from "../../Interfaces/semantics";
export declare function mirrorChildOrder(children: React.ReactNode, dir: DirectionValue, lineStarts?: ReadonlyArray<number>): React.ReactNode;
export declare function useMirroredChildOrder(children: React.ReactNode, dir: DirectionValue, wraps: boolean): [React.ReactNode, React.MutableRefObject<UIListLayout | undefined>];
export type MirrorableHorizontalAlignment = Enum.HorizontalAlignment | HorizontalSide | React.Binding<Enum.HorizontalAlignment>;
export declare function mirrorHorizontalAlignment(alignment: MirrorableHorizontalAlignment | undefined, dir: DirectionValue): MirrorableHorizontalAlignment | undefined;
export declare function mirrorPositionProps<P extends PositionElementProps>(props: P, dir: DirectionValue): P;
