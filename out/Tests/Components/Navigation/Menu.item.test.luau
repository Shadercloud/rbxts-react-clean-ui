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
local ColorHelper = TS.import(script, script.Parent.Parent.Parent.Parent, "Helpers").ColorHelper
local RegistryProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "registry.provider").RegistryProvider
local DefaultTheme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme").DefaultTheme
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local waitForGuiObject = _layout.waitForGuiObject
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
local LONG_TITLE = "Delete every saved game"
local function menuWith(items)
	return React.createElement(RegistryProvider, nil, React.createElement(Menu, {
		title = "Main",
	}, items))
end
local function intentFill(intent, state)
	return ColorHelper:getIntentColors(DefaultTheme, intent, state, DefaultTheme.components.button.intents).backgroundColor
end
local function itemTitled(menu, title)
	for _, descendant in menu:GetDescendants() do
		if not descendant:IsA("ImageButton") then
			continue
		end
		local label = descendant:FindFirstChild("ButtonText", true)
		if label ~= nil and label.Text == title and label:FindFirstAncestorWhichIsA("ImageButton") == descendant then
			return descendant
		end
	end
	return nil
end
local function waitForItem(menu, title)
	return waitForLayout(function()
		local item = itemTitled(menu, title)
		return if item ~= nil and item.AbsoluteSize.X > 0 then item else nil
	end, `Timed out waiting for a laid-out Menu.Item titled "{title}"`)
end
local function waitForSameWidth(items, label)
	local _exp = function()
		local width = items[1].AbsoluteSize.X
		-- ▼ ReadonlyArray.every ▼
		local _result = true
		local _callback = function(item)
			return math.abs(item.AbsoluteSize.X - width) <= 1
		end
		for _k, _v in items do
			if not _callback(_v, _k - 1, items) then
				_result = false
				break
			end
		end
		-- ▲ ReadonlyArray.every ▲
		return if _result then true else nil
	end
	local _exp_1 = label
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#items)
	local _callback = function(item)
		return item.AbsoluteSize.X
	end
	for _k, _v in items do
		_newValue[_k] = _callback(_v, _k - 1, items)
	end
	-- ▲ ReadonlyArray.map ▲
	waitForLayout(_exp, `{_exp_1}: timed out waiting for the grouped items to share one width ({table.concat(_newValue, ", ")})`)
