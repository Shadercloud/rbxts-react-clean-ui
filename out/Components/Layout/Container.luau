-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local _ = TS.import(script, script.Parent.Parent.Parent, "Helpers")
local SizeHelper = _.SizeHelper
local CssHelper = _.CssHelper
local _Decorator = TS.import(script, script.Parent.Parent, "Decorator")
local Corners = _Decorator.Corners
local Gradient = _Decorator.Gradient
local Padding = _Decorator.Padding
local _Group = TS.import(script, script.Parent, "Group")
local Group = _Group.Group
local GroupContext = _Group.GroupContext
local useDirection = TS.import(script, script.Parent.Parent.Parent, "Contexts", "direction.context").useDirection
local mirrorPositionProps = TS.import(script, script.Parent, "Layout.mirror").mirrorPositionProps
local Container = React.forwardRef(function(props, ref)
	local group = React.useContext(GroupContext)
	local dir = useDirection(props.mirror)
	local positionProps = mirrorPositionProps(props, dir)
	local autoSize = SizeHelper:GetAutoSize(props)
	local isAutoSizeActive = autoSize ~= Enum.AutomaticSize.None and autoSize ~= "None"
	local centerViaLayout = props.center == true and props.Position == nil and props.AnchorPoint == nil and isAutoSizeActive
	local backgroundImage = CssHelper:resolveBackgroundImage(props.backgroundImage)
	local _condition = props.borderThickness
	if _condition == nil then
		_condition = 0
	end
	local borderThickness = _condition
	local sizeConstraint = SizeHelper:GetSizeConstraint(props)
	local _attributes = {}
	local _condition_1 = props.name
	if _condition_1 == nil then
		_condition_1 = "Container"
	end
	_attributes.key = _condition_1
	_attributes.ref = ref
	_attributes.Archivable = props.Archivable
	_attributes.Tag = props.Tag
	_attributes.Active = props.Active
	_attributes.AnchorPoint = if centerViaLayout then Vector2.zero else SizeHelper:GetAnchor(positionProps)
	_attributes.AutomaticSize = autoSize
	_attributes.BackgroundColor3 = props.BackgroundColor3
	local _condition_2 = props.BackgroundTransparency
	if _condition_2 == nil then
		_condition_2 = 1
	end
	_attributes.BackgroundTransparency = _condition_2
	_attributes.BorderColor3 = props.BorderColor3
	_attributes.BorderMode = props.BorderMode
	_attributes.BorderSizePixel = if props.BorderSizePixel == nil then 0 else props.BorderSizePixel
	_attributes.ClipsDescendants = props.ClipsDescendants
	_attributes.Interactable = props.Interactable
	_attributes.LayoutOrder = props.LayoutOrder
	_attributes.NextSelectionDown = props.NextSelectionDown
	_attributes.NextSelectionLeft = props.NextSelectionLeft
	_attributes.NextSelectionRight = props.NextSelectionRight
	_attributes.NextSelectionUp = props.NextSelectionUp
	_attributes.Position = if centerViaLayout then UDim2.fromOffset(0, 0) else SizeHelper:GetPosition(positionProps)
	_attributes.Rotation = props.Rotation
	_attributes.Selectable = props.Selectable
	_attributes.SelectionGroup = props.SelectionGroup
	_attributes.SelectionImageObject = props.SelectionImageObject
	_attributes.SelectionOrder = props.SelectionOrder
	local _exp = props
	local _result
	if props.group then
		local _result_1 = group
		if _result_1 ~= nil then
			_result_1 = _result_1.size
			if _result_1 ~= nil then
				_result_1 = _result_1.X
			end
		end
		local _condition_3 = _result_1
		if _condition_3 == nil then
			_condition_3 = 0
		end
		_result = _condition_3
	else
		_result = 0
	end
	_attributes.Size = SizeHelper:GetSize(_exp, UDim2.fromOffset(_result, 0))
	_attributes.SizeConstraint = props.SizeConstraint
	_attributes.Visible = props.Visible
	_attributes.ZIndex = props.ZIndex
	_attributes.AutoLocalize = props.AutoLocalize
	_attributes.RootLocalizationTable = props.RootLocalizationTable
	_attributes.Image = backgroundImage.Image
	_attributes.ImageColor3 = backgroundImage.ImageColor3
	_attributes.ImageTransparency = backgroundImage.ImageTransparency
	_attributes.ScaleType = backgroundImage.ScaleType
	_attributes.SliceCenter = backgroundImage.SliceCenter
	_attributes.SliceScale = backgroundImage.SliceScale
	_attributes.TileSize = backgroundImage.TileSize
	_attributes.Change = props.Change
	_attributes.Event = props.Event
	local content = (React.createElement("imagelabel", _attributes, React.createElement(Gradient, {
		value = props.backgroundGradient,
	}), borderThickness > 0 and (React.createElement("uistroke", {
		key = "Stroke",
		Thickness = borderThickness,
		Color = props.borderColor,
		Transparency = props.borderTransparency,
		BorderStrokePosition = if props.borderPosition == "outer" then Enum.BorderStrokePosition.Outer else Enum.BorderStrokePosition.Inner,
	})), props.padding ~= nil and React.createElement(Padding, {
		resolvedPadding = CssHelper:parseCssQuad(props.padding),
		mirror = props.mirror,
	}), React.createElement(Corners, {
		radius = props.cornerRadius,
	}), sizeConstraint ~= nil and (React.createElement("uisizeconstraint", {
		key = "SizeConstraint",
		MinSize = sizeConstraint.MinSize,
		MaxSize = sizeConstraint.MaxSize,
	})), React.createElement(Group.Element, {
		enabled = props.group,
	}, props.children)))
	if not centerViaLayout then
		return content
	end
	return React.createElement("frame", {
		key = if props.name ~= nil then `{props.name}CenterWrapper` else "ContainerCenterWrapper",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = props.ZIndex,
		LayoutOrder = props.LayoutOrder,
	}, React.createElement("uilistlayout", {
		key = "CenterLayout",
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	}), content)
end)
return {
	Container = Container,
}
