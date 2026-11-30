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
local ThemeProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "theme.provider").ThemeProvider
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local rect = _layout.rect
local waitForGuiObject = _layout.waitForGuiObject
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
local FAST_THEME = TS.import(script, script.Parent.Parent.Parent, "Helpers", "tooltip").FAST_THEME
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local inProviders = _direction.inProviders
local withDirection = _direction.withDirection
local WIDTH = 600
local HEIGHT = 400
local function tooltip(mirror, placement)
	if placement == nil then
		placement = "Left"
	end
	return React.createElement(ThemeProvider, {
		theme = FAST_THEME,
	}, React.createElement(Tooltip, {
		content = "Helpful hint",
		placement = placement,
		open = true,
		mirror = mirror,
	}, React.createElement("frame", {
		key = "Trigger",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(100, 40),
		Position = UDim2.fromOffset(250, 180),
	})))
end
local function popupOf(mounted)
	local overlay = waitForGuiObject(mounted.host, "OverlayProvider")
	local popup = waitForGuiObject(overlay, "Tooltip")
	return waitForLayout(function()
		return if popup.GroupTransparency <= 0.01 then popup else nil
	end, "Timed out waiting for the tooltip to finish fading in")
end
local function trigger(mounted)
	return waitForGuiObject(mounted.host, "Trigger")
end
local TooltipRightToLeft
do
	TooltipRightToLeft = setmetatable({}, {
		__tostring = function()
			return "TooltipRightToLeft"
		end,
	})
	TooltipRightToLeft.__index = TooltipRightToLeft
	function TooltipRightToLeft.new(...)
		local self = setmetatable({}, TooltipRightToLeft)
		return self:constructor(...) or self
	end
	function TooltipRightToLeft:constructor()
	end
	function TooltipRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = WIDTH,
			height = HEIGHT,
			build = function(mirror)
				return tooltip(mirror)
			end,
			ready = function(mounted)
				return popupOf(mounted)
			end,
			settle = 10,
			verify = function(host)
				local popup = host:FindFirstChild("Tooltip", true)
				local target = host:FindFirstChild("Trigger", true)
				Assert:equal(popup.AnchorPoint, Vector2.new(1, 0.5))
				Assert["true"](Assert, rect(popup).right <= rect(target).left + 1, "ltr Left opens on the left")
			end,
		})
	end
	function TooltipRightToLeft:leftOpensRight()
		withMounted(WIDTH, HEIGHT, inProviders(tooltip(), "rtl"), function(mounted)
			local popup = popupOf(mounted)
			Assert:equal(popup.AnchorPoint, Vector2.new(0, 0.5))
			Assert["true"](Assert, rect(popup).left >= rect(trigger(mounted)).right - 1, `expected the popup (left {rect(popup).left}) right of the trigger (right {rect(trigger(mounted)).right})`)
		end)
	end
	function TooltipRightToLeft:rightOpensLeft()
		withMounted(WIDTH, HEIGHT, inProviders(tooltip(nil, "Right"), "rtl"), function(mounted)
			local popup = popupOf(mounted)
			Assert["true"](Assert, rect(popup).right <= rect(trigger(mounted)).left + 1, "popup left of the trigger")
		end)
	end
	function TooltipRightToLeft:mirrorOffReverts()
		withMounted(WIDTH, HEIGHT, inProviders(tooltip(false), "rtl"), function(mounted)
			Assert["true"](Assert, rect(popupOf(mounted)).right <= rect(trigger(mounted)).left + 1, "mirror off")
		end)
		withMounted(WIDTH, HEIGHT, inProviders(withDirection("ltr", tooltip()), "rtl"), function(mounted)
			Assert["true"](Assert, rect(popupOf(mounted)).right <= rect(trigger(mounted)).left + 1, "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off an open tooltip is identical")
	local _descriptor = Test(TooltipRightToLeft, "ltrUnchanged", {
		value = TooltipRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		TooltipRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(TooltipRightToLeft, "ltrUnchanged", {
		value = TooltipRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		TooltipRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(TooltipRightToLeft, "ltrUnchanged", {
		value = TooltipRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		TooltipRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl placement Left opens on the right of the trigger, anchored like an ltr Right tooltip")
	local _descriptor_3 = Test(TooltipRightToLeft, "leftOpensRight", {
		value = TooltipRightToLeft.leftOpensRight,
	})
	if _descriptor_3 then
		TooltipRightToLeft.leftOpensRight = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(TooltipRightToLeft, "leftOpensRight", {
		value = TooltipRightToLeft.leftOpensRight,
	})
	if _descriptor_4 then
		TooltipRightToLeft.leftOpensRight = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(TooltipRightToLeft, "leftOpensRight", {
		value = TooltipRightToLeft.leftOpensRight,
	})
	if _descriptor_5 then
		TooltipRightToLeft.leftOpensRight = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl placement Right opens on the left of the trigger")
	local _descriptor_6 = Test(TooltipRightToLeft, "rightOpensLeft", {
		value = TooltipRightToLeft.rightOpensLeft,
	})
	if _descriptor_6 then
		TooltipRightToLeft.rightOpensLeft = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(TooltipRightToLeft, "rightOpensLeft", {
		value = TooltipRightToLeft.rightOpensLeft,
	})
	if _descriptor_7 then
		TooltipRightToLeft.rightOpensLeft = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(TooltipRightToLeft, "rightOpensLeft", {
		value = TooltipRightToLeft.rightOpensLeft,
	})
	if _descriptor_8 then
		TooltipRightToLeft.rightOpensLeft = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("With mirror off, or under a nested ltr provider, placement Left opens on the left")
	local _descriptor_9 = Test(TooltipRightToLeft, "mirrorOffReverts", {
		value = TooltipRightToLeft.mirrorOffReverts,
	})
	if _descriptor_9 then
		TooltipRightToLeft.mirrorOffReverts = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(TooltipRightToLeft, "mirrorOffReverts", {
		value = TooltipRightToLeft.mirrorOffReverts,
	})
	if _descriptor_10 then
		TooltipRightToLeft.mirrorOffReverts = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(TooltipRightToLeft, "mirrorOffReverts", {
		value = TooltipRightToLeft.mirrorOffReverts,
	})
	if _descriptor_11 then
		TooltipRightToLeft.mirrorOffReverts = _descriptor_11.value
	end
	TooltipRightToLeft = Tag("Studio")(TooltipRightToLeft) or TooltipRightToLeft
end
return TooltipRightToLeft
