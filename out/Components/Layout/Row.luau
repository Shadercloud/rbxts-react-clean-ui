-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local Column = TS.import(script, script.Parent, "Column").Column
local _Contexts = TS.import(script, script.Parent.Parent.Parent, "Contexts")
local CleanThemeContext = _Contexts.CleanThemeContext
local RowContext = _Contexts.RowContext
local useUiScale = _Contexts.useUiScale
local useDirection = TS.import(script, script.Parent.Parent.Parent, "Contexts", "direction.context").useDirection
local _ = TS.import(script, script.Parent.Parent.Parent, "Helpers")
local BreakpointHelper = _.BreakpointHelper
local SpacingHelper = _.SpacingHelper
local toDesignPixels = _.toDesignPixels
local useMirroredChildOrder = TS.import(script, script.Parent, "Layout.mirror").useMirroredChildOrder
local Row = React.forwardRef(function(props, ref)
	local theme = React.useContext(CleanThemeContext)
	local uiScale = useUiScale()
	local dir = useDirection(props.mirror)
	local _binding = useMirroredChildOrder(props.children, dir, true)
	local children = _binding[1]
	local layoutRef = _binding[2]
	local screenWidth, setScreenWidth = React.useState(0)
	local width = toDesignPixels(screenWidth, uiScale)
	local breakpoints = props.breakpoints or theme.breakpoints
	local padding = UDim.new(0, SpacingHelper:GetPadding(theme, props.spacing))
	local _attributes = {}
	local _condition = props.name
	if _condition == nil then
		_condition = "Row"
	end
	_attributes.key = _condition
	_attributes.ref = ref
	_attributes.Size = UDim2.fromScale(1, 1)
	_attributes.AutomaticSize = Enum.AutomaticSize.Y
	_attributes.BackgroundTransparency = 1
	_attributes.BorderSizePixel = 0
	_attributes.Change = {
		AbsoluteSize = function(instance)
			local nextWidth = instance.AbsoluteSize.X
			setScreenWidth(function(currentWidth)
				return if currentWidth == nextWidth then currentWidth else nextWidth
			end)
		end,
	}
	local _exp = React.createElement("uilistlayout", {
		key = "RowLayout",
		ref = layoutRef,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = padding,
		Wraps = true,
		HorizontalAlignment = if dir.mirrored then dir.flipHorizontalAlignment(Enum.HorizontalAlignment.Left) else nil,
	})
	local _attributes_1 = {}
	local _object = {
		width = width,
	}
	local _left = "children"
	local _exp_1 = React.Children.toArray(props.children)
	-- ▼ ReadonlyArray.filter ▼
	local _newValue = {}
	local _callback = function(child)
		return React.isValidElement(child) and child.type == Column
	end
	local _length = 0
	for _k, _v in _exp_1 do
		if _callback(_v, _k - 1, _exp_1) == true then
			_length += 1
			_newValue[_length] = _v
		end
	end
	-- ▲ ReadonlyArray.filter ▲
	_object[_left] = #_newValue
	_object.padding = padding
	_object.breakpoint = BreakpointHelper:getBreakpoint(width, breakpoints)
	_attributes_1.value = _object
	return React.createElement("frame", _attributes, _exp, React.createElement(RowContext.Provider, _attributes_1, children))
end)
return {
	Row = Row,
}