end
local MenuItemPropsValidation
do
	MenuItemPropsValidation = setmetatable({}, {
		__tostring = function()
			return "MenuItemPropsValidation"
		end,
	})
	MenuItemPropsValidation.__index = MenuItemPropsValidation
	function MenuItemPropsValidation.new(...)
		local self = setmetatable({}, MenuItemPropsValidation)
		return self:constructor(...) or self
	end
	function MenuItemPropsValidation:constructor()
	end
	function MenuItemPropsValidation:dangerIntent()
		withMounted(400, 400, menuWith({ React.createElement(Menu.Item, {
			key = "Danger",
			title = "Delete",
			intent = "danger",
		}) }), function(mounted)
			local item = waitForItem(waitForGuiObject(mounted.host, "Menu"), "Delete")
			local danger = intentFill("danger", "default")
			Assert["true"](Assert, danger ~= intentFill("primary", "default"), "Expected the danger fill to differ from primary")
			Assert:equal(item.BackgroundColor3, danger)
		end)
	end
	function MenuItemPropsValidation:disabledItem()
		withMounted(400, 400, menuWith({ React.createElement(Menu.Item, {
			key = "Off",
			title = "Locked",
			disabled = true,
		}) }), function(mounted)
			local item = waitForItem(waitForGuiObject(mounted.host, "Menu"), "Locked")
			Assert["false"](Assert, item.Active, "Expected a disabled Menu.Item to be inactive")
			Assert:equal(item.BackgroundColor3, intentFill("primary", "disabled"))
		end)
	end
	function MenuItemPropsValidation:plainGrouped()
		withMounted(400, 400, menuWith({ React.createElement(Menu.Item, {
			key = "Long",
			title = LONG_TITLE,
		}), React.createElement(Menu.Item, {
			key = "Short",
			title = "Home",
		}) }), function(mounted)
			local menu = waitForGuiObject(mounted.host, "Menu")
			local long = waitForItem(menu, LONG_TITLE)
			local short = waitForItem(menu, "Home")
			Assert:equal(short.Name, "MenuItem")
			Assert:equal(long.Name, "MenuItem")
			waitForSameWidth({ long, short }, "plain items")
		end)
	end
	function MenuItemPropsValidation:overridesApply()
		withMounted(400, 400, menuWith({ React.createElement(Menu.Item, {
			key = "Long",
			title = LONG_TITLE,
		}), React.createElement(Menu.Item, {
			key = "Named",
			title = "Named",
			name = "CustomItem",
		}), React.createElement(Menu.Item, {
			key = "Solo",
			title = "Solo",
			group = false,
		}) }), function(mounted)
			local menu = waitForGuiObject(mounted.host, "Menu")
			local long = waitForItem(menu, LONG_TITLE)
			local named = waitForItem(menu, "Named")
			local solo = waitForItem(menu, "Solo")
			Assert:equal(named.Name, "CustomItem")
			waitForSameWidth({ long, named }, "named grouped item")
			Assert["true"](Assert, solo.AbsoluteSize.X < long.AbsoluteSize.X - 1, `Expected the group=\{false\} item ({solo.AbsoluteSize.X}px) to stay narrower than the grouped width ({long.AbsoluteSize.X}px)`)
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("intent=danger reaches the item's ImageButton as the danger fill")
	local _descriptor = Test(MenuItemPropsValidation, "dangerIntent", {
		value = MenuItemPropsValidation.dangerIntent,
	})
	if _descriptor then
		MenuItemPropsValidation.dangerIntent = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(MenuItemPropsValidation, "dangerIntent", {
		value = MenuItemPropsValidation.dangerIntent,
	})
	if _descriptor_1 then
		MenuItemPropsValidation.dangerIntent = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(MenuItemPropsValidation, "dangerIntent", {
		value = MenuItemPropsValidation.dangerIntent,
	})
	if _descriptor_2 then
		MenuItemPropsValidation.dangerIntent = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("disabled reaches the item's ImageButton as Active=false with the disabled fill")
	local _descriptor_3 = Test(MenuItemPropsValidation, "disabledItem", {
		value = MenuItemPropsValidation.disabledItem,
	})
	if _descriptor_3 then
		MenuItemPropsValidation.disabledItem = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(MenuItemPropsValidation, "disabledItem", {
		value = MenuItemPropsValidation.disabledItem,
	})
	if _descriptor_4 then
		MenuItemPropsValidation.disabledItem = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(MenuItemPropsValidation, "disabledItem", {
		value = MenuItemPropsValidation.disabledItem,
	})
	if _descriptor_5 then
		MenuItemPropsValidation.disabledItem = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("A plain item is still named MenuItem and shares the group width with a longer item")
	local _descriptor_6 = Test(MenuItemPropsValidation, "plainGrouped", {
		value = MenuItemPropsValidation.plainGrouped,
	})
	if _descriptor_6 then
		MenuItemPropsValidation.plainGrouped = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(MenuItemPropsValidation, "plainGrouped", {
		value = MenuItemPropsValidation.plainGrouped,
	})
	if _descriptor_7 then
		MenuItemPropsValidation.plainGrouped = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(MenuItemPropsValidation, "plainGrouped", {
		value = MenuItemPropsValidation.plainGrouped,
	})
	if _descriptor_8 then
		MenuItemPropsValidation.plainGrouped = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("name renames the item's ImageButton and group={false} keeps it at its own content width")
	local _descriptor_9 = Test(MenuItemPropsValidation, "overridesApply", {
		value = MenuItemPropsValidation.overridesApply,
	})
	if _descriptor_9 then
		MenuItemPropsValidation.overridesApply = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(MenuItemPropsValidation, "overridesApply", {
		value = MenuItemPropsValidation.overridesApply,
	})
	if _descriptor_10 then
		MenuItemPropsValidation.overridesApply = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(MenuItemPropsValidation, "overridesApply", {
		value = MenuItemPropsValidation.overridesApply,
	})
	if _descriptor_11 then
		MenuItemPropsValidation.overridesApply = _descriptor_11.value
	end
	MenuItemPropsValidation = Tag("Studio")(MenuItemPropsValidation) or MenuItemPropsValidation
end
return MenuItemPropsValidation
