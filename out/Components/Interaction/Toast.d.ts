import React from "@rbxts/react";
import { MirrorElementProps, SizeElementProps } from "../../Interfaces";
import { ToastOptions } from "../../Contexts";
interface ToastProps extends ToastOptions, MirrorElementProps {
    onDismiss: () => void;
}
export declare function Toast({ title, description, icon, intent, duration, dismissible, children, name, mirror, onDismiss, }: ToastProps): React.JSX.Element;
interface ToastContainerProps extends SizeElementProps, MirrorElementProps {
    name?: string;
}
export declare function ToastContainer(props: ToastContainerProps): React.JSX.Element | undefined;
export {};
