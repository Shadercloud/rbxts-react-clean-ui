-- Compiled with roblox-ts v3.0.0
local MIRRORED_SIDES = {
	Left = "Right",
	Center = "Center",
	Right = "Left",
}
local MIRRORED_CORNERS = {
	TopLeft = "TopRight",
	TopRight = "TopLeft",
	BottomLeft = "BottomRight",
	BottomRight = "BottomLeft",
}
local DIRECTIONAL_ICON_PAIRS = { { "chevron-left", "chevron-right" }, { "chevron-circle-left", "chevron-circle-right" }, { "angle-left", "angle-right" }, { "angle-double-left", "angle-double-right" }, { "arrow-left", "arrow-right" }, { "arrow-circle-left", "arrow-circle-right" }, { "arrow-circle-o-left", "arrow-circle-o-right" }, { "long-arrow-left", "long-arrow-right" }, { "caret-left", "caret-right" }, { "caret-square-o-left", "caret-square-o-right" }, { "hand-o-left", "hand-o-right" } }
local MIRRORED_ICONS = {}
for _, _binding in DIRECTIONAL_ICON_PAIRS do
	local left = _binding[1]
	local right = _binding[2]
	MIRRORED_ICONS[left] = right
	MIRRORED_ICONS[right] = left
end
local DirectionHelper
do
	DirectionHelper = setmetatable({}, {
		__tostring = function()
			return "DirectionHelper"
		end,
	})
	DirectionHelper.__index = DirectionHelper
	function DirectionHelper.new(...)
		local self = setmetatable({}, DirectionHelper)
		return self:constructor(...) or self
	end
	function DirectionHelper:constructor()
	end
	function DirectionHelper:resolveLayoutDirection(direction, mirror)
		return if direction == "rtl" and mirror ~= false then "rtl" else "ltr"
	end
	function DirectionHelper:flipSide(side, direction)
		return if direction == "rtl" then MIRRORED_SIDES[side] else side
	end
	function DirectionHelper:flipHorizontalAlignment(alignment, direction)
		if direction ~= "rtl" then
			return alignment
		end
		if alignment == Enum.HorizontalAlignment.Left then
			return Enum.HorizontalAlignment.Right
		end
		if alignment == Enum.HorizontalAlignment.Right then
			return Enum.HorizontalAlignment.Left
		end
		return alignment
	end
	function DirectionHelper:flipTextXAlignment(alignment, direction)
		if direction ~= "rtl" then
			return alignment
		end
		if alignment == Enum.TextXAlignment.Left then
			return Enum.TextXAlignment.Right
		end
		if alignment == Enum.TextXAlignment.Right then
			return Enum.TextXAlignment.Left
		end
		return alignment
	end
	function DirectionHelper:flipAnchorX(x, direction)
		return if direction == "rtl" then 1 - x else x
	end
	function DirectionHelper:flipAnchorPoint(anchorPoint, direction)
		return if direction == "rtl" then Vector2.new(1 - anchorPoint.X, anchorPoint.Y) else anchorPoint
	end
	function DirectionHelper:flipPositionX(scale, offset, direction)
		return if direction == "rtl" then { 1 - scale, 0 - offset } else { scale, offset }
	end
	function DirectionHelper:flipPosition(position, direction)
		if direction ~= "rtl" then
			return position
		end
		return UDim2.new(1 - position.X.Scale, 0 - position.X.Offset, position.Y.Scale, position.Y.Offset)
	end
	function DirectionHelper:flipCorner(corner, direction)
		return if direction == "rtl" then MIRRORED_CORNERS[corner] else corner
	end
	function DirectionHelper:flipStartCorner(corner, direction)
		if direction ~= "rtl" then
			return corner
		end
		if corner == Enum.StartCorner.TopLeft then
			return Enum.StartCorner.TopRight
		end
		if corner == Enum.StartCorner.TopRight then
			return Enum.StartCorner.TopLeft
		end
		if corner == Enum.StartCorner.BottomLeft then
			return Enum.StartCorner.BottomRight
		end
		if corner == Enum.StartCorner.BottomRight then
			return Enum.StartCorner.BottomLeft
		end
		return corner
	end
	function DirectionHelper:flipLayoutOrder(order, direction)
		return if direction == "rtl" then 0 - order else order
	end
	function DirectionHelper:flipIcon(name, direction)
		if direction ~= "rtl" then
			return name
		end
		local _name = name
		local _condition = (MIRRORED_ICONS[_name])
		if _condition == nil then
			_condition = name
		end
		return _condition
	end
	function DirectionHelper:flipVerticalScrollBarPosition(position, direction)
		if direction ~= "rtl" then
			return position
		end
		local _exp = position
		local _result = Enum.VerticalScrollBarPosition
		if _result ~= nil then
			_result = _result.Left
		end
		local _result_1
		if _exp == _result then
			local _result_2 = Enum.VerticalScrollBarPosition
			if _result_2 ~= nil then
				_result_2 = _result_2.Right
			end
			_result_1 = _result_2
		else
			local _result_2 = Enum.VerticalScrollBarPosition
			if _result_2 ~= nil then
				_result_2 = _result_2.Left
			end
			_result_1 = _result_2
		end
		return _result_1
	end
end
return {
	DirectionHelper = DirectionHelper,
}
