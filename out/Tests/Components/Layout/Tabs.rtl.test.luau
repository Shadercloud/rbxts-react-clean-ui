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
local Tabs = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Tabs").Tabs
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local assertAlignedRight = _layout.assertAlignedRight
local findDescendant = _layout.findDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local assertLtrUnchanged = _direction.assertLtrUnchanged
local assertOrderedLeftToRight = _direction.assertOrderedLeftToRight
local assertOrderedRightToLeft = _direction.assertOrderedRightToLeft
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local WIDTH = 600
local HEIGHT = 300
local function tabs(mirror)
	return React.createElement(Tabs, {
		defaultValue = "one",
		mirror = mirror,
	}, React.createElement(Tabs.List, nil, React.createElement(Tabs.Title, {
		value = "one",
		text = "One",
		icon = "star",
	}), React.createElement(Tabs.Title, {
		value = "two",
		text = "Two",
	}), React.createElement(Tabs.Title, {
		value = "three",
		text = "Three",
	})), React.createElement(Tabs.Body, nil, React.createElement(Tabs.Content, {
		value = "one",
	}, React.createElement("frame", {
		key = "OneContent",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(100, 40),
	}))))
end
local function titles(host)
	local _exp = { "one", "two", "three" }
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#_exp)
	local _callback = function(value)
		return guiNamed(host, `TabButton-{value}`)
	end
	for _k, _v in _exp do
		_newValue[_k] = _callback(_v, _k - 1, _exp)
	end
	-- ▲ ReadonlyArray.map ▲
	return _newValue
end
local TabsRightToLeft
do
	TabsRightToLeft = setmetatable({}, {
		__tostring = function()
			return "TabsRightToLeft"
		end,
	})
	TabsRightToLeft.__index = TabsRightToLeft
	function TabsRightToLeft.new(...)
		local self = setmetatable({}, TabsRightToLeft)
		return self:constructor(...) or self
	end
	function TabsRightToLeft:constructor()
	end
	function TabsRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = WIDTH,
			height = HEIGHT,
			build = function(mirror)
				return tabs(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "TabButton-three")
			end,
			verify = function(host)
				local one = guiNamed(host, "TabButton-one")
				assertOrderedLeftToRight(titles(host), "ltr titles")
				Assert:equal(findDescendant(one, "TabTitleIcon").LayoutOrder, 1)
				Assert:equal(findDescendant(one, "TabTitleText").LayoutOrder, 2)
			end,
		})
	end
	function TabsRightToLeft:titlesFromRight()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", tabs()), function(mounted)
			local _binding_1 = titles(mounted.host)
			local one = _binding_1[1]
			local two = _binding_1[2]
			local three = _binding_1[3]
			assertOrderedRightToLeft({ one, two, three }, "rtl titles")
			Assert:equal(one.LayoutOrder, 0)
			Assert:equal(two.LayoutOrder, -1)
			Assert:equal(three.LayoutOrder, -2)
			assertAlignedRight(one, guiNamed(mounted.host, "TabsList"), 16, "titles start at the list's right edge")
		end)
	end
	function TabsRightToLeft:iconAfterText()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", tabs()), function(mounted)
			local one = guiNamed(mounted.host, "TabButton-one")
			local icon = findDescendant(one, "TabTitleIcon")
			local text = findDescendant(one, "TabTitleText")
			Assert:equal(icon.LayoutOrder, -1)
			Assert:equal(text.LayoutOrder, -2)
			assertLeftOf(text, icon, "text left of icon")
		end)
	end
	function TabsRightToLeft:mirrorOffReverts()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", tabs(false)), function(mounted)
			local one = guiNamed(mounted.host, "TabButton-one")
			assertOrderedLeftToRight(titles(mounted.host), "mirror off")
			assertLeftOf(findDescendant(one, "TabTitleIcon"), findDescendant(one, "TabTitleText"), "icon first")
		end)
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", tabs())), function(mounted)
			assertOrderedLeftToRight(titles(mounted.host), "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the tabs are identical")
	local _descriptor = Test(TabsRightToLeft, "ltrUnchanged", {
		value = TabsRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		TabsRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(TabsRightToLeft, "ltrUnchanged", {
		value = TabsRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		TabsRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(TabsRightToLeft, "ltrUnchanged", {
		value = TabsRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		TabsRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the first title is rightmost and the list hugs the right edge")
	local _descriptor_3 = Test(TabsRightToLeft, "titlesFromRight", {
		value = TabsRightToLeft.titlesFromRight,
	})
	if _descriptor_3 then
		TabsRightToLeft.titlesFromRight = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(TabsRightToLeft, "titlesFromRight", {
		value = TabsRightToLeft.titlesFromRight,
	})
	if _descriptor_4 then
		TabsRightToLeft.titlesFromRight = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(TabsRightToLeft, "titlesFromRight", {
		value = TabsRightToLeft.titlesFromRight,
	})
	if _descriptor_5 then
		TabsRightToLeft.titlesFromRight = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl a title's icon comes after its text in reading order, so it sits on the right of the text")
	local _descriptor_6 = Test(TabsRightToLeft, "iconAfterText", {
		value = TabsRightToLeft.iconAfterText,
	})
	if _descriptor_6 then
		TabsRightToLeft.iconAfterText = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(TabsRightToLeft, "iconAfterText", {
		value = TabsRightToLeft.iconAfterText,
	})
	if _descriptor_7 then
		TabsRightToLeft.iconAfterText = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(TabsRightToLeft, "iconAfterText", {
		value = TabsRightToLeft.iconAfterText,
	})
	if _descriptor_8 then
		TabsRightToLeft.iconAfterText = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("With mirror off, or under a nested ltr provider, titles run left to right with the icon before the text")
	local _descriptor_9 = Test(TabsRightToLeft, "mirrorOffReverts", {
		value = TabsRightToLeft.mirrorOffReverts,
	})
	if _descriptor_9 then
		TabsRightToLeft.mirrorOffReverts = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(TabsRightToLeft, "mirrorOffReverts", {
		value = TabsRightToLeft.mirrorOffReverts,
	})
	if _descriptor_10 then
		TabsRightToLeft.mirrorOffReverts = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(TabsRightToLeft, "mirrorOffReverts", {
		value = TabsRightToLeft.mirrorOffReverts,
	})
	if _descriptor_11 then
		TabsRightToLeft.mirrorOffReverts = _descriptor_11.value
	end
	TabsRightToLeft = Tag("Studio")(TabsRightToLeft) or TabsRightToLeft
end
return TabsRightToLeft
