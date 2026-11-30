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
local FlexItem = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "FlexItem").FlexItem
local HStack = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "HStack").HStack
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local assertAlignedLeft = _layout.assertAlignedLeft
local assertAlignedRight = _layout.assertAlignedRight
local findDescendant = _layout.findDescendant
local withMounted = _layout.withMounted
local assertCenteredIn = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout").assertCenteredIn
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local WIDTH = 400
local HEIGHT = 200
local function row(mirror, align)
	return React.createElement("frame", {
		key = "Stack",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(WIDTH, 100),
	}, React.createElement(HStack, {
		mirror = mirror,
	}, React.createElement(FlexItem, {
		name = "Item",
		align = align,
		mirror = mirror,
		Size = UDim2.new(0, 0, 0, 40),
		LayoutOrder = 1,
	}, React.createElement("frame", {
		key = "Inner",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(60, 30),
	}))))
end
local function layoutOf(host)
	return findDescendant(host, "FlexItemLayout")
end
local FlexItemRightToLeft
do
	FlexItemRightToLeft = setmetatable({}, {
		__tostring = function()
			return "FlexItemRightToLeft"
		end,
	})
	FlexItemRightToLeft.__index = FlexItemRightToLeft
	function FlexItemRightToLeft.new(...)
		local self = setmetatable({}, FlexItemRightToLeft)
		return self:constructor(...) or self
	end
	function FlexItemRightToLeft:constructor()
	end
	function FlexItemRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = WIDTH,
			height = HEIGHT,
			build = function(mirror)
				return row(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "Inner")
			end,
			verify = function(host)
				return Assert:equal(layoutOf(host).HorizontalAlignment, Enum.HorizontalAlignment.Left)
			end,
		})
	end
	function FlexItemRightToLeft:unsetHugsRight()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row()), function(mounted)
			local item = guiNamed(mounted.host, "Item")
			Assert:equal(layoutOf(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Right)
			assertAlignedRight(guiNamed(mounted.host, "Inner"), item, 1, "content at the right edge")
		end)
	end
	function FlexItemRightToLeft:explicitFlips()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row(nil, "Left")), function(mounted)
			Assert:equal(layoutOf(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Right)
			assertAlignedRight(guiNamed(mounted.host, "Inner"), guiNamed(mounted.host, "Item"), 1, "Left reads as the right edge")
		end)
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row(nil, "Right")), function(mounted)
			Assert:equal(layoutOf(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Left)
			assertAlignedLeft(guiNamed(mounted.host, "Inner"), guiNamed(mounted.host, "Item"), 1, "Right reads as the left edge")
		end)
	end
	function FlexItemRightToLeft:centerStays()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row(nil, "Center")), function(mounted)
			Assert:equal(layoutOf(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Center)
			assertCenteredIn(guiNamed(mounted.host, "Inner"), guiNamed(mounted.host, "Item"), "x", 1, "centred content")
		end)
	end
	function FlexItemRightToLeft:mirrorOffReverts()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row(false)), function(mounted)
			assertAlignedLeft(guiNamed(mounted.host, "Inner"), guiNamed(mounted.host, "Item"), 1, "content at the left edge")
		end)
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row(false, "Left")), function(mounted)
			Assert:equal(layoutOf(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Left)
		end)
	end
	function FlexItemRightToLeft:nestedLtrRestores()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", row())), function(mounted)
			assertAlignedLeft(guiNamed(mounted.host, "Inner"), guiNamed(mounted.host, "Item"), 1, "content at the left edge")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the flex item is identical")
	local _descriptor = Test(FlexItemRightToLeft, "ltrUnchanged", {
		value = FlexItemRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		FlexItemRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(FlexItemRightToLeft, "ltrUnchanged", {
		value = FlexItemRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		FlexItemRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(FlexItemRightToLeft, "ltrUnchanged", {
		value = FlexItemRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		FlexItemRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl with no align the content hugs the item's right edge")
	local _descriptor_3 = Test(FlexItemRightToLeft, "unsetHugsRight", {
		value = FlexItemRightToLeft.unsetHugsRight,
	})
	if _descriptor_3 then
		FlexItemRightToLeft.unsetHugsRight = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(FlexItemRightToLeft, "unsetHugsRight", {
		value = FlexItemRightToLeft.unsetHugsRight,
	})
	if _descriptor_4 then
		FlexItemRightToLeft.unsetHugsRight = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(FlexItemRightToLeft, "unsetHugsRight", {
		value = FlexItemRightToLeft.unsetHugsRight,
	})
	if _descriptor_5 then
		FlexItemRightToLeft.unsetHugsRight = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl align Left is read as start and lands on the right while Right lands on the left")
	local _descriptor_6 = Test(FlexItemRightToLeft, "explicitFlips", {
		value = FlexItemRightToLeft.explicitFlips,
	})
	if _descriptor_6 then
		FlexItemRightToLeft.explicitFlips = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(FlexItemRightToLeft, "explicitFlips", {
		value = FlexItemRightToLeft.explicitFlips,
	})
	if _descriptor_7 then
		FlexItemRightToLeft.explicitFlips = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(FlexItemRightToLeft, "explicitFlips", {
		value = FlexItemRightToLeft.explicitFlips,
	})
	if _descriptor_8 then
		FlexItemRightToLeft.explicitFlips = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("Under rtl align Center stays centred")
	local _descriptor_9 = Test(FlexItemRightToLeft, "centerStays", {
		value = FlexItemRightToLeft.centerStays,
	})
	if _descriptor_9 then
		FlexItemRightToLeft.centerStays = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(FlexItemRightToLeft, "centerStays", {
		value = FlexItemRightToLeft.centerStays,
	})
	if _descriptor_10 then
		FlexItemRightToLeft.centerStays = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(FlexItemRightToLeft, "centerStays", {
		value = FlexItemRightToLeft.centerStays,
	})
	if _descriptor_11 then
		FlexItemRightToLeft.centerStays = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("With mirror off under rtl the content stays on the left and an explicit Left stays Left")
	local _descriptor_12 = Test(FlexItemRightToLeft, "mirrorOffReverts", {
		value = FlexItemRightToLeft.mirrorOffReverts,
	})
	if _descriptor_12 then
		FlexItemRightToLeft.mirrorOffReverts = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(FlexItemRightToLeft, "mirrorOffReverts", {
		value = FlexItemRightToLeft.mirrorOffReverts,
	})
	if _descriptor_13 then
		FlexItemRightToLeft.mirrorOffReverts = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(FlexItemRightToLeft, "mirrorOffReverts", {
		value = FlexItemRightToLeft.mirrorOffReverts,
	})
	if _descriptor_14 then
		FlexItemRightToLeft.mirrorOffReverts = _descriptor_14.value
	end
	local _decorator_10 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_11 = DisplayName("A nested ltr provider inside an rtl root keeps the content on the left")
	local _descriptor_15 = Test(FlexItemRightToLeft, "nestedLtrRestores", {
		value = FlexItemRightToLeft.nestedLtrRestores,
	})
	if _descriptor_15 then
		FlexItemRightToLeft.nestedLtrRestores = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_11(FlexItemRightToLeft, "nestedLtrRestores", {
		value = FlexItemRightToLeft.nestedLtrRestores,
	})
	if _descriptor_16 then
		FlexItemRightToLeft.nestedLtrRestores = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_10(FlexItemRightToLeft, "nestedLtrRestores", {
		value = FlexItemRightToLeft.nestedLtrRestores,
	})
	if _descriptor_17 then
		FlexItemRightToLeft.nestedLtrRestores = _descriptor_17.value
	end
	FlexItemRightToLeft = Tag("Studio")(FlexItemRightToLeft) or FlexItemRightToLeft
end
return FlexItemRightToLeft
