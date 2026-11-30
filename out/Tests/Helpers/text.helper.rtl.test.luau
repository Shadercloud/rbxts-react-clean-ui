-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local _lunit = TS.import(script, TS.getModule(script, "@rbxts", "lunit").out)
local Test = _lunit.Test
local Assert = _lunit.Assert
local Decorators = _lunit.Decorators
local Tag = _lunit.Tag
local DisplayName = _lunit.DisplayName
local TextHelper = TS.import(script, script.Parent.Parent.Parent, "Helpers", "text.helper").TextHelper
local _binding = Decorators
local Each = _binding.Each
local ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}"
local HEBREW = "\u{5E9}\u{5DC}\u{5D5}\u{5DD}"
local SYRIAC = "\u{710}\u{712}"
local THAANA = "\u{780}\u{781}"
local NKO = "\u{7CA}\u{7CB}"
local ADLAM = "\u{1E900}\u{1E901}"
local ARABIC_PRESENTATION_A = "\u{FB50}"
local ARABIC_PRESENTATION_B = "\u{FEFB}"
local HEBREW_PRESENTATION = "\u{FB2A}"
local ARABIC_INDIC_DIGITS = "\u{660}\u{661}\u{662}\u{669}"
local EXTENDED_ARABIC_INDIC_DIGITS = "\u{6F0}\u{6F1}\u{6F9}"
local DEVANAGARI = "\u{928}\u{92E}\u{938}\u{94D}\u{924}\u{947}"
local CYRILLIC = "\u{41F}\u{440}\u{438}\u{432}\u{435}\u{442}"
local CJK = "\u{65E5}\u{672C}\u{8A9E}"
local RLM = "\u{200F}"
local RLE = "\u{202B}"
local RLI = "\u{2067}"
local BOM = "\u{FEFF}"
local INVALID_BYTE = string.char(0xff)
local TextHelperRightToLeft
do
	TextHelperRightToLeft = setmetatable({}, {
		__tostring = function()
			return "TextHelperRightToLeft"
		end,
	})
	TextHelperRightToLeft.__index = TextHelperRightToLeft
	function TextHelperRightToLeft.new(...)
		local self = setmetatable({}, TextHelperRightToLeft)
		return self:constructor(...) or self
	end
	function TextHelperRightToLeft:constructor()
	end
	function TextHelperRightToLeft:rtlScripts(text)
		Assert["true"](Assert, TextHelper:hasRightToLeftText(text), `Expected right-to-left for {text}`)
	end
	function TextHelperRightToLeft:presentationForms(text)
		Assert["true"](Assert, TextHelper:hasRightToLeftText(text), `Expected right-to-left for {text}`)
	end
	function TextHelperRightToLeft:mixedLines(text)
		Assert["true"](Assert, TextHelper:hasRightToLeftText(text), `Expected right-to-left for {text}`)
	end
	function TextHelperRightToLeft:ltrScripts(text)
		Assert["false"](Assert, TextHelper:hasRightToLeftText(text), `Expected no right-to-left letter in {text}`)
	end
	function TextHelperRightToLeft:digitsOnly(text)
		Assert["false"](Assert, TextHelper:hasRightToLeftText(text), `Expected digits alone not to be right-to-left`)
	end
	function TextHelperRightToLeft:controlsIgnored(text)
		Assert["false"](Assert, TextHelper:hasRightToLeftText(text), "Expected control characters alone not to be right-to-left")
	end
	function TextHelperRightToLeft:emptyString()
		Assert["false"](Assert, TextHelper:hasRightToLeftText(""))
	end
	function TextHelperRightToLeft:invalidUtf8()
		Assert["false"](Assert, TextHelper:hasRightToLeftText(`{ARABIC}{INVALID_BYTE}`))
		Assert["false"](Assert, TextHelper:hasRightToLeftText(INVALID_BYTE))
	end
	function TextHelperRightToLeft:rangeBoundaries(codepoint, expected)
		local text = `a{utf8.char(codepoint)}b`
		Assert:equal(TextHelper:hasRightToLeftText(text), expected, `U+{string.format("%04X", codepoint)} should {if expected then "" else "not "}be right-to-left`)
	end
	function TextHelperRightToLeft:ltrDirectionUnset(text)
		Assert:undefined(TextHelper:getTextDirection(text, "ltr"))
	end
	local _decorator = Each({ { ARABIC }, { HEBREW }, { SYRIAC }, { THAANA }, { NKO }, { ADLAM } })
	local _decorator_1 = DisplayName("Arabic, Hebrew and the other right-to-left scripts count as right-to-left text")
	local _descriptor = Test(TextHelperRightToLeft, "rtlScripts", {
		value = TextHelperRightToLeft.rtlScripts,
	})
	if _descriptor then
		TextHelperRightToLeft.rtlScripts = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(TextHelperRightToLeft, "rtlScripts", {
		value = TextHelperRightToLeft.rtlScripts,
	})
	if _descriptor_1 then
		TextHelperRightToLeft.rtlScripts = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(TextHelperRightToLeft, "rtlScripts", {
		value = TextHelperRightToLeft.rtlScripts,
	})
	if _descriptor_2 then
		TextHelperRightToLeft.rtlScripts = _descriptor_2.value
	end
	local _decorator_2 = Each({ { ARABIC_PRESENTATION_A }, { ARABIC_PRESENTATION_B }, { HEBREW_PRESENTATION } })
	local _decorator_3 = DisplayName("Arabic and Hebrew presentation forms count as right-to-left letters")
	local _descriptor_3 = Test(TextHelperRightToLeft, "presentationForms", {
		value = TextHelperRightToLeft.presentationForms,
	})
	if _descriptor_3 then
		TextHelperRightToLeft.presentationForms = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(TextHelperRightToLeft, "presentationForms", {
		value = TextHelperRightToLeft.presentationForms,
	})
	if _descriptor_4 then
		TextHelperRightToLeft.presentationForms = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(TextHelperRightToLeft, "presentationForms", {
		value = TextHelperRightToLeft.presentationForms,
	})
	if _descriptor_5 then
		TextHelperRightToLeft.presentationForms = _descriptor_5.value
	end
	local _decorator_4 = Each({ { `Hello {ARABIC}` }, { `{ARABIC} Hello` }, { `Player1 {HEBREW} 42` }, { `{ARABIC_INDIC_DIGITS} {ARABIC}` } })
	local _decorator_5 = DisplayName("A line mixing Latin or digits with one right-to-left word is right-to-left wherever the word sits")
	local _descriptor_6 = Test(TextHelperRightToLeft, "mixedLines", {
		value = TextHelperRightToLeft.mixedLines,
	})
	if _descriptor_6 then
		TextHelperRightToLeft.mixedLines = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(TextHelperRightToLeft, "mixedLines", {
		value = TextHelperRightToLeft.mixedLines,
	})
	if _descriptor_7 then
		TextHelperRightToLeft.mixedLines = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(TextHelperRightToLeft, "mixedLines", {
		value = TextHelperRightToLeft.mixedLines,
	})
	if _descriptor_8 then
		TextHelperRightToLeft.mixedLines = _descriptor_8.value
	end
	local _decorator_6 = Each({ { "Hello World" }, { "Score: 1,250 (x2)" }, { "caf\u{E9} na\u{EF}ve" }, { CYRILLIC }, { DEVANAGARI }, { CJK } })
	local _decorator_7 = DisplayName("Latin, accented Latin and left-to-right scripts are not right-to-left text")
	local _descriptor_9 = Test(TextHelperRightToLeft, "ltrScripts", {
		value = TextHelperRightToLeft.ltrScripts,
	})
	if _descriptor_9 then
		TextHelperRightToLeft.ltrScripts = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(TextHelperRightToLeft, "ltrScripts", {
		value = TextHelperRightToLeft.ltrScripts,
	})
	if _descriptor_10 then
		TextHelperRightToLeft.ltrScripts = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(TextHelperRightToLeft, "ltrScripts", {
		value = TextHelperRightToLeft.ltrScripts,
	})
	if _descriptor_11 then
		TextHelperRightToLeft.ltrScripts = _descriptor_11.value
	end
	local _decorator_8 = Each({ { ARABIC_INDIC_DIGITS }, { EXTENDED_ARABIC_INDIC_DIGITS }, { `{ARABIC_INDIC_DIGITS} 12` } })
	local _decorator_9 = DisplayName("A label of Arabic-Indic digits alone is not right-to-left")
	local _descriptor_12 = Test(TextHelperRightToLeft, "digitsOnly", {
		value = TextHelperRightToLeft.digitsOnly,
	})
	if _descriptor_12 then
		TextHelperRightToLeft.digitsOnly = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(TextHelperRightToLeft, "digitsOnly", {
		value = TextHelperRightToLeft.digitsOnly,
	})
	if _descriptor_13 then
		TextHelperRightToLeft.digitsOnly = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(TextHelperRightToLeft, "digitsOnly", {
		value = TextHelperRightToLeft.digitsOnly,
	})
	if _descriptor_14 then
		TextHelperRightToLeft.digitsOnly = _descriptor_14.value
	end
	local _decorator_10 = Each({ { RLM }, { RLE }, { RLI }, { BOM }, { `abc{RLM}def` } })
	local _decorator_11 = DisplayName("Bidi control characters and the byte order mark on their own are not counted as letters")
	local _descriptor_15 = Test(TextHelperRightToLeft, "controlsIgnored", {
		value = TextHelperRightToLeft.controlsIgnored,
	})
	if _descriptor_15 then
		TextHelperRightToLeft.controlsIgnored = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_11(TextHelperRightToLeft, "controlsIgnored", {
		value = TextHelperRightToLeft.controlsIgnored,
	})
	if _descriptor_16 then
		TextHelperRightToLeft.controlsIgnored = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_10(TextHelperRightToLeft, "controlsIgnored", {
		value = TextHelperRightToLeft.controlsIgnored,
	})
	if _descriptor_17 then
		TextHelperRightToLeft.controlsIgnored = _descriptor_17.value
	end
	local _decorator_12 = DisplayName("An empty string has no right-to-left text")
	local _descriptor_18 = Test(TextHelperRightToLeft, "emptyString", {
		value = TextHelperRightToLeft.emptyString,
	})
	if _descriptor_18 then
		TextHelperRightToLeft.emptyString = _descriptor_18.value
	end
	local _descriptor_19 = _decorator_12(TextHelperRightToLeft, "emptyString", {
		value = TextHelperRightToLeft.emptyString,
	})
	if _descriptor_19 then
		TextHelperRightToLeft.emptyString = _descriptor_19.value
	end
	local _decorator_13 = DisplayName("Invalid UTF-8 is never right-to-left, even when it also holds an Arabic letter")
	local _descriptor_20 = Test(TextHelperRightToLeft, "invalidUtf8", {
		value = TextHelperRightToLeft.invalidUtf8,
	})
	if _descriptor_20 then
		TextHelperRightToLeft.invalidUtf8 = _descriptor_20.value
	end
	local _descriptor_21 = _decorator_13(TextHelperRightToLeft, "invalidUtf8", {
		value = TextHelperRightToLeft.invalidUtf8,
	})
	if _descriptor_21 then
		TextHelperRightToLeft.invalidUtf8 = _descriptor_21.value
	end
	local _decorator_14 = Each({ { 0x058f, false }, { 0x0590, true }, { 0x065f, true }, { 0x0660, false }, { 0x0669, false }, { 0x066a, true }, { 0x06ef, true }, { 0x06f0, false }, { 0x06f9, false }, { 0x06fa, true }, { 0x08ff, true }, { 0x0900, false }, { 0xfb1c, false }, { 0xfb1d, true }, { 0xfdff, true }, { 0xfe00, false }, { 0xfe6f, false }, { 0xfe70, true }, { 0xfefe, true }, { 0xfeff, false }, { 0x107ff, false }, { 0x10800, true }, { 0x10fff, true }, { 0x11000, false }, { 0x1e7ff, false }, { 0x1e800, true }, { 0x1eeff, true }, { 0x1ef00, false } })
	local _decorator_15 = DisplayName("Code points just inside and just outside each documented right-to-left range are classified correctly")
	local _descriptor_22 = Test(TextHelperRightToLeft, "rangeBoundaries", {
		value = TextHelperRightToLeft.rangeBoundaries,
	})
	if _descriptor_22 then
		TextHelperRightToLeft.rangeBoundaries = _descriptor_22.value
	end
	local _descriptor_23 = _decorator_15(TextHelperRightToLeft, "rangeBoundaries", {
		value = TextHelperRightToLeft.rangeBoundaries,
	})
	if _descriptor_23 then
		TextHelperRightToLeft.rangeBoundaries = _descriptor_23.value
	end
	local _descriptor_24 = _decorator_14(TextHelperRightToLeft, "rangeBoundaries", {
		value = TextHelperRightToLeft.rangeBoundaries,
	})
	if _descriptor_24 then
		TextHelperRightToLeft.rangeBoundaries = _descriptor_24.value
	end
	local _decorator_16 = Each({ { ARABIC }, { "Hello" }, { "" } })
	local _decorator_17 = DisplayName("Under ltr getTextDirection sets nothing so labels keep the engine default")
	local _descriptor_25 = Test(TextHelperRightToLeft, "ltrDirectionUnset", {
		value = TextHelperRightToLeft.ltrDirectionUnset,
	})
	if _descriptor_25 then
		TextHelperRightToLeft.ltrDirectionUnset = _descriptor_25.value
	end
	local _descriptor_26 = _decorator_17(TextHelperRightToLeft, "ltrDirectionUnset", {
		value = TextHelperRightToLeft.ltrDirectionUnset,
	})
	if _descriptor_26 then
		TextHelperRightToLeft.ltrDirectionUnset = _descriptor_26.value
	end
	local _descriptor_27 = _decorator_16(TextHelperRightToLeft, "ltrDirectionUnset", {
		value = TextHelperRightToLeft.ltrDirectionUnset,
	})
	if _descriptor_27 then
		TextHelperRightToLeft.ltrDirectionUnset = _descriptor_27.value
	end
	TextHelperRightToLeft = Tag("Lune")(TextHelperRightToLeft) or TextHelperRightToLeft
end
return TextHelperRightToLeft
