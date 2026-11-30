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
local Select = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Select").Select
local ColorHelper = TS.import(script, script.Parent.Parent.Parent.Parent, "Helpers").ColorHelper
local OverlayProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "overlay.provider").OverlayProvider
local DefaultTheme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme").DefaultTheme
local _fiber = TS.import(script, script.Parent.Parent.Parent, "Helpers", "fiber")
local activateButton = _fiber.activateButton
local fireHostEvent = _fiber.fireHostEvent
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local waitForGuiObject = _layout.waitForGuiObject
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
local CUSTOM_FILL = Color3.fromRGB(13, 99, 177)
local OPTIONS = { "Alpha", "Beta", "Gamma" }
local function intentFill(state)
	return ColorHelper:getIntentColors(DefaultTheme, "primary", state, DefaultTheme.components.select.intents).backgroundColor
end
local function colouredSelect()
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#OPTIONS)
	local _callback = function(text)
		return React.createElement(Select.Option, {
			key = text,
			text = text,
			BackgroundColor3 = CUSTOM_FILL,
		})
	end
	for _k, _v in OPTIONS do
		_newValue[_k] = _callback(_v, _k - 1, OPTIONS)
	end
	-- ▲ ReadonlyArray.map ▲
	return React.createElement(OverlayProvider, nil, React.createElement(Select, {
		selected = 0,
	}, _newValue))
end
local function openOptions(mounted)
	waitForGuiObject(mounted.host, "OverlayProvider")
	local selectRoot = waitForGuiObject(mounted.host, "Select")
	activateButton(mounted, findDescendant(selectRoot, "SelectButton"))
	local dropdown = waitForGuiObject(mounted.host, "SelectDropdown")
	return waitForLayout(function()
		local first = dropdown:FindFirstChild("Option", true)
		if first == nil or first.Parent == nil then
			return nil
		end
		local options = {}
		for _, child in first.Parent:GetChildren() do
			if child:IsA("ImageButton") and child.Name == "Option" then
				table.insert(options, child)
			end
		end
		return if #options == #OPTIONS then options else nil
	end, `Timed out waiting for {#OPTIONS} Option buttons in the dropdown`)
end
local function optionWithText(options, text)
	for _, option in options do
		local label = option:FindFirstChild("OptionText", true)
		if label ~= nil and label.Text == text then
			return option
		end
	end
	return Assert:fail(`Expected an Option showing "{text}"`)
end
local SelectOptionColorValidation
do
	SelectOptionColorValidation = setmetatable({}, {
		__tostring = function()
			return "SelectOptionColorValidation"
		end,
	})
	SelectOptionColorValidation.__index = SelectOptionColorValidation
	function SelectOptionColorValidation.new(...)
		local self = setmetatable({}, SelectOptionColorValidation)
		return self:constructor(...) or self
	end
	function SelectOptionColorValidation:constructor()
	end
	function SelectOptionColorValidation:defaultUsesProp()
		withMounted(400, 300, colouredSelect(), function(mounted)
			local option = optionWithText(openOptions(mounted), "Beta")
			Assert:equal(option.BackgroundColor3, CUSTOM_FILL)
		end)
	end
	function SelectOptionColorValidation:hoverKeepsIntent()
		withMounted(400, 300, colouredSelect(), function(mounted)
			local option = optionWithText(openOptions(mounted), "Gamma")
			local hoverFill = intentFill("hover")
			Assert["true"](Assert, hoverFill ~= CUSTOM_FILL, "Expected the theme hover colour to differ from the custom fill")
			fireHostEvent(mounted, option, "MouseEnter", 0, 0)
			waitForLayout(function()
				return if option.BackgroundColor3 == hoverFill then true else nil
			end, `Timed out waiting for the hover colour, got {option.BackgroundColor3}`)
			fireHostEvent(mounted, option, "MouseLeave", 0, 0)
			waitForLayout(function()
				return if option.BackgroundColor3 == CUSTOM_FILL then true else nil
			end, `Timed out waiting for the custom colour after MouseLeave, got {option.BackgroundColor3}`)
		end)
	end
	function SelectOptionColorValidation:selectedKeepsIntent()
		withMounted(400, 300, colouredSelect(), function(mounted)
			local option = optionWithText(openOptions(mounted), "Alpha")
			Assert:equal(option.BackgroundColor3, intentFill("focus"))
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("An unselected, unhovered option shows its own BackgroundColor3")
	local _descriptor = Test(SelectOptionColorValidation, "defaultUsesProp", {
		value = SelectOptionColorValidation.defaultUsesProp,
	})
	if _descriptor then
		SelectOptionColorValidation.defaultUsesProp = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(SelectOptionColorValidation, "defaultUsesProp", {
		value = SelectOptionColorValidation.defaultUsesProp,
	})
	if _descriptor_1 then
		SelectOptionColorValidation.defaultUsesProp = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(SelectOptionColorValidation, "defaultUsesProp", {
		value = SelectOptionColorValidation.defaultUsesProp,
	})
	if _descriptor_2 then
		SelectOptionColorValidation.defaultUsesProp = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Hovering a custom-coloured option switches it to the theme hover colour and leaving restores its own")
	local _descriptor_3 = Test(SelectOptionColorValidation, "hoverKeepsIntent", {
		value = SelectOptionColorValidation.hoverKeepsIntent,
	})
	if _descriptor_3 then
		SelectOptionColorValidation.hoverKeepsIntent = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(SelectOptionColorValidation, "hoverKeepsIntent", {
		value = SelectOptionColorValidation.hoverKeepsIntent,
	})
	if _descriptor_4 then
		SelectOptionColorValidation.hoverKeepsIntent = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(SelectOptionColorValidation, "hoverKeepsIntent", {
		value = SelectOptionColorValidation.hoverKeepsIntent,
	})
	if _descriptor_5 then
		SelectOptionColorValidation.hoverKeepsIntent = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("The selected option keeps the theme focus colour instead of its own BackgroundColor3")
	local _descriptor_6 = Test(SelectOptionColorValidation, "selectedKeepsIntent", {
		value = SelectOptionColorValidation.selectedKeepsIntent,
	})
	if _descriptor_6 then
		SelectOptionColorValidation.selectedKeepsIntent = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(SelectOptionColorValidation, "selectedKeepsIntent", {
		value = SelectOptionColorValidation.selectedKeepsIntent,
	})
	if _descriptor_7 then
		SelectOptionColorValidation.selectedKeepsIntent = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(SelectOptionColorValidation, "selectedKeepsIntent", {
		value = SelectOptionColorValidation.selectedKeepsIntent,
	})
	if _descriptor_8 then
		SelectOptionColorValidation.selectedKeepsIntent = _descriptor_8.value
	end
	SelectOptionColorValidation = Tag("Studio")(SelectOptionColorValidation) or SelectOptionColorValidation
end
return SelectOptionColorValidation
