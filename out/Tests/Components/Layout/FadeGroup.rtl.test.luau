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
local FadeGroup = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "FadeGroup").FadeGroup
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local assertAlignedLeft = _layout.assertAlignedLeft
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local WIDTH = 400
local HEIGHT = 200
local function faded(mirror, left)
	return React.createElement("frame", {
		key = "Area",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(WIDTH, HEIGHT),
	}, React.createElement(FadeGroup, {
		mirror = mirror,
		Size = UDim2.fromOffset(100, 50),
		left = left,
	}, React.createElement("frame", {
		key = "Inner",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	})))
end
local FadeGroupRightToLeft
do
	FadeGroupRightToLeft = setmetatable({}, {
		__tostring = function()
			return "FadeGroupRightToLeft"
		end,
	})
	FadeGroupRightToLeft.__index = FadeGroupRightToLeft
	function FadeGroupRightToLeft.new(...)
		local self = setmetatable({}, FadeGroupRightToLeft)
		return self:constructor(...) or self
	end
	function FadeGroupRightToLeft:constructor()
	end
	function FadeGroupRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = WIDTH,
			height = HEIGHT,
			build = function(mirror)
				return faded(mirror, 8)
			end,
			verify = function(host)
				local group = guiNamed(host, "FadeGroup")
				Assert:equal(group.AnchorPoint, Vector2.new(0, 0))
				Assert:equal(group.Position.X, UDim.new(0, 8))
			end,
		})
	end
	function FadeGroupRightToLeft:mirrorsPlacement()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", faded(nil, 8)), function(mounted)
			local group = guiNamed(mounted.host, "FadeGroup")
			Assert:equal(group.AnchorPoint, Vector2.new(1, 0))
			Assert:equal(group.Position.X, UDim.new(1, -8))
		end)
		withMounted(WIDTH, HEIGHT, withDirection("rtl", faded()), function(mounted)
			local group = guiNamed(mounted.host, "FadeGroup")
			Assert:equal(group.AnchorPoint, Vector2.new(0, 0))
			assertAlignedLeft(group, guiNamed(mounted.host, "Area"), 1, "default placement")
		end)
	end
	function FadeGroupRightToLeft:mirrorOffReverts()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", faded(false)), function(mounted)
			assertAlignedLeft(guiNamed(mounted.host, "FadeGroup"), guiNamed(mounted.host, "Area"), 1, "mirror off")
		end)
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", faded())), function(mounted)
			assertAlignedLeft(guiNamed(mounted.host, "FadeGroup"), guiNamed(mounted.host, "Area"), 1, "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the group is placed identically")
	local _descriptor = Test(FadeGroupRightToLeft, "ltrUnchanged", {
		value = FadeGroupRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		FadeGroupRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(FadeGroupRightToLeft, "ltrUnchanged", {
		value = FadeGroupRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		FadeGroupRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(FadeGroupRightToLeft, "ltrUnchanged", {
		value = FadeGroupRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		FadeGroupRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl left 8 is read as start while the default placement stays at the top left")
	local _descriptor_3 = Test(FadeGroupRightToLeft, "mirrorsPlacement", {
		value = FadeGroupRightToLeft.mirrorsPlacement,
	})
	if _descriptor_3 then
		FadeGroupRightToLeft.mirrorsPlacement = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(FadeGroupRightToLeft, "mirrorsPlacement", {
		value = FadeGroupRightToLeft.mirrorsPlacement,
	})
	if _descriptor_4 then
		FadeGroupRightToLeft.mirrorsPlacement = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(FadeGroupRightToLeft, "mirrorsPlacement", {
		value = FadeGroupRightToLeft.mirrorsPlacement,
	})
	if _descriptor_5 then
		FadeGroupRightToLeft.mirrorsPlacement = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("With mirror off, or under a nested ltr provider, the group stays at the top left")
	local _descriptor_6 = Test(FadeGroupRightToLeft, "mirrorOffReverts", {
		value = FadeGroupRightToLeft.mirrorOffReverts,
	})
	if _descriptor_6 then
		FadeGroupRightToLeft.mirrorOffReverts = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(FadeGroupRightToLeft, "mirrorOffReverts", {
		value = FadeGroupRightToLeft.mirrorOffReverts,
	})
	if _descriptor_7 then
		FadeGroupRightToLeft.mirrorOffReverts = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(FadeGroupRightToLeft, "mirrorOffReverts", {
		value = FadeGroupRightToLeft.mirrorOffReverts,
	})
	if _descriptor_8 then
		FadeGroupRightToLeft.mirrorOffReverts = _descriptor_8.value
	end
	FadeGroupRightToLeft = Tag("Studio")(FadeGroupRightToLeft) or FadeGroupRightToLeft
end
return FadeGroupRightToLeft
