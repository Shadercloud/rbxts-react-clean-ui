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
local Switch = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Switch").Switch
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local rect = _layout.rect
local settleFrames = _layout.settleFrames
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local SETTLE = 30
local function toggle(checked, mirror)
	return React.createElement(Switch, {
		checked = checked,
		mirror = mirror,
	})
end
local function thumbSide(host)
	local track = guiNamed(host, "Switch")
	local thumb = findDescendant(track, "Thumb")
	settleFrames(SETTLE)
	return if rect(thumb).centerX < rect(track).centerX then "left" else "right"
end
local SwitchRightToLeft
do
	SwitchRightToLeft = setmetatable({}, {
		__tostring = function()
			return "SwitchRightToLeft"
		end,
	})
	SwitchRightToLeft.__index = SwitchRightToLeft
	function SwitchRightToLeft.new(...)
		local self = setmetatable({}, SwitchRightToLeft)
		return self:constructor(...) or self
	end
	function SwitchRightToLeft:constructor()
	end
	function SwitchRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 200,
			height = 100,
			build = function(mirror)
				return toggle(true, mirror)
			end,
			settle = SETTLE,
			verify = function(host)
				Assert:equal(findDescendant(host, "Thumb").AnchorPoint, Vector2.new(0, 0.5))
				Assert:equal(thumbSide(host), "right", "ltr on sits right")
			end,
		})
	end
	function SwitchRightToLeft:thumbMirrored()
		withMounted(200, 100, withDirection("rtl", toggle(false)), function(mounted)
			Assert:equal(thumbSide(mounted.host), "right", "off")
			Assert:equal(findDescendant(mounted.host, "Thumb").AnchorPoint, Vector2.new(1, 0.5))
		end)
		withMounted(200, 100, withDirection("rtl", toggle(true)), function(mounted)
			Assert:equal(thumbSide(mounted.host), "left", "on")
		end)
	end
	function SwitchRightToLeft:mirrorOffReverts()
		withMounted(200, 100, withDirection("rtl", toggle(false, false)), function(mounted)
			Assert:equal(thumbSide(mounted.host), "left", "mirror off")
		end)
		withMounted(200, 100, withDirection("rtl", withDirection("ltr", toggle(false))), function(mounted)
			Assert:equal(thumbSide(mounted.host), "left", "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the switch is identical")
	local _descriptor = Test(SwitchRightToLeft, "ltrUnchanged", {
		value = SwitchRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		SwitchRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(SwitchRightToLeft, "ltrUnchanged", {
		value = SwitchRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		SwitchRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(SwitchRightToLeft, "ltrUnchanged", {
		value = SwitchRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		SwitchRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the thumb sits on the right when off and on the left when on")
	local _descriptor_3 = Test(SwitchRightToLeft, "thumbMirrored", {
		value = SwitchRightToLeft.thumbMirrored,
	})
	if _descriptor_3 then
		SwitchRightToLeft.thumbMirrored = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(SwitchRightToLeft, "thumbMirrored", {
		value = SwitchRightToLeft.thumbMirrored,
	})
	if _descriptor_4 then
		SwitchRightToLeft.thumbMirrored = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(SwitchRightToLeft, "thumbMirrored", {
		value = SwitchRightToLeft.thumbMirrored,
	})
	if _descriptor_5 then
		SwitchRightToLeft.thumbMirrored = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("With mirror off, or under a nested ltr provider, an off switch keeps its thumb on the left")
	local _descriptor_6 = Test(SwitchRightToLeft, "mirrorOffReverts", {
		value = SwitchRightToLeft.mirrorOffReverts,
	})
	if _descriptor_6 then
		SwitchRightToLeft.mirrorOffReverts = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(SwitchRightToLeft, "mirrorOffReverts", {
		value = SwitchRightToLeft.mirrorOffReverts,
	})
	if _descriptor_7 then
		SwitchRightToLeft.mirrorOffReverts = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(SwitchRightToLeft, "mirrorOffReverts", {
		value = SwitchRightToLeft.mirrorOffReverts,
	})
	if _descriptor_8 then
		SwitchRightToLeft.mirrorOffReverts = _descriptor_8.value
	end
	SwitchRightToLeft = Tag("Studio")(SwitchRightToLeft) or SwitchRightToLeft
end
return SwitchRightToLeft
