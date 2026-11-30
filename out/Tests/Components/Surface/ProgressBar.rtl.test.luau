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
local ProgressBar = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Surface", "ProgressBar").ProgressBar
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local rect = _layout.rect
local waitForDescendant = _layout.waitForDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local assertLtrUnchanged = _direction.assertLtrUnchanged
local assertNear = _direction.assertNear
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local WIDTH = 400
local function bar(mirror)
	return React.createElement("frame", {
		key = "Area",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(WIDTH, 100),
	}, React.createElement(ProgressBar, {
		value = 25,
		label = "Loading",
		showValue = true,
		striped = false,
		mirror = mirror,
	}))
end
local function settledFill(host)
	return waitForDescendant(host, "Fill", function(fill)
		local track = fill.Parent
		return track.AbsoluteSize.X > 0 and math.abs(fill.AbsoluteSize.X - track.AbsoluteSize.X * 0.25) <= 1
	end)
end
local ProgressBarRightToLeft
do
	ProgressBarRightToLeft = setmetatable({}, {
		__tostring = function()
			return "ProgressBarRightToLeft"
		end,
	})
	ProgressBarRightToLeft.__index = ProgressBarRightToLeft
	function ProgressBarRightToLeft.new(...)
		local self = setmetatable({}, ProgressBarRightToLeft)
		return self:constructor(...) or self
	end
	function ProgressBarRightToLeft:constructor()
	end
	function ProgressBarRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 500,
			height = 200,
			build = function(mirror)
				return bar(mirror)
			end,
			ready = function(mounted)
				return settledFill(mounted.host)
			end,
			verify = function(host)
				local fill = settledFill(host)
				local header = findDescendant(findDescendant(host, "ProgressBarHeader"), "HStack")
				Assert:equal(fill.AnchorPoint, Vector2.new(0, 0))
				Assert:equal(fill.Position, UDim2.fromScale(0, 0))
				Assert:equal(guiNamed(host, "ProgressBarValue").LayoutOrder, 0)
				Assert:equal(header.HorizontalAlignment, Enum.HorizontalAlignment.Left)
				assertNear(rect(fill).left, rect(fill.Parent).left, 1, "fill grows from the left")
			end,
		})
	end
	function ProgressBarRightToLeft:fillFromRight()
		withMounted(500, 200, withDirection("rtl", bar()), function(mounted)
			local fill = settledFill(mounted.host)
			local track = fill.Parent
			Assert:equal(fill.AnchorPoint, Vector2.new(1, 0))
			Assert:equal(fill.Position, UDim2.fromScale(1, 0))
			assertNear(rect(fill).right, rect(track).right, 1, "fill right edge on the track's right edge")
		end)
	end
	function ProgressBarRightToLeft:headerSwaps()
		withMounted(500, 200, withDirection("rtl", bar()), function(mounted)
			local value = guiNamed(mounted.host, "ProgressBarValue")
			local label = guiNamed(mounted.host, "ProgressBarLabel")
			Assert:equal(value.LayoutOrder, -1)
			assertLeftOf(value, label, "value left of label")
		end)
	end
	function ProgressBarRightToLeft:mirrorOffReverts()
		withMounted(500, 200, withDirection("rtl", bar(false)), function(mounted)
			local fill = settledFill(mounted.host)
			assertNear(rect(fill).left, rect(fill.Parent).left, 1, "mirror off fill")
			assertLeftOf(guiNamed(mounted.host, "ProgressBarLabel"), guiNamed(mounted.host, "ProgressBarValue"), "mirror off header")
		end)
		withMounted(500, 200, withDirection("rtl", withDirection("ltr", bar())), function(mounted)
			local fill = settledFill(mounted.host)
			assertNear(rect(fill).left, rect(fill.Parent).left, 1, "nested ltr fill")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the bar is identical")
	local _descriptor = Test(ProgressBarRightToLeft, "ltrUnchanged", {
		value = ProgressBarRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		ProgressBarRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(ProgressBarRightToLeft, "ltrUnchanged", {
		value = ProgressBarRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		ProgressBarRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(ProgressBarRightToLeft, "ltrUnchanged", {
		value = ProgressBarRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		ProgressBarRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the fill grows from the right edge of the track")
	local _descriptor_3 = Test(ProgressBarRightToLeft, "fillFromRight", {
		value = ProgressBarRightToLeft.fillFromRight,
	})
	if _descriptor_3 then
		ProgressBarRightToLeft.fillFromRight = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(ProgressBarRightToLeft, "fillFromRight", {
		value = ProgressBarRightToLeft.fillFromRight,
	})
	if _descriptor_4 then
		ProgressBarRightToLeft.fillFromRight = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(ProgressBarRightToLeft, "fillFromRight", {
		value = ProgressBarRightToLeft.fillFromRight,
	})
	if _descriptor_5 then
		ProgressBarRightToLeft.fillFromRight = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl the value sits on the left of the header and the label on the right")
	local _descriptor_6 = Test(ProgressBarRightToLeft, "headerSwaps", {
		value = ProgressBarRightToLeft.headerSwaps,
	})
	if _descriptor_6 then
		ProgressBarRightToLeft.headerSwaps = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(ProgressBarRightToLeft, "headerSwaps", {
		value = ProgressBarRightToLeft.headerSwaps,
	})
	if _descriptor_7 then
		ProgressBarRightToLeft.headerSwaps = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(ProgressBarRightToLeft, "headerSwaps", {
		value = ProgressBarRightToLeft.headerSwaps,
	})
	if _descriptor_8 then
		ProgressBarRightToLeft.headerSwaps = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("With mirror off, or under a nested ltr provider, the fill grows from the left and the label leads")
	local _descriptor_9 = Test(ProgressBarRightToLeft, "mirrorOffReverts", {
		value = ProgressBarRightToLeft.mirrorOffReverts,
	})
	if _descriptor_9 then
		ProgressBarRightToLeft.mirrorOffReverts = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(ProgressBarRightToLeft, "mirrorOffReverts", {
		value = ProgressBarRightToLeft.mirrorOffReverts,
	})
	if _descriptor_10 then
		ProgressBarRightToLeft.mirrorOffReverts = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(ProgressBarRightToLeft, "mirrorOffReverts", {
		value = ProgressBarRightToLeft.mirrorOffReverts,
	})
	if _descriptor_11 then
		ProgressBarRightToLeft.mirrorOffReverts = _descriptor_11.value
	end
	ProgressBarRightToLeft = Tag("Studio")(ProgressBarRightToLeft) or ProgressBarRightToLeft
end
return ProgressBarRightToLeft
