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
local Input = TS.import(script, script.Parent.Parent.Parent, "Components", "Input", "Input").Input
local Textarea = TS.import(script, script.Parent.Parent.Parent, "Components", "Input", "Textarea").Textarea
local Text = TS.import(script, script.Parent.Parent.Parent, "Components", "Typography", "Text").Text
local ThemeProvider = TS.import(script, script.Parent.Parent.Parent, "Providers", "theme.provider").ThemeProvider
local _Theme = TS.import(script, script.Parent.Parent.Parent, "Theme")
local DefaultTheme = _Theme.DefaultTheme
local extendTheme = _Theme.extendTheme
local _layout = TS.import(script, script.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local waitForDescendant = _layout.waitForDescendant
local waitForGuiObject = _layout.waitForGuiObject
local withMounted = _layout.withMounted
local FACE_FAMILY = "rbxasset://fonts/families/Merriweather.json"
local function faceTheme(element)
	return React.createElement(ThemeProvider, {
		theme = extendTheme(DefaultTheme, {
			typography = {
				font = Font.new(FACE_FAMILY),
			},
		}),
	}, element)
end
local function assertFamily(label, name)
	Assert:equal(label.FontFace.Family, FACE_FAMILY, `{name}: expected the theme fontFace family, got {label.FontFace.Family}`)
end
local ThemeFontFaceRendering
do
	ThemeFontFaceRendering = setmetatable({}, {
		__tostring = function()
			return "ThemeFontFaceRendering"
		end,
	})
	ThemeFontFaceRendering.__index = ThemeFontFaceRendering
	function ThemeFontFaceRendering.new(...)
		local self = setmetatable({}, ThemeFontFaceRendering)
		return self:constructor(...) or self
	end
	function ThemeFontFaceRendering:constructor()
	end
	function ThemeFontFaceRendering:textUsesFace()
		withMounted(300, 100, faceTheme(React.createElement(Text, {
			text = "Hello",
		})), function(mounted)
			assertFamily(waitForGuiObject(mounted.host, "Text"), "Text")
		end)
	end
	function ThemeFontFaceRendering:inputUsesFace()
		withMounted(300, 100, faceTheme(React.createElement(Input, {
			value = "Hello",
		})), function(mounted)
			local root = waitForGuiObject(mounted.host, "Input")
			assertFamily(waitForDescendant(root, "TextBox", function()
				return true
			end), "Input")
		end)
	end
	function ThemeFontFaceRendering:textareaUsesFace()
		withMounted(300, 200, faceTheme(React.createElement(Textarea, {
			value = "Hello",
		})), function(mounted)
			local root = waitForGuiObject(mounted.host, "Textarea")
			assertFamily(waitForDescendant(root, "TextBox", function(box)
				return box:IsA("TextBox")
			end), "Textarea")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("Text renders the family of a theme-wide fontFace")
	local _descriptor = Test(ThemeFontFaceRendering, "textUsesFace", {
		value = ThemeFontFaceRendering.textUsesFace,
	})
	if _descriptor then
		ThemeFontFaceRendering.textUsesFace = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(ThemeFontFaceRendering, "textUsesFace", {
		value = ThemeFontFaceRendering.textUsesFace,
	})
	if _descriptor_1 then
		ThemeFontFaceRendering.textUsesFace = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(ThemeFontFaceRendering, "textUsesFace", {
		value = ThemeFontFaceRendering.textUsesFace,
	})
	if _descriptor_2 then
		ThemeFontFaceRendering.textUsesFace = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Input's TextBox renders the family of a theme-wide fontFace")
	local _descriptor_3 = Test(ThemeFontFaceRendering, "inputUsesFace", {
		value = ThemeFontFaceRendering.inputUsesFace,
	})
	if _descriptor_3 then
		ThemeFontFaceRendering.inputUsesFace = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(ThemeFontFaceRendering, "inputUsesFace", {
		value = ThemeFontFaceRendering.inputUsesFace,
	})
	if _descriptor_4 then
		ThemeFontFaceRendering.inputUsesFace = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(ThemeFontFaceRendering, "inputUsesFace", {
		value = ThemeFontFaceRendering.inputUsesFace,
	})
	if _descriptor_5 then
		ThemeFontFaceRendering.inputUsesFace = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Textarea's TextBox renders the family of a theme-wide fontFace")
	local _descriptor_6 = Test(ThemeFontFaceRendering, "textareaUsesFace", {
		value = ThemeFontFaceRendering.textareaUsesFace,
	})
	if _descriptor_6 then
		ThemeFontFaceRendering.textareaUsesFace = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(ThemeFontFaceRendering, "textareaUsesFace", {
		value = ThemeFontFaceRendering.textareaUsesFace,
	})
	if _descriptor_7 then
		ThemeFontFaceRendering.textareaUsesFace = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(ThemeFontFaceRendering, "textareaUsesFace", {
		value = ThemeFontFaceRendering.textareaUsesFace,
	})
	if _descriptor_8 then
		ThemeFontFaceRendering.textareaUsesFace = _descriptor_8.value
	end
	ThemeFontFaceRendering = Tag("Studio")(ThemeFontFaceRendering) or ThemeFontFaceRendering
end
return ThemeFontFaceRendering
