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
local Accordion = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Accordion").Accordion
local DefaultIconSet = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme").DefaultIconSet
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local assertLtrUnchanged = _direction.assertLtrUnchanged
local assertOrderedLeftToRight = _direction.assertOrderedLeftToRight
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local WIDTH = 500
local HEIGHT = 400
local function accordion(mirror, open)
	if open == nil then
		open = "one"
	end
	return React.createElement(Accordion, {
		defaultValue = open,
		animationDuration = 0,
		mirror = mirror,
	}, React.createElement(Accordion.Item, {
		value = "one",
	}, React.createElement(Accordion.Header, {
		text = "Section one",
		icon = "star",
	}), React.createElement(Accordion.Content, {
		text = "Content for section one.",
	})), React.createElement(Accordion.Item, {
		value = "two",
	}, React.createElement(Accordion.Header, {
		text = "Section two",
	}), React.createElement(Accordion.Content, {
		text = "Content for section two.",
	})))
end
local function headerParts(host)
	local header = guiNamed(host, "AccordionHeaderButton-one")
	return {
		icon = findDescendant(header, "AccordionHeaderIcon"),
		text = findDescendant(header, "AccordionHeaderTextContainer"),
		chevron = findDescendant(header, "AccordionChevronContainer"),
		chevronIcon = findDescendant(header, "AccordionChevronIcon"),
	}
end
local AccordionRightToLeft
do
	AccordionRightToLeft = setmetatable({}, {
		__tostring = function()
			return "AccordionRightToLeft"
		end,
	})
	AccordionRightToLeft.__index = AccordionRightToLeft
	function AccordionRightToLeft.new(...)
		local self = setmetatable({}, AccordionRightToLeft)
		return self:constructor(...) or self
	end
	function AccordionRightToLeft:constructor()
	end
	function AccordionRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = WIDTH,
			height = HEIGHT,
			build = function(mirror)
				return accordion(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "AccordionContentText")
			end,
			verify = function(host)
				local parts = headerParts(host)
				assertOrderedLeftToRight({ parts.icon, parts.text, parts.chevron }, "ltr header row")
				Assert:equal(parts.icon.LayoutOrder, 0)
				Assert:equal(parts.text.LayoutOrder, 0)
				Assert:equal(parts.chevron.LayoutOrder, 0)
			end,
		})
	end
	function AccordionRightToLeft:headerReversed()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", accordion()), function(mounted)
			local parts = headerParts(mounted.host)
			assertLeftOf(parts.text, parts.icon, "text left of icon")
			assertLeftOf(parts.chevron, parts.text, "chevron left of text")
			Assert:equal(parts.icon.LayoutOrder, 0)
			Assert:equal(parts.text.LayoutOrder, -1)
			Assert:equal(parts.chevron.LayoutOrder, -2)
		end)
	end
	function AccordionRightToLeft:chevronUnchanged()
		local ltrRotation = 0
		withMounted(WIDTH, HEIGHT, accordion(), function(mounted)
			guiNamed(mounted.host, "AccordionContentText")
			ltrRotation = headerParts(mounted.host).chevronIcon.Rotation
		end)
		withMounted(WIDTH, HEIGHT, withDirection("rtl", accordion()), function(mounted)
			guiNamed(mounted.host, "AccordionContentText")
			local chevron = headerParts(mounted.host).chevronIcon
			Assert:equal(chevron.Image, `rbxassetid://{DefaultIconSet["chevron-down"]}`)
			Assert:equal(chevron.Rotation, ltrRotation)
		end)
	end
	function AccordionRightToLeft:mirrorOffReverts()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", accordion(false)), function(mounted)
			local parts = headerParts(mounted.host)
			assertOrderedLeftToRight({ parts.icon, parts.text, parts.chevron }, "mirror off")
		end)
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", accordion())), function(mounted)
			local parts = headerParts(mounted.host)
			assertOrderedLeftToRight({ parts.icon, parts.text, parts.chevron }, "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the accordion is identical")
	local _descriptor = Test(AccordionRightToLeft, "ltrUnchanged", {
		value = AccordionRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		AccordionRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(AccordionRightToLeft, "ltrUnchanged", {
		value = AccordionRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		AccordionRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(AccordionRightToLeft, "ltrUnchanged", {
		value = AccordionRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		AccordionRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the header icon is on the right, then the text, and the chevron moves to the left edge")
	local _descriptor_3 = Test(AccordionRightToLeft, "headerReversed", {
		value = AccordionRightToLeft.headerReversed,
	})
	if _descriptor_3 then
		AccordionRightToLeft.headerReversed = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(AccordionRightToLeft, "headerReversed", {
		value = AccordionRightToLeft.headerReversed,
	})
	if _descriptor_4 then
		AccordionRightToLeft.headerReversed = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(AccordionRightToLeft, "headerReversed", {
		value = AccordionRightToLeft.headerReversed,
	})
	if _descriptor_5 then
		AccordionRightToLeft.headerReversed = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl the chevron keeps chevron-down and the same open rotation as ltr")
	local _descriptor_6 = Test(AccordionRightToLeft, "chevronUnchanged", {
		value = AccordionRightToLeft.chevronUnchanged,
	})
	if _descriptor_6 then
		AccordionRightToLeft.chevronUnchanged = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(AccordionRightToLeft, "chevronUnchanged", {
		value = AccordionRightToLeft.chevronUnchanged,
	})
	if _descriptor_7 then
		AccordionRightToLeft.chevronUnchanged = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(AccordionRightToLeft, "chevronUnchanged", {
		value = AccordionRightToLeft.chevronUnchanged,
	})
	if _descriptor_8 then
		AccordionRightToLeft.chevronUnchanged = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("With mirror off, or under a nested ltr provider, the chevron stays on the right")
	local _descriptor_9 = Test(AccordionRightToLeft, "mirrorOffReverts", {
		value = AccordionRightToLeft.mirrorOffReverts,
	})
	if _descriptor_9 then
		AccordionRightToLeft.mirrorOffReverts = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(AccordionRightToLeft, "mirrorOffReverts", {
		value = AccordionRightToLeft.mirrorOffReverts,
	})
	if _descriptor_10 then
		AccordionRightToLeft.mirrorOffReverts = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(AccordionRightToLeft, "mirrorOffReverts", {
		value = AccordionRightToLeft.mirrorOffReverts,
	})
	if _descriptor_11 then
		AccordionRightToLeft.mirrorOffReverts = _descriptor_11.value
	end
	AccordionRightToLeft = Tag("Studio")(AccordionRightToLeft) or AccordionRightToLeft
end
return AccordionRightToLeft
