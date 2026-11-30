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
local Menu = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Navigation", "Menu").Menu
local DefaultIconSet = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme").DefaultIconSet
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local settleFrames = _layout.settleFrames
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local assertLtrUnchanged = _direction.assertLtrUnchanged
local guiNamed = _direction.guiNamed
local inProviders = _direction.inProviders
local withDirection = _direction.withDirection
local function menu(mirror)
	return React.createElement("frame", {
		key = "Area",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(300, 400),
	}, React.createElement(Menu, {
		title = "Main",
		mirror = mirror,
	}, React.createElement(Menu.Item, {
		name = "HomeItem",
		title = "Home",
		icon = "arrow-right",
		mirror = mirror,
	}), React.createElement(Menu.Item, {
		name = "ToolsItem",
		title = "Tools",
		icon = "star",
		mirror = mirror,
	})))
end
local function ready(host)
	guiNamed(host, "MenuTitle")
	guiNamed(host, "HomeItem")
	settleFrames(10)
end
local function itemParts(host)
	local item = guiNamed(host, "HomeItem")
	return {
		item = item,
		icon = findDescendant(item, "ButtonIcon"),
		text = findDescendant(item, "ButtonText"),
	}
end
local MenuRightToLeft
do
	MenuRightToLeft = setmetatable({}, {
		__tostring = function()
			return "MenuRightToLeft"
		end,
	})
	MenuRightToLeft.__index = MenuRightToLeft
	function MenuRightToLeft.new(...)
		local self = setmetatable({}, MenuRightToLeft)
		return self:constructor(...) or self
	end
	function MenuRightToLeft:constructor()
	end
	function MenuRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 400,
			height = 500,
			build = function(mirror)
				return menu(mirror)
			end,
			ready = function(mounted)
				return ready(mounted.host)
			end,
			verify = function(host)
				Assert:equal(guiNamed(host, "MenuToggleButton").LayoutOrder, 1)
				Assert:equal(guiNamed(host, "MenuTitle").LayoutOrder, 2)
				assertLeftOf(guiNamed(host, "MenuToggleButton"), guiNamed(host, "MenuTitle"), "ltr toggle first")
			end,
		})
	end
	function MenuRightToLeft:headerMirrored()
		withMounted(400, 500, inProviders(menu(), "rtl"), function(mounted)
			ready(mounted.host)
			local toggle = guiNamed(mounted.host, "MenuToggleButton")
			local title = guiNamed(mounted.host, "MenuTitle")
			Assert:equal(toggle.LayoutOrder, -1)
			Assert:equal(title.LayoutOrder, -2)
			assertLeftOf(title, toggle, "title left of toggle")
		end)
	end
	function MenuRightToLeft:itemsMirrored()
		withMounted(400, 500, inProviders(menu(), "rtl"), function(mounted)
			ready(mounted.host)
			local _binding_1 = itemParts(mounted.host)
			local icon = _binding_1.icon
			local text = _binding_1.text
			assertLeftOf(text, icon, "text left of icon")
			Assert:equal(icon.Image, `rbxassetid://{DefaultIconSet["arrow-left"]}`)
		end)
	end
	function MenuRightToLeft:mirrorOffReverts()
		withMounted(400, 500, inProviders(menu(false), "rtl"), function(mounted)
			ready(mounted.host)
			local _binding_1 = itemParts(mounted.host)
			local icon = _binding_1.icon
			local text = _binding_1.text
			assertLeftOf(guiNamed(mounted.host, "MenuToggleButton"), guiNamed(mounted.host, "MenuTitle"), "mirror off header")
			assertLeftOf(icon, text, "mirror off item")
		end)
		withMounted(400, 500, inProviders(withDirection("ltr", menu()), "rtl"), function(mounted)
			ready(mounted.host)
			assertLeftOf(guiNamed(mounted.host, "MenuToggleButton"), guiNamed(mounted.host, "MenuTitle"), "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the menu is identical")
	local _descriptor = Test(MenuRightToLeft, "ltrUnchanged", {
		value = MenuRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		MenuRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(MenuRightToLeft, "ltrUnchanged", {
		value = MenuRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		MenuRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(MenuRightToLeft, "ltrUnchanged", {
		value = MenuRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		MenuRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the bars toggle is at the right of the header with the title to its left")
	local _descriptor_3 = Test(MenuRightToLeft, "headerMirrored", {
		value = MenuRightToLeft.headerMirrored,
	})
	if _descriptor_3 then
		MenuRightToLeft.headerMirrored = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(MenuRightToLeft, "headerMirrored", {
		value = MenuRightToLeft.headerMirrored,
	})
	if _descriptor_4 then
		MenuRightToLeft.headerMirrored = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(MenuRightToLeft, "headerMirrored", {
		value = MenuRightToLeft.headerMirrored,
	})
	if _descriptor_5 then
		MenuRightToLeft.headerMirrored = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl each item shows its icon after the text and a directional icon points the other way")
	local _descriptor_6 = Test(MenuRightToLeft, "itemsMirrored", {
		value = MenuRightToLeft.itemsMirrored,
	})
	if _descriptor_6 then
		MenuRightToLeft.itemsMirrored = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(MenuRightToLeft, "itemsMirrored", {
		value = MenuRightToLeft.itemsMirrored,
	})
	if _descriptor_7 then
		MenuRightToLeft.itemsMirrored = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(MenuRightToLeft, "itemsMirrored", {
		value = MenuRightToLeft.itemsMirrored,
	})
	if _descriptor_8 then
		MenuRightToLeft.itemsMirrored = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("With mirror off, or under a nested ltr provider, the toggle and item icons lead")
	local _descriptor_9 = Test(MenuRightToLeft, "mirrorOffReverts", {
		value = MenuRightToLeft.mirrorOffReverts,
	})
	if _descriptor_9 then
		MenuRightToLeft.mirrorOffReverts = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(MenuRightToLeft, "mirrorOffReverts", {
		value = MenuRightToLeft.mirrorOffReverts,
	})
	if _descriptor_10 then
		MenuRightToLeft.mirrorOffReverts = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(MenuRightToLeft, "mirrorOffReverts", {
		value = MenuRightToLeft.mirrorOffReverts,
	})
	if _descriptor_11 then
		MenuRightToLeft.mirrorOffReverts = _descriptor_11.value
	end
	MenuRightToLeft = Tag("Studio")(MenuRightToLeft) or MenuRightToLeft
end
return MenuRightToLeft
