-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local useTween = TS.import(script, TS.getModule(script, "@rbxts", "react-ripple").src).useTween
local CleanThemeContext = TS.import(script, script.Parent.Parent.Parent, "Contexts").CleanThemeContext
local useDirection = TS.import(script, script.Parent.Parent.Parent, "Contexts", "direction.context").useDirection
local FieldsetContext = TS.import(script, script.Parent.Parent, "Layout").FieldsetContext
local _Decorator = TS.import(script, script.Parent.Parent, "Decorator")
local Corners = _Decorator.Corners
local BoxShadow = _Decorator.BoxShadow
local _Helpers = TS.import(script, script.Parent.Parent.Parent, "Helpers")
local ColorHelper = _Helpers.ColorHelper
local SizeHelper = _Helpers.SizeHelper
local function lerpUDim(from, to, alpha)
	return UDim.new(from.Scale + (to.Scale - from.Scale) * alpha, from.Offset + (to.Offset - from.Offset) * alpha)
end
local function Switch(props)
	local theme = React.useContext(CleanThemeContext)
	local fieldset = React.useContext(FieldsetContext)
	local _condition = props.disabled == true
	if not _condition then
		local _result = fieldset
		if _result ~= nil then
			_result = _result.disabled
		end
		_condition = _result == true
	end
	local disabled = _condition
	local switchTheme = theme.components.switch
	local dir = useDirection(props.mirror)
	local controlled = props.checked ~= nil
	local _condition_1 = props.defaultChecked
	if _condition_1 == nil then
		_condition_1 = false
	end
	local internalChecked, setInternalChecked = React.useState(_condition_1)
	local checked = if controlled then props.checked == true else internalChecked
	local requestChange = function(value)
		if disabled then
			return nil
		end
		if not controlled then
			setInternalChecked(value)
		end
		local _result = props.onChange
		if _result ~= nil then
			_result(value)
		end
	end
	local toggleRef = React.useRef()
	toggleRef.current = function()
		return requestChange(not checked)
	end
	React.useEffect(function()
		if not fieldset then
			return nil
		end
		local _connection = fieldset.labelActivated
		if _connection ~= nil then
			_connection = _connection.Event:Connect(function()
				local _result = toggleRef.current
				if _result ~= nil then
					_result()
				end
			end)
		end
		local connection = _connection
		return function()
			local _result = connection
			if _result ~= nil then
				_result:Disconnect()
			end
		end
	end, { fieldset })
	local duration = switchTheme.animation.duration
	local progress, progressTween = useTween(if checked then 1 else 0, {
		duration = duration,
	})
	React.useEffect(function()
		local goal = if checked then 1 else 0
		progressTween:setGoal(goal, {
			duration = duration,
		})
		if duration == 0 then
			progressTween:setPosition(goal)
		end
		progressTween:start()
	end, { checked, duration, progressTween })
	local onColors = ColorHelper:getIntentColors(theme, props.intent, if disabled then "disabled" else "default", switchTheme.track.intents)
	local offBackgroundColor = switchTheme.track.backgroundColor
	local offBorderColor = switchTheme.track.borderColor
	local trackBackgroundColor = progress:map(function(value)
		return offBackgroundColor:Lerp(onColors.backgroundColor, value)
	end)
	local trackBorderColor = progress:map(function(value)
		return offBorderColor:Lerp(onColors.borderColor, value)
	end)
	local trackWidth = SizeHelper:toUDim(switchTheme.width)
	local trackHeight = SizeHelper:toUDim(switchTheme.height)
	local inset = SizeHelper:toUDim(switchTheme.thumb.inset)
	local insetDoubled = inset + inset
	local thumbDiameter = trackHeight - insetDoubled
	local thumbOffX = inset
	local thumbOnX = trackWidth - inset - thumbDiameter
	local thumbPosition = progress:map(function(value)
		return dir.flipPosition(UDim2.new(lerpUDim(thumbOffX, thumbOnX, value), UDim.new(0.5, 0)))
	end)
	local _attributes = {}
	local _condition_2 = props.name
	if _condition_2 == nil then
		_condition_2 = "Switch"
	end
	_attributes.key = _condition_2
	_attributes.Active = not disabled
	_attributes.Selectable = not disabled
	_attributes.AutoButtonColor = false
	_attributes.Size = UDim2.new(trackWidth, trackHeight)
	_attributes.ZIndex = props.ZIndex
	_attributes.LayoutOrder = props.LayoutOrder
	_attributes.BorderSizePixel = 0
	_attributes.BackgroundColor3 = trackBackgroundColor
	local _result
	if disabled then
		_result = switchTheme.disabledTransparency
	else
		local _condition_3 = props.BackgroundTransparency
		if _condition_3 == nil then
			_condition_3 = switchTheme.track.backgroundTransparency
		end
		_result = _condition_3
	end
	_attributes.BackgroundTransparency = _result
	_attributes.Event = {
		Activated = function()
			requestChange(not checked)
		end,
	}
	return React.createElement("imagebutton", _attributes, React.createElement(Corners, {
		radius = switchTheme.cornerRadius,
	}), React.createElement("uistroke", {
		key = "TrackStroke",
		Thickness = switchTheme.borderThickness,
		BorderStrokePosition = Enum.BorderStrokePosition.Inner,
		Color = trackBorderColor,
	}), React.createElement("frame", {
		key = "Thumb",
		Position = thumbPosition,
		AnchorPoint = dir.flipAnchorPoint(Vector2.new(0, 0.5)),
		Size = UDim2.new(thumbDiameter, thumbDiameter),
		BackgroundColor3 = switchTheme.thumb.backgroundColor,
		BackgroundTransparency = if disabled then switchTheme.disabledTransparency else switchTheme.thumb.backgroundTransparency,
		BorderSizePixel = 0,
	}, React.createElement("uistroke", {
		key = "ThumbStroke",
		Thickness = switchTheme.thumb.borderThickness,
		Color = switchTheme.thumb.borderColor,
	}), React.createElement(Corners, {
		radius = switchTheme.thumb.cornerRadius,
	}), React.createElement(BoxShadow, {
		["box-shadow"] = switchTheme.thumb.boxShadow,
		mirror = props.mirror,
	})))
end
return {
	Switch = Switch,
}
