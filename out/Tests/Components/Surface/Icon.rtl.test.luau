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
local Each = _binding.Each
local Icon = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Surface", "Icon").Icon
local DefaultIconSet = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme").DefaultIconSet
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local waitForDescendant = _layout.waitForDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local withDirection = _direction.withDirection
local function image(name)
	return `rbxassetid://{DefaultIconSet[name]}`
end
local function icons(mirror)
	return React.createElement("frame", {
		key = "Icons",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(300, 100),
	}, React.createElement("uilistlayout", {
		key = "IconsLayout",
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}), React.createElement(Icon, {
		name = "Left",
		icon = "chevron-left",
		mirror = mirror,
		LayoutOrder = 1,
	}), React.createElement(Icon, {
		name = "Rotated",
		icon = "chevron-right",
		Rotation = 90,
		mirror = mirror,
		LayoutOrder = 2,
	}), React.createElement(Icon, {
		name = "Star",
		icon = "star",
		Rotation = 30,
		mirror = mirror,
		LayoutOrder = 3,
	}), React.createElement(Icon, {
		name = "Up",
		icon = "chevron-up",
		mirror = mirror,
		LayoutOrder = 4,
	}))
end
local function single(icon, mirror, rotation)
	return React.createElement(Icon, {
		name = "Subject",
		icon = icon,
		Rotation = rotation,
		mirror = mirror,
	})
end
local function subject(host)
	return waitForDescendant(host, "Subject", function()
		return true
	end)
