import React from "@rbxts/react";
import { CssBackgroundGradient, IconName, MirrorElementProps, PaddingProps, ScalableElementProps, ScaleSize } from "../../Interfaces";
import { CssBackgroundImage } from "../../Theme";
interface TabTitleProps extends PaddingProps {
    value: string;
    text?: string;
    icon?: IconName;
    iconScale?: ScaleSize;
    LayoutOrder?: number;
}
declare function TabTitle(props: TabTitleProps): React.JSX.Element;
interface TabContentProps {
    value: string;
    children?: React.ReactNode;
}
declare function TabContent(props: TabContentProps): React.JSX.Element;
interface TabsListProps extends ScalableElementProps {
    fill?: boolean;
    children?: React.ReactNode;
}
declare const TabsList: React.ForwardRefExoticComponent<TabsListProps & React.RefAttributes<ImageLabel>>;
interface TabsBodyProps extends ScalableElementProps {
    backgroundImage?: CssBackgroundImage;
    backgroundGradient?: CssBackgroundGradient;
    children?: React.ReactNode;
    LayoutOrder?: number;
}
declare const TabsBody: React.ForwardRefExoticComponent<TabsBodyProps & React.RefAttributes<ImageLabel>>;
export interface TabsProps extends MirrorElementProps {
    children?: React.ReactNode;
    defaultValue?: string;
    value?: string;
    onValueChange?: (value: string) => void;
}
type TabsComponent = React.ForwardRefExoticComponent<TabsProps & React.RefAttributes<Frame>> & {
    List: typeof TabsList;
    Body: typeof TabsBody;
    Title: typeof TabTitle;
    Content: typeof TabContent;
};
declare const Tabs: TabsComponent;
export { Tabs };
