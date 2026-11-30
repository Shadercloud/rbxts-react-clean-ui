-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local _lunit = TS.import(script, TS.getModule(script, "@rbxts", "lunit").out)
local Test = _lunit.Test
local Assert = _lunit.Assert
local Tag = _lunit.Tag
local DisplayName = _lunit.DisplayName
local Decorators = _lunit.Decorators
local TypographyHelper = TS.import(script, script.Parent.Parent.Parent, "Helpers", "typography.helper").TypographyHelper
local _Theme = TS.import(script, script.Parent.Parent.Parent, "Theme")
local DefaultTheme = _Theme.DefaultTheme
local extendTheme = _Theme.extendTheme
local _binding = Decorators
local Each = _binding.Each
local FACE_FAMILY = "rbxasset://fonts/families/Merriweather.json"
local OTHER_FAMILY = "rbxasset://fonts/families/Balthazar.json"
local function face()
	return Font.new(FACE_FAMILY, Enum.FontWeight.Bold, Enum.FontStyle.Italic)
end
local function assertFamilyEndsWith(face, suffix, label)
	local _family = face.Family
	local _arg0 = -#suffix
	Assert:equal(string.sub(_family, _arg0), suffix, `{label}: expected Family to end with {suffix}, got {face.Family}`)
end
local TypographyFontFace
do
	TypographyFontFace = setmetatable({}, {
		__tostring = function()
			return "TypographyFontFace"
		end,
	})
	TypographyFontFace.__index = TypographyFontFace
	function TypographyFontFace.new(...)
		local self = setmetatable({}, TypographyFontFace)
		return self:constructor(...) or self
	end
	function TypographyFontFace:constructor()
	end
	function TypographyFontFace:legacyFamily(font, suffix)
		assertFamilyEndsWith(TypographyHelper:toFontFace(font), suffix, font.Name)
	end
	function TypographyFontFace:matchesFromName(font, weight)
		local face = TypographyHelper:toFontFace(font, weight)
		local expected = Font.fromName(font.Name, weight)
		Assert:equal(face.Family, expected.Family, `{font.Name}: Family mismatch`)
		Assert:equal(face.Weight, expected.Weight, `{font.Name}: Weight mismatch`)
	end
	function TypographyFontFace:keepsBold()
		local face = TypographyHelper:toFontFace(Enum.Font.Fantasy, Enum.FontWeight.Bold)
		Assert:equal(face.Weight, Enum.FontWeight.Bold)
	end
	function TypographyFontFace:overridesBakedWeight()
		local face = TypographyHelper:toFontFace(Enum.Font.SourceSansBold, Enum.FontWeight.Regular)
		Assert:equal(face.Weight, Enum.FontWeight.Regular)
	end
	function TypographyFontFace:defaultWeightAndStyle()
		local face = TypographyHelper:toFontFace(Enum.Font.Fantasy)
		Assert:equal(face.Weight, Enum.FontWeight.Regular)
		Assert:equal(face.Style, Enum.FontStyle.Normal)
	end
	function TypographyFontFace:unknownFallsBack()
		local ok, result = pcall(function()
			return TypographyHelper:toFontFace(Enum.Font.Unknown)
		end)
		Assert["true"](Assert, ok, `Expected toFontFace(Unknown) not to throw, got {result}`)
		Assert:equal(typeof(result), "Font", `Expected a Font, got {typeof(result)}`)
	end
	function TypographyFontFace:fontCallerWeight()
		local result = TypographyHelper:toFontFace(face(), Enum.FontWeight.Light, Enum.FontStyle.Normal)
		Assert:equal(result.Family, FACE_FAMILY)
		Assert:equal(result.Weight, Enum.FontWeight.Light)
		Assert:equal(result.Style, Enum.FontStyle.Normal)
	end
	function TypographyFontFace:fontOwnWeight()
		local result = TypographyHelper:toFontFace(face())
		Assert:equal(result.Family, FACE_FAMILY)
		Assert:equal(result.Weight, Enum.FontWeight.Bold)
		Assert:equal(result.Style, Enum.FontStyle.Italic)
	end
	function TypographyFontFace:enumUnchanged()
		local result = TypographyHelper:toFontFace(Enum.Font.Merriweather, Enum.FontWeight.Bold)
		Assert:equal(result.Family, Font.fromEnum(Enum.Font.Merriweather).Family)
		Assert:equal(result.Weight, Enum.FontWeight.Bold)
		Assert:equal(result.Style, Enum.FontStyle.Normal)
	end
	function TypographyFontFace:componentFontClears()
		local theme = extendTheme(DefaultTheme, {
			typography = {
				font = face(),
			},
		})
		local result = TypographyHelper:getTypography(theme, nil, {
			font = Enum.Font.Arcade,
		})
		Assert:equal(result.font, Enum.Font.Arcade)
		Assert:undefined(result.fontFace, "Expected the inherited fontFace to be cleared")
	end
	function TypographyFontFace:componentFaceKept()
		local theme = extendTheme(DefaultTheme, {
			typography = {
				font = face(),
			},
		})
		local other = Font.new(OTHER_FAMILY)
		local result = TypographyHelper:getTypography(theme, nil, {
			font = Enum.Font.Arcade,
			fontFace = other,
		})
		local _result = result.fontFace
		if _result ~= nil then
			_result = _result.Family
		end
		Assert:equal(_result, OTHER_FAMILY)
	end
	function TypographyFontFace:componentWeightKeepsFace()
		local theme = extendTheme(DefaultTheme, {
			typography = {
				font = face(),
			},
		})
		local result = TypographyHelper:getTypography(theme, nil, {
			weight = Enum.FontWeight.Bold,
		})
		local _result = result.fontFace
		if _result ~= nil then
			_result = _result.Family
		end
		Assert:equal(_result, FACE_FAMILY)
	end
	local _decorator = Each({ { Enum.Font.Fantasy, "Balthazar.json" }, { Enum.Font.Garamond, "Guru.json" }, { Enum.Font.Bodoni, "AccanthisADFStd.json" }, { Enum.Font.Antique, "RomanAntique.json" } })
	local _decorator_1 = DisplayName("Legacy enums whose name differs from their family resolve to the real family file")
	local _descriptor = Test(TypographyFontFace, "legacyFamily", {
		value = TypographyFontFace.legacyFamily,
	})
	if _descriptor then
		TypographyFontFace.legacyFamily = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(TypographyFontFace, "legacyFamily", {
		value = TypographyFontFace.legacyFamily,
	})
	if _descriptor_1 then
		TypographyFontFace.legacyFamily = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(TypographyFontFace, "legacyFamily", {
		value = TypographyFontFace.legacyFamily,
	})
	if _descriptor_2 then
		TypographyFontFace.legacyFamily = _descriptor_2.value
	end
	local _decorator_2 = Each({ { Enum.Font.Merriweather, Enum.FontWeight.Regular }, { Enum.Font.Fondamento, Enum.FontWeight.Bold }, { Enum.Font.BuilderSans, Enum.FontWeight.Medium } })
	local _decorator_3 = DisplayName("Enums whose name already matches their family produce the same Family and Weight as Font.fromName")
	local _descriptor_3 = Test(TypographyFontFace, "matchesFromName", {
		value = TypographyFontFace.matchesFromName,
	})
	if _descriptor_3 then
		TypographyFontFace.matchesFromName = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(TypographyFontFace, "matchesFromName", {
		value = TypographyFontFace.matchesFromName,
	})
	if _descriptor_4 then
		TypographyFontFace.matchesFromName = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(TypographyFontFace, "matchesFromName", {
		value = TypographyFontFace.matchesFromName,
	})
	if _descriptor_5 then
		TypographyFontFace.matchesFromName = _descriptor_5.value
	end
	local _decorator_4 = DisplayName("A requested Bold weight is kept on the resolved face")
	local _descriptor_6 = Test(TypographyFontFace, "keepsBold", {
		value = TypographyFontFace.keepsBold,
	})
	if _descriptor_6 then
		TypographyFontFace.keepsBold = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_4(TypographyFontFace, "keepsBold", {
		value = TypographyFontFace.keepsBold,
	})
	if _descriptor_7 then
		TypographyFontFace.keepsBold = _descriptor_7.value
	end
	local _decorator_5 = DisplayName("A requested Regular weight overrides the Bold baked into SourceSansBold")
	local _descriptor_8 = Test(TypographyFontFace, "overridesBakedWeight", {
		value = TypographyFontFace.overridesBakedWeight,
	})
	if _descriptor_8 then
		TypographyFontFace.overridesBakedWeight = _descriptor_8.value
	end
	local _descriptor_9 = _decorator_5(TypographyFontFace, "overridesBakedWeight", {
		value = TypographyFontFace.overridesBakedWeight,
	})
	if _descriptor_9 then
		TypographyFontFace.overridesBakedWeight = _descriptor_9.value
	end
	local _decorator_6 = DisplayName("Omitting weight and style gives a Regular, Normal face")
	local _descriptor_10 = Test(TypographyFontFace, "defaultWeightAndStyle", {
		value = TypographyFontFace.defaultWeightAndStyle,
	})
	if _descriptor_10 then
		TypographyFontFace.defaultWeightAndStyle = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(TypographyFontFace, "defaultWeightAndStyle", {
		value = TypographyFontFace.defaultWeightAndStyle,
	})
	if _descriptor_11 then
		TypographyFontFace.defaultWeightAndStyle = _descriptor_11.value
	end
	local _decorator_7 = DisplayName("Enum.Font.Unknown falls back without throwing and still returns a Font")
	local _descriptor_12 = Test(TypographyFontFace, "unknownFallsBack", {
		value = TypographyFontFace.unknownFallsBack,
	})
	if _descriptor_12 then
		TypographyFontFace.unknownFallsBack = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_7(TypographyFontFace, "unknownFallsBack", {
		value = TypographyFontFace.unknownFallsBack,
	})
	if _descriptor_13 then
		TypographyFontFace.unknownFallsBack = _descriptor_13.value
	end
	local _decorator_8 = DisplayName("A Font keeps its Family and takes the caller's weight and style when both are passed")
	local _descriptor_14 = Test(TypographyFontFace, "fontCallerWeight", {
		value = TypographyFontFace.fontCallerWeight,
	})
	if _descriptor_14 then
		TypographyFontFace.fontCallerWeight = _descriptor_14.value
	end
	local _descriptor_15 = _decorator_8(TypographyFontFace, "fontCallerWeight", {
		value = TypographyFontFace.fontCallerWeight,
	})
	if _descriptor_15 then
		TypographyFontFace.fontCallerWeight = _descriptor_15.value
	end
	local _decorator_9 = DisplayName("A Font with no weight or style passed keeps its own Bold weight and Italic style")
	local _descriptor_16 = Test(TypographyFontFace, "fontOwnWeight", {
		value = TypographyFontFace.fontOwnWeight,
	})
	if _descriptor_16 then
		TypographyFontFace.fontOwnWeight = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_9(TypographyFontFace, "fontOwnWeight", {
		value = TypographyFontFace.fontOwnWeight,
	})
	if _descriptor_17 then
		TypographyFontFace.fontOwnWeight = _descriptor_17.value
	end
	local _decorator_10 = DisplayName("An Enum.Font still resolves to the Font.fromEnum family with the requested weight")
	local _descriptor_18 = Test(TypographyFontFace, "enumUnchanged", {
		value = TypographyFontFace.enumUnchanged,
	})
	if _descriptor_18 then
		TypographyFontFace.enumUnchanged = _descriptor_18.value
	end
	local _descriptor_19 = _decorator_10(TypographyFontFace, "enumUnchanged", {
		value = TypographyFontFace.enumUnchanged,
	})
	if _descriptor_19 then
		TypographyFontFace.enumUnchanged = _descriptor_19.value
	end
	local _decorator_11 = DisplayName("A component typography that sets font without fontFace clears the theme-wide fontFace")
	local _descriptor_20 = Test(TypographyFontFace, "componentFontClears", {
		value = TypographyFontFace.componentFontClears,
	})
	if _descriptor_20 then
		TypographyFontFace.componentFontClears = _descriptor_20.value
	end
	local _descriptor_21 = _decorator_11(TypographyFontFace, "componentFontClears", {
		value = TypographyFontFace.componentFontClears,
	})
	if _descriptor_21 then
		TypographyFontFace.componentFontClears = _descriptor_21.value
	end
	local _decorator_12 = DisplayName("A component typography that sets both font and fontFace keeps its own fontFace")
	local _descriptor_22 = Test(TypographyFontFace, "componentFaceKept", {
		value = TypographyFontFace.componentFaceKept,
	})
	if _descriptor_22 then
		TypographyFontFace.componentFaceKept = _descriptor_22.value
	end
	local _descriptor_23 = _decorator_12(TypographyFontFace, "componentFaceKept", {
		value = TypographyFontFace.componentFaceKept,
	})
	if _descriptor_23 then
		TypographyFontFace.componentFaceKept = _descriptor_23.value
	end
	local _decorator_13 = DisplayName("A component typography without a font keeps the theme-wide fontFace")
	local _descriptor_24 = Test(TypographyFontFace, "componentWeightKeepsFace", {
		value = TypographyFontFace.componentWeightKeepsFace,
	})
	if _descriptor_24 then
		TypographyFontFace.componentWeightKeepsFace = _descriptor_24.value
	end
	local _descriptor_25 = _decorator_13(TypographyFontFace, "componentWeightKeepsFace", {
		value = TypographyFontFace.componentWeightKeepsFace,
	})
	if _descriptor_25 then
		TypographyFontFace.componentWeightKeepsFace = _descriptor_25.value
	end
	TypographyFontFace = Tag("Studio")(TypographyFontFace) or TypographyFontFace
end
return TypographyFontFace