end
local IconRightToLeft
do
	IconRightToLeft = setmetatable({}, {
		__tostring = function()
			return "IconRightToLeft"
		end,
	})
	IconRightToLeft.__index = IconRightToLeft
	function IconRightToLeft.new(...)
		local self = setmetatable({}, IconRightToLeft)
		return self:constructor(...) or self
	end
	function IconRightToLeft:constructor()
	end
	function IconRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 400,
			height = 200,
			build = function(mirror)
				return icons(mirror)
			end,
			verify = function(host)
				Assert:equal(findDescendant(host, "Left").Image, image("chevron-left"))
				Assert:equal(findDescendant(host, "Rotated").Rotation, 90)
			end,
		})
	end
	function IconRightToLeft:pairSwaps(icon, partner)
		withMounted(200, 100, withDirection("rtl", single(icon)), function(mounted)
			Assert:equal(subject(mounted.host).Image, image(partner))
		end)
	end
	function IconRightToLeft:rotationNegated()
		withMounted(200, 100, withDirection("rtl", single("chevron-right", nil, 90)), function(mounted)
			local icon = subject(mounted.host)
			Assert:equal(icon.Image, image("chevron-left"))
			Assert:equal(icon.Rotation, -90)
		end)
	end
	function IconRightToLeft:unpairedKept()
		withMounted(200, 100, withDirection("rtl", single("star", nil, 30)), function(mounted)
			Assert:equal(subject(mounted.host).Image, image("star"))
			Assert:equal(subject(mounted.host).Rotation, 30)
		end)
		withMounted(200, 100, withDirection("rtl", single("chevron-up")), function(mounted)
			Assert:equal(subject(mounted.host).Image, image("chevron-up"))
		end)
	end
	function IconRightToLeft:mirrorOffReverts()
		withMounted(200, 100, withDirection("rtl", single("chevron-right", false, 90)), function(mounted)
			Assert:equal(subject(mounted.host).Image, image("chevron-right"))
			Assert:equal(subject(mounted.host).Rotation, 90)
		end)
		withMounted(200, 100, withDirection("rtl", withDirection("ltr", single("chevron-left"))), function(mounted)
			Assert:equal(subject(mounted.host).Image, image("chevron-left"))
		end)
	end
	function IconRightToLeft:spinningSwapsOnce()
		withMounted(200, 100, withDirection("rtl", React.createElement(Icon, {
			name = "Subject",
			icon = "arrow-right",
			spinning = true,
		})), function(mounted)
			local wrapper = waitForDescendant(mounted.host, "Subject", function()
				return true
			end)
			local inner = waitForDescendant(wrapper, "Icon", function()
				return true
			end)
			Assert:equal(inner.Image, image("arrow-left"))
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off icons and rotations are identical")
	local _descriptor = Test(IconRightToLeft, "ltrUnchanged", {
		value = IconRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		IconRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(IconRightToLeft, "ltrUnchanged", {
		value = IconRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		IconRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(IconRightToLeft, "ltrUnchanged", {
		value = IconRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		IconRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = Each({ { "chevron-left", "chevron-right" }, { "chevron-right", "chevron-left" }, { "arrow-right", "arrow-left" } })
	local _decorator_4 = DisplayName("Under rtl a directional icon is drawn with its partner's image")
	local _descriptor_3 = Test(IconRightToLeft, "pairSwaps", {
		value = IconRightToLeft.pairSwaps,
	})
	if _descriptor_3 then
		IconRightToLeft.pairSwaps = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_4(IconRightToLeft, "pairSwaps", {
		value = IconRightToLeft.pairSwaps,
	})
	if _descriptor_4 then
		IconRightToLeft.pairSwaps = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_3(IconRightToLeft, "pairSwaps", {
		value = IconRightToLeft.pairSwaps,
	})
	if _descriptor_5 then
		IconRightToLeft.pairSwaps = _descriptor_5.value
	end
	local _descriptor_6 = _decorator_2(IconRightToLeft, "pairSwaps", {
		value = IconRightToLeft.pairSwaps,
	})
	if _descriptor_6 then
		IconRightToLeft.pairSwaps = _descriptor_6.value
	end
	local _decorator_5 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_6 = DisplayName("Under rtl a swapped icon's rotation is negated so it still points the same way vertically")
	local _descriptor_7 = Test(IconRightToLeft, "rotationNegated", {
		value = IconRightToLeft.rotationNegated,
	})
	if _descriptor_7 then
		IconRightToLeft.rotationNegated = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_6(IconRightToLeft, "rotationNegated", {
		value = IconRightToLeft.rotationNegated,
	})
	if _descriptor_8 then
		IconRightToLeft.rotationNegated = _descriptor_8.value
	end
	local _descriptor_9 = _decorator_5(IconRightToLeft, "rotationNegated", {
		value = IconRightToLeft.rotationNegated,
	})
	if _descriptor_9 then
		IconRightToLeft.rotationNegated = _descriptor_9.value
	end
	local _decorator_7 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_8 = DisplayName("Under rtl a non-directional or vertical icon keeps its image and rotation")
	local _descriptor_10 = Test(IconRightToLeft, "unpairedKept", {
		value = IconRightToLeft.unpairedKept,
	})
	if _descriptor_10 then
		IconRightToLeft.unpairedKept = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_8(IconRightToLeft, "unpairedKept", {
		value = IconRightToLeft.unpairedKept,
	})
	if _descriptor_11 then
		IconRightToLeft.unpairedKept = _descriptor_11.value
	end
	local _descriptor_12 = _decorator_7(IconRightToLeft, "unpairedKept", {
		value = IconRightToLeft.unpairedKept,
	})
	if _descriptor_12 then
		IconRightToLeft.unpairedKept = _descriptor_12.value
	end
	local _decorator_9 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_10 = DisplayName("With mirror off, or under a nested ltr provider, a directional icon keeps its own image and rotation")
	local _descriptor_13 = Test(IconRightToLeft, "mirrorOffReverts", {
		value = IconRightToLeft.mirrorOffReverts,
	})
	if _descriptor_13 then
		IconRightToLeft.mirrorOffReverts = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_10(IconRightToLeft, "mirrorOffReverts", {
		value = IconRightToLeft.mirrorOffReverts,
	})
	if _descriptor_14 then
		IconRightToLeft.mirrorOffReverts = _descriptor_14.value
	end
	local _descriptor_15 = _decorator_9(IconRightToLeft, "mirrorOffReverts", {
		value = IconRightToLeft.mirrorOffReverts,
	})
	if _descriptor_15 then
		IconRightToLeft.mirrorOffReverts = _descriptor_15.value
	end
	local _decorator_11 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_12 = DisplayName("Under rtl a spinning directional icon is swapped exactly once")
	local _descriptor_16 = Test(IconRightToLeft, "spinningSwapsOnce", {
		value = IconRightToLeft.spinningSwapsOnce,
	})
	if _descriptor_16 then
		IconRightToLeft.spinningSwapsOnce = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_12(IconRightToLeft, "spinningSwapsOnce", {
		value = IconRightToLeft.spinningSwapsOnce,
	})
	if _descriptor_17 then
		IconRightToLeft.spinningSwapsOnce = _descriptor_17.value
	end
	local _descriptor_18 = _decorator_11(IconRightToLeft, "spinningSwapsOnce", {
		value = IconRightToLeft.spinningSwapsOnce,
	})
	if _descriptor_18 then
		IconRightToLeft.spinningSwapsOnce = _descriptor_18.value
	end
	IconRightToLeft = Tag("Studio")(IconRightToLeft) or IconRightToLeft
end
return IconRightToLeft
