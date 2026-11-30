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
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local waitForGuiObject = _layout.waitForGuiObject
local withMounted = _layout.withMounted
local activateButton = TS.import(script, script.Parent.Parent.Parent, "Helpers", "fiber").activateButton
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local assertLtrUnchanged = _direction.assertLtrUnchanged
local guiNamed = _direction.guiNamed
local inProviders = _direction.inProviders
local withDirection = _direction.withDirection
local function selectFixture(mirror)
	return React.createElement("frame", {
		key = "Area",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(300, 60),
	}, React.createElement(Select, {
		selected = 0,
		mirror = mirror,
	}, React.createElement(Select.Option, {
		text = "Alpha",
	}), React.createElement(Select.Option, {
		text = "Beta",
	})))
end
local function openDropdown(mounted)
	waitForGuiObject(mounted.host, "OverlayProvider")
	activateButton(mounted, waitForGuiObject(mounted.host, "SelectButton"))
	return waitForGuiObject(mounted.host, "SelectDropdown")
end
local function optionTexts(dropdown)
	local found = {}
	for _, descendant in dropdown:GetDescendants() do
		if descendant:IsA("TextLabel") and descendant.Name == "OptionText" then
			table.insert(found, descendant)
		end
	end
	return found
end
local function selectedText(host)
	return guiNamed(host, "SelectedText")
end
local SelectRightToLeft
do
	SelectRightToLeft = setmetatable({}, {
		__tostring = function()
			return "SelectRightToLeft"
		end,
	})
	SelectRightToLeft.__index = SelectRightToLeft
	function SelectRightToLeft.new(...)
		local self = setmetatable({}, SelectRightToLeft)
		return self:constructor(...) or self
	end
	function SelectRightToLeft:constructor()
	end
	function SelectRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 400,
			height = 300,
			build = function(mirror)
				return selectFixture(mirror)
			end,
			ready = function(mounted)
				guiNamed(mounted.host, "SelectCaret")
				openDropdown(mounted)
			end,
			verify = function(host)
				local option = optionTexts(host)[1]
				Assert:equal(selectedText(host).TextXAlignment, Enum.TextXAlignment.Left)
				Assert:equal(guiNamed(host, "SelectCaret").LayoutOrder, 0)
				assertLeftOf(selectedText(host), guiNamed(host, "SelectCaret"), "ltr caret on the right")
				Assert:equal(option.AnchorPoint, Vector2.new(0, 0))
				Assert:equal(option.Position, UDim2.new(0, 0, 0, 0))
			end,
		})
	end
	function SelectRightToLeft:caretOnLeft()
		withMounted(400, 300, inProviders(selectFixture(), "rtl"), function(mounted)
			local caret = guiNamed(mounted.host, "SelectCaret")
			Assert:equal(caret.LayoutOrder, -1)
			assertLeftOf(caret, selectedText(mounted.host), "caret left of text")
			Assert:equal(selectedText(mounted.host).TextXAlignment, Enum.TextXAlignment.Right)
		end)
	end
	function SelectRightToLeft:optionsRight()
		withMounted(400, 300, inProviders(selectFixture(), "rtl"), function(mounted)
			local dropdown = openDropdown(mounted)
			local options = optionTexts(dropdown)
			Assert["true"](Assert, #options >= 2, "Expected both options in the dropdown")
			for _, option in options do
				Assert:equal(option.AnchorPoint, Vector2.new(1, 0))
				Assert:equal(option.Position, UDim2.fromScale(1, 0))
			end
		end)
	end
	function SelectRightToLeft:mirrorOffReverts()
		withMounted(400, 300, inProviders(selectFixture(false), "rtl"), function(mounted)
			assertLeftOf(selectedText(mounted.host), guiNamed(mounted.host, "SelectCaret"), "mirror off")
			Assert:equal(selectedText(mounted.host).TextXAlignment, Enum.TextXAlignment.Left)
		end)
		withMounted(400, 300, inProviders(withDirection("ltr", selectFixture()), "rtl"), function(mounted)
			assertLeftOf(selectedText(mounted.host), guiNamed(mounted.host, "SelectCaret"), "nested ltr")
			local dropdown = openDropdown(mounted)
			Assert:equal(findDescendant(dropdown, "OptionText").AnchorPoint, Vector2.new(0, 0))
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the open select is identical")
	local _descriptor = Test(SelectRightToLeft, "ltrUnchanged", {
		value = SelectRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		SelectRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(SelectRightToLeft, "ltrUnchanged", {
		value = SelectRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		SelectRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(SelectRightToLeft, "ltrUnchanged", {
		value = SelectRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		SelectRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the caret moves to the left of the right-aligned selected text")
	local _descriptor_3 = Test(SelectRightToLeft, "caretOnLeft", {
		value = SelectRightToLeft.caretOnLeft,
	})
	if _descriptor_3 then
		SelectRightToLeft.caretOnLeft = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(SelectRightToLeft, "caretOnLeft", {
		value = SelectRightToLeft.caretOnLeft,
	})
	if _descriptor_4 then
		SelectRightToLeft.caretOnLeft = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(SelectRightToLeft, "caretOnLeft", {
		value = SelectRightToLeft.caretOnLeft,
	})
	if _descriptor_5 then
		SelectRightToLeft.caretOnLeft = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl each option's text is anchored to the dropdown's right edge")
	local _descriptor_6 = Test(SelectRightToLeft, "optionsRight", {
		value = SelectRightToLeft.optionsRight,
	})
	if _descriptor_6 then
		SelectRightToLeft.optionsRight = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(SelectRightToLeft, "optionsRight", {
		value = SelectRightToLeft.optionsRight,
	})
	if _descriptor_7 then
		SelectRightToLeft.optionsRight = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(SelectRightToLeft, "optionsRight", {
		value = SelectRightToLeft.optionsRight,
	})
	if _descriptor_8 then
		SelectRightToLeft.optionsRight = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("With mirror off, or under a nested ltr provider, the caret stays on the right of left-aligned text")
	local _descriptor_9 = Test(SelectRightToLeft, "mirrorOffReverts", {
		value = SelectRightToLeft.mirrorOffReverts,
	})
	if _descriptor_9 then
		SelectRightToLeft.mirrorOffReverts = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(SelectRightToLeft, "mirrorOffReverts", {
		value = SelectRightToLeft.mirrorOffReverts,
	})
	if _descriptor_10 then
		SelectRightToLeft.mirrorOffReverts = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(SelectRightToLeft, "mirrorOffReverts", {
		value = SelectRightToLeft.mirrorOffReverts,
	})
	if _descriptor_11 then
		SelectRightToLeft.mirrorOffReverts = _descriptor_11.value
	end
	SelectRightToLeft = Tag("Studio")(SelectRightToLeft) or SelectRightToLeft
end
return SelectRightToLeft
