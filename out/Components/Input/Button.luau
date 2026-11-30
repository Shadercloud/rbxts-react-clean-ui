-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local CleanThemeContext = TS.import(script, script.Parent.Parent.Parent, "Contexts").CleanThemeContext
local useDirection = TS.import(script, script.Parent.Parent.Parent, "Contexts", "direction.context").useDirection
local _Decorator = TS.import(script, script.Parent.Parent, "Decorator")
local BoxShadow = _Decorator.BoxShadow
local Corners = _Decorator.Corners
local Gradient = _Decorator.Gradient
local Padding = _Decorator.Padding
local Text = TS.import(script, script.Parent.Parent, "Typography").Text
local _Helpers = TS.import(script, script.Parent.Parent.Parent, "Helpers")
local ColorHelper = _Helpers.ColorHelper
local CssHelper = _Helpers.CssHelper
local SizeHelper = _Helpers.SizeHelper
local SpacingHelper = _Helpers.SpacingHelper
local TypographyHelper = _Helpers.TypographyHelper
local Icon = TS.import(script, script.Parent.Parent, "Surface").Icon
local HStack = TS.import(script, script.Parent.Parent, "Layout").HStack
local _ = TS.import(script, script.Parent.Parent, "Layout")
local Group = _.Group
local GroupContext = _.GroupContext
local _HoverButton = TS.import(script, script.Parent, "HoverButton")
local HoverButton = _HoverButton.HoverButton
local HoverButtonContext = _HoverButton.HoverButtonContext
local function resolveOwnIntentTransparency(intent, state, intents)
	if intent == nil or intent == "primary" then
		return nil
	end
	local _entry = intents
	if _entry ~= nil then
		_entry = _entry[intent]
	end
	local entry = _entry
	local _result = entry
	if _result ~= nil then
		_result = _result[state]
		if _result ~= nil then
			_result = _result.backgroundTransparency
		end
	end
	local _condition = _result
	if _condition == nil then
		local _result_1 = entry
		if _result_1 ~= nil then
			_result_1 = _result_1.default
			if _result_1 ~= nil then
				_result_1 = _result_1.backgroundTransparency
			end
		end
		_condition = _result_1
	end
	return _condition
end
local function ButtonText(props)
	local theme = React.useContext(CleanThemeContext)
	local _attributes = {
		name = "ButtonText",
		text = props.text,
	}
	local _exp = props.scale
	local _object = {}
	local _spread = theme.components.button.typography
	if _spread then
		for _k, _v in _spread do
			_object[_k] = _v
		end
	end
	local _result = props.styleOverride
	if _result ~= nil then
		_result = _result.typography
	end
	if _result then
		for _k, _v in _result do
			_object[_k] = _v
		end
	end
	_attributes.typography = TypographyHelper:getTypography(theme, _exp, _object)
	_attributes.LayoutOrder = props.LayoutOrder
	_attributes.weight = props.fontWeight
	_attributes.mirror = props.mirror
	local _exp_1 = props.intent
	local _exp_2 = if props.disabled then "disabled" else "default"
	local _exp_3 = theme.components.button.intents
	local _result_1 = props.styleOverride
	if _result_1 ~= nil then
		_result_1 = _result_1.intents
	end
	_attributes.TextColor3 = ColorHelper:getIntentColors(theme, _exp_1, _exp_2, _exp_3, _result_1).textColor
	return React.createElement(Text, _attributes)
end
local function ButtonIcon(props)
	local theme = React.useContext(CleanThemeContext)
	local _attributes = {}
	local _condition = props.name
	if _condition == nil then
		_condition = "ButtonIcon"
	end
	_attributes.name = _condition
	_attributes.scale = props.scale
	_attributes.icon = props.icon
	_attributes.spinning = props.spinning
	_attributes.speed = props.speed
	_attributes.LayoutOrder = props.LayoutOrder
	_attributes.mirror = props.mirror
	local _exp = props.intent
	local _exp_1 = if props.disabled then "disabled" else "default"
	local _exp_2 = theme.components.button.intents
	local _result = props.styleOverride
	if _result ~= nil then
		_result = _result.intents
	end
	_attributes.color = ColorHelper:getIntentColors(theme, _exp, _exp_1, _exp_2, _result).textColor
	return React.createElement(Icon, _attributes)
