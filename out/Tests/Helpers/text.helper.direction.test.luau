-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local _lunit = TS.import(script, TS.getModule(script, "@rbxts", "lunit").out)
local Test = _lunit.Test
local Assert = _lunit.Assert
local Decorators = _lunit.Decorators
local Runtime = _lunit.Runtime
local Tag = _lunit.Tag
local DisplayName = _lunit.DisplayName
local TextHelper = TS.import(script, script.Parent.Parent.Parent, "Helpers", "text.helper").TextHelper
local STUDIO_SKIP_MESSAGE = TS.import(script, script.Parent, "layout").STUDIO_SKIP_MESSAGE
local _binding = Decorators
local Skip = _binding.Skip
local Each = _binding.Each
local ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}"
local HEBREW = "\u{5E9}\u{5DC}\u{5D5}\u{5DD}"
local ARABIC_INDIC_DIGITS = "\u{660}\u{661}\u{662}"
local TextHelperDirection
do
	TextHelperDirection = setmetatable({}, {
		__tostring = function()
			return "TextHelperDirection"
		end,
	})
	TextHelperDirection.__index = TextHelperDirection
	function TextHelperDirection.new(...)
		local self = setmetatable({}, TextHelperDirection)
		return self:constructor(...) or self
	end
	function TextHelperDirection:constructor()
	end
	function TextHelperDirection:rtlLetters(text)
		Assert:equal(TextHelper:getTextDirection(text, "rtl"), Enum.TextDirection.RightToLeft)
	end
	function TextHelperDirection:autoOtherwise(text)
		Assert:equal(TextHelper:getTextDirection(text, "rtl"), Enum.TextDirection.Auto)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = Each({ { ARABIC }, { HEBREW }, { `Ahmed {ARABIC}` }, { `{ARABIC} 3` } })
	local _decorator_2 = DisplayName("Under rtl a line holding any Arabic or Hebrew letter is drawn RightToLeft, even when it opens with a Latin name")
	local _descriptor = Test(TextHelperDirection, "rtlLetters", {
		value = TextHelperDirection.rtlLetters,
	})
	if _descriptor then
		TextHelperDirection.rtlLetters = _descriptor.value
	end
	local _descriptor_1 = _decorator_2(TextHelperDirection, "rtlLetters", {
		value = TextHelperDirection.rtlLetters,
	})
	if _descriptor_1 then
		TextHelperDirection.rtlLetters = _descriptor_1.value
	end
	local _descriptor_2 = _decorator_1(TextHelperDirection, "rtlLetters", {
		value = TextHelperDirection.rtlLetters,
	})
	if _descriptor_2 then
		TextHelperDirection.rtlLetters = _descriptor_2.value
	end
	local _descriptor_3 = _decorator(TextHelperDirection, "rtlLetters", {
		value = TextHelperDirection.rtlLetters,
	})
	if _descriptor_3 then
		TextHelperDirection.rtlLetters = _descriptor_3.value
	end
	local _decorator_3 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_4 = Each({ { "Hello World" }, { ARABIC_INDIC_DIGITS }, { "" } })
	local _decorator_5 = DisplayName("Under rtl a Latin, digits-only or empty line gets an explicit Auto")
	local _descriptor_4 = Test(TextHelperDirection, "autoOtherwise", {
		value = TextHelperDirection.autoOtherwise,
	})
	if _descriptor_4 then
		TextHelperDirection.autoOtherwise = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_5(TextHelperDirection, "autoOtherwise", {
		value = TextHelperDirection.autoOtherwise,
	})
	if _descriptor_5 then
		TextHelperDirection.autoOtherwise = _descriptor_5.value
	end
	local _descriptor_6 = _decorator_4(TextHelperDirection, "autoOtherwise", {
		value = TextHelperDirection.autoOtherwise,
	})
	if _descriptor_6 then
		TextHelperDirection.autoOtherwise = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_3(TextHelperDirection, "autoOtherwise", {
		value = TextHelperDirection.autoOtherwise,
	})
	if _descriptor_7 then
		TextHelperDirection.autoOtherwise = _descriptor_7.value
	end
	TextHelperDirection = Tag("Studio")(TextHelperDirection) or TextHelperDirection
end
return TextHelperDirection
