-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local TextService = TS.import(script, TS.getModule(script, "@rbxts", "services")).TextService
local _Contexts = TS.import(script, script.Parent.Parent.Parent, "Contexts")
local CleanThemeContext = _Contexts.CleanThemeContext
local useUiScale = _Contexts.useUiScale
local TextWrapDefaultContext = TS.import(script, script.Parent.Parent.Parent, "Contexts", "textwrap.context").TextWrapDefaultContext
local useDirection = TS.import(script, script.Parent.Parent.Parent, "Contexts", "direction.context").useDirection
local _Helpers = TS.import(script, script.Parent.Parent.Parent, "Helpers")
local ElementHelper = _Helpers.ElementHelper
local SizeHelper = _Helpers.SizeHelper
local TextHelper = _Helpers.TextHelper
local TypographyHelper = _Helpers.TypographyHelper
local toDesignPixels = _Helpers.toDesignPixels
local toScreenTextSizeRange = _Helpers.toScreenTextSizeRange
local _PinTextSize_preferred = TS.import(script, script.Parent, "PinTextSize.preferred")
local PreferredTextSizePin = _PinTextSize_preferred.PreferredTextSizePin
local usePreferredTextSizePin = _PinTextSize_preferred.usePreferredTextSizePin
local SHRINK_MEASURE_WIDTH = 100000
local SHRINK_MAX_CORRECTIONS = 4
local SHRINK_MAX_ROUNDS = 4
local SHRINK_MAX_VERIFICATIONS = 2
local SHRINK_FILL_TOLERANCE = 0.5
local SHRINK_SCALE_PRECISION = 0.001
local SHRINK_SCALE_EPSILON = 0.000001
local function measureTextWidth(text, fontFace, font, size, richText)
	local measured, bounds = pcall(function()
		local params = Instance.new("GetTextBoundsParams")
		params.Text = text
		params.Font = fontFace
		params.Size = size
		params.Width = SHRINK_MEASURE_WIDTH
		params.RichText = richText
		return TextService:GetTextBoundsAsync(params)
	end)
	if measured and typeof(bounds) == "Vector2" then
		return bounds.X
	end
	local fallback, fallbackBounds = pcall(function()
		return TextService:GetTextSize(text, size, font, Vector2.new(SHRINK_MEASURE_WIDTH, SHRINK_MEASURE_WIDTH))
	end)
	return if fallback and typeof(fallbackBounds) == "Vector2" then fallbackBounds.X else nil
end
local function getShrinkEstimate(natural, available, minScale, current)
	if natural == nil or natural <= 0 then
		return current
	end
	return math.clamp(available / natural, minScale, 1)
end
local function getContentWidth(parent, uiScale)
	local width = toDesignPixels(parent.AbsoluteSize.X, uiScale)
	local padding = parent:FindFirstChildOfClass("UIPadding")
	if padding == nil then
		return width
	end
	return width - padding.PaddingLeft.Scale * width - padding.PaddingLeft.Offset - padding.PaddingRight.Scale * width - padding.PaddingRight.Offset