end
local function ButtonSurface(props)
	local theme = React.useContext(CleanThemeContext)
	local hoverButton = React.useContext(HoverButtonContext)
	local _exp = props.intent
	local _result
	if props.disabled then
		_result = "disabled"
	else
		local _result_1 = hoverButton
		if _result_1 ~= nil then
			_result_1 = _result_1.hover
		end
		_result = if _result_1 then "hover" else "default"
	end
	local _exp_1 = theme.components.button.intents
	local _result_1 = props.styleOverride
	if _result_1 ~= nil then
		_result_1 = _result_1.intents
	end
	local intentColors = ColorHelper:getIntentColors(theme, _exp, _result, _exp_1, _result_1)
	local _attributes = {
		key = "Stroke",
	}
	local _condition = intentColors.borderThickness
	if _condition == nil then
		local _result_2 = props.styleOverride
		if _result_2 ~= nil then
			_result_2 = _result_2.borderThickness
		end
		_condition = _result_2
		if _condition == nil then
			_condition = theme.components.button.borderThickness
		end
	end
	_attributes.Thickness = _condition
	_attributes.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	_attributes.Color = intentColors.borderColor
	return React.createElement(React.Fragment, nil, React.createElement("uistroke", _attributes), React.createElement(Gradient, {
		value = intentColors.backgroundGradient,
	}))
