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
local Each = _binding.Each
local Scroller = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Scroller").Scroller
local UiScaleRoot = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "UiScaleRoot").UiScaleRoot
local ThemeProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "theme.provider").ThemeProvider
local _Theme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme")
local DefaultTheme = _Theme.DefaultTheme
local extendTheme = _Theme.extendTheme
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local settleFrames = _layout.settleFrames
local waitForDescendant = _layout.waitForDescendant
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
local HOST_WIDTH = 450
local HOST_HEIGHT = 300
local CONTENT_HEIGHT = 600
local THRESHOLD = 20
local THUMB_THEME = extendTheme(DefaultTheme, {
	components = {
		scroller = {
			thumbBorderThickness = 2,
			thumbBorderColor = Color3.fromRGB(40, 40, 40),
		},
	},
})
local _condition = THUMB_THEME.components.scroller.thickness
if _condition == nil then
	_condition = 12
end
local THICKNESS = math.max(0, _condition)
local function scaledScroller(scale, log)
	return React.createElement(ThemeProvider, {
		theme = THUMB_THEME,
	}, React.createElement(UiScaleRoot, {
		scale = scale,
	}, React.createElement(Scroller, {
		nearEndThreshold = THRESHOLD,
		onNearEnd = function()
			local _original = log.nearEnd
			log.nearEnd += 1
			return _original
		end,
	}, React.createElement("frame", {
		key = "Content",
		Size = UDim2.new(1, 0, 0, CONTENT_HEIGHT),
		BackgroundTransparency = 1,
	}))))
end
local function waitForCanvas(host, scale)
	local frame = waitForDescendant(host, "Scroller", function()
		return true
	end)
	local scrolling = if frame:IsA("ScrollingFrame") then frame else frame:FindFirstChildWhichIsA("ScrollingFrame", true)
	Assert:notUndefined(scrolling, "Expected a ScrollingFrame inside the Scroller")
	return waitForLayout(function()
		return if scrolling.AbsoluteCanvasSize.Y >= CONTENT_HEIGHT * scale - 1 and scrolling.AbsoluteWindowSize.Y > 0 then scrolling else nil
	end, `Timed out waiting for the canvas to reach {CONTENT_HEIGHT * scale}px on screen`)
end
local function designMaxScroll(scrolling, scale)
	return (scrolling.AbsoluteCanvasSize.Y - scrolling.AbsoluteWindowSize.Y) / scale
end
local function scrollToDesign(scrolling, designY, scale)
	scrolling.CanvasPosition = Vector2.new(0, designY * scale)
	settleFrames(2)
