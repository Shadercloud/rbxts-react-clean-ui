-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local DirectionHelper = TS.import(script, script.Parent.Parent, "Helpers", "direction.helper").DirectionHelper
local TextHelper = TS.import(script, script.Parent.Parent, "Helpers", "text.helper").TextHelper
local DirectionContext = React.createContext("ltr")
local directionValues = {}
local function createDirectionValue(direction, layoutDirection)
	return {
		direction = direction,
		isRtl = direction == "rtl",
		mirrored = layoutDirection == "rtl",
		layoutDirection = layoutDirection,
		flipSide = function(side)
			return DirectionHelper:flipSide(side, layoutDirection)
		end,
		flipHorizontalAlignment = function(alignment)
			return DirectionHelper:flipHorizontalAlignment(alignment, layoutDirection)
		end,
		flipTextXAlignment = function(alignment)
			return DirectionHelper:flipTextXAlignment(alignment, layoutDirection)
		end,
		flipAnchorX = function(x)
			return DirectionHelper:flipAnchorX(x, layoutDirection)
		end,
		flipAnchorPoint = function(anchorPoint)
			return DirectionHelper:flipAnchorPoint(anchorPoint, layoutDirection)
		end,
		flipPositionX = function(scale, offset)
			return DirectionHelper:flipPositionX(scale, offset, layoutDirection)
		end,
		flipPosition = function(position)
			return DirectionHelper:flipPosition(position, layoutDirection)
		end,
		flipCorner = function(corner)
			return DirectionHelper:flipCorner(corner, layoutDirection)
		end,
		flipStartCorner = function(corner)
			return DirectionHelper:flipStartCorner(corner, layoutDirection)
		end,
		flipLayoutOrder = function(order)
			return DirectionHelper:flipLayoutOrder(order, layoutDirection)
		end,
		flipIcon = function(name)
			return DirectionHelper:flipIcon(name, layoutDirection)
		end,
		flipVerticalScrollBarPosition = function(position)
			return DirectionHelper:flipVerticalScrollBarPosition(position, layoutDirection)
		end,
		getTextDirection = function(text)
			return TextHelper:getTextDirection(text, direction)
		end,
	}
end
local function getDirectionValue(direction, mirror)
	local resolved = if direction == "rtl" then "rtl" else "ltr"
	local layoutDirection = DirectionHelper:resolveLayoutDirection(resolved, mirror)
	local key = `{resolved}:{layoutDirection}`
	local existing = directionValues[key]
	if existing ~= nil then
		return existing
	end
	local created = createDirectionValue(resolved, layoutDirection)
	directionValues[key] = created
	return created
end
local function useDirection(mirror)
	local direction = React.useContext(DirectionContext)
	return getDirectionValue(direction, mirror)
end
return {
	getDirectionValue = getDirectionValue,
	useDirection = useDirection,
	DirectionContext = DirectionContext,
}
