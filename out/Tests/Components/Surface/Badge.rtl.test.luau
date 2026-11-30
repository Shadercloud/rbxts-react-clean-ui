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
local Badge = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Surface", "Badge").Badge
local DefaultIconSet = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme").DefaultIconSet
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local assertLtrUnchanged = _direction.assertLtrUnchanged
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local function image(name)
	return `rbxassetid://{DefaultIconSet[name]}`
end
local function badge(mirror)
	return React.createElement(Badge, {
		text = "New",
		icon = "arrow-right",
		mirror = mirror,
	})
end
local BadgeRightToLeft
do
	BadgeRightToLeft = setmetatable({}, {
		__tostring = function()
			return "BadgeRightToLeft"
		end,
	})
	BadgeRightToLeft.__index = BadgeRightToLeft
	function BadgeRightToLeft.new(...)
		local self = setmetatable({}, BadgeRightToLeft)
		return self:constructor(...) or self
	end
	function BadgeRightToLeft:constructor()
	end
	function BadgeRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 400,
			height = 200,
			build = function(mirror)
				return badge(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "BadgeText")
			end,
			verify = function(host)
				local icon = guiNamed(host, "BadgeIcon")
				local text = guiNamed(host, "BadgeText")
				Assert:equal(icon.LayoutOrder, 1)
				Assert:equal(text.LayoutOrder, 2)
				Assert:equal(icon.Image, image("arrow-right"))
				assertLeftOf(icon, text, "ltr icon first")
			end,
		})
	end
	function BadgeRightToLeft:reversed()
		withMounted(400, 200, withDirection("rtl", badge()), function(mounted)
			local icon = guiNamed(mounted.host, "BadgeIcon")
			local text = guiNamed(mounted.host, "BadgeText")
			Assert:equal(icon.LayoutOrder, -1)
			Assert:equal(text.LayoutOrder, -2)
			assertLeftOf(text, icon, "text left of icon")
			Assert:equal(icon.Image, image("arrow-left"))
		end)
	end
	function BadgeRightToLeft:mirrorOffReverts()
		withMounted(400, 200, withDirection("rtl", badge(false)), function(mounted)
			local icon = guiNamed(mounted.host, "BadgeIcon")
			assertLeftOf(icon, guiNamed(mounted.host, "BadgeText"), "mirror off")
			Assert:equal(icon.Image, image("arrow-right"))
		end)
		withMounted(400, 200, withDirection("rtl", withDirection("ltr", badge())), function(mounted)
			assertLeftOf(guiNamed(mounted.host, "BadgeIcon"), guiNamed(mounted.host, "BadgeText"), "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the badge is identical")
	local _descriptor = Test(BadgeRightToLeft, "ltrUnchanged", {
		value = BadgeRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		BadgeRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(BadgeRightToLeft, "ltrUnchanged", {
		value = BadgeRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		BadgeRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(BadgeRightToLeft, "ltrUnchanged", {
		value = BadgeRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		BadgeRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the text comes first on the left, the icon follows on the right and points the other way")
	local _descriptor_3 = Test(BadgeRightToLeft, "reversed", {
		value = BadgeRightToLeft.reversed,
	})
	if _descriptor_3 then
		BadgeRightToLeft.reversed = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(BadgeRightToLeft, "reversed", {
		value = BadgeRightToLeft.reversed,
	})
	if _descriptor_4 then
		BadgeRightToLeft.reversed = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(BadgeRightToLeft, "reversed", {
		value = BadgeRightToLeft.reversed,
	})
	if _descriptor_5 then
		BadgeRightToLeft.reversed = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("With mirror off, or under a nested ltr provider, the icon stays first and keeps its image")
	local _descriptor_6 = Test(BadgeRightToLeft, "mirrorOffReverts", {
		value = BadgeRightToLeft.mirrorOffReverts,
	})
	if _descriptor_6 then
		BadgeRightToLeft.mirrorOffReverts = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(BadgeRightToLeft, "mirrorOffReverts", {
		value = BadgeRightToLeft.mirrorOffReverts,
	})
	if _descriptor_7 then
		BadgeRightToLeft.mirrorOffReverts = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(BadgeRightToLeft, "mirrorOffReverts", {
		value = BadgeRightToLeft.mirrorOffReverts,
	})
	if _descriptor_8 then
		BadgeRightToLeft.mirrorOffReverts = _descriptor_8.value
	end
	BadgeRightToLeft = Tag("Studio")(BadgeRightToLeft) or BadgeRightToLeft
end
return BadgeRightToLeft