end
local Button = React.forwardRef(function(props, ref)
	local theme = React.useContext(CleanThemeContext)
	local group = React.useContext(GroupContext)
	local dir = useDirection(props.mirror)
	local padding = SpacingHelper:GetResolvedPadding(theme, props)
	local resolveSurface = function(state)
		local _exp = props.intent
		local _exp_1 = state
		local _exp_2 = theme.components.button.intents
		local _result = props.styleOverride
		if _result ~= nil then
			_result = _result.intents
		end
		local intentColors = ColorHelper:getIntentColors(theme, _exp, _exp_1, _exp_2, _result)
		local backgroundImage = CssHelper:resolveBackgroundImage(intentColors.backgroundImage)
		local _exp_3 = props.intent
		local _exp_4 = state
		local _result_1 = props.styleOverride
		if _result_1 ~= nil then
			_result_1 = _result_1.intents
		end
		local _condition = resolveOwnIntentTransparency(_exp_3, _exp_4, _result_1)
		if _condition == nil then
			_condition = resolveOwnIntentTransparency(props.intent, state, theme.components.button.intents)
		end
		local intentBackgroundTransparency = _condition
		local _object = {}
		local _left = "BackgroundTransparency"
		local _condition_1 = props.BackgroundTransparency
		if _condition_1 == nil then
			local _result_2 = props.styleOverride
			if _result_2 ~= nil then
				_result_2 = _result_2.backgroundTransparency
			end
			_condition_1 = _result_2
			if _condition_1 == nil then
				_condition_1 = intentBackgroundTransparency
				if _condition_1 == nil then
					_condition_1 = theme.components.button.backgroundTransparency
				end
			end
		end
		_object[_left] = _condition_1
		_object.BackgroundColor3 = intentColors.backgroundColor
		_object.Image = backgroundImage.Image
		_object.ImageColor3 = backgroundImage.ImageColor3
		_object.ImageTransparency = backgroundImage.ImageTransparency
		_object.ScaleType = backgroundImage.ScaleType
		_object.SliceCenter = backgroundImage.SliceCenter
		_object.SliceScale = backgroundImage.SliceScale
		_object.TileSize = backgroundImage.TileSize
		return _object
	end
	local _attributes = {}
	local _condition = props.name
	if _condition == nil then
		_condition = "Button"
	end
	_attributes.name = _condition
	_attributes.ref = ref
	_attributes.disableHover = props.disabled
	_attributes.pressOn = props.pressOn
	_attributes.onRelease = props.onRelease
	local _object = {}
	local _spread = props.Event
	if _spread then
		for _k, _v in _spread do
			_object[_k] = _v
		end
	end
	_object.Activated = function(button, inputObject, clickCount)
		if props.disabled then
			return nil
		end
		local _result = props.Event
		if _result ~= nil then
			_result = _result.Activated
			if _result ~= nil then
				_result(button, inputObject, clickCount)
			end
		end
	end
	_attributes.Event = _object
	local _object_1 = table.clone(resolveSurface(if props.disabled then "disabled" else "default"))
	setmetatable(_object_1, nil)
	_object_1.Active = not props.disabled
	local _left = "Modal"
	local _condition_1 = props.modal
	if _condition_1 == nil then
		_condition_1 = false
	end
	_object_1[_left] = _condition_1
	local _left_1 = "Size"
	local _result
	if props.width ~= nil then
		_result = SizeHelper:GetSize({
			width = props.width,
		})
	else
		local _result_1
		if props.group then
			local _result_2 = group
			if _result_2 ~= nil then
				_result_2 = _result_2.size
				if _result_2 ~= nil then
					_result_2 = _result_2.X
				end
			end
			local _condition_2 = _result_2
			if _condition_2 == nil then
				_condition_2 = 0
			end
			_result_1 = _condition_2
		else
			_result_1 = 0
		end
		_result = UDim2.fromOffset(_result_1, 0)
	end
	_object_1[_left_1] = _result
	_object_1.AutomaticSize = if props.width ~= nil then SizeHelper:GetAutoSize({
		width = props.width,
	}) elseif props.fill then Enum.AutomaticSize.Y else Enum.AutomaticSize.XY
	_object_1.AutoButtonColor = false
	_object_1.LayoutOrder = props.LayoutOrder
	_object_1.ZIndex = props.ZIndex
	_object_1.BorderSizePixel = 0
	_attributes.default = _object_1
	_attributes.hover = if props.disabled then nil else resolveSurface("hover")
	local _attributes_1 = {}
	local _result_1 = props.styleOverride
	if _result_1 ~= nil then
		_result_1 = _result_1.cornerRadius
	end
	local _condition_2 = _result_1
	if _condition_2 == nil then
		_condition_2 = theme.components.button.cornerRadius
	end
	_attributes_1.radius = _condition_2
	local _exp = React.createElement(Corners, _attributes_1)
	local _exp_1 = props.fill and React.createElement("uiflexitem", {
		key = "FlexItem",
		FlexMode = Enum.UIFlexMode.Fill,
	})
	local _exp_2 = React.createElement(ButtonSurface, {
		intent = props.intent,
		disabled = props.disabled,
		styleOverride = props.styleOverride,
	})
	local _attributes_2 = table.clone(props)
	setmetatable(_attributes_2, nil)
	local _result_2 = props.styleOverride
	if _result_2 ~= nil then
		_result_2 = _result_2.boxShadow
	end
	local _condition_3 = _result_2
	if _condition_3 == nil then
		_condition_3 = theme.components.button.boxShadow
	end
	_attributes_2.value = _condition_3
	local _exp_3 = React.createElement(BoxShadow, _attributes_2)
	local _attributes_3 = table.clone(props)
	setmetatable(_attributes_3, nil)
	return React.createElement(HoverButton, _attributes, _exp, _exp_1, _exp_2, _exp_3, React.createElement(Padding, _attributes_3), React.createElement(Group.Element, {
		enabled = props.group,
		padding = padding,
	}, (props.icon ~= nil or props.text ~= nil) and React.createElement(HStack, {
		valign = "Center",
		spacing = props.spacing,
		Wraps = false,
		HorizontalAlignment = if props.fill or props.width ~= nil then Enum.HorizontalAlignment.Center else nil,
		mirror = props.mirror,
	}, props.icon ~= nil and React.createElement(ButtonIcon, {
		LayoutOrder = dir.flipLayoutOrder(1),
		scale = props.scale,
		intent = props.intent,
		disabled = props.disabled,
		icon = props.icon,
		mirror = props.mirror,
		spinning = props.spinning,
		styleOverride = props.styleOverride,
	}), props.text ~= nil and React.createElement(ButtonText, {
		LayoutOrder = dir.flipLayoutOrder(2),
		text = props.text,
		fontWeight = props.fontWeight,
		intent = props.intent,
		disabled = props.disabled,
		scale = props.scale,
		mirror = props.mirror,
		styleOverride = props.styleOverride,
	})), props.children))
end)
Button.Text = ButtonText
Button.Icon = ButtonIcon
return {
	Button = Button,
}
