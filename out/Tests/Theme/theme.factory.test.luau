-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local _lunit = TS.import(script, TS.getModule(script, "@rbxts", "lunit").out)
local Test = _lunit.Test
local Assert = _lunit.Assert
local Tag = _lunit.Tag
local DisplayName = _lunit.DisplayName
local _Theme = TS.import(script, script.Parent.Parent.Parent, "Theme")
local DefaultTheme = _Theme.DefaultTheme
local createTheme = _Theme.createTheme
local extendTheme = _Theme.extendTheme
local VARIANTS = { "display", "title", "heading", "body", "label", "caption" }
local FACE_FAMILY = "rbxasset://fonts/families/Merriweather.json"
local OTHER_FAMILY = "rbxasset://fonts/families/Balthazar.json"
local function face()
	return Font.new(FACE_FAMILY)
end
local function assertAllFace(theme, family, label)
	for _, variant in VARIANTS do
		local _result = theme.typography[variant].fontFace
		if _result ~= nil then
			_result = _result.Family
		end
		Assert:equal(_result, family, `{label}: {variant}.fontFace`)
	end
end
local function assertAllEnum(theme, font, label)
	for _, variant in VARIANTS do
		Assert:equal(theme.typography[variant].font, font, `{label}: {variant}.font`)
		Assert:undefined(theme.typography[variant].fontFace, `{label}: expected {variant}.fontFace to be cleared`)
	end