end
local ScrollerUiScaleValidation
do
	ScrollerUiScaleValidation = setmetatable({}, {
		__tostring = function()
			return "ScrollerUiScaleValidation"
		end,
	})
	ScrollerUiScaleValidation.__index = ScrollerUiScaleValidation
	function ScrollerUiScaleValidation.new(...)
		local self = setmetatable({}, ScrollerUiScaleValidation)
		return self:constructor(...) or self
	end
	function ScrollerUiScaleValidation:constructor()
	end
	function ScrollerUiScaleValidation:thumbAtHalf(scale)
		local log = {
			nearEnd = 0,
		}
		withMounted(HOST_WIDTH, HOST_HEIGHT, scaledScroller(scale, log), function(mounted)
			local scrolling = waitForCanvas(mounted.host, scale)
			scrollToDesign(scrolling, designMaxScroll(scrolling, scale) / 2, scale)
			local thumb = waitForDescendant(mounted.host, "ScrollerThumb", function(gui)
				return gui.Visible
			end)
			local windowHeight = scrolling.AbsoluteWindowSize.Y / scale
			local canvasHeight = scrolling.AbsoluteCanvasSize.Y / scale
			local length = math.min(windowHeight, math.max(THICKNESS, (windowHeight * windowHeight) / canvasHeight))
			local progress = scrolling.CanvasPosition.Y / scale / (canvasHeight - windowHeight)
			local expected = progress * (windowHeight - length)
			local actual = thumb.Position.Y.Offset
			local content = waitForDescendant(scrolling, "Content", function()
				return true
			end)
			local shifted = scrolling.AbsolutePosition.Y - content.AbsolutePosition.Y
			Assert["true"](Assert, math.abs(shifted - scrolling.CanvasPosition.Y) <= 1, `scale {scale}: expected CanvasPosition.Y ({scrolling.CanvasPosition.Y}) to be the content's on-screen shift ({shifted})`)
			Assert["true"](Assert, math.abs(progress - 0.5) <= 0.01, `scale {scale}: expected the canvas to be scrolled halfway, got progress {progress}`)
			Assert["true"](Assert, math.abs(actual - expected) <= 1, `scale {scale}: expected the thumb offset near {expected}, got {actual}`)
		end)
	end
	function ScrollerUiScaleValidation:nearEndDistance(scale)
		local log = {
			nearEnd = 0,
		}
		withMounted(HOST_WIDTH, HOST_HEIGHT, scaledScroller(scale, log), function(mounted)
			local scrolling = waitForCanvas(mounted.host, scale)
			settleFrames(2)
			local maxScroll = designMaxScroll(scrolling, scale)
			local baseline = log.nearEnd
			scrollToDesign(scrolling, maxScroll - 40, scale)
			Assert:equal(log.nearEnd - baseline, 0, `scale {scale}: expected no near-end call 40px from the end`)
			scrollToDesign(scrolling, maxScroll - 10, scale)
			Assert:equal(log.nearEnd - baseline, 1, `scale {scale}: expected one near-end call 10px from the end`)
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = Each({ { 1.5 }, { 1 } })
	local _decorator_2 = DisplayName("Halfway down the canvas the custom thumb sits halfway along its travel, in design pixels")
	local _descriptor = Test(ScrollerUiScaleValidation, "thumbAtHalf", {
		value = ScrollerUiScaleValidation.thumbAtHalf,
	})
	if _descriptor then
		ScrollerUiScaleValidation.thumbAtHalf = _descriptor.value
	end
	local _descriptor_1 = _decorator_2(ScrollerUiScaleValidation, "thumbAtHalf", {
		value = ScrollerUiScaleValidation.thumbAtHalf,
	})
	if _descriptor_1 then
		ScrollerUiScaleValidation.thumbAtHalf = _descriptor_1.value
	end
	local _descriptor_2 = _decorator_1(ScrollerUiScaleValidation, "thumbAtHalf", {
		value = ScrollerUiScaleValidation.thumbAtHalf,
	})
	if _descriptor_2 then
		ScrollerUiScaleValidation.thumbAtHalf = _descriptor_2.value
	end
	local _descriptor_3 = _decorator(ScrollerUiScaleValidation, "thumbAtHalf", {
		value = ScrollerUiScaleValidation.thumbAtHalf,
	})
	if _descriptor_3 then
		ScrollerUiScaleValidation.thumbAtHalf = _descriptor_3.value
	end
	local _decorator_3 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_4 = Each({ { 1.5 }, { 1 } })
	local _decorator_5 = DisplayName("onNearEnd stays quiet 40 design pixels from the end and fires once within the 20px threshold")
	local _descriptor_4 = Test(ScrollerUiScaleValidation, "nearEndDistance", {
		value = ScrollerUiScaleValidation.nearEndDistance,
	})
	if _descriptor_4 then
		ScrollerUiScaleValidation.nearEndDistance = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_5(ScrollerUiScaleValidation, "nearEndDistance", {
		value = ScrollerUiScaleValidation.nearEndDistance,
	})
	if _descriptor_5 then
		ScrollerUiScaleValidation.nearEndDistance = _descriptor_5.value
	end
	local _descriptor_6 = _decorator_4(ScrollerUiScaleValidation, "nearEndDistance", {
		value = ScrollerUiScaleValidation.nearEndDistance,
	})
	if _descriptor_6 then
		ScrollerUiScaleValidation.nearEndDistance = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_3(ScrollerUiScaleValidation, "nearEndDistance", {
		value = ScrollerUiScaleValidation.nearEndDistance,
	})
	if _descriptor_7 then
		ScrollerUiScaleValidation.nearEndDistance = _descriptor_7.value
	end
	ScrollerUiScaleValidation = Tag("Studio")(ScrollerUiScaleValidation) or ScrollerUiScaleValidation
end
return ScrollerUiScaleValidation
