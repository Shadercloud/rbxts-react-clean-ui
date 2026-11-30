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
local Button = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Button").Button
local DefaultIconSet = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme").DefaultIconSet
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local assertLtrUnchanged = _direction.assertLtrUnchanged
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local function image(name)
	return `rbxassetid://{DefaultIconSet[name]}`
end
local function button(mirror, width)
	return React.createElement("frame", {
		key = "Area",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(300, 60),
	}, React.createElement(Button, {
		name = "Subject",
		text = "Next",
		icon = "arrow-right",
		width = width,
		mirror = mirror,
	}))
end
local function contentRow(host)
	return findDescendant(guiNamed(host, "Subject"), "HStack")
end
local ButtonRightToLeft
do
	ButtonRightToLeft = setmetatable({}, {
		__tostring = function()
			return "ButtonRightToLeft"
		end,
	})
	ButtonRightToLeft.__index = ButtonRightToLeft
	function ButtonRightToLeft.new(...)
		local self = setmetatable({}, ButtonRightToLeft)
		return self:constructor(...) or self
	end
	function ButtonRightToLeft:constructor()
	end
	function ButtonRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 400,
			height = 200,
			build = function(mirror)
				return button(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "ButtonText")
			end,
			verify = function(host)
				local icon = guiNamed(host, "ButtonIcon")
				Assert:equal(icon.LayoutOrder, 1)
				Assert:equal(guiNamed(host, "ButtonText").LayoutOrder, 2)
				Assert:equal(icon.Image, image("arrow-right"))
				Assert:equal(contentRow(host).HorizontalAlignment, Enum.HorizontalAlignment.Left)
			end,
		})
	end
	function ButtonRightToLeft:iconAfterText()
		withMounted(400, 200, withDirection("rtl", button()), function(mounted)
			local icon = guiNamed(mounted.host, "ButtonIcon")
			local text = guiNamed(mounted.host, "ButtonText")
			Assert:equal(icon.LayoutOrder, -1)
			Assert:equal(text.LayoutOrder, -2)
			assertLeftOf(text, icon, "text left of icon")
			Assert:equal(contentRow(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Right)
		end)
	end
	function ButtonRightToLeft:iconSwaps()
		withMounted(400, 200, withDirection("rtl", button()), function(mounted)
			Assert:equal(guiNamed(mounted.host, "ButtonIcon").Image, image("arrow-left"))
		end)
	end
	function ButtonRightToLeft:fillCentred()
		withMounted(400, 200, withDirection("rtl", button(nil, 200)), function(mounted)
			Assert:equal(contentRow(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Center)
		end)
	end
	function ButtonRightToLeft:mirrorOffReverts()
		withMounted(400, 200, withDirection("rtl", button(false)), function(mounted)
			local icon = guiNamed(mounted.host, "ButtonIcon")
			assertLeftOf(icon, guiNamed(mounted.host, "ButtonText"), "icon first")
			Assert:equal(icon.Image, image("arrow-right"))
			Assert:equal(contentRow(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Left)
		end)
	end
	function ButtonRightToLeft:nestedLtrRestores()
		withMounted(400, 200, withDirection("rtl", withDirection("ltr", button())), function(mounted)
			local icon = guiNamed(mounted.host, "ButtonIcon")
			assertLeftOf(icon, guiNamed(mounted.host, "ButtonText"), "icon first")
			Assert:equal(icon.Image, image("arrow-right"))
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the button is identical")
	local _descriptor = Test(ButtonRightToLeft, "ltrUnchanged", {
		value = ButtonRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		ButtonRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(ButtonRightToLeft, "ltrUnchanged", {
		value = ButtonRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		ButtonRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(ButtonRightToLeft, "ltrUnchanged", {
		value = ButtonRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		ButtonRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the text reads first on the left and the icon follows on the right")
	local _descriptor_3 = Test(ButtonRightToLeft, "iconAfterText", {
		value = ButtonRightToLeft.iconAfterText,
	})
	if _descriptor_3 then
		ButtonRightToLeft.iconAfterText = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(ButtonRightToLeft, "iconAfterText", {
		value = ButtonRightToLeft.iconAfterText,
	})
	if _descriptor_4 then
		ButtonRightToLeft.iconAfterText = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(ButtonRightToLeft, "iconAfterText", {
		value = ButtonRightToLeft.iconAfterText,
	})
	if _descriptor_5 then
		ButtonRightToLeft.iconAfterText = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl a directional icon is drawn as its partner, so arrow-right shows arrow-left")
	local _descriptor_6 = Test(ButtonRightToLeft, "iconSwaps", {
		value = ButtonRightToLeft.iconSwaps,
	})
	if _descriptor_6 then
		ButtonRightToLeft.iconSwaps = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(ButtonRightToLeft, "iconSwaps", {
		value = ButtonRightToLeft.iconSwaps,
	})
	if _descriptor_7 then
		ButtonRightToLeft.iconSwaps = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(ButtonRightToLeft, "iconSwaps", {
		value = ButtonRightToLeft.iconSwaps,
	})
	if _descriptor_8 then
		ButtonRightToLeft.iconSwaps = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("Under rtl a button with a width keeps its content centred")
	local _descriptor_9 = Test(ButtonRightToLeft, "fillCentred", {
		value = ButtonRightToLeft.fillCentred,
	})
	if _descriptor_9 then
		ButtonRightToLeft.fillCentred = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(ButtonRightToLeft, "fillCentred", {
		value = ButtonRightToLeft.fillCentred,
	})
	if _descriptor_10 then
		ButtonRightToLeft.fillCentred = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(ButtonRightToLeft, "fillCentred", {
		value = ButtonRightToLeft.fillCentred,
	})
	if _descriptor_11 then
		ButtonRightToLeft.fillCentred = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("With mirror off under rtl the icon leads, keeps its own image and the row is not right-aligned")
	local _descriptor_12 = Test(ButtonRightToLeft, "mirrorOffReverts", {
		value = ButtonRightToLeft.mirrorOffReverts,
	})
	if _descriptor_12 then
		ButtonRightToLeft.mirrorOffReverts = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(ButtonRightToLeft, "mirrorOffReverts", {
		value = ButtonRightToLeft.mirrorOffReverts,
	})
	if _descriptor_13 then
		ButtonRightToLeft.mirrorOffReverts = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(ButtonRightToLeft, "mirrorOffReverts", {
		value = ButtonRightToLeft.mirrorOffReverts,
	})
	if _descriptor_14 then
		ButtonRightToLeft.mirrorOffReverts = _descriptor_14.value
	end
	local _decorator_10 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_11 = DisplayName("A nested ltr provider inside an rtl root restores the icon-first order and image")
	local _descriptor_15 = Test(ButtonRightToLeft, "nestedLtrRestores", {
		value = ButtonRightToLeft.nestedLtrRestores,
	})
	if _descriptor_15 then
		ButtonRightToLeft.nestedLtrRestores = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_11(ButtonRightToLeft, "nestedLtrRestores", {
		value = ButtonRightToLeft.nestedLtrRestores,
	})
	if _descriptor_16 then
		ButtonRightToLeft.nestedLtrRestores = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_10(ButtonRightToLeft, "nestedLtrRestores", {
		value = ButtonRightToLeft.nestedLtrRestores,
	})
	if _descriptor_17 then
		ButtonRightToLeft.nestedLtrRestores = _descriptor_17.value
	end
	ButtonRightToLeft = Tag("Studio")(ButtonRightToLeft) or ButtonRightToLeft
end
return ButtonRightToLeft
