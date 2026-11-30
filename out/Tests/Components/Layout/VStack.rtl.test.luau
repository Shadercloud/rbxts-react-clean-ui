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
local VStack = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "VStack").VStack
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local assertAlignedLeft = _layout.assertAlignedLeft
local assertAlignedRight = _layout.assertAlignedRight
local assertStackedVertically = _layout.assertStackedVertically
local findDescendant = _layout.findDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local WIDTH = 400
local HEIGHT = 300
local function stack(mirror, alignment)
	return React.createElement("frame", {
		key = "Stack",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(WIDTH, HEIGHT),
	}, React.createElement(VStack, {
		mirror = mirror,
		HorizontalAlignment = alignment,
		HorizontalFlex = Enum.UIFlexAlignment.None,
	}, React.createElement("frame", {
		key = "First",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(60, 30),
	}), React.createElement("frame", {
		key = "Second",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(80, 30),
	})))
end
local function layoutOf(host)
	return findDescendant(host, "VStack")
end
local VStackRightToLeft
do
	VStackRightToLeft = setmetatable({}, {
		__tostring = function()
			return "VStackRightToLeft"
		end,
	})
	VStackRightToLeft.__index = VStackRightToLeft
	function VStackRightToLeft.new(...)
		local self = setmetatable({}, VStackRightToLeft)
		return self:constructor(...) or self
	end
	function VStackRightToLeft:constructor()
	end
	function VStackRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = WIDTH,
			height = HEIGHT,
			build = function(mirror)
				return stack(mirror)
			end,
			verify = function(host)
				return Assert:equal(layoutOf(host).HorizontalAlignment, Enum.HorizontalAlignment.Left)
			end,
		})
	end
	function VStackRightToLeft:hugsRight()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack()), function(mounted)
			local stackFrame = guiNamed(mounted.host, "Stack")
			local first = guiNamed(mounted.host, "First")
			local second = guiNamed(mounted.host, "Second")
			Assert:equal(layoutOf(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Right)
			assertAlignedRight(first, stackFrame, 1, "First at the right edge")
			assertAlignedRight(second, stackFrame, 1, "Second at the right edge")
			assertStackedVertically({ first, second }, "vertical order kept")
		end)
	end
	function VStackRightToLeft:explicitFlips()
		local cases = { { Enum.HorizontalAlignment.Left, Enum.HorizontalAlignment.Right }, { Enum.HorizontalAlignment.Right, Enum.HorizontalAlignment.Left }, { Enum.HorizontalAlignment.Center, Enum.HorizontalAlignment.Center } }
		for _, _binding_1 in cases do
			local given = _binding_1[1]
			local expected = _binding_1[2]
			withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(nil, given)), function(mounted)
				Assert:equal(layoutOf(mounted.host).HorizontalAlignment, expected, `given {given}`)
			end)
		end
	end
	function VStackRightToLeft:mirrorOffReverts()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(false)), function(mounted)
			assertAlignedLeft(guiNamed(mounted.host, "First"), guiNamed(mounted.host, "Stack"), 1, "First at the left edge")
		end)
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(false, Enum.HorizontalAlignment.Left)), function(mounted)
			Assert:equal(layoutOf(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Left)
		end)
	end
	function VStackRightToLeft:nestedLtrRestores()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", stack())), function(mounted)
			assertAlignedLeft(guiNamed(mounted.host, "First"), guiNamed(mounted.host, "Stack"), 1, "First at the left edge")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the stack is identical")
	local _descriptor = Test(VStackRightToLeft, "ltrUnchanged", {
		value = VStackRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		VStackRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(VStackRightToLeft, "ltrUnchanged", {
		value = VStackRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		VStackRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(VStackRightToLeft, "ltrUnchanged", {
		value = VStackRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		VStackRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl narrow children hug the right edge while their vertical order is unchanged")
	local _descriptor_3 = Test(VStackRightToLeft, "hugsRight", {
		value = VStackRightToLeft.hugsRight,
	})
	if _descriptor_3 then
		VStackRightToLeft.hugsRight = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(VStackRightToLeft, "hugsRight", {
		value = VStackRightToLeft.hugsRight,
	})
	if _descriptor_4 then
		VStackRightToLeft.hugsRight = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(VStackRightToLeft, "hugsRight", {
		value = VStackRightToLeft.hugsRight,
	})
	if _descriptor_5 then
		VStackRightToLeft.hugsRight = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl an explicit Left flips to Right, Right to Left, and Center stays Center")
	local _descriptor_6 = Test(VStackRightToLeft, "explicitFlips", {
		value = VStackRightToLeft.explicitFlips,
	})
	if _descriptor_6 then
		VStackRightToLeft.explicitFlips = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(VStackRightToLeft, "explicitFlips", {
		value = VStackRightToLeft.explicitFlips,
	})
	if _descriptor_7 then
		VStackRightToLeft.explicitFlips = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(VStackRightToLeft, "explicitFlips", {
		value = VStackRightToLeft.explicitFlips,
	})
	if _descriptor_8 then
		VStackRightToLeft.explicitFlips = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("With mirror off under rtl children stay on the left and an explicit alignment is kept")
	local _descriptor_9 = Test(VStackRightToLeft, "mirrorOffReverts", {
		value = VStackRightToLeft.mirrorOffReverts,
	})
	if _descriptor_9 then
		VStackRightToLeft.mirrorOffReverts = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(VStackRightToLeft, "mirrorOffReverts", {
		value = VStackRightToLeft.mirrorOffReverts,
	})
	if _descriptor_10 then
		VStackRightToLeft.mirrorOffReverts = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(VStackRightToLeft, "mirrorOffReverts", {
		value = VStackRightToLeft.mirrorOffReverts,
	})
	if _descriptor_11 then
		VStackRightToLeft.mirrorOffReverts = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("A nested ltr provider inside an rtl root keeps children on the left")
	local _descriptor_12 = Test(VStackRightToLeft, "nestedLtrRestores", {
		value = VStackRightToLeft.nestedLtrRestores,
	})
	if _descriptor_12 then
		VStackRightToLeft.nestedLtrRestores = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(VStackRightToLeft, "nestedLtrRestores", {
		value = VStackRightToLeft.nestedLtrRestores,
	})
	if _descriptor_13 then
		VStackRightToLeft.nestedLtrRestores = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(VStackRightToLeft, "nestedLtrRestores", {
		value = VStackRightToLeft.nestedLtrRestores,
	})
	if _descriptor_14 then
		VStackRightToLeft.nestedLtrRestores = _descriptor_14.value
	end
	VStackRightToLeft = Tag("Studio")(VStackRightToLeft) or VStackRightToLeft
end
return VStackRightToLeft
