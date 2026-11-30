-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local _lunit = TS.import(script, TS.getModule(script, "@rbxts", "lunit").out)
local Test = _lunit.Test
local Assert = _lunit.Assert
local Decorators = _lunit.Decorators
local Runtime = _lunit.Runtime
local Tag = _lunit.Tag
local DisplayName = _lunit.DisplayName
local _binding = Decorators
local Skip = _binding.Skip
local Tooltip = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Interaction", "Tooltip").Tooltip
local SpacingHelper = TS.import(script, script.Parent.Parent.Parent.Parent, "Helpers").SpacingHelper
local OverlayProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "overlay.provider").OverlayProvider
local DefaultTheme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme").DefaultTheme
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local settleFrames = _layout.settleFrames
local sizeConstraintsOf = _layout.sizeConstraintsOf
local waitForGuiObject = _layout.waitForGuiObject
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
local SHORT_TEXT = "Hint"
local LONG_TEXT = "This tooltip explains a setting in a sentence that is far too long for one narrow line"
local PADDING = SpacingHelper:ResolveNumberPadding(SpacingHelper:GetPadding(DefaultTheme, nil, DefaultTheme.components.tooltip.spacing))
local PADDING_X = PADDING.left + PADDING.right
local function sizedTooltip(content, size)
	return React.createElement(OverlayProvider, nil, React.createElement(Tooltip, {
		content = content,
		open = true,
		width = size.width,
		minWidth = size.minWidth,
		maxWidth = size.maxWidth,
	}, React.createElement("frame", {
		key = "SizeTarget",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(100, 40),
		Position = UDim2.fromOffset(100, 300),
	})))
end
local function waitForPopup(host)
	waitForGuiObject(host, "OverlayProvider")
	local popup = waitForGuiObject(host, "Tooltip")
	local content = waitForGuiObject(popup, "Content")
	local text = waitForGuiObject(content, "TooltipText", function(label)
		return label.TextBounds.Y > 0
	end)
	settleFrames(3)
	return {
		content = content,
		text = text,
	}
