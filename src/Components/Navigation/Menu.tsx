import React from "@rbxts/react";
import { Button, ButtonProps } from "../Input";
import { Container, FlexItem, Group, HStack, Scroller, VStack } from "../Layout";
import { Text } from "../Typography";
import { NavigationContext } from "../../Contexts";
import { useDirection } from "../../Contexts/direction.context";
import { MirrorElementProps } from "../../Interfaces";

interface MenuItemProps extends ButtonProps, MirrorElementProps {
    title: string;
}

export function MenuItem(props: MenuItemProps) {
    const context = React.useContext(NavigationContext);
    return (
        <Button
            {...props}
            mirror={props.mirror ?? context.mirror}
            name={props.name ?? "MenuItem"}
            text={!context.collapsed ? props.title : undefined}
            group={props.group ?? true}
        />
    );
}

interface MenuProps extends MirrorElementProps {
    title: string;
    collapsed?: boolean;
    name?: string;
}

type MenuComponent = React.ForwardRefExoticComponent<
    MenuProps & React.RefAttributes<ImageLabel>
> & {
    Item: typeof MenuItem;
};

const Menu = React.forwardRef<ImageLabel, MenuProps>(
    (props, ref) => {
        const dir = useDirection(props.mirror);

        const [collapsed, setCollapsed] = React.useState<boolean>(props.collapsed ?? false)


        return <NavigationContext.Provider value={{
            collapsed: collapsed,
            mirror: props.mirror,
        }}>

            <Container name={props.name ?? "Menu"} ref={ref} mirror={props.mirror}>
                <Group>
                    <VStack spacing="sm" mirror={props.mirror}>
                        <Container name="MenuHeader" group mirror={props.mirror}>
                            <HStack valign="Center" mirror={props.mirror}>
                                <Button name="MenuToggleButton" icon="bars" LayoutOrder={dir.flipLayoutOrder(1)} mirror={props.mirror} Event={{
                                    Activated: () => {
                                        setCollapsed(!collapsed);
                                    }
                                }} />
                                {!collapsed && <Text name="MenuTitle" text={props.title} variant="heading" LayoutOrder={dir.flipLayoutOrder(2)} mirror={props.mirror} />}
                            </HStack>
                        </Container>
                        <FlexItem mode="Fill" mirror={props.mirror}>
                            <Scroller height="100%" mirror={props.mirror}>
                                <VStack spacing="sm" HorizontalFlex={Enum.UIFlexAlignment.None} mirror={props.mirror}>
                                    {props.children}
                                </VStack>
                            </Scroller>
                        </FlexItem>
                    </VStack>
                </Group>
            </Container>
        </NavigationContext.Provider>

    }) as MenuComponent;

Menu.Item = MenuItem;
export { Menu }