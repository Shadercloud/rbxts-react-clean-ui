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
local Slider = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Slider").Slider
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local rect = _layout.rect
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local assertLtrUnchanged = _direction.assertLtrUnchanged
local assertNear = _direction.assertNear
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local function slider(mirror, highlight)
	if highlight == nil then
		highlight = "start"
	end
	return React.createElement(Slider, {
		["max-value"] = 100,
		value = 25,
		highlight = highlight,
		mirror = mirror,
	})
end
local function rangeSlider()
	return React.createElement(Slider, {
		["max-value"] = 100,
		range = true,
		value = Vector2.new(20, 80),
		highlight = "middle",
	})
end
local function handleFraction(host, index)
	if index == nil then
		index = 0
	end
	local container = guiNamed(host, "HandleContainer")
	local handle = guiNamed(host, `Handle-{index}`)
	local containerRect = rect(container)
	return (rect(handle).centerX - containerRect.left) / containerRect.width
end
local SliderRightToLeft
do
	SliderRightToLeft = setmetatable({}, {
		__tostring = function()
			return "SliderRightToLeft"
		end,
	})
	SliderRightToLeft.__index = SliderRightToLeft
	function SliderRightToLeft.new(...)
		local self = setmetatable({}, SliderRightToLeft)
		return self:constructor(...) or self
	end
	function SliderRightToLeft:constructor()
	end
	function SliderRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 400,
			height = 100,
			build = function(mirror)
				return slider(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "Handle-0")
			end,
			verify = function(host)
				local highlight = guiNamed(host, "Highlight")
				assertNear(handleFraction(host), 0.25, 0.01, "ltr handle at 25%")
				Assert:equal(highlight.AnchorPoint, Vector2.new(0, 0.5))
			end,
		})
	end
	function SliderRightToLeft:handleMirrored()
		withMounted(400, 100, withDirection("rtl", slider()), function(mounted)
			assertNear(handleFraction(mounted.host), 0.75, 0.01, "rtl handle")
		end)
	end
	function SliderRightToLeft:startHighlightRight()
		withMounted(400, 100, withDirection("rtl", slider()), function(mounted)
			local highlight = guiNamed(mounted.host, "Highlight")
			local bar = guiNamed(mounted.host, "Bar")
			assertNear(rect(highlight).right, rect(bar).right, 1, "highlight right edge on the bar's right edge")
			assertNear(rect(highlight).left, rect(guiNamed(mounted.host, "Handle-0")).centerX, 2, "highlight ends at the handle")
		end)
	end
	function SliderRightToLeft:endHighlightLeft()
		withMounted(400, 100, withDirection("rtl", slider(nil, "end")), function(mounted)
			local highlight = guiNamed(mounted.host, "Highlight")
			assertNear(rect(highlight).left, rect(guiNamed(mounted.host, "Bar")).left, 1, "highlight on the bar's left edge")
		end)
	end
	function SliderRightToLeft:rangeFirstOnRight()
		withMounted(400, 100, withDirection("rtl", rangeSlider()), function(mounted)
			assertLeftOf(guiNamed(mounted.host, "Handle-1"), guiNamed(mounted.host, "Handle-0"), "second handle left of first")
			assertNear(handleFraction(mounted.host, 0), 0.8, 0.01, "value.X 20 at 80%")
		end)
	end
	function SliderRightToLeft:mirrorOffReverts()
		withMounted(400, 100, withDirection("rtl", slider(false)), function(mounted)
			assertNear(handleFraction(mounted.host), 0.25, 0.01, "mirror off")
		end)
		withMounted(400, 100, withDirection("rtl", withDirection("ltr", slider())), function(mounted)
			assertNear(handleFraction(mounted.host), 0.25, 0.01, "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the slider is identical")
	local _descriptor = Test(SliderRightToLeft, "ltrUnchanged", {
		value = SliderRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		SliderRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(SliderRightToLeft, "ltrUnchanged", {
		value = SliderRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		SliderRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(SliderRightToLeft, "ltrUnchanged", {
		value = SliderRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		SliderRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the minimum is at the right edge, so 25 of 100 sits 75% along from the left")
	local _descriptor_3 = Test(SliderRightToLeft, "handleMirrored", {
		value = SliderRightToLeft.handleMirrored,
	})
	if _descriptor_3 then
		SliderRightToLeft.handleMirrored = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(SliderRightToLeft, "handleMirrored", {
		value = SliderRightToLeft.handleMirrored,
	})
	if _descriptor_4 then
		SliderRightToLeft.handleMirrored = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(SliderRightToLeft, "handleMirrored", {
		value = SliderRightToLeft.handleMirrored,
	})
	if _descriptor_5 then
		SliderRightToLeft.handleMirrored = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl a start highlight grows leftwards from the right edge to the handle")
	local _descriptor_6 = Test(SliderRightToLeft, "startHighlightRight", {
		value = SliderRightToLeft.startHighlightRight,
	})
	if _descriptor_6 then
		SliderRightToLeft.startHighlightRight = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(SliderRightToLeft, "startHighlightRight", {
		value = SliderRightToLeft.startHighlightRight,
	})
	if _descriptor_7 then
		SliderRightToLeft.startHighlightRight = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(SliderRightToLeft, "startHighlightRight", {
		value = SliderRightToLeft.startHighlightRight,
	})
	if _descriptor_8 then
		SliderRightToLeft.startHighlightRight = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("Under rtl an end highlight starts at the left edge")
	local _descriptor_9 = Test(SliderRightToLeft, "endHighlightLeft", {
		value = SliderRightToLeft.endHighlightLeft,
	})
	if _descriptor_9 then
		SliderRightToLeft.endHighlightLeft = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(SliderRightToLeft, "endHighlightLeft", {
		value = SliderRightToLeft.endHighlightLeft,
	})
	if _descriptor_10 then
		SliderRightToLeft.endHighlightLeft = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(SliderRightToLeft, "endHighlightLeft", {
		value = SliderRightToLeft.endHighlightLeft,
	})
	if _descriptor_11 then
		SliderRightToLeft.endHighlightLeft = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("Under rtl a range's first handle is the right-hand one")
	local _descriptor_12 = Test(SliderRightToLeft, "rangeFirstOnRight", {
		value = SliderRightToLeft.rangeFirstOnRight,
	})
	if _descriptor_12 then
		SliderRightToLeft.rangeFirstOnRight = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(SliderRightToLeft, "rangeFirstOnRight", {
		value = SliderRightToLeft.rangeFirstOnRight,
	})
	if _descriptor_13 then
		SliderRightToLeft.rangeFirstOnRight = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(SliderRightToLeft, "rangeFirstOnRight", {
		value = SliderRightToLeft.rangeFirstOnRight,
	})
	if _descriptor_14 then
		SliderRightToLeft.rangeFirstOnRight = _descriptor_14.value
	end
	local _decorator_10 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_11 = DisplayName("With mirror off, or under a nested ltr provider, 25 of 100 sits 25% along from the left")
	local _descriptor_15 = Test(SliderRightToLeft, "mirrorOffReverts", {
		value = SliderRightToLeft.mirrorOffReverts,
	})
	if _descriptor_15 then
		SliderRightToLeft.mirrorOffReverts = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_11(SliderRightToLeft, "mirrorOffReverts", {
		value = SliderRightToLeft.mirrorOffReverts,
	})
	if _descriptor_16 then
		SliderRightToLeft.mirrorOffReverts = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_10(SliderRightToLeft, "mirrorOffReverts", {
		value = SliderRightToLeft.mirrorOffReverts,
	})
	if _descriptor_17 then
		SliderRightToLeft.mirrorOffReverts = _descriptor_17.value
	end
	SliderRightToLeft = Tag("Studio")(SliderRightToLeft) or SliderRightToLeft
end
return SliderRightToLeft