end
local TooltipSizeValidation
do
	TooltipSizeValidation = setmetatable({}, {
		__tostring = function()
			return "TooltipSizeValidation"
		end,
	})
	TooltipSizeValidation.__index = TooltipSizeValidation
	function TooltipSizeValidation.new(...)
		local self = setmetatable({}, TooltipSizeValidation)
		return self:constructor(...) or self
	end
	function TooltipSizeValidation:constructor()
	end
	function TooltipSizeValidation:maxWidthWraps()
		withMounted(600, 400, sizedTooltip(LONG_TEXT, {
			maxWidth = 120,
		}), function(mounted)
			local popup = waitForPopup(mounted.host)
			Assert["true"](Assert, popup.content.AbsoluteSize.X <= 120.5, `Expected the Content surface to be at most 120px wide, got {popup.content.AbsoluteSize.X}`)
			Assert["true"](Assert, popup.text.AbsoluteSize.Y > popup.text.TextSize * 1.5, `Expected TooltipText to wrap onto several lines, got height {popup.text.AbsoluteSize.Y} at TextSize {popup.text.TextSize}`)
		end)
	end
	function TooltipSizeValidation:fixedWidth()
		withMounted(600, 400, sizedTooltip(LONG_TEXT, {
			width = 150,
		}), function(mounted)
			local popup = waitForPopup(mounted.host)
			waitForLayout(function()
				return if math.abs(popup.content.AbsoluteSize.X - 150) <= 0.5 then true else nil
			end, `Timed out waiting for a 150px Content surface, got {popup.content.AbsoluteSize.X}`)
		end)
	end
	function TooltipSizeValidation:unsizedUnchanged()
		withMounted(600, 400, sizedTooltip(SHORT_TEXT, {}), function(mounted)
			local popup = waitForPopup(mounted.host)
			Assert:equal(#sizeConstraintsOf(popup.content), 0, "Expected no UISizeConstraint on Content")
			Assert:equal(popup.content.Size, UDim2.fromOffset(0, 0))
			Assert:equal(popup.content.AutomaticSize, Enum.AutomaticSize.XY)
			Assert["true"](Assert, math.abs(popup.content.AbsoluteSize.X - (popup.text.AbsoluteSize.X + PADDING_X)) <= 1, `Expected Content ({popup.content.AbsoluteSize.X}) to be the text width ({popup.text.AbsoluteSize.X}) plus {PADDING_X}px padding`)
			Assert:undefined(findDescendant(popup.content, "TooltipText"):FindFirstChild("SizeConstraint"))
		end)
	end
	function TooltipSizeValidation:minWidthPlusPadding()
		withMounted(900, 400, sizedTooltip(SHORT_TEXT, {
			minWidth = 700,
		}), function(mounted)
			local popup = waitForPopup(mounted.host)
			local expected = 700 + PADDING_X
			waitForLayout(function()
				return if math.abs(popup.content.AbsoluteSize.X - expected) <= 0.5 then true else nil
			end, `Timed out waiting for a {expected}px Content surface, got {popup.content.AbsoluteSize.X}`)
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("maxWidth 120 keeps the surface within 120px and wraps long text over several lines")
	local _descriptor = Test(TooltipSizeValidation, "maxWidthWraps", {
		value = TooltipSizeValidation.maxWidthWraps,
	})
	if _descriptor then
		TooltipSizeValidation.maxWidthWraps = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(TooltipSizeValidation, "maxWidthWraps", {
		value = TooltipSizeValidation.maxWidthWraps,
	})
	if _descriptor_1 then
		TooltipSizeValidation.maxWidthWraps = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(TooltipSizeValidation, "maxWidthWraps", {
		value = TooltipSizeValidation.maxWidthWraps,
	})
	if _descriptor_2 then
		TooltipSizeValidation.maxWidthWraps = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("width 150 fixes the surface at 150px")
	local _descriptor_3 = Test(TooltipSizeValidation, "fixedWidth", {
		value = TooltipSizeValidation.fixedWidth,
	})
	if _descriptor_3 then
		TooltipSizeValidation.fixedWidth = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(TooltipSizeValidation, "fixedWidth", {
		value = TooltipSizeValidation.fixedWidth,
	})
	if _descriptor_4 then
		TooltipSizeValidation.fixedWidth = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(TooltipSizeValidation, "fixedWidth", {
		value = TooltipSizeValidation.fixedWidth,
	})
	if _descriptor_5 then
		TooltipSizeValidation.fixedWidth = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Without size props the surface has no SizeConstraint and hugs its text plus padding")
	local _descriptor_6 = Test(TooltipSizeValidation, "unsizedUnchanged", {
		value = TooltipSizeValidation.unsizedUnchanged,
	})
	if _descriptor_6 then
		TooltipSizeValidation.unsizedUnchanged = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(TooltipSizeValidation, "unsizedUnchanged", {
		value = TooltipSizeValidation.unsizedUnchanged,
	})
	if _descriptor_7 then
		TooltipSizeValidation.unsizedUnchanged = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(TooltipSizeValidation, "unsizedUnchanged", {
		value = TooltipSizeValidation.unsizedUnchanged,
	})
	if _descriptor_8 then
		TooltipSizeValidation.unsizedUnchanged = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("minWidth 700 applies inside the padding, so the surface is 700px plus its left and right padding")
	local _descriptor_9 = Test(TooltipSizeValidation, "minWidthPlusPadding", {
		value = TooltipSizeValidation.minWidthPlusPadding,
	})
	if _descriptor_9 then
		TooltipSizeValidation.minWidthPlusPadding = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(TooltipSizeValidation, "minWidthPlusPadding", {
		value = TooltipSizeValidation.minWidthPlusPadding,
	})
	if _descriptor_10 then
		TooltipSizeValidation.minWidthPlusPadding = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(TooltipSizeValidation, "minWidthPlusPadding", {
		value = TooltipSizeValidation.minWidthPlusPadding,
	})
	if _descriptor_11 then
		TooltipSizeValidation.minWidthPlusPadding = _descriptor_11.value
	end
	TooltipSizeValidation = Tag("Studio")(TooltipSizeValidation) or TooltipSizeValidation
end
return TooltipSizeValidation