end
local ThemeFontResolution
do
	ThemeFontResolution = setmetatable({}, {
		__tostring = function()
			return "ThemeFontResolution"
		end,
	})
	ThemeFontResolution.__index = ThemeFontResolution
	function ThemeFontResolution.new(...)
		local self = setmetatable({}, ThemeFontResolution)
		return self:constructor(...) or self
	end
	function ThemeFontResolution:constructor()
	end
	function ThemeFontResolution:createEnum()
		assertAllEnum(createTheme({
			typography = {
				font = Enum.Font.Arcade,
			},
		}), Enum.Font.Arcade, "createTheme")
	end
	function ThemeFontResolution:enumClearsFace()
		local base = extendTheme(DefaultTheme, {
			typography = {
				font = face(),
			},
		})
		assertAllEnum(extendTheme(base, {
			typography = {
				font = Enum.Font.Arcade,
			},
		}), Enum.Font.Arcade, "extendTheme")
	end
	function ThemeFontResolution:faceKeepsEnum()
		local theme = extendTheme(DefaultTheme, {
			typography = {
				font = face(),
			},
		})
		assertAllFace(theme, FACE_FAMILY, "Font override")
		for _, variant in VARIANTS do
			Assert:equal(theme.typography[variant].font, DefaultTheme.typography[variant].font, `{variant}.font`)
		end
	end
	function ThemeFontResolution:styleOwnWins()
		local theme = extendTheme(DefaultTheme, {
			typography = {
				font = face(),
				heading = {
					font = Enum.Font.Arcade,
				},
				caption = {
					fontFace = Font.new(OTHER_FAMILY),
				},
			},
		})
		Assert:equal(theme.typography.heading.font, Enum.Font.Arcade)
		Assert:undefined(theme.typography.heading.fontFace, "Expected heading's own enum font to leave no fontFace")
		local _result = theme.typography.caption.fontFace
		if _result ~= nil then
			_result = _result.Family
		end
		Assert:equal(_result, OTHER_FAMILY)
		local _result_1 = theme.typography.body.fontFace
		if _result_1 ~= nil then
			_result_1 = _result_1.Family
		end
		Assert:equal(_result_1, FACE_FAMILY)
	end
	function ThemeFontResolution:laterExtendKeeps()
		local base = extendTheme(DefaultTheme, {
			typography = {
				font = face(),
			},
		})
		assertAllFace(extendTheme(base, {
			spacing = {
				md = 14,
			},
		}), FACE_FAMILY, "no typography")
		assertAllFace(extendTheme(base, {
			typography = {
				body = {
					size = Enum.FontSize.Size24,
				},
			},
		}), FACE_FAMILY, "typography without font")
	end
	function ThemeFontResolution:bodyFontClears()
		local base = extendTheme(DefaultTheme, {
			typography = {
				font = face(),
			},
		})
		local theme = extendTheme(base, {
			typography = {
				body = {
					font = Enum.Font.Arcade,
				},
			},
		})
		Assert:equal(theme.typography.body.font, Enum.Font.Arcade)
		Assert:undefined(theme.typography.body.fontFace, "Expected body.fontFace to be cleared")
		local _result = theme.typography.title.fontFace
		if _result ~= nil then
			_result = _result.Family
		end
		Assert:equal(_result, FACE_FAMILY)
	end
	local _decorator = DisplayName("createTheme with an Enum.Font sets every style's font and leaves no fontFace")
	local _descriptor = Test(ThemeFontResolution, "createEnum", {
		value = ThemeFontResolution.createEnum,
	})
	if _descriptor then
		ThemeFontResolution.createEnum = _descriptor.value
	end
	local _descriptor_1 = _decorator(ThemeFontResolution, "createEnum", {
		value = ThemeFontResolution.createEnum,
	})
	if _descriptor_1 then
		ThemeFontResolution.createEnum = _descriptor_1.value
	end
	local _decorator_1 = DisplayName("extendTheme with an Enum.Font clears a fontFace inherited from the base theme")
	local _descriptor_2 = Test(ThemeFontResolution, "enumClearsFace", {
		value = ThemeFontResolution.enumClearsFace,
	})
	if _descriptor_2 then
		ThemeFontResolution.enumClearsFace = _descriptor_2.value
	end
	local _descriptor_3 = _decorator_1(ThemeFontResolution, "enumClearsFace", {
		value = ThemeFontResolution.enumClearsFace,
	})
	if _descriptor_3 then
		ThemeFontResolution.enumClearsFace = _descriptor_3.value
	end
	local _decorator_2 = DisplayName("A Font sets every style's fontFace and keeps the base theme's enum font for measurement")
	local _descriptor_4 = Test(ThemeFontResolution, "faceKeepsEnum", {
		value = ThemeFontResolution.faceKeepsEnum,
	})
	if _descriptor_4 then
		ThemeFontResolution.faceKeepsEnum = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(ThemeFontResolution, "faceKeepsEnum", {
		value = ThemeFontResolution.faceKeepsEnum,
	})
	if _descriptor_5 then
		ThemeFontResolution.faceKeepsEnum = _descriptor_5.value
	end
	local _decorator_3 = DisplayName("A style's own font or fontFace in the same overrides wins over the theme-wide font")
	local _descriptor_6 = Test(ThemeFontResolution, "styleOwnWins", {
		value = ThemeFontResolution.styleOwnWins,
	})
	if _descriptor_6 then
		ThemeFontResolution.styleOwnWins = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_3(ThemeFontResolution, "styleOwnWins", {
		value = ThemeFontResolution.styleOwnWins,
	})
	if _descriptor_7 then
		ThemeFontResolution.styleOwnWins = _descriptor_7.value
	end
	local _decorator_4 = DisplayName("A later extendTheme that sets no theme-wide font keeps the resolved fontFace on every style")
	local _descriptor_8 = Test(ThemeFontResolution, "laterExtendKeeps", {
		value = ThemeFontResolution.laterExtendKeeps,
	})
	if _descriptor_8 then
		ThemeFontResolution.laterExtendKeeps = _descriptor_8.value
	end
	local _descriptor_9 = _decorator_4(ThemeFontResolution, "laterExtendKeeps", {
		value = ThemeFontResolution.laterExtendKeeps,
	})
	if _descriptor_9 then
		ThemeFontResolution.laterExtendKeeps = _descriptor_9.value
	end
	local _decorator_5 = DisplayName("Overriding body.font alone clears body's inherited fontFace and leaves the other styles alone")
	local _descriptor_10 = Test(ThemeFontResolution, "bodyFontClears", {
		value = ThemeFontResolution.bodyFontClears,
	})
	if _descriptor_10 then
		ThemeFontResolution.bodyFontClears = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_5(ThemeFontResolution, "bodyFontClears", {
		value = ThemeFontResolution.bodyFontClears,
	})
	if _descriptor_11 then
		ThemeFontResolution.bodyFontClears = _descriptor_11.value
	end
	ThemeFontResolution = Tag("Studio")(ThemeFontResolution) or ThemeFontResolution
end
return ThemeFontResolution
