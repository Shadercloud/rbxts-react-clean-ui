-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local _react = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local React = _react
local useRef = _react.useRef
local useState = _react.useState
local CleanThemeContext = TS.import(script, script.Parent.Parent.Parent, "Contexts").CleanThemeContext
local useDirection = TS.import(script, script.Parent.Parent.Parent, "Contexts", "direction.context").useDirection
local _Helpers = TS.import(script, script.Parent.Parent.Parent, "Helpers")
local CssHelper = _Helpers.CssHelper
local TypographyHelper = _Helpers.TypographyHelper
local _Decorator = TS.import(script, script.Parent.Parent, "Decorator")
local Corners = _Decorator.Corners
local Gradient = _Decorator.Gradient
local Padding = _Decorator.Padding
local _Layout = TS.import(script, script.Parent.Parent, "Layout")
local FieldsetContext = _Layout.FieldsetContext
local FlexItem = _Layout.FlexItem
local HStack = _Layout.HStack
local Icon = TS.import(script, script.Parent.Parent, "Surface").Icon
local PreferredTextSizePin = TS.import(script, script.Parent.Parent, "Typography", "PinTextSize.preferred").PreferredTextSizePin
local _Input_field = TS.import(script, script.Parent, "Input.field")
local FieldBoxShadow = _Input_field.FieldBoxShadow
local FieldInnerShadow = _Input_field.FieldInnerShadow
local resolveFieldState = _Input_field.resolveFieldState
local resolveFieldStateStyle = _Input_field.resolveFieldStateStyle
local _Input_validation = TS.import(script, script.Parent, "Input.validation")
local resolveClampedText = _Input_validation.resolveClampedText
local resolveValidatedText = _Input_validation.resolveValidatedText
local function Input(props)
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
	local dir = useDirection(props.mirror)
	local _labelActivated = fieldset
	if _labelActivated ~= nil then
		_labelActivated = _labelActivated.labelActivated
	end
	local labelActivated = _labelActivated
	local ref = useRef()
	local value, setValue = useState(props.value)
	local focused, setFocused = useState(false)
	local hovered, setHovered = useState(false)
	local lastValidText = useRef(props.value)
	local focusedRef = useRef(false)
	local heldText = useRef()
	local reportedTexts = useRef({})
	local sourceText = if props.controlled then props.value else value
	local _condition_1 = heldText.current
	if _condition_1 == nil then
		_condition_1 = sourceText
	end
	local displayText = _condition_1
	local writtenText = useRef()
	if not focusedRef.current and heldText.current == nil then
		writtenText.current = displayText
	end
	local _condition_2 = props.PlaceholderText
	if _condition_2 == nil then
		_condition_2 = props.placeholder
	end
	local placeholderText = _condition_2
	local directionText = if focused then value else displayText
	local textDirection = dir.getTextDirection(if directionText ~= "" then directionText elseif type(placeholderText) == "string" then placeholderText else "")
	local textXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	local resolvedTextXAlignment = if not dir.mirrored then textXAlignment elseif type(textXAlignment) == "string" then dir.flipSide(textXAlignment) elseif typeof(textXAlignment) == "EnumItem" then dir.flipTextXAlignment(textXAlignment) else textXAlignment:map(dir.flipTextXAlignment)
	local inputTheme = theme.components.input
	local stateStyle = resolveFieldStateStyle(inputTheme.states, resolveFieldState(disabled, focused, hovered))
	local _condition_3 = stateStyle.borderThickness
	if _condition_3 == nil then
		_condition_3 = inputTheme.borderThickness
	end
	local borderThickness = _condition_3
	local typography = TypographyHelper:getTypography(theme, props.scale, theme.components.input.typography)
	local placeholderTypography = TypographyHelper:getTypography(theme, props.scale, theme.components.input.placeholder)
	local backgroundImage = CssHelper:resolveBackgroundImage(theme.components.input.backgroundImage)
	React.useEffect(function()
		if not labelActivated then
			return nil
		end
		local connection = labelActivated.Event:Connect(function()
			if disabled then
				return nil
			end
			local _result = ref.current
			if _result ~= nil then
				_result:CaptureFocus()
			end
		end)
		return function()
			return connection:Disconnect()
		end
	end, { labelActivated, ref, disabled })
	React.useEffect(function()
		if disabled then
			local _result = ref.current
			if _result ~= nil then
				_result:ReleaseFocus()
			end
		end
	end, { disabled })
	React.useEffect(function()
		local textBox = ref.current
		if focusedRef.current or heldText.current == nil or textBox == nil then
			return nil
		end
		if textBox.Text ~= sourceText and reportedTexts.current[sourceText] ~= nil then
			return nil
		end
		heldText.current = nil
		writtenText.current = sourceText
		if textBox.Text ~= sourceText then
			textBox.Text = sourceText
		end
	end, { focused, sourceText })
	local _attributes = table.clone(props)
	setmetatable(_attributes, nil)
	local _exp = React.createElement(Padding, _attributes)
	local _exp_1 = props.icon ~= nil and (React.createElement(Icon, {
		name = "InputIcon",
		icon = props.icon,
		mirror = props.mirror,
		color = theme.components.input.iconColor,
		LayoutOrder = if dir.mirrored then 1 else nil,
	}))
	local _attributes_1 = {
		key = "TextBox",
		ref = ref,
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		TextXAlignment = resolvedTextXAlignment,
		TextDirection = textDirection,
		FontFace = TypographyHelper:toFontFace(typography.fontFace or typography.font, typography.weight or Enum.FontWeight.Regular),
		FontSize = typography.size,
		PlaceholderText = placeholderText,
		PlaceholderColor3 = props.PlaceholderColor3 or placeholderTypography.color,
		TextScaled = props.TextScaled,
		LineHeight = typography.lineHeight,
		Text = displayText,
		TextColor3 = props.TextColor3 or typography.color or theme.colors.intents.primary.default.textColor,
	}
	local _condition_4 = props.TextTransparency
	if _condition_4 == nil then
		_condition_4 = typography.transparency
	end
	_attributes_1.TextTransparency = _condition_4
	_attributes_1.Active = props.Active
	_attributes_1.Archivable = props.Archivable
	_attributes_1.BorderColor3 = props.BorderColor3
	_attributes_1.BorderMode = props.BorderMode
	_attributes_1.BorderSizePixel = if props.BorderSizePixel == nil then 0 else props.BorderSizePixel
	_attributes_1.ClipsDescendants = props.ClipsDescendants
	_attributes_1.Rotation = props.Rotation
	_attributes_1.Selectable = props.Selectable
	_attributes_1.SelectionImageObject = props.SelectionImageObject
	_attributes_1.SizeConstraint = props.SizeConstraint
	_attributes_1.Tag = props.Tag
	_attributes_1.AutoLocalize = props.AutoLocalize
	_attributes_1.RootLocalizationTable = props.RootLocalizationTable
	_attributes_1.NextSelectionDown = props.NextSelectionDown
	_attributes_1.NextSelectionLeft = props.NextSelectionLeft
	_attributes_1.NextSelectionRight = props.NextSelectionRight
	_attributes_1.NextSelectionUp = props.NextSelectionUp
	_attributes_1.SelectionGroup = props.SelectionGroup
	_attributes_1.SelectionOrder = props.SelectionOrder
	local _condition_5 = props.ClearTextOnFocus
	if _condition_5 == nil then
		_condition_5 = false
	end
	_attributes_1.ClearTextOnFocus = _condition_5
	_attributes_1.CursorPosition = props.CursorPosition
	_attributes_1.MultiLine = props.MultiLine
	_attributes_1.SelectionStart = props.SelectionStart
	_attributes_1.ShowNativeInput = props.ShowNativeInput
	_attributes_1.TextEditable = if disabled then false else props.TextEditable
	_attributes_1.Interactable = if disabled then false else nil
	_attributes_1.TextTruncate = props.TextTruncate
	_attributes_1.RichText = props.RichText
	local _object = {}
	local _spread = props.Event
	if _spread then
		for _k, _v in _spread do
			_object[_k] = _v
		end
	end
	_object.Focused = function(rbx)
		focusedRef.current = true
		writtenText.current = nil
		heldText.current = displayText
		table.clear(reportedTexts.current)
		setFocused(true)
		local _result = props.Event
		if _result ~= nil then
			_result = _result.Focused
			if _result ~= nil then
				_result(rbx)
			end
		end
	end
	_object.FocusLost = function(rbx, enterPressed, inputThatCausedFocusLoss)
		local clampedText = resolveClampedText(props.validation, rbx.Text, props.min, props.max)
		if clampedText ~= nil then
			lastValidText.current = clampedText
			writtenText.current = clampedText
			ref.current.Text = clampedText
			reportedTexts.current[clampedText] = true
			setValue(clampedText)
			local _result = props.onChange
			if _result ~= nil then
				_result(clampedText)
			end
		end
		focusedRef.current = false
		setFocused(false)
		local _result = props.Event
		if _result ~= nil then
			_result = _result.FocusLost
			if _result ~= nil then
				_result(rbx, enterPressed, inputThatCausedFocusLoss)
			end
		end
	end
	_attributes_1.Event = _object
	local _object_1 = {}
	local _spread_1 = props.Change
	if _spread_1 then
		for _k, _v in _spread_1 do
			_object_1[_k] = _v
		end
	end
	_object_1.Text = function(rbx)
		local resolved = resolveValidatedText(props.validation, rbx.Text, lastValidText.current)
		if resolved ~= rbx.Text then
			ref.current.Text = resolved
			return nil
		end
		local userEdit = if focusedRef.current then rbx.Text ~= lastValidText.current else rbx.Text ~= writtenText.current
		lastValidText.current = rbx.Text
		setValue(rbx.Text)
		if userEdit then
			local _current = reportedTexts.current
			local _text = rbx.Text
			_current[_text] = true
			local _result = props.onChange
			if _result ~= nil then
				_result(rbx.Text)
			end
		end
		local _result = props.Change
		if _result ~= nil then
			_result = _result.Text
			if _result ~= nil then
				_result(rbx)
			end
		end
	end
	_attributes_1.Change = _object_1
	local content = (React.createElement(React.Fragment, nil, _exp, React.createElement(HStack, {
		valign = "Center",
		Wraps = false,
		mirror = props.mirror,
	}, _exp_1, React.createElement(FlexItem, {
		mirror = props.mirror,
	}, React.createElement("textbox", _attributes_1, React.createElement(PreferredTextSizePin, {
		size = typography.size,
		scaled = props.TextScaled,
	}))))))
	local _attributes_2 = {}
	local _condition_6 = props.name
	if _condition_6 == nil then
		_condition_6 = "Input"
	end
	_attributes_2.key = _condition_6
	_attributes_2.Size = props.Size or UDim2.fromScale(1, 0)
	_attributes_2.AutomaticSize = Enum.AutomaticSize.Y
	_attributes_2.BackgroundColor3 = stateStyle.backgroundColor or inputTheme.backgroundColor
	local _condition_7 = stateStyle.backgroundTransparency
	if _condition_7 == nil then
		_condition_7 = inputTheme.backgroundTransparency
		if _condition_7 == nil then
			_condition_7 = 1
		end
	end
	_attributes_2.BackgroundTransparency = _condition_7
	_attributes_2.AnchorPoint = props.AnchorPoint
	_attributes_2.Position = props.Position
	_attributes_2.LayoutOrder = props.LayoutOrder
	_attributes_2.Visible = props.Visible
	_attributes_2.ZIndex = props.ZIndex
	_attributes_2.BorderSizePixel = 0
	_attributes_2.Image = backgroundImage.Image
	_attributes_2.ImageColor3 = backgroundImage.ImageColor3
	_attributes_2.ImageTransparency = backgroundImage.ImageTransparency
	_attributes_2.ScaleType = backgroundImage.ScaleType
	_attributes_2.SliceCenter = backgroundImage.SliceCenter
	_attributes_2.SliceScale = backgroundImage.SliceScale
	_attributes_2.TileSize = backgroundImage.TileSize
	_attributes_2.Event = {
		MouseEnter = function()
			return setHovered(true)
		end,
		MouseLeave = function()
			return setHovered(false)
		end,
	}
	return React.createElement("imagelabel", _attributes_2, React.createElement("uistroke", {
		key = "Stroke",
		Thickness = borderThickness,
		BorderStrokePosition = Enum.BorderStrokePosition.Inner,
		Color = stateStyle.borderColor or inputTheme.borderColor,
	}), React.createElement(Corners, {
		radius = inputTheme.cornerRadius,
	}), React.createElement(Gradient, {
		value = stateStyle.backgroundGradient or inputTheme.backgroundGradient,
	}), React.createElement(FieldBoxShadow, {
		value = inputTheme.boxShadow,
		mirror = props.mirror,
	}), if inputTheme.innerShadow == nil then content else (React.createElement(React.Fragment, nil, React.createElement(FieldInnerShadow, {
		value = inputTheme.innerShadow,
		cornerRadius = inputTheme.cornerRadius,
		inset = borderThickness,
	}), React.createElement("frame", {
		key = "Content",
		Size = UDim2.fromScale(1, 1),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, content))))
end
return {
	Input = Input,
}
