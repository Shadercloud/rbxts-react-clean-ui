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
local Textarea = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Textarea").Textarea
local SpacingHelper = TS.import(script, script.Parent.Parent.Parent.Parent, "Helpers", "spacing.helper").SpacingHelper
local DefaultTheme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme").DefaultTheme
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local waitForDescendant = _layout.waitForDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}"
local function textarea(mirror, value)
	if value == nil then
		value = "Hello there"
	end
	return React.createElement("frame", {
		key = "Area",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(300, 200),
	}, React.createElement(Textarea, {
		value = value,
		showCount = true,
		maxLength = 50,
		mirror = mirror,
	}))
end
local function textBox(host)
	return waitForDescendant(guiNamed(host, "Textarea"), "TextBox", function()
		return true
	end)
end
local function counter(host)
	return findDescendant(guiNamed(host, "Textarea"), "Counter")
end
local TextareaRightToLeft
do
	TextareaRightToLeft = setmetatable({}, {
		__tostring = function()
			return "TextareaRightToLeft"
		end,
	})
	TextareaRightToLeft.__index = TextareaRightToLeft
	function TextareaRightToLeft.new(...)
		local self = setmetatable({}, TextareaRightToLeft)
		return self:constructor(...) or self
	end
	function TextareaRightToLeft:constructor()
	end
	function TextareaRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 400,
			height = 300,
			build = function(mirror)
				return textarea(mirror)
			end,
			ready = function(mounted)
				return textBox(mounted.host)
			end,
			settle = 10,
			verify = function(host)
				Assert:equal(textBox(host).TextXAlignment, Enum.TextXAlignment.Left)
				Assert:equal(textBox(host).TextDirection, Enum.TextDirection.Auto)
				Assert:equal(counter(host).TextXAlignment, Enum.TextXAlignment.Right)
			end,
		})
	end
	function TextareaRightToLeft:mirrored()
		local resolved = SpacingHelper:GetResolvedPadding(DefaultTheme, {})
		withMounted(400, 300, withDirection("rtl", textarea()), function(mounted)
			local box = textBox(mounted.host)
			Assert:equal(box.TextXAlignment, Enum.TextXAlignment.Right)
			Assert:equal(box.Position.X.Offset, resolved.right, "text box inset by the right padding")
			Assert:equal(counter(mounted.host).TextXAlignment, Enum.TextXAlignment.Left)
		end)
	end
	function TextareaRightToLeft:textDirection()
		withMounted(400, 300, withDirection("rtl", textarea(nil, ARABIC)), function(mounted)
			Assert:equal(textBox(mounted.host).TextDirection, Enum.TextDirection.RightToLeft)
		end)
		withMounted(400, 300, withDirection("rtl", textarea()), function(mounted)
			Assert:equal(textBox(mounted.host).TextDirection, Enum.TextDirection.Auto)
		end)
	end
	function TextareaRightToLeft:mirrorOffReverts()
		withMounted(400, 300, withDirection("rtl", textarea(false, ARABIC)), function(mounted)
			Assert:equal(textBox(mounted.host).TextXAlignment, Enum.TextXAlignment.Left)
			Assert:equal(textBox(mounted.host).TextDirection, Enum.TextDirection.RightToLeft)
			Assert:equal(counter(mounted.host).TextXAlignment, Enum.TextXAlignment.Right)
		end)
		withMounted(400, 300, withDirection("rtl", withDirection("ltr", textarea(nil, ARABIC))), function(mounted)
			Assert:equal(textBox(mounted.host).TextXAlignment, Enum.TextXAlignment.Left)
			Assert:equal(textBox(mounted.host).TextDirection, Enum.TextDirection.Auto)
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the textarea is identical")
	local _descriptor = Test(TextareaRightToLeft, "ltrUnchanged", {
		value = TextareaRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		TextareaRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(TextareaRightToLeft, "ltrUnchanged", {
		value = TextareaRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		TextareaRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(TextareaRightToLeft, "ltrUnchanged", {
		value = TextareaRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		TextareaRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the text is right-aligned, inset by the right padding, and the counter is left-aligned")
	local _descriptor_3 = Test(TextareaRightToLeft, "mirrored", {
		value = TextareaRightToLeft.mirrored,
	})
	if _descriptor_3 then
		TextareaRightToLeft.mirrored = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(TextareaRightToLeft, "mirrored", {
		value = TextareaRightToLeft.mirrored,
	})
	if _descriptor_4 then
		TextareaRightToLeft.mirrored = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(TextareaRightToLeft, "mirrored", {
		value = TextareaRightToLeft.mirrored,
	})
	if _descriptor_5 then
		TextareaRightToLeft.mirrored = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl Arabic text is drawn RightToLeft and Latin text gets Auto")
	local _descriptor_6 = Test(TextareaRightToLeft, "textDirection", {
		value = TextareaRightToLeft.textDirection,
	})
	if _descriptor_6 then
		TextareaRightToLeft.textDirection = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(TextareaRightToLeft, "textDirection", {
		value = TextareaRightToLeft.textDirection,
	})
	if _descriptor_7 then
		TextareaRightToLeft.textDirection = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(TextareaRightToLeft, "textDirection", {
		value = TextareaRightToLeft.textDirection,
	})
	if _descriptor_8 then
		TextareaRightToLeft.textDirection = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("With mirror off under rtl the text stays left-aligned but Arabic is still RightToLeft")
	local _descriptor_9 = Test(TextareaRightToLeft, "mirrorOffReverts", {
		value = TextareaRightToLeft.mirrorOffReverts,
	})
	if _descriptor_9 then
		TextareaRightToLeft.mirrorOffReverts = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(TextareaRightToLeft, "mirrorOffReverts", {
		value = TextareaRightToLeft.mirrorOffReverts,
	})
	if _descriptor_10 then
		TextareaRightToLeft.mirrorOffReverts = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(TextareaRightToLeft, "mirrorOffReverts", {
		value = TextareaRightToLeft.mirrorOffReverts,
	})
	if _descriptor_11 then
		TextareaRightToLeft.mirrorOffReverts = _descriptor_11.value
	end
	TextareaRightToLeft = Tag("Studio")(TextareaRightToLeft) or TextareaRightToLeft
end
return TextareaRightToLeft
