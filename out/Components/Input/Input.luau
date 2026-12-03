-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local _react = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local React = _react
local useRef = _react.useRef
local useState = _react.useState
local _services = TS.import(script, TS.getModule(script, "@rbxts", "services"))
local RunService = _services.RunService
local UserInputService = _services.UserInputService
local _Contexts = TS.import(script, script.Parent.Parent.Parent, "Contexts")
local CleanThemeContext = _Contexts.CleanThemeContext
local useUiScale = _Contexts.useUiScale
local useDirection = TS.import(script, script.Parent.Parent.Parent, "Contexts", "direction.context").useDirection
local _Helpers = TS.import(script, script.Parent.Parent.Parent, "Helpers")
local CssHelper = _Helpers.CssHelper
local GuiHelper = _Helpers.GuiHelper
local TypographyHelper = _Helpers.TypographyHelper
local toScreenPixels = _Helpers.toScreenPixels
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
local _Input_scroll = TS.import(script, script.Parent, "Input.scroll")
local INPUT_CARET_MARGIN = _Input_scroll.INPUT_CARET_MARGIN
local resolveInputCaretText = _Input_scroll.resolveInputCaretText
local resolveInputRightToLeftRun = _Input_scroll.resolveInputRightToLeftRun
local resolveInputScroll = _Input_scroll.resolveInputScroll
local resolveInputScrollAnchor = _Input_scroll.resolveInputScrollAnchor
local _Input_validation = TS.import(script, script.Parent, "Input.validation")
local resolveClampedText = _Input_validation.resolveClampedText
local resolveValidatedText = _Input_validation.resolveValidatedText
local MEASURE_WIDTH = 100000
local REMEASURE_FRAMES = 3
local PreferredInput = Enum.PreferredInput
local isTouchPreferred = function()
	return PreferredInput ~= nil and UserInputService.PreferredInput == PreferredInput.Touch
