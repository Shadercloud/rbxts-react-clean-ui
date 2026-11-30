import React from "@rbxts/react";
import { GamepadSelectionMode } from "../../Helpers";
import { IntentElementProps, MirrorElementProps } from "../../Interfaces";
import { BoxProps } from "../Surface";
export interface ModalProps extends BoxProps, IntentElementProps, MirrorElementProps {
    open?: boolean;
    defaultOpen?: boolean;
    onOpenChange?: (open: boolean) => void;
    closeOnBackdropClick?: boolean;
    closeOnEscape?: boolean;
    draggable?: boolean;
    initialFocus?: React.RefObject<GuiObject>;
    selectionMode?: GamepadSelectionMode;
    children?: React.ReactNode;
}
export declare function Modal(props: ModalProps): React.JSX.Element | undefined;
