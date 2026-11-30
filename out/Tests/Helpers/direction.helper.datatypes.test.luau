-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local _lunit = TS.import(script, TS.getModule(script, "@rbxts", "lunit").out)
local Test = _lunit.Test
local Assert = _lunit.Assert
local Decorators = _lunit.Decorators
local Runtime = _lunit.Runtime
local Tag = _lunit.Tag
local DisplayName = _lunit.DisplayName
local DirectionHelper = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction.helper").DirectionHelper
local STUDIO_SKIP_MESSAGE = TS.import(script, script.Parent, "layout").STUDIO_SKIP_MESSAGE
local _binding = Decorators
local Skip = _binding.Skip
local DirectionHelperDatatypes
do
	DirectionHelperDatatypes = setmetatable({}, {
		__tostring = function()
			return "DirectionHelperDatatypes"
		end,
	})
	DirectionHelperDatatypes.__index = DirectionHelperDatatypes
	function DirectionHelperDatatypes.new(...)
		local self = setmetatable({}, DirectionHelperDatatypes)
		return self:constructor(...) or self
	end
	function DirectionHelperDatatypes:constructor()
	end
	function DirectionHelperDatatypes:horizontalAlignmentRtl()
		Assert:equal(DirectionHelper:flipHorizontalAlignment(Enum.HorizontalAlignment.Left, "rtl"), Enum.HorizontalAlignment.Right)
		Assert:equal(DirectionHelper:flipHorizontalAlignment(Enum.HorizontalAlignment.Right, "rtl"), Enum.HorizontalAlignment.Left)
		Assert:equal(DirectionHelper:flipHorizontalAlignment(Enum.HorizontalAlignment.Center, "rtl"), Enum.HorizontalAlignment.Center)
	end
	function DirectionHelperDatatypes:textXAlignmentRtl()
		Assert:equal(DirectionHelper:flipTextXAlignment(Enum.TextXAlignment.Left, "rtl"), Enum.TextXAlignment.Right)
		Assert:equal(DirectionHelper:flipTextXAlignment(Enum.TextXAlignment.Right, "rtl"), Enum.TextXAlignment.Left)
		Assert:equal(DirectionHelper:flipTextXAlignment(Enum.TextXAlignment.Center, "rtl"), Enum.TextXAlignment.Center)
	end
	function DirectionHelperDatatypes:anchorPointRtl()
		Assert:equal(DirectionHelper:flipAnchorPoint(Vector2.new(0, 0.5), "rtl"), Vector2.new(1, 0.5))
		Assert:equal(DirectionHelper:flipAnchorPoint(Vector2.new(0.25, 1), "rtl"), Vector2.new(0.75, 1))
		Assert:equal(DirectionHelper:flipAnchorPoint(Vector2.new(0.5, 0), "rtl"), Vector2.new(0.5, 0))
	end
	function DirectionHelperDatatypes:positionRtl()
		Assert:equal(DirectionHelper:flipPosition(UDim2.new(0.25, 10, 0.5, 4), "rtl"), UDim2.new(0.75, -10, 0.5, 4))
		Assert:equal(DirectionHelper:flipPosition(UDim2.fromOffset(5, 5), "rtl"), UDim2.new(1, -5, 0, 5))
		Assert:equal(DirectionHelper:flipPosition(UDim2.fromScale(1, 0), "rtl"), UDim2.fromScale(0, 0))
	end
	function DirectionHelperDatatypes:startCornerRtl()
		Assert:equal(DirectionHelper:flipStartCorner(Enum.StartCorner.TopLeft, "rtl"), Enum.StartCorner.TopRight)
		Assert:equal(DirectionHelper:flipStartCorner(Enum.StartCorner.TopRight, "rtl"), Enum.StartCorner.TopLeft)
		Assert:equal(DirectionHelper:flipStartCorner(Enum.StartCorner.BottomLeft, "rtl"), Enum.StartCorner.BottomRight)
		Assert:equal(DirectionHelper:flipStartCorner(Enum.StartCorner.BottomRight, "rtl"), Enum.StartCorner.BottomLeft)
	end
	function DirectionHelperDatatypes:scrollBarRtl()
		Assert:equal(DirectionHelper:flipVerticalScrollBarPosition(nil, "rtl"), Enum.VerticalScrollBarPosition.Left)
		Assert:equal(DirectionHelper:flipVerticalScrollBarPosition(Enum.VerticalScrollBarPosition.Right, "rtl"), Enum.VerticalScrollBarPosition.Left)
		Assert:equal(DirectionHelper:flipVerticalScrollBarPosition(Enum.VerticalScrollBarPosition.Left, "rtl"), Enum.VerticalScrollBarPosition.Right)
	end
	function DirectionHelperDatatypes:datatypesLtr()
		local anchor = Vector2.new(0.25, 1)
		local position = UDim2.new(0.25, 10, 0.5, 4)
		Assert:equal(DirectionHelper:flipHorizontalAlignment(Enum.HorizontalAlignment.Left, "ltr"), Enum.HorizontalAlignment.Left)
		Assert:equal(DirectionHelper:flipTextXAlignment(Enum.TextXAlignment.Right, "ltr"), Enum.TextXAlignment.Right)
		Assert:equal(DirectionHelper:flipAnchorPoint(anchor, "ltr"), anchor)
		Assert:equal(DirectionHelper:flipPosition(position, "ltr"), position)
		Assert:equal(DirectionHelper:flipStartCorner(Enum.StartCorner.TopLeft, "ltr"), Enum.StartCorner.TopLeft)
		Assert:equal(DirectionHelper:flipVerticalScrollBarPosition(Enum.VerticalScrollBarPosition.Right, "ltr"), Enum.VerticalScrollBarPosition.Right)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("Under rtl HorizontalAlignment Left and Right swap and Center is kept")
	local _descriptor = Test(DirectionHelperDatatypes, "horizontalAlignmentRtl", {
		value = DirectionHelperDatatypes.horizontalAlignmentRtl,
	})
	if _descriptor then
		DirectionHelperDatatypes.horizontalAlignmentRtl = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(DirectionHelperDatatypes, "horizontalAlignmentRtl", {
		value = DirectionHelperDatatypes.horizontalAlignmentRtl,
	})
	if _descriptor_1 then
		DirectionHelperDatatypes.horizontalAlignmentRtl = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(DirectionHelperDatatypes, "horizontalAlignmentRtl", {
		value = DirectionHelperDatatypes.horizontalAlignmentRtl,
	})
	if _descriptor_2 then
		DirectionHelperDatatypes.horizontalAlignmentRtl = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl TextXAlignment Left and Right swap and Center is kept")
	local _descriptor_3 = Test(DirectionHelperDatatypes, "textXAlignmentRtl", {
		value = DirectionHelperDatatypes.textXAlignmentRtl,
	})
	if _descriptor_3 then
		DirectionHelperDatatypes.textXAlignmentRtl = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(DirectionHelperDatatypes, "textXAlignmentRtl", {
		value = DirectionHelperDatatypes.textXAlignmentRtl,
	})
	if _descriptor_4 then
		DirectionHelperDatatypes.textXAlignmentRtl = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(DirectionHelperDatatypes, "textXAlignmentRtl", {
		value = DirectionHelperDatatypes.textXAlignmentRtl,
	})
	if _descriptor_5 then
		DirectionHelperDatatypes.textXAlignmentRtl = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl an AnchorPoint mirrors its X and keeps its Y")
	local _descriptor_6 = Test(DirectionHelperDatatypes, "anchorPointRtl", {
		value = DirectionHelperDatatypes.anchorPointRtl,
	})
	if _descriptor_6 then
		DirectionHelperDatatypes.anchorPointRtl = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(DirectionHelperDatatypes, "anchorPointRtl", {
		value = DirectionHelperDatatypes.anchorPointRtl,
	})
	if _descriptor_7 then
		DirectionHelperDatatypes.anchorPointRtl = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(DirectionHelperDatatypes, "anchorPointRtl", {
		value = DirectionHelperDatatypes.anchorPointRtl,
	})
	if _descriptor_8 then
		DirectionHelperDatatypes.anchorPointRtl = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("Under rtl a UDim2 mirrors its X to one minus the scale with a negated offset and keeps its Y")
	local _descriptor_9 = Test(DirectionHelperDatatypes, "positionRtl", {
		value = DirectionHelperDatatypes.positionRtl,
	})
	if _descriptor_9 then
		DirectionHelperDatatypes.positionRtl = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(DirectionHelperDatatypes, "positionRtl", {
		value = DirectionHelperDatatypes.positionRtl,
	})
	if _descriptor_10 then
		DirectionHelperDatatypes.positionRtl = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(DirectionHelperDatatypes, "positionRtl", {
		value = DirectionHelperDatatypes.positionRtl,
	})
	if _descriptor_11 then
		DirectionHelperDatatypes.positionRtl = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("Under rtl each StartCorner swaps left and right and keeps top and bottom")
	local _descriptor_12 = Test(DirectionHelperDatatypes, "startCornerRtl", {
		value = DirectionHelperDatatypes.startCornerRtl,
	})
	if _descriptor_12 then
		DirectionHelperDatatypes.startCornerRtl = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(DirectionHelperDatatypes, "startCornerRtl", {
		value = DirectionHelperDatatypes.startCornerRtl,
	})
	if _descriptor_13 then
		DirectionHelperDatatypes.startCornerRtl = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(DirectionHelperDatatypes, "startCornerRtl", {
		value = DirectionHelperDatatypes.startCornerRtl,
	})
	if _descriptor_14 then
		DirectionHelperDatatypes.startCornerRtl = _descriptor_14.value
	end
	local _decorator_10 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_11 = DisplayName("Under rtl the scroll bar moves to the left, an unset position counting as the default right")
	local _descriptor_15 = Test(DirectionHelperDatatypes, "scrollBarRtl", {
		value = DirectionHelperDatatypes.scrollBarRtl,
	})
	if _descriptor_15 then
		DirectionHelperDatatypes.scrollBarRtl = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_11(DirectionHelperDatatypes, "scrollBarRtl", {
		value = DirectionHelperDatatypes.scrollBarRtl,
	})
	if _descriptor_16 then
		DirectionHelperDatatypes.scrollBarRtl = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_10(DirectionHelperDatatypes, "scrollBarRtl", {
		value = DirectionHelperDatatypes.scrollBarRtl,
	})
	if _descriptor_17 then
		DirectionHelperDatatypes.scrollBarRtl = _descriptor_17.value
	end
	local _decorator_12 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_13 = DisplayName("Under ltr real enum, Vector2 and UDim2 values come back equal to the input")
	local _descriptor_18 = Test(DirectionHelperDatatypes, "datatypesLtr", {
		value = DirectionHelperDatatypes.datatypesLtr,
	})
	if _descriptor_18 then
		DirectionHelperDatatypes.datatypesLtr = _descriptor_18.value
	end
	local _descriptor_19 = _decorator_13(DirectionHelperDatatypes, "datatypesLtr", {
		value = DirectionHelperDatatypes.datatypesLtr,
	})
	if _descriptor_19 then
		DirectionHelperDatatypes.datatypesLtr = _descriptor_19.value
	end
	local _descriptor_20 = _decorator_12(DirectionHelperDatatypes, "datatypesLtr", {
		value = DirectionHelperDatatypes.datatypesLtr,
	})
	if _descriptor_20 then
		DirectionHelperDatatypes.datatypesLtr = _descriptor_20.value
	end
	DirectionHelperDatatypes = Tag("Studio")(DirectionHelperDatatypes) or DirectionHelperDatatypes
end
return DirectionHelperDatatypes
