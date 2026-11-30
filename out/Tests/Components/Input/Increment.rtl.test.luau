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
local Increment = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Increment").Increment
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local assertOrderedLeftToRight = _direction.assertOrderedLeftToRight
local assertOrderedRightToLeft = _direction.assertOrderedRightToLeft
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local function increment(mirror)
	return React.createElement(Increment, {
		value = 5,
		width = 240,
		mirror = mirror,
	})
end
local function parts(host)
	return { guiNamed(host, "DecrementButton"), guiNamed(host, "IncrementInput"), guiNamed(host, "IncrementButton") }
end
local IncrementRightToLeft
do
	IncrementRightToLeft = setmetatable({}, {
		__tostring = function()
			return "IncrementRightToLeft"
		end,
	})
	IncrementRightToLeft.__index = IncrementRightToLeft
	function IncrementRightToLeft.new(...)
		local self = setmetatable({}, IncrementRightToLeft)
		return self:constructor(...) or self
	end
	function IncrementRightToLeft:constructor()
	end
	function IncrementRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 400,
			height = 200,
			build = function(mirror)
				return increment(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "IncrementButton")
			end,
			verify = function(host)
				assertOrderedLeftToRight(parts(host), "minus, field, plus")
				Assert:equal(findDescendant(guiNamed(host, "IncrementInput"), "TextBox").TextXAlignment, Enum.TextXAlignment.Center)
			end,
		})
	end
	function IncrementRightToLeft:reversed()
		withMounted(400, 200, withDirection("rtl", increment()), function(mounted)
			local _binding_1 = parts(mounted.host)
			local decrement = _binding_1[1]
			local field = _binding_1[2]
			local incrementButton = _binding_1[3]
			assertOrderedRightToLeft({ decrement, field, incrementButton }, "minus, field, plus from the right")
			Assert:equal(incrementButton.LayoutOrder, -2)
			Assert:equal(decrement.LayoutOrder, 0)
			Assert:equal(findDescendant(field, "TextBox").TextXAlignment, Enum.TextXAlignment.Center)
		end)
	end
	function IncrementRightToLeft:mirrorOffReverts()
		withMounted(400, 200, withDirection("rtl", increment(false)), function(mounted)
			assertOrderedLeftToRight(parts(mounted.host), "mirror off")
		end)
		withMounted(400, 200, withDirection("rtl", withDirection("ltr", increment())), function(mounted)
			assertOrderedLeftToRight(parts(mounted.host), "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the increment row is identical")
	local _descriptor = Test(IncrementRightToLeft, "ltrUnchanged", {
		value = IncrementRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		IncrementRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(IncrementRightToLeft, "ltrUnchanged", {
		value = IncrementRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		IncrementRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(IncrementRightToLeft, "ltrUnchanged", {
		value = IncrementRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		IncrementRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl plus is on the left, minus on the right and the value stays centred")
	local _descriptor_3 = Test(IncrementRightToLeft, "reversed", {
		value = IncrementRightToLeft.reversed,
	})
	if _descriptor_3 then
		IncrementRightToLeft.reversed = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(IncrementRightToLeft, "reversed", {
		value = IncrementRightToLeft.reversed,
	})
	if _descriptor_4 then
		IncrementRightToLeft.reversed = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(IncrementRightToLeft, "reversed", {
		value = IncrementRightToLeft.reversed,
	})
	if _descriptor_5 then
		IncrementRightToLeft.reversed = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("With mirror off, or under a nested ltr provider, minus stays on the left")
	local _descriptor_6 = Test(IncrementRightToLeft, "mirrorOffReverts", {
		value = IncrementRightToLeft.mirrorOffReverts,
	})
	if _descriptor_6 then
		IncrementRightToLeft.mirrorOffReverts = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(IncrementRightToLeft, "mirrorOffReverts", {
		value = IncrementRightToLeft.mirrorOffReverts,
	})
	if _descriptor_7 then
		IncrementRightToLeft.mirrorOffReverts = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(IncrementRightToLeft, "mirrorOffReverts", {
		value = IncrementRightToLeft.mirrorOffReverts,
	})
	if _descriptor_8 then
		IncrementRightToLeft.mirrorOffReverts = _descriptor_8.value
	end
	IncrementRightToLeft = Tag("Studio")(IncrementRightToLeft) or IncrementRightToLeft
end
return IncrementRightToLeft
