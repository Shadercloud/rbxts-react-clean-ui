-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local DefaultTheme = TS.import(script, script.Parent, "themes", "default.theme").DefaultTheme
local TEXT_VARIANTS = { "display", "title", "heading", "body", "label", "caption" }
local function isRecord(value)
	local _value = value
	return type(_value) == "table"
end
local function deepMerge(base, overrides)
	local _object = {}
	if base then
		for _k, _v in base do
			_object[_k] = _v
		end
	end
	local result = _object
	local overrideRecord = overrides
	for key, overrideValue in pairs(overrideRecord) do
		local baseValue = result[key]
		if isRecord(baseValue) and isRecord(overrideValue) then
			result[key] = deepMerge(baseValue, overrideValue)
		elseif overrideValue ~= nil then
			result[key] = overrideValue
		end
	end
	return result
end
local function resolveTypographyFonts(theme, overrides)
	local overrideTypography = overrides.typography
	if overrideTypography == nil then
		return theme
	end
	local font = overrideTypography.font
	local _object = table.clone(theme.typography)
	setmetatable(_object, nil)
	local typography = _object
	for _, variant in TEXT_VARIANTS do
		local style = overrideTypography[variant]
		local _result = style
		if _result ~= nil then
			_result = _result.fontFace
		end
		if _result ~= nil then
			continue
		end
		local _result_1 = style
		if _result_1 ~= nil then
			_result_1 = _result_1.font
		end
		if _result_1 ~= nil then
			local _object_1 = table.clone(typography[variant])
			setmetatable(_object_1, nil)
			_object_1.fontFace = nil
			typography[variant] = _object_1
		elseif font ~= nil then
			local _result_2
			if typeof(font) == "Font" then
				local _object_1 = table.clone(typography[variant])
				setmetatable(_object_1, nil)
				_object_1.fontFace = font
				_result_2 = _object_1
			else
				local _object_1 = table.clone(typography[variant])
				setmetatable(_object_1, nil)
				_object_1.font = font
				_object_1.fontFace = nil
				_result_2 = _object_1
			end
			typography[variant] = _result_2
		end
	end
	local _object_1 = table.clone(theme)
	setmetatable(_object_1, nil)
	_object_1.typography = typography
	return _object_1
end
local function createTheme(overrides)
	if overrides == nil then
		overrides = {}
	end
	return resolveTypographyFonts(deepMerge(DefaultTheme, overrides), overrides)
end
local function extendTheme(baseTheme, overrides)
	return resolveTypographyFonts(deepMerge(baseTheme, overrides), overrides)
end
return {
	createTheme = createTheme,
	extendTheme = extendTheme,
}
