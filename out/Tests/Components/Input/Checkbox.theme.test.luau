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
local Checkbox = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Checkbox").Checkbox
local ThemeProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "theme.provider").ThemeProvider
local _Theme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme")
local DefaultTheme = _Theme.DefaultTheme
local WoodenTheme = _Theme.WoodenTheme
local extendTheme = _Theme.extendTheme
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local waitForGuiObject = _layout.waitForGuiObject
local withMounted = _layout.withMounted
local WOODEN_FILL = Color3.fromHex("#A16B30")
local LAYERED_THEME = extendTheme(DefaultTheme, {
	components = {
		checkbox = {
			backgroundTransparency = 0.5,
		},
		button = {
			backgroundTransparency = 0.75,
		},
	},
})
local BUTTON_ONLY_THEME = extendTheme(DefaultTheme, {
	components = {
		button = {
			backgroundTransparency = 1,
		},
	},
})
local function themedCheckbox(theme, transparency)
	return React.createElement(ThemeProvider, {
		theme = theme,
	}, React.createElement(Checkbox, {
		checked = false,
		BackgroundTransparency = transparency,
	}))
end
local function fixtureFor(source)
	if source == "prop" then
		return themedCheckbox(LAYERED_THEME, 0.25)
	end
	if source == "checkbox" then
		return themedCheckbox(LAYERED_THEME)
	end
	return themedCheckbox(BUTTON_ONLY_THEME)
end
local function strokeOf(box)
	local stroke = box:FindFirstChild("Stroke")
	Assert:notUndefined(stroke, `Expected a Stroke UIStroke directly under {box.Name}`)
	return stroke
end
local CheckboxThemeValidation
do
	CheckboxThemeValidation = setmetatable({}, {
		__tostring = function()
			return "CheckboxThemeValidation"
		end,
	})
	CheckboxThemeValidation.__index = CheckboxThemeValidation
	function CheckboxThemeValidation.new(...)
		local self = setmetatable({}, CheckboxThemeValidation)
		return self:constructor(...) or self
	end
	function CheckboxThemeValidation:constructor()
	end
	function CheckboxThemeValidation:fillPrecedence(source, expected)
		withMounted(200, 200, fixtureFor(source), function(mounted)
			local box = waitForGuiObject(mounted.host, "Checkbox")
			Assert:equal(box.BackgroundTransparency, expected, `{source}: BackgroundTransparency`)
		end)
	end
	function CheckboxThemeValidation:woodenFill()
		withMounted(200, 200, themedCheckbox(WoodenTheme), function(mounted)
			local box = waitForGuiObject(mounted.host, "Checkbox")
			Assert:equal(box.BackgroundTransparency, 0, "fill transparency")
			Assert:equal(box.BackgroundColor3, WOODEN_FILL, "fill colour")
			Assert:equal(strokeOf(box).Thickness, 3, "border thickness")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = Each({ { "prop", 0.25 }, { "checkbox", 0.5 }, { "button", 1 } })
	local _decorator_2 = DisplayName("Fill transparency resolves from the prop, then checkbox.backgroundTransparency, then button.backgroundTransparency")
	local _descriptor = Test(CheckboxThemeValidation, "fillPrecedence", {
		value = CheckboxThemeValidation.fillPrecedence,
	})
	if _descriptor then
		CheckboxThemeValidation.fillPrecedence = _descriptor.value
	end
	local _descriptor_1 = _decorator_2(CheckboxThemeValidation, "fillPrecedence", {
		value = CheckboxThemeValidation.fillPrecedence,
	})
	if _descriptor_1 then
		CheckboxThemeValidation.fillPrecedence = _descriptor_1.value
	end
	local _descriptor_2 = _decorator_1(CheckboxThemeValidation, "fillPrecedence", {
		value = CheckboxThemeValidation.fillPrecedence,
	})
	if _descriptor_2 then
		CheckboxThemeValidation.fillPrecedence = _descriptor_2.value
	end
	local _descriptor_3 = _decorator(CheckboxThemeValidation, "fillPrecedence", {
		value = CheckboxThemeValidation.fillPrecedence,
	})
	if _descriptor_3 then
		CheckboxThemeValidation.fillPrecedence = _descriptor_3.value
	end
	local _decorator_3 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_4 = DisplayName("Under WoodenTheme the box has an opaque #A16B30 fill and a 3px border")
	local _descriptor_4 = Test(CheckboxThemeValidation, "woodenFill", {
		value = CheckboxThemeValidation.woodenFill,
	})
	if _descriptor_4 then
		CheckboxThemeValidation.woodenFill = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_4(CheckboxThemeValidation, "woodenFill", {
		value = CheckboxThemeValidation.woodenFill,
	})
	if _descriptor_5 then
		CheckboxThemeValidation.woodenFill = _descriptor_5.value
	end
	local _descriptor_6 = _decorator_3(CheckboxThemeValidation, "woodenFill", {
		value = CheckboxThemeValidation.woodenFill,
	})
	if _descriptor_6 then
		CheckboxThemeValidation.woodenFill = _descriptor_6.value
	end
	CheckboxThemeValidation = Tag("Studio")(CheckboxThemeValidation) or CheckboxThemeValidation
end
return CheckboxThemeValidation
