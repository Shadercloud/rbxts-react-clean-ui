-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local Container = TS.import(script, script.Parent, "Container").Container
local _Group = TS.import(script, script.Parent, "Group")
local Group = _Group.Group
local GroupContext = _Group.GroupContext
local SizeHelper = TS.import(script, script.Parent.Parent.Parent, "Helpers").SizeHelper
local FlexItem = React.forwardRef(function(props, ref)
	local group = React.useContext(GroupContext)
	local flexItem = (React.createElement("uiflexitem", {
		key = "FlexItemConstraint",
		FlexMode = props.mode or "Grow",
		GrowRatio = props.GrowRatio,
		ShrinkRatio = props.ShrinkRatio,
		ItemLineAlignment = props.ItemLineAlignment,
	}))
	local fillDirection = if props.direction == "vertical" then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal
	if props.group ~= true or group == nil then
		local _attributes = table.clone(props)
		setmetatable(_attributes, nil)
		_attributes.ref = ref
		local _condition = props.name
		if _condition == nil then
			_condition = "FlexItem"
		end
		_attributes.name = _condition
		return React.createElement(Container, _attributes, flexItem, props.layout ~= false and (React.createElement("uilistlayout", {
			key = "FlexItemLayout",
			HorizontalFlex = props.HorizontalFlex,
			FillDirection = fillDirection,
			HorizontalAlignment = props.align,
		})), props.children)
	end
	local usesGroupWidth = props.Size == nil and props.width == nil and props.height == nil
	local _attributes = table.clone(props)
	setmetatable(_attributes, nil)
	_attributes.ref = ref
	local _condition = props.name
	if _condition == nil then
		_condition = "FlexItem"
	end
	_attributes.name = _condition
	_attributes.group = false
	_attributes.Size = if usesGroupWidth then UDim2.fromOffset(group.size.X, 0) else props.Size
	_attributes.AutomaticSize = if usesGroupWidth then SizeHelper:GetAutoSize(props) else props.AutomaticSize
	return React.createElement(Container, _attributes, flexItem, props.layout ~= false and (React.createElement("uilistlayout", {
		key = "FlexItemLayout",
		FillDirection = fillDirection,
		HorizontalAlignment = props.align,
	})), React.createElement(Group.Element, {
		enabled = true,
	}, props.layout ~= false and (React.createElement("uilistlayout", {
		key = "FlexItemContentLayout",
		HorizontalFlex = props.HorizontalFlex,
		FillDirection = fillDirection,
	})), props.children))
end)
return {
	FlexItem = FlexItem,
}
