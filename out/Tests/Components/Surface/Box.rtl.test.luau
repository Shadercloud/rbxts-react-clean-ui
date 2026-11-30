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
local Box = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Surface", "Box").Box
local ThemeProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "theme.provider").ThemeProvider
local _Theme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme")
local DefaultTheme = _Theme.DefaultTheme
local extendTheme = _Theme.extendTheme
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local PADDED_THEME = extendTheme(DefaultTheme, {
	components = {
		box = {
			padding = "2px 16px 2px 4px",
		},
	},
})
local function box(mirror)
	return React.createElement(ThemeProvider, {
		theme = PADDED_THEME,
	}, React.createElement(Box, {
		mirror = mirror,
		["box-shadow"] = "6px 4px 8px 2px",
		Size = UDim2.fromOffset(200, 100),
	}))
end
local function parts(host)
	local root = guiNamed(host, "Box")
	return {
		padding = findDescendant(root, "Padding"),
		shadow = findDescendant(root, "BoxBoxShadow"),
	}
end
local BoxRightToLeft
do
	BoxRightToLeft = setmetatable({}, {
		__tostring = function()
			return "BoxRightToLeft"
		end,
	})
	BoxRightToLeft.__index = BoxRightToLeft
	function BoxRightToLeft.new(...)
		local self = setmetatable({}, BoxRightToLeft)
		return self:constructor(...) or self
	end
	function BoxRightToLeft:constructor()
	end
	function BoxRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 400,
			height = 200,
			build = function(mirror)
				return box(mirror)
			end,
			verify = function(host)
				local _binding_1 = parts(host)
				local padding = _binding_1.padding
				local shadow = _binding_1.shadow
				Assert:equal(padding.PaddingLeft, UDim.new(0, 4))
				Assert:equal(padding.PaddingRight, UDim.new(0, 16))
				Assert:equal(shadow.Offset, UDim2.fromOffset(6, 4))
			end,
		})
	end
	function BoxRightToLeft:decoratorsMirror()
		local ltrLeft = 0
		local ltrRight = 0
		withMounted(400, 200, box(), function(mounted)
			local _binding_1 = parts(mounted.host)
			local padding = _binding_1.padding
			ltrLeft = padding.PaddingLeft.Offset
			ltrRight = padding.PaddingRight.Offset
		end)
		withMounted(400, 200, withDirection("rtl", box()), function(mounted)
			local _binding_1 = parts(mounted.host)
			local padding = _binding_1.padding
			local shadow = _binding_1.shadow
			Assert:equal(padding.PaddingLeft.Offset, ltrRight)
			Assert:equal(padding.PaddingRight.Offset, ltrLeft)
			Assert:equal(shadow.Offset, UDim2.fromOffset(-6, 4))
		end)
	end
	function BoxRightToLeft:mirrorOffReverts()
		withMounted(400, 200, withDirection("rtl", box(false)), function(mounted)
			Assert:equal(parts(mounted.host).shadow.Offset, UDim2.fromOffset(6, 4))
		end)
		withMounted(400, 200, withDirection("rtl", withDirection("ltr", box())), function(mounted)
			Assert:equal(parts(mounted.host).shadow.Offset, UDim2.fromOffset(6, 4))
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the box is identical")
	local _descriptor = Test(BoxRightToLeft, "ltrUnchanged", {
		value = BoxRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		BoxRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(BoxRightToLeft, "ltrUnchanged", {
		value = BoxRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		BoxRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(BoxRightToLeft, "ltrUnchanged", {
		value = BoxRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		BoxRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the box swaps its left and right padding and casts its shadow to the left")
	local _descriptor_3 = Test(BoxRightToLeft, "decoratorsMirror", {
		value = BoxRightToLeft.decoratorsMirror,
	})
	if _descriptor_3 then
		BoxRightToLeft.decoratorsMirror = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(BoxRightToLeft, "decoratorsMirror", {
		value = BoxRightToLeft.decoratorsMirror,
	})
	if _descriptor_4 then
		BoxRightToLeft.decoratorsMirror = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(BoxRightToLeft, "decoratorsMirror", {
		value = BoxRightToLeft.decoratorsMirror,
	})
	if _descriptor_5 then
		BoxRightToLeft.decoratorsMirror = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("With mirror off, or under a nested ltr provider, the shadow stays on the right")
	local _descriptor_6 = Test(BoxRightToLeft, "mirrorOffReverts", {
		value = BoxRightToLeft.mirrorOffReverts,
	})
	if _descriptor_6 then
		BoxRightToLeft.mirrorOffReverts = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(BoxRightToLeft, "mirrorOffReverts", {
		value = BoxRightToLeft.mirrorOffReverts,
	})
	if _descriptor_7 then
		BoxRightToLeft.mirrorOffReverts = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(BoxRightToLeft, "mirrorOffReverts", {
		value = BoxRightToLeft.mirrorOffReverts,
	})
	if _descriptor_8 then
		BoxRightToLeft.mirrorOffReverts = _descriptor_8.value
	end
	BoxRightToLeft = Tag("Studio")(BoxRightToLeft) or BoxRightToLeft
end
return BoxRightToLeft
