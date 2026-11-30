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
local Modal = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Interaction", "Modal").Modal
local Button = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Button").Button
local FlexItem = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "FlexItem").FlexItem
local HStack = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "HStack").HStack
local Card = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Surface", "Card").Card
local Text = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Typography", "Text").Text
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local assertAlignedLeft = _layout.assertAlignedLeft
local assertAlignedRight = _layout.assertAlignedRight
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local assertLtrUnchanged = _direction.assertLtrUnchanged
local guiNamed = _direction.guiNamed
local inProviders = _direction.inProviders
local withDirection = _direction.withDirection
local WIDTH = 800
local HEIGHT = 600
local function modal(mirror)
	return React.createElement(Modal, {
		open = true,
		width = 360,
		mirror = mirror,
	}, React.createElement(Card.Header, nil, React.createElement(HStack, {
		valign = "Center",
		Wraps = false,
		mirror = mirror,
	}, React.createElement(Text, {
		name = "ModalTitle",
		text = "Settings",
		mirror = mirror,
	}), React.createElement(FlexItem, {
		name = "ModalCloseSlot",
		align = "Right",
		mirror = mirror,
	}, React.createElement(Button, {
		name = "ModalClose",
		icon = "times",
		mirror = mirror,
	})))), React.createElement(Card.Body, nil, React.createElement(Text, {
		name = "ModalBody",
		text = "Body",
		mirror = mirror,
	})))
end
local ModalRightToLeft
do
	ModalRightToLeft = setmetatable({}, {
		__tostring = function()
			return "ModalRightToLeft"
		end,
	})
	ModalRightToLeft.__index = ModalRightToLeft
	function ModalRightToLeft.new(...)
		local self = setmetatable({}, ModalRightToLeft)
		return self:constructor(...) or self
	end
	function ModalRightToLeft:constructor()
	end
	function ModalRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = WIDTH,
			height = HEIGHT,
			build = function(mirror)
				return modal(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "ModalClose")
			end,
			settle = 10,
			verify = function(host)
				assertLeftOf(guiNamed(host, "ModalTitle"), guiNamed(host, "ModalClose"), "ltr title first")
				Assert:equal(guiNamed(host, "ModalTitle").LayoutOrder, 0)
			end,
		})
	end
	function ModalRightToLeft:headerMirrored()
		withMounted(WIDTH, HEIGHT, inProviders(modal(), "rtl"), function(mounted)
			local title = guiNamed(mounted.host, "ModalTitle")
			local close = guiNamed(mounted.host, "ModalClose")
			local header = guiNamed(mounted.host, "CardHeader")
			assertLeftOf(close, title, "close left of title")
			Assert:equal(title.LayoutOrder, 0)
			Assert:equal(guiNamed(mounted.host, "ModalCloseSlot").LayoutOrder, -1)
			assertAlignedRight(title, header, 24, "title near the header's right edge")
			assertAlignedLeft(close, header, 24, "close near the header's left edge")
		end)
	end
	function ModalRightToLeft:mirrorOffReverts()
		withMounted(WIDTH, HEIGHT, inProviders(modal(false), "rtl"), function(mounted)
			assertLeftOf(guiNamed(mounted.host, "ModalTitle"), guiNamed(mounted.host, "ModalClose"), "mirror off")
		end)
		withMounted(WIDTH, HEIGHT, inProviders(withDirection("ltr", modal()), "rtl"), function(mounted)
			assertLeftOf(guiNamed(mounted.host, "ModalTitle"), guiNamed(mounted.host, "ModalClose"), "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the modal header row is identical")
	local _descriptor = Test(ModalRightToLeft, "ltrUnchanged", {
		value = ModalRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		ModalRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(ModalRightToLeft, "ltrUnchanged", {
		value = ModalRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		ModalRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(ModalRightToLeft, "ltrUnchanged", {
		value = ModalRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		ModalRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl a Card.Header HStack row puts the title at the right and the close button at the left")
	local _descriptor_3 = Test(ModalRightToLeft, "headerMirrored", {
		value = ModalRightToLeft.headerMirrored,
	})
	if _descriptor_3 then
		ModalRightToLeft.headerMirrored = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(ModalRightToLeft, "headerMirrored", {
		value = ModalRightToLeft.headerMirrored,
	})
	if _descriptor_4 then
		ModalRightToLeft.headerMirrored = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(ModalRightToLeft, "headerMirrored", {
		value = ModalRightToLeft.headerMirrored,
	})
	if _descriptor_5 then
		ModalRightToLeft.headerMirrored = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("With mirror off, or under a nested ltr provider, the title stays on the left")
	local _descriptor_6 = Test(ModalRightToLeft, "mirrorOffReverts", {
		value = ModalRightToLeft.mirrorOffReverts,
	})
	if _descriptor_6 then
		ModalRightToLeft.mirrorOffReverts = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(ModalRightToLeft, "mirrorOffReverts", {
		value = ModalRightToLeft.mirrorOffReverts,
	})
	if _descriptor_7 then
		ModalRightToLeft.mirrorOffReverts = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(ModalRightToLeft, "mirrorOffReverts", {
		value = ModalRightToLeft.mirrorOffReverts,
	})
	if _descriptor_8 then
		ModalRightToLeft.mirrorOffReverts = _descriptor_8.value
	end
	ModalRightToLeft = Tag("Studio")(ModalRightToLeft) or ModalRightToLeft
end
return ModalRightToLeft
