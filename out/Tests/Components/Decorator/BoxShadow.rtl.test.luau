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
local BoxShadow = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Decorator", "BoxShadow").BoxShadow
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local withDirection = _direction.withDirection
local function shadowed(mirror, complete)
	if complete == nil then
		complete = false
	end
	return React.createElement("frame", {
		key = "Target",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(100, 60),
	}, if complete then React.createElement(BoxShadow, {
		completeShadow = {
			shadow = "6px 4px 8px 2px",
			color = Color3.new(0, 0, 0),
			transparency = 0.5,
		},
		mirror = mirror,
	}) else React.createElement(BoxShadow, {
		value = "6px 4px 8px 2px",
		mirror = mirror,
	}))
end
local function shadowOf(host)
	return findDescendant(host, "BoxShadow")
end
local BoxShadowRightToLeft
do
	BoxShadowRightToLeft = setmetatable({}, {
		__tostring = function()
			return "BoxShadowRightToLeft"
		end,
	})
	BoxShadowRightToLeft.__index = BoxShadowRightToLeft
	function BoxShadowRightToLeft.new(...)
		local self = setmetatable({}, BoxShadowRightToLeft)
		return self:constructor(...) or self
	end
	function BoxShadowRightToLeft:constructor()
	end
	function BoxShadowRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 300,
			height = 200,
			build = function(mirror)
				return shadowed(mirror)
			end,
			verify = function(host)
				return Assert:equal(shadowOf(host).Offset, UDim2.fromOffset(6, 4))
			end,
		})
	end
	function BoxShadowRightToLeft:negatesX()
		withMounted(300, 200, withDirection("rtl", shadowed()), function(mounted)
			Assert:equal(shadowOf(mounted.host).Offset, UDim2.fromOffset(-6, 4))
		end)
		withMounted(300, 200, withDirection("rtl", shadowed(nil, true)), function(mounted)
			Assert:equal(shadowOf(mounted.host).Offset, UDim2.fromOffset(-6, 4))
		end)
	end
	function BoxShadowRightToLeft:mirrorOffReverts()
		withMounted(300, 200, withDirection("rtl", shadowed(false)), function(mounted)
			Assert:equal(shadowOf(mounted.host).Offset, UDim2.fromOffset(6, 4))
		end)
	end
	function BoxShadowRightToLeft:nestedLtrRestores()
		withMounted(300, 200, withDirection("rtl", withDirection("ltr", shadowed())), function(mounted)
			Assert:equal(shadowOf(mounted.host).Offset, UDim2.fromOffset(6, 4))
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the shadow is identical")
	local _descriptor = Test(BoxShadowRightToLeft, "ltrUnchanged", {
		value = BoxShadowRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		BoxShadowRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(BoxShadowRightToLeft, "ltrUnchanged", {
		value = BoxShadowRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		BoxShadowRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(BoxShadowRightToLeft, "ltrUnchanged", {
		value = BoxShadowRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		BoxShadowRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the horizontal shadow offset is negated and the vertical one kept, for both value forms")
	local _descriptor_3 = Test(BoxShadowRightToLeft, "negatesX", {
		value = BoxShadowRightToLeft.negatesX,
	})
	if _descriptor_3 then
		BoxShadowRightToLeft.negatesX = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(BoxShadowRightToLeft, "negatesX", {
		value = BoxShadowRightToLeft.negatesX,
	})
	if _descriptor_4 then
		BoxShadowRightToLeft.negatesX = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(BoxShadowRightToLeft, "negatesX", {
		value = BoxShadowRightToLeft.negatesX,
	})
	if _descriptor_5 then
		BoxShadowRightToLeft.negatesX = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl with mirror off the shadow still falls to the right")
	local _descriptor_6 = Test(BoxShadowRightToLeft, "mirrorOffReverts", {
		value = BoxShadowRightToLeft.mirrorOffReverts,
	})
	if _descriptor_6 then
		BoxShadowRightToLeft.mirrorOffReverts = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(BoxShadowRightToLeft, "mirrorOffReverts", {
		value = BoxShadowRightToLeft.mirrorOffReverts,
	})
	if _descriptor_7 then
		BoxShadowRightToLeft.mirrorOffReverts = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(BoxShadowRightToLeft, "mirrorOffReverts", {
		value = BoxShadowRightToLeft.mirrorOffReverts,
	})
	if _descriptor_8 then
		BoxShadowRightToLeft.mirrorOffReverts = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("A nested ltr provider inside an rtl root keeps the shadow offset as given")
	local _descriptor_9 = Test(BoxShadowRightToLeft, "nestedLtrRestores", {
		value = BoxShadowRightToLeft.nestedLtrRestores,
	})
	if _descriptor_9 then
		BoxShadowRightToLeft.nestedLtrRestores = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(BoxShadowRightToLeft, "nestedLtrRestores", {
		value = BoxShadowRightToLeft.nestedLtrRestores,
	})
	if _descriptor_10 then
		BoxShadowRightToLeft.nestedLtrRestores = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(BoxShadowRightToLeft, "nestedLtrRestores", {
		value = BoxShadowRightToLeft.nestedLtrRestores,
	})
	if _descriptor_11 then
		BoxShadowRightToLeft.nestedLtrRestores = _descriptor_11.value
	end
	BoxShadowRightToLeft = Tag("Studio")(BoxShadowRightToLeft) or BoxShadowRightToLeft
end
return BoxShadowRightToLeft