end
local Text = React.forwardRef(function(props, ref)
	local theme = React.useContext(CleanThemeContext)
	local uiScale = useUiScale()
	local defaultTextWrap = React.useContext(TextWrapDefaultContext)
	local dir = useDirection(props.mirror)
	local baseTextXAlignment = props.align or (props.TextXAlignment or Enum.TextXAlignment.Left)
	local textXAlignment = if not dir.mirrored then baseTextXAlignment elseif type(baseTextXAlignment) == "string" then dir.flipSide(baseTextXAlignment) elseif typeof(baseTextXAlignment) == "EnumItem" then dir.flipTextXAlignment(baseTextXAlignment) else baseTextXAlignment:map(function(alignment)
		return dir.flipTextXAlignment(alignment)
	end)
	local style = props.typography or theme.typography[props.variant or "body"]
	local weight = if props.weight == "bold" then Enum.FontWeight.Bold else props.weight or style.weight or Enum.FontWeight.Regular
	local textwrapped = if props.TextWrap == false or props.TextWrapped == false then false else props.TextWrap == true or props.TextWrapped == true or defaultTextWrap
	local _condition = props.letterSpacing
	if _condition == nil then
		_condition = style.letterSpacing
	end
	local letterSpacing = _condition
	local characters = if letterSpacing ~= nil and letterSpacing ~= 0 and props.text ~= "" then TextHelper:splitGraphemes(props.text) else nil
	local letterSpaced = characters ~= nil
	local rootRef = React.useRef()
	local shrinkScale, setShrinkScale = React.useBinding(1)
	local setLabel = React.useCallback(function(instance)
		rootRef.current = instance
		ElementHelper:assignRef(ref, instance)
	end, { ref })
	local setFrame = React.useCallback(function(instance)
		rootRef.current = instance
		ElementHelper:assignRef(ref, instance)
	end, { ref })
	local shrinkToFit = props.shrinkToFit == true
	local _condition_1 = props.shrinkMinScale
	if _condition_1 == nil then
		_condition_1 = 0
	end
	local shrinkMinScale = math.clamp(_condition_1, 0, 1)
	local shrinkWidth = if shrinkToFit and props.maxWidth ~= nil then SizeHelper:toUDim(props.maxWidth).Offset else nil
	local hasTextSizeConstraint = props.minTextSize ~= nil or props.maxTextSize ~= nil
	local _condition_2 = props.minTextSize
	if _condition_2 == nil then
		_condition_2 = 1
	end
	local minTextSize = math.clamp(_condition_2, 1, 100)
	local _condition_3 = props.maxTextSize
	if _condition_3 == nil then
		_condition_3 = 100
	end
	local maxTextSize = math.clamp(_condition_3, minTextSize, 100)
	local baseTextSize = TypographyHelper:toTextSize(style.size)
	local designTextSize = if baseTextSize ~= nil and hasTextSizeConstraint then math.clamp(baseTextSize, minTextSize, maxTextSize) else baseTextSize
	local richText = props.RichText ~= false
	React.useEffect(function()
		local root = rootRef.current
		if not shrinkToFit or root == nil then
			setShrinkScale(1)
			return nil
		end
		local active = true
		local measured = false
		local natural
		local searchedAvailable
		local searching = false
		local restart = false
		local verification = 0
		local parentConnection
		local quantum = if designTextSize ~= nil and designTextSize > 0 then 1 / (designTextSize * uiScale) else 0
		local writeScale = function(scale)
			if math.abs(scale - shrinkScale:getValue()) > SHRINK_SCALE_EPSILON then
				setShrinkScale(scale)
			end
		end
		local search = function(available)
			local padding = root:FindFirstChildOfClass("UIPadding")
			local extra = if padding ~= nil then padding.PaddingLeft.Offset + padding.PaddingRight.Offset else 0
			local scale = getShrinkEstimate(if natural ~= nil then natural + extra else nil, available, shrinkMinScale, shrinkScale:getValue())
			local fitScale
			local overflowScale
			local fits = true
			for step = 0, SHRINK_MAX_CORRECTIONS do
				writeScale(scale)
				local width = toDesignPixels(root.AbsoluteSize.X, uiScale)
				if restart or not active or width <= 0 then
					return nil
				end
				fits = width <= available
				if fits then
					fitScale = if fitScale == nil then scale else math.max(fitScale, scale)
					if scale >= 1 or available - width <= SHRINK_FILL_TOLERANCE then
						break
					end
				else
					overflowScale = if overflowScale == nil then scale else math.min(overflowScale, scale)
					if scale <= shrinkMinScale then
						break
					end
				end
				if fitScale ~= nil and overflowScale ~= nil and overflowScale - fitScale <= SHRINK_SCALE_PRECISION then
					break
				end
				local nextScale = scale * available / width
				if not fits then
					nextScale = math.min(nextScale, scale - quantum / 2)
				end
				nextScale = math.clamp(nextScale, shrinkMinScale, 1)
				if (fitScale ~= nil and nextScale <= fitScale) or (overflowScale ~= nil and nextScale >= overflowScale) then
					local _condition_4 = fitScale
					if _condition_4 == nil then
						_condition_4 = shrinkMinScale
					end
					local _condition_5 = overflowScale
					if _condition_5 == nil then
						_condition_5 = 1
					end
					nextScale = (_condition_4 + _condition_5) / 2
				end
				if math.abs(nextScale - scale) <= SHRINK_SCALE_PRECISION / 10 then
					break
				end
				scale = nextScale
			end
			if not fits and fitScale ~= nil then
				writeScale(fitScale)
			end
		end
		local verify = function(available)
			verification += 1
			local id = verification
			task.spawn(function()
				for check = 0, SHRINK_MAX_VERIFICATIONS - 1 do
					task.wait()
					if not active or id ~= verification or not root:IsDescendantOf(game) then
						return nil
					end
					local scale = shrinkScale:getValue()
					local width = toDesignPixels(root.AbsoluteSize.X, uiScale)
					if not active or id ~= verification or width <= 0 or width <= available or scale <= shrinkMinScale then
						return nil
					end
					writeScale(math.clamp(math.min(scale * available / width, scale - math.max(quantum / 2, SHRINK_SCALE_PRECISION)), shrinkMinScale, 1))
				end
			end)
		end
		local update = function()
			if not active or not measured then
				return nil
			end
			if not root:IsDescendantOf(game) then
				return nil
			end
			local parent = root.Parent
			local _condition_4 = shrinkWidth
			if _condition_4 == nil then
				_condition_4 = (if parent ~= nil and parent:IsA("GuiBase2d") then getContentWidth(parent, uiScale) else nil)
			end
			local available = _condition_4
			if available == nil or available <= 0 or available == searchedAvailable then
				return nil
			end
			searchedAvailable = available
			if searching then
				restart = true
				return nil
			end
			searching = true
			for round = 0, SHRINK_MAX_ROUNDS - 1 do
				restart = false
				search(searchedAvailable)
				if not restart or not active then
					break
				end
			end
			restart = false
			searching = false
			verify(searchedAvailable)
		end
		local bindParent = function()
			local _result = parentConnection
			if _result ~= nil then
				_result:Disconnect()
			end
			parentConnection = nil
			local parent = root.Parent
			if shrinkWidth == nil and parent ~= nil and parent:IsA("GuiBase2d") then
				parentConnection = parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
			end
			update()
		end
		bindParent()
		local ancestryConnection = root.AncestryChanged:Connect(bindParent)
		local fontFace = TypographyHelper:toFontFace(style.fontFace or style.font, weight)
		task.spawn(function()
			local width
			if designTextSize == nil then
				width = nil
			elseif characters ~= nil and letterSpacing ~= nil then
				local widths = {}
				width = letterSpacing * (#characters - 1)
				for _, character in characters do
					if not (widths[character] ~= nil) then
						local _arg1 = measureTextWidth(character, fontFace, style.font, designTextSize, false)
						widths[character] = _arg1
					end
					local characterWidth = widths[character]
					if characterWidth == nil or not active then
						width = nil
						break
					end
					width += characterWidth
				end
			else
				width = measureTextWidth(props.text, fontFace, style.font, designTextSize, richText)
			end
			if not active then
				return nil
			end
			natural = width
			measured = true
			update()
		end)
		return function()
			active = false
			ancestryConnection:Disconnect()
			local _result = parentConnection
			if _result ~= nil then
				_result:Disconnect()
			end
		end
	end, { shrinkToFit, letterSpaced, shrinkWidth, shrinkMinScale, uiScale, props.text, style.font, style.fontFace, weight, designTextSize, richText, letterSpacing })
	local sizeConstraint = SizeHelper:GetSizeConstraint({
		minWidth = props.minWidth,
		maxWidth = if shrinkToFit then nil else props.maxWidth,
		minHeight = props.minHeight,
		maxHeight = props.maxHeight,
	})
	local _outline = props.outline
	local outlineProp = if type(_outline) == "table" then props.outline else nil
	local hasOutline = props.outline ~= false and (props.outline ~= nil or style.outline ~= nil)
	local pinsTextSize = usePreferredTextSizePin(style.size, props.TextScaled, if hasTextSizeConstraint then minTextSize else nil, if hasTextSizeConstraint then maxTextSize else nil) ~= nil
	local textSizeRange = toScreenTextSizeRange(minTextSize, maxTextSize, uiScale)
	local shrunkTextSizeRange = if shrinkToFit then shrinkScale:map(function(scale)
		return toScreenTextSizeRange(minTextSize, maxTextSize, uiScale * scale)
	end) else nil
	local renderTextDecorations = function()
		local _condition_4 = hasOutline
		if _condition_4 then
			local _attributes = {
				key = "Outline",
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			}
			local _result = outlineProp
			if _result ~= nil then
				_result = _result.color
			end
			local _condition_5 = _result
			if _condition_5 == nil then
				local _result_1 = style.outline
				if _result_1 ~= nil then
					_result_1 = _result_1.color
				end
				_condition_5 = _result_1
				if _condition_5 == nil then
					_condition_5 = Color3.new(0, 0, 0)
				end
			end
			_attributes.Color = _condition_5
			local _result_1 = outlineProp
			if _result_1 ~= nil then
				_result_1 = _result_1.thickness
			end
			local _condition_6 = _result_1
			if _condition_6 == nil then
				local _result_2 = style.outline
				if _result_2 ~= nil then
					_result_2 = _result_2.thickness
				end
				_condition_6 = _result_2
				if _condition_6 == nil then
					_condition_6 = 1
				end
			end
			_attributes.Thickness = _condition_6
			local _result_2 = outlineProp
			if _result_2 ~= nil then
				_result_2 = _result_2.transparency
			end
			local _condition_7 = _result_2
			if _condition_7 == nil then
				local _result_3 = style.outline
				if _result_3 ~= nil then
					_result_3 = _result_3.transparency
				end
				_condition_7 = _result_3
				if _condition_7 == nil then
					_condition_7 = 0
				end
			end
			_attributes.Transparency = _condition_7
			_condition_4 = (React.createElement("uistroke", _attributes))
		end
		local _condition_5 = hasTextSizeConstraint and not pinsTextSize
		if _condition_5 then
			local _attributes = {
				key = "TextSizeConstraint",
			}
			local _result = shrunkTextSizeRange
			if _result ~= nil then
				_result = _result:map(function(range)
					return range[1]
				end)
			end
			local _condition_6 = _result
			if _condition_6 == nil then
				_condition_6 = textSizeRange[1]
			end
			_attributes.MinTextSize = _condition_6
			local _result_1 = shrunkTextSizeRange
			if _result_1 ~= nil then
				_result_1 = _result_1:map(function(range)
					return range[2]
				end)
			end
			local _condition_7 = _result_1
			if _condition_7 == nil then
				_condition_7 = textSizeRange[2]
			end
			_attributes.MaxTextSize = _condition_7
			_condition_5 = (React.createElement("uitextsizeconstraint", _attributes))
		end
		return React.createElement(React.Fragment, nil, _condition_4, _condition_5, React.createElement(PreferredTextSizePin, {
			size = style.size,
			scaled = props.TextScaled,
			minTextSize = if hasTextSizeConstraint then minTextSize else nil,
			maxTextSize = if hasTextSizeConstraint then maxTextSize else nil,
			shrinkScale = if shrinkToFit then shrinkScale else nil,
		}))
	end
	local renderBoxDecorations = function()
		return React.createElement(React.Fragment, nil, sizeConstraint ~= nil and (React.createElement("uisizeconstraint", {
			key = "SizeConstraint",
			MinSize = sizeConstraint.MinSize,
			MaxSize = sizeConstraint.MaxSize,
		})), shrinkToFit and (React.createElement("uiscale", {
			key = "ShrinkScale",
			Scale = shrinkScale,
		})))
	end
	if letterSpacing ~= nil and characters ~= nil then
		local _attributes = {}
		local _condition_4 = props.name
		if _condition_4 == nil then
			_condition_4 = "Text"
		end
		_attributes.key = _condition_4
		_attributes.ref = setFrame
		_attributes.Size = UDim2.fromScale(0, 0)
		_attributes.AutomaticSize = Enum.AutomaticSize.XY
		_attributes.AnchorPoint = props.AnchorPoint
		_attributes.BackgroundTransparency = 1
		_attributes.BorderSizePixel = 0
		_attributes.Position = props.Position
		_attributes.ZIndex = props.ZIndex
		_attributes.LayoutOrder = props.LayoutOrder
		_attributes.Visible = props.Visible
		_attributes.Rotation = props.Rotation
		local _exp = React.createElement("uilistlayout", {
			key = "LetterSpacing",
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, letterSpacing),
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = if props.align ~= nil then dir.flipSide(props.align) else dir.flipHorizontalAlignment(Enum.HorizontalAlignment.Left),
		})
		-- ▼ ReadonlyArray.map ▼
		local _newValue = table.create(#characters)
		local _callback = function(character, index)
			local _attributes_1 = {
				key = index,
				LayoutOrder = index,
				Size = UDim2.fromScale(0, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				TextColor3 = props.TextColor3 or theme.colors.intents.primary.default.textColor,
				Text = character,
			}
			local _condition_5 = props.LineHeight
			if _condition_5 == nil then
				_condition_5 = style.lineHeight
			end
			_attributes_1.LineHeight = _condition_5
			_attributes_1.FontFace = TypographyHelper:toFontFace(style.fontFace or style.font, weight)
			_attributes_1.FontSize = style.size
			_attributes_1.RichText = false
			local _condition_6 = props.TextScaled
			if _condition_6 == nil then
				_condition_6 = false
			end
			_attributes_1.TextScaled = _condition_6
			_attributes_1.TextStrokeColor3 = props.TextStrokeColor3
			_attributes_1.TextStrokeTransparency = props.TextStrokeTransparency
			_attributes_1.TextTransparency = props.TextTransparency
			return React.createElement("textlabel", _attributes_1, renderTextDecorations())
		end
		for _k, _v in characters do
			_newValue[_k] = _callback(_v, _k - 1, characters)
		end
		-- ▲ ReadonlyArray.map ▲
		return React.createElement("frame", _attributes, _exp, _newValue, renderBoxDecorations())
	end
	local _attributes = {}
	local _condition_4 = props.name
	if _condition_4 == nil then
		_condition_4 = "Text"
	end
	_attributes.key = _condition_4
	_attributes.ref = setLabel
	_attributes.Size = props.Size or UDim2.fromScale(0, 0)
	_attributes.AutomaticSize = props.AutomaticSize or Enum.AutomaticSize.XY
	_attributes.AnchorPoint = props.AnchorPoint
	local _condition_5 = props.LineHeight
	if _condition_5 == nil then
		_condition_5 = style.lineHeight
	end
	_attributes.LineHeight = _condition_5
	local _condition_6 = props.BackgroundTransparency
	if _condition_6 == nil then
		_condition_6 = 1
	end
	_attributes.BackgroundTransparency = _condition_6
	_attributes.TextXAlignment = textXAlignment
	_attributes.TextDirection = dir.getTextDirection(props.text)
	_attributes.TextColor3 = props.TextColor3 or theme.colors.intents.primary.default.textColor
	_attributes.Text = props.text
	_attributes.Position = props.Position
	_attributes.TextWrap = textwrapped
	_attributes.TextWrapped = textwrapped
	_attributes.FontFace = TypographyHelper:toFontFace(style.fontFace or style.font, weight)
	_attributes.FontSize = style.size
	local _condition_7 = props.RichText
	if _condition_7 == nil then
		_condition_7 = true
	end
	_attributes.RichText = _condition_7
	local _condition_8 = props.TextScaled
	if _condition_8 == nil then
		_condition_8 = false
	end
	_attributes.TextScaled = _condition_8
	_attributes.ZIndex = props.ZIndex
	_attributes.LayoutOrder = props.LayoutOrder
	_attributes.Visible = props.Visible
	_attributes.Rotation = props.Rotation
	_attributes.Active = props.Active
	_attributes.Archivable = props.Archivable
	_attributes.BackgroundColor3 = props.BackgroundColor3
	_attributes.BorderColor3 = props.BorderColor3
	_attributes.BorderMode = props.BorderMode
	_attributes.BorderSizePixel = if props.BorderSizePixel == nil then 0 else props.BorderSizePixel
	_attributes.ClipsDescendants = props.ClipsDescendants
	_attributes.Selectable = props.Selectable
	_attributes.SelectionImageObject = props.SelectionImageObject
	_attributes.SizeConstraint = props.SizeConstraint
	_attributes.Tag = props.Tag
	_attributes.AutoLocalize = props.AutoLocalize
	_attributes.RootLocalizationTable = props.RootLocalizationTable
	_attributes.NextSelectionDown = props.NextSelectionDown
	_attributes.NextSelectionLeft = props.NextSelectionLeft
	_attributes.NextSelectionRight = props.NextSelectionRight
	_attributes.NextSelectionUp = props.NextSelectionUp
	_attributes.SelectionGroup = props.SelectionGroup
	_attributes.SelectionOrder = props.SelectionOrder
	_attributes.TextStrokeColor3 = props.TextStrokeColor3
	_attributes.TextStrokeTransparency = props.TextStrokeTransparency
	_attributes.TextTransparency = props.TextTransparency
	_attributes.TextTruncate = props.TextTruncate
	_attributes.Change = props.Change
	_attributes.Event = props.Event
	return React.createElement("textlabel", _attributes, renderTextDecorations(), renderBoxDecorations(), props.children)
end)
return {
	Text = Text,
}
