import React from "@rbxts/react";
import type { Direction } from "../../Interfaces/semantics";
import { MountedElement } from "./layout";
export declare const SNAPSHOT_PROPERTIES: string[];
export type DirectionVariant = "none" | "cleanUi" | "ltrProvider" | "rtlNoMirror" | "rtl";
export declare const ALL_VARIANTS: DirectionVariant[];
export declare const PROVIDER_VARIANTS: DirectionVariant[];
export interface SnapshotOptions {
    ignore?: string[];
    geometry?: boolean;
    skip?: (instance: Instance) => boolean;
}
export interface LtrUnchangedSpec {
    width: number;
    height: number;
    build: (mirror?: boolean) => React.ReactElement;
    ready?: (mounted: MountedElement) => void;
    verify?: (host: Frame) => void;
    variants?: DirectionVariant[];
    options?: SnapshotOptions;
    settle?: number;
    rtlDiffers?: boolean;
}
export declare function snapshotTree(root: Instance, options?: SnapshotOptions): Map<string, string>;
export declare function diffSnapshots(expected: Map<string, string>, actual: Map<string, string>, limit?: number): string[];
export declare function assertSnapshotsEqual(expected: Map<string, string>, actual: Map<string, string>, label: string): void;
export declare function withDirection(direction: Direction, element: React.ReactElement): React.ReactElement;
export declare function inProviders(element: React.ReactElement, direction?: Direction): React.ReactElement;
export declare function variantElement(variant: DirectionVariant, build: (mirror?: boolean) => React.ReactElement): React.ReactElement;
export declare function waitForAnyGui(host: Instance): GuiObject;
export declare function captureVariant(variant: DirectionVariant, spec: LtrUnchangedSpec, inspect?: (mounted: MountedElement) => void): Map<string, string>;
export declare function assertLtrUnchanged(spec: LtrUnchangedSpec): void;
export declare function assertLtrDefaults(root: Instance): void;
export declare function guiNamed<T extends GuiObject = GuiObject>(root: Instance, name: string): T;
export declare function assertLeftOf(left: GuiObject, right: GuiObject, label: string): void;
export declare function assertOrderedRightToLeft(items: GuiObject[], label: string): void;
export declare function assertOrderedLeftToRight(items: GuiObject[], label: string): void;
export declare function assertNear(actual: number, expected: number, tolerance: number, label: string): void;
export declare function directChildNamed<T extends Instance = Instance>(parent: Instance, name: string): T;
export declare function textObjects(root: Instance): (TextLabel | TextBox | TextButton)[];
