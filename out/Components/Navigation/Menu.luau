-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local Button = TS.import(script, script.Parent.Parent, "Input").Button
local _Layout = TS.import(script, script.Parent.Parent, "Layout")
local Container = _Layout.Container
local FlexItem = _Layout.FlexItem
local Group = _Layout.Group
local HStack = _Layout.HStack
local Scroller = _Layout.Scroller
local VStack = _Layout.VStack
local Text = TS.import(script, script.Parent.Parent, "Typography").Text
local NavigationContext = TS.import(script, script.Parent.Parent.Parent, "Contexts").NavigationContext
local useDirection = TS.import(script, script.Parent.Parent.Parent, "Contexts", "direction.context").useDirection
local function MenuItem(props)
	local context = React.useContext(NavigationContext)
	local _attributes = table.clone(props)
	setmetatable(_attributes, nil)
	local _condition = props.mirror
	if _condition == nil then
		_condition = context.mirror
	end
	_attributes.mirror = _condition
	local _condition_1 = props.name
	if _condition_1 == nil then
		_condition_1 = "MenuItem"
	end
	_attributes.name = _condition_1
	_attributes.text = if not context.collapsed then props.title else nil
	local _condition_2 = props.group
	if _condition_2 == nil then
		_condition_2 = true
	end
	_attributes.group = _condition_2
	return React.createElement(Button, _attributes)
end
local Menu = React.forwardRef(function(props, ref)
	local dir = useDirection(props.mirror)
	local _condition = props.collapsed
	if _condition == nil then
		_condition = false
	end
	local collapsed, setCollapsed = React.useState(_condition)
	local _attributes = {}
	local _condition_1 = props.name
	if _condition_1 == nil then
		_condition_1 = "Menu"
	end
	_attributes.name = _condition_1
	_attributes.ref = ref
	_attributes.mirror = props.mirror
	return React.createElement(NavigationContext.Provider, {
		value = {
			collapsed = collapsed,
			mirror = props.mirror,
		},
	}, React.createElement(Container, _attributes, React.createElement(Group, nil, React.createElement(VStack, {
		spacing = "sm",
		mirror = props.mirror,
	}, React.createElement(Container, {
		name = "MenuHeader",
		group = true,
		mirror = props.mirror,
	}, React.createElement(HStack, {
		valign = "Center",
		mirror = props.mirror,
	}, React.createElement(Button, {
		name = "MenuToggleButton",
		icon = "bars",
		LayoutOrder = dir.flipLayoutOrder(1),
		mirror = props.mirror,
		Event = {
			Activated = function()
				setCollapsed(not collapsed)
			end,
		},
	}), not collapsed and React.createElement(Text, {
		name = "MenuTitle",
		text = props.title,
		variant = "heading",
		LayoutOrder = dir.flipLayoutOrder(2),
		mirror = props.mirror,
	}))), React.createElement(FlexItem, {
		mode = "Fill",
		mirror = props.mirror,
	}, React.createElement(Scroller, {
		height = "100%",
		mirror = props.mirror,
	}, React.createElement(VStack, {
		spacing = "sm",
		HorizontalFlex = Enum.UIFlexAlignment.None,
		mirror = props.mirror,
	}, props.children)))))))
end)
Menu.Item = MenuItem
return {
	MenuItem = MenuItem,
	Menu = Menu,
}
