import React from "@rbxts/react";
import { ButtonProps } from "../Input";
import { MirrorElementProps } from "../../Interfaces";
interface MenuItemProps extends ButtonProps, MirrorElementProps {
    title: string;
}
export declare function MenuItem(props: MenuItemProps): React.JSX.Element;
interface MenuProps extends MirrorElementProps {
    title: string;
    collapsed?: boolean;
    name?: string;
}
type MenuComponent = React.ForwardRefExoticComponent<MenuProps & React.RefAttributes<ImageLabel>> & {
    Item: typeof MenuItem;
};
declare const Menu: MenuComponent;
export { Menu };
