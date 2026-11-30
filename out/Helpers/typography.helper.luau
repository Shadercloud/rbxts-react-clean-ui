-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local ScaleSizes = TS.import(script, script.Parent.Parent, "Interfaces").ScaleSizes
local TypographyHelper
do
	TypographyHelper = setmetatable({}, {
		__tostring = function()
			return "TypographyHelper"
		end,
	})
	TypographyHelper.__index = TypographyHelper
	function TypographyHelper.new(...)
		local self = setmetatable({}, TypographyHelper)
		return self:constructor(...) or self
	end
	function TypographyHelper:constructor()
	end
	function TypographyHelper:getTypography(theme, scale, component)
		local resolvedScale = scale or theme.default.scale
		local _object = table.clone(theme.typography[theme.typeScaleMap[resolvedScale]])
		setmetatable(_object, nil)
		local typography = _object
		if component == nil then
			return typography
		end
		local componentTypography = if self:isScaledTypographyStyle(component) then self:getClosestTypography(component, resolvedScale) else component
		if componentTypography ~= nil then
			local _object_1 = table.clone(typography)
			setmetatable(_object_1, nil)
			for _k, _v in componentTypography do
				_object_1[_k] = _v
			end
			typography = _object_1
			if componentTypography.font ~= nil and componentTypography.fontFace == nil then
				typography.fontFace = nil
			end
		end
		return typography
	end
	function TypographyHelper:getClosestTypography(typography, scale)
		local _scale = scale
		local scaleIndex = (table.find(ScaleSizes, _scale) or 0) - 1
		do
			local index = scaleIndex
			local _shouldIncrement = false
			while true do
				if _shouldIncrement then
					index -= 1
				else
					_shouldIncrement = true
				end
				if not (index >= 0) then
					break
				end
				local value = typography[ScaleSizes[index + 1]]
				if value ~= nil then
					return value
				end
			end
		end
		do
			local index = scaleIndex + 1
			local _shouldIncrement = false
			while true do
				if _shouldIncrement then
					index += 1
				else
					_shouldIncrement = true
				end
				if not (index < #ScaleSizes) then
					break
				end
				local value = typography[ScaleSizes[index + 1]]
				if value ~= nil then
					return value
				end
			end
		end
		return nil
	end
	function TypographyHelper:isScaledTypographyStyle(value)
		for _, key in ScaleSizes do
			if value[key] ~= nil then
				return true
			end
		end
		return false
	end
	function TypographyHelper:toTextSize(size)
		local digits = string.match(size.Name, "^Size(%d+)$")
		return if digits ~= nil then tonumber(digits) else nil
	end
	function TypographyHelper:toFontFace(font, weight, style)
		local _font = font
		if typeof(_font) == "Font" then
			return Font.new(font.Family, weight or font.Weight, style or font.Style)
		end
		local resolvedWeight = weight or Enum.FontWeight.Regular
		local resolvedStyle = style or Enum.FontStyle.Normal
		local success, family = pcall(function()
			return Font.fromEnum(font).Family
		end)
		if success and type(family) == "string" and family ~= "" then
			return Font.new(family, resolvedWeight, resolvedStyle)
		end
		return Font.fromName(font.Name, resolvedWeight, resolvedStyle)
	end
end
return {
	TypographyHelper = TypographyHelper,
}