end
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
	local uiScale = useUiScale()
	local _labelActivated = fieldset
	if _labelActivated ~= nil then
		_labelActivated = _labelActivated.labelActivated
	end
	local labelActivated = _labelActivated
	local ref = useRef()
	local value, setValue = useState(props.value)
	local focused, setFocused = useState(false)
	local hovered, setHovered = useState(false)
	local touchPreferred, setTouchPreferred = useState(isTouchPreferred)
	local lastValidText = useRef(props.value)
	local focusedRef = useRef(false)
	local heldText = useRef()
	local reportedTexts = useRef({})
	local clipRef = useRef()
	local probeRef = useRef()
	local windowLeft = useRef()
	local textLayout, setTextLayout = useState()
	local textLayoutRef = useRef()
	local remeasure = useRef()
	local remeasureFrames = useRef(0)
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
	local fontFace = TypographyHelper:toFontFace(typography.fontFace or typography.font, typography.weight or Enum.FontWeight.Regular)
	local backgroundImage = CssHelper:resolveBackgroundImage(theme.components.input.backgroundImage)
	local follows = props.ClipsDescendants ~= false and props.TextScaled ~= true and props.MultiLine ~= true
	local applyTextLayout = function(layout)
		local current = textLayoutRef.current
		if current == layout or (current ~= nil and layout ~= nil and current.size == layout.size and current.position == layout.position) then
			return nil
		end
		textLayoutRef.current = layout
		setTextLayout(layout)
	end
	local scheduleRemeasure
	local updateTextLayout = function()
		local textBox = ref.current
		local clip = clipRef.current
		if textBox == nil or clip == nil then
			return nil
		end
		local isFocused = textBox:IsFocused()
		if not isFocused then
			windowLeft.current = nil
		end
		local text = textBox.Text
		local viewWidth = clip.AbsoluteSize.X
		local cursorPosition = textBox.CursorPosition
		if not follows or text == "" or not (viewWidth > 0) or not (type(cursorPosition) == "number") then
			applyTextLayout(nil)
			return nil
		end
		local caretWidth
		local probe = probeRef.current
		if isFocused and probe ~= nil then
			local caretText = resolveInputCaretText(text, cursorPosition)
			if caretText ~= nil then
				if probe.Text ~= caretText then
					probe.Text = caretText
					scheduleRemeasure()
				end
				caretWidth = if caretText == "" then 0 else probe.TextBounds.X
			end
		end
		local alignment = textBox.TextXAlignment.Name
		local rightToLeft = resolveInputRightToLeftRun(text, textBox.TextDirection.Name)
		local scroll = resolveInputScroll({
			viewWidth = viewWidth,
			textWidth = textBox.TextBounds.X,
			margin = toScreenPixels(INPUT_CARET_MARGIN, uiScale),
			alignment = alignment,
			anchor = resolveInputScrollAnchor(rightToLeft),
			focused = isFocused,
			caretWidth = caretWidth,
			rightToLeft = rightToLeft,
			previous = windowLeft.current,
		})
		if scroll == nil then
			windowLeft.current = nil
			applyTextLayout(nil)
			return nil
		end
		if isFocused then
			windowLeft.current = scroll.windowLeft
		end
		applyTextLayout({
			size = scroll.boxWidth / viewWidth,
			position = -scroll.windowLeft / viewWidth,
		})
	end
	local updateTextLayoutRef = useRef(updateTextLayout)
	updateTextLayoutRef.current = updateTextLayout
	function scheduleRemeasure()
		remeasureFrames.current = REMEASURE_FRAMES
		if remeasure.current ~= nil then
			return nil
		end
		remeasure.current = RunService.Heartbeat:Connect(function()
			remeasureFrames.current -= 1
			if remeasureFrames.current <= 0 then
				local _result = remeasure.current
				if _result ~= nil then
					_result:Disconnect()
				end
				remeasure.current = nil
			end
			updateTextLayoutRef.current()
		end)
	end
	React.useEffect(function()
		return function()
			local _result = remeasure.current
			if _result ~= nil then
				_result:Disconnect()
			end
			remeasure.current = nil
		end
	end, {})
	React.useEffect(function()
		updateTextLayoutRef.current()
	end, { follows, dir.mirrored, uiScale, resolvedTextXAlignment, textDirection })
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
		if PreferredInput == nil then
			return nil
		end
		local update = function()
			return setTouchPreferred(isTouchPreferred())
		end
		update()
		local connection = UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(update)
		return function()
			return connection:Disconnect()
		end
	end, {})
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
	local focusField = function()
		local textBox = ref.current
		if not disabled and textBox ~= nil and textBox.TextEditable and not textBox:IsFocused() then
			textBox:CaptureFocus()
		end
	end
	local textPress = touchPreferred and not disabled and not focused
	local mousePress = function(_, input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return nil
		end
		local clip = clipRef.current
		if not textPress and clip ~= nil and GuiHelper:isPointInsideGuiObject(clip, Vector2.new(input.Position.X, input.Position.Y)) then
			return nil
		end
		focusField()
	end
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
		key = "TextClip",
		ref = clipRef,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}
	local _condition_4 = props.ClipsDescendants
	if _condition_4 == nil then
		_condition_4 = true
	end
	_attributes_1.ClipsDescendants = _condition_4
	_attributes_1.Change = {
		AbsoluteSize = function()
			return updateTextLayoutRef.current()
		end,
	}
	local _attributes_2 = {
		key = "TextBox",
		ref = ref,
		Size = if textLayout ~= nil then UDim2.fromScale(textLayout.size, 0) else UDim2.fromScale(1, 0),
		Position = if textLayout ~= nil then UDim2.fromScale(textLayout.position, 0) else UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		TextXAlignment = resolvedTextXAlignment,
		TextDirection = textDirection,
		FontFace = fontFace,
		FontSize = typography.size,
		PlaceholderText = placeholderText,
		PlaceholderColor3 = props.PlaceholderColor3 or placeholderTypography.color,
		TextScaled = props.TextScaled,
		LineHeight = typography.lineHeight,
		Text = displayText,
		TextColor3 = props.TextColor3 or typography.color or theme.colors.intents.primary.default.textColor,
	}
	local _condition_5 = props.TextTransparency
	if _condition_5 == nil then
		_condition_5 = typography.transparency
	end
	_attributes_2.TextTransparency = _condition_5
	_attributes_2.Active = props.Active
	_attributes_2.Archivable = props.Archivable
	_attributes_2.BorderColor3 = props.BorderColor3
	_attributes_2.BorderMode = props.BorderMode
	_attributes_2.BorderSizePixel = if props.BorderSizePixel == nil then 0 else props.BorderSizePixel
	_attributes_2.ClipsDescendants = props.ClipsDescendants
	_attributes_2.Rotation = props.Rotation
	_attributes_2.Selectable = props.Selectable
	_attributes_2.SelectionImageObject = props.SelectionImageObject
	_attributes_2.SizeConstraint = props.SizeConstraint
	_attributes_2.Tag = props.Tag
	_attributes_2.AutoLocalize = props.AutoLocalize
	_attributes_2.RootLocalizationTable = props.RootLocalizationTable
	_attributes_2.NextSelectionDown = props.NextSelectionDown
	_attributes_2.NextSelectionLeft = props.NextSelectionLeft
	_attributes_2.NextSelectionRight = props.NextSelectionRight
	_attributes_2.NextSelectionUp = props.NextSelectionUp
	_attributes_2.SelectionGroup = props.SelectionGroup
	_attributes_2.SelectionOrder = props.SelectionOrder
	local _condition_6 = props.ClearTextOnFocus
	if _condition_6 == nil then
		_condition_6 = false
	end
	_attributes_2.ClearTextOnFocus = _condition_6
	_attributes_2.CursorPosition = props.CursorPosition
	_attributes_2.MultiLine = props.MultiLine
	_attributes_2.SelectionStart = props.SelectionStart
	_attributes_2.ShowNativeInput = props.ShowNativeInput
	_attributes_2.TextEditable = if disabled then false else props.TextEditable
	_attributes_2.Interactable = if disabled then false else nil
	_attributes_2.TextTruncate = props.TextTruncate
	_attributes_2.RichText = props.RichText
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
		updateTextLayoutRef.current()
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
		updateTextLayoutRef.current()
		local _result = props.Event
		if _result ~= nil then
			_result = _result.FocusLost
			if _result ~= nil then
				_result(rbx, enterPressed, inputThatCausedFocusLoss)
			end
		end
	end
	_attributes_2.Event = _object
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
	_object_1.CursorPosition = function(rbx)
		updateTextLayoutRef.current()
		local _result = props.Change
		if _result ~= nil then
			_result = _result.CursorPosition
			if _result ~= nil then
				_result(rbx)
			end
		end
	end
	_object_1.TextBounds = function(rbx)
		updateTextLayoutRef.current()
		local _result = props.Change
		if _result ~= nil then
			_result = _result.TextBounds
			if _result ~= nil then
				_result(rbx)
			end
		end
	end
	_attributes_2.Change = _object_1
	local content = (React.createElement(React.Fragment, nil, _exp, React.createElement(HStack, {
		valign = "Center",
		Wraps = false,
		mirror = if dir.mirrored then false else props.mirror,
	}, _exp_1, React.createElement(FlexItem, {
		mode = "Fill",
		AutomaticSize = Enum.AutomaticSize.Y,
		mirror = props.mirror,
	}, React.createElement("frame", _attributes_1, React.createElement("textbox", _attributes_2, React.createElement(PreferredTextSizePin, {
		size = typography.size,
		scaled = props.TextScaled,
	})), React.createElement("imagebutton", {
		key = "TextPress",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Selectable = false,
		Visible = textPress,
		ZIndex = 2,
		Event = {
			InputBegan = mousePress,
			TouchTap = focusField,
		},
	}), follows and (React.createElement("frame", {
		key = "CaretMeasure",
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
	}, React.createElement("textlabel", {
		key = "CaretProbe",
		ref = probeRef,
		Size = UDim2.fromOffset(MEASURE_WIDTH, 1000),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		TextTransparency = 1,
		Active = false,
		Interactable = false,
		Selectable = false,
		AutoLocalize = false,
		FontFace = fontFace,
		FontSize = typography.size,
		LineHeight = typography.lineHeight,
		RichText = props.RichText,
		TextXAlignment = Enum.TextXAlignment.Left,
		Change = {
			TextBounds = function()
				return updateTextLayoutRef.current()
			end,
		},
	}, React.createElement(PreferredTextSizePin, {
		size = typography.size,
		scaled = props.TextScaled,
	})))))))))
	local _attributes_3 = {}
	local _condition_7 = props.name
	if _condition_7 == nil then
		_condition_7 = "Input"
	end
	_attributes_3.key = _condition_7
	_attributes_3.Size = props.Size or UDim2.fromScale(1, 0)
	_attributes_3.AutomaticSize = Enum.AutomaticSize.Y
	_attributes_3.BackgroundColor3 = stateStyle.backgroundColor or inputTheme.backgroundColor
	local _condition_8 = stateStyle.backgroundTransparency
	if _condition_8 == nil then
		_condition_8 = inputTheme.backgroundTransparency
		if _condition_8 == nil then
			_condition_8 = 1
		end
	end
	_attributes_3.BackgroundTransparency = _condition_8
	_attributes_3.AnchorPoint = props.AnchorPoint
	_attributes_3.Position = props.Position
	_attributes_3.LayoutOrder = props.LayoutOrder
	_attributes_3.Visible = props.Visible
	_attributes_3.ZIndex = props.ZIndex
	_attributes_3.BorderSizePixel = 0
	_attributes_3.Image = backgroundImage.Image
	_attributes_3.ImageColor3 = backgroundImage.ImageColor3
	_attributes_3.ImageTransparency = backgroundImage.ImageTransparency
	_attributes_3.ScaleType = backgroundImage.ScaleType
	_attributes_3.SliceCenter = backgroundImage.SliceCenter
	_attributes_3.SliceScale = backgroundImage.SliceScale
	_attributes_3.TileSize = backgroundImage.TileSize
	_attributes_3.Event = {
		InputBegan = mousePress,
		TouchTap = focusField,
		MouseEnter = function()
			return setHovered(true)
		end,
		MouseLeave = function()
			return setHovered(false)
		end,
	}
	return React.createElement("imagelabel", _attributes_3, React.createElement("uistroke", {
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
