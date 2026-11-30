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
local Padding = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Decorator", "Padding").Padding
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local withDirection = _direction.withDirection
local function padded(mirror)
	return React.createElement("frame", {
		key = "Box",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(200, 100),
	}, React.createElement(Padding, {
		resolvedPadding = {
			left = 4,
			right = 16,
			top = 2,
			bottom = 3,
		},
		mirror = mirror,
	}), React.createElement("frame", {
		key = "Inner",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}))
end
local function paddingOf(host)
	return findDescendant(host, "Padding")
end
local PaddingRightToLeft
do
	PaddingRightToLeft = setmetatable({}, {
		__tostring = function()
			return "PaddingRightToLeft"
		end,
	})
	PaddingRightToLeft.__index = PaddingRightToLeft
	function PaddingRightToLeft.new(...)
		local self = setmetatable({}, PaddingRightToLeft)
		return self:constructor(...) or self
	end
	function PaddingRightToLeft:constructor()
	end
	function PaddingRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 300,
			height = 200,
			build = function(mirror)
				return padded(mirror)
			end,
			verify = function(host)
				local padding = paddingOf(host)
				Assert:equal(padding.PaddingLeft, UDim.new(0, 4))
				Assert:equal(padding.PaddingRight, UDim.new(0, 16))
			end,
		})
	end
	function PaddingRightToLeft:swapsSides()
		withMounted(300, 200, withDirection("rtl", padded()), function(mounted)
			local padding = paddingOf(mounted.host)
			Assert:equal(padding.PaddingLeft, UDim.new(0, 16))
			Assert:equal(padding.PaddingRight, UDim.new(0, 4))
			Assert:equal(padding.PaddingTop, UDim.new(0, 2))
			Assert:equal(padding.PaddingBottom, UDim.new(0, 3))
		end)
	end
	function PaddingRightToLeft:mirrorOffReverts()
		withMounted(300, 200, withDirection("rtl", padded(false)), function(mounted)
			local padding = paddingOf(mounted.host)
			Assert:equal(padding.PaddingLeft, UDim.new(0, 4))
			Assert:equal(padding.PaddingRight, UDim.new(0, 16))
		end)
	end
	function PaddingRightToLeft:nestedLtrRestores()
		withMounted(300, 200, withDirection("rtl", withDirection("ltr", padded())), function(mounted)
			Assert:equal(paddingOf(mounted.host).PaddingLeft, UDim.new(0, 4))
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the padding is identical")
	local _descriptor = Test(PaddingRightToLeft, "ltrUnchanged", {
		value = PaddingRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		PaddingRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(PaddingRightToLeft, "ltrUnchanged", {
		value = PaddingRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		PaddingRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(PaddingRightToLeft, "ltrUnchanged", {
		value = PaddingRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		PaddingRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the left value is applied on the right and the right value on the left, top and bottom unchanged")
	local _descriptor_3 = Test(PaddingRightToLeft, "swapsSides", {
		value = PaddingRightToLeft.swapsSides,
	})
	if _descriptor_3 then
		PaddingRightToLeft.swapsSides = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(PaddingRightToLeft, "swapsSides", {
		value = PaddingRightToLeft.swapsSides,
	})
	if _descriptor_4 then
		PaddingRightToLeft.swapsSides = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(PaddingRightToLeft, "swapsSides", {
		value = PaddingRightToLeft.swapsSides,
	})
	if _descriptor_5 then
		PaddingRightToLeft.swapsSides = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl with mirror off the padding keeps left on the left")
	local _descriptor_6 = Test(PaddingRightToLeft, "mirrorOffReverts", {
		value = PaddingRightToLeft.mirrorOffReverts,
	})
	if _descriptor_6 then
		PaddingRightToLeft.mirrorOffReverts = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(PaddingRightToLeft, "mirrorOffReverts", {
		value = PaddingRightToLeft.mirrorOffReverts,
	})
	if _descriptor_7 then
		PaddingRightToLeft.mirrorOffReverts = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(PaddingRightToLeft, "mirrorOffReverts", {
		value = PaddingRightToLeft.mirrorOffReverts,
	})
	if _descriptor_8 then
		PaddingRightToLeft.mirrorOffReverts = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("A nested ltr provider inside an rtl root keeps the padding unswapped")
	local _descriptor_9 = Test(PaddingRightToLeft, "nestedLtrRestores", {
		value = PaddingRightToLeft.nestedLtrRestores,
	})
	if _descriptor_9 then
		PaddingRightToLeft.nestedLtrRestores = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(PaddingRightToLeft, "nestedLtrRestores", {
		value = PaddingRightToLeft.nestedLtrRestores,
	})
	if _descriptor_10 then
		PaddingRightToLeft.nestedLtrRestores = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(PaddingRightToLeft, "nestedLtrRestores", {
		value = PaddingRightToLeft.nestedLtrRestores,
	})
	if _descriptor_11 then
		PaddingRightToLeft.nestedLtrRestores = _descriptor_11.value
	end
	PaddingRightToLeft = Tag("Studio")(PaddingRightToLeft) or PaddingRightToLeft
end
return PaddingRightToLeft
