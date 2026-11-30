-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local _lunit = TS.import(script, TS.getModule(script, "@rbxts", "lunit").out)
local Test = _lunit.Test
local Assert = _lunit.Assert
local Decorators = _lunit.Decorators
local Tag = _lunit.Tag
local DisplayName = _lunit.DisplayName
local DirectionHelper = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction.helper").DirectionHelper
local _binding = Decorators
local Each = _binding.Each
local ICON_PAIRS = { { "chevron-left", "chevron-right" }, { "chevron-circle-left", "chevron-circle-right" }, { "angle-left", "angle-right" }, { "angle-double-left", "angle-double-right" }, { "arrow-left", "arrow-right" }, { "arrow-circle-left", "arrow-circle-right" }, { "arrow-circle-o-left", "arrow-circle-o-right" }, { "long-arrow-left", "long-arrow-right" }, { "caret-left", "caret-right" }, { "caret-square-o-left", "caret-square-o-right" }, { "hand-o-left", "hand-o-right" } }
local function sentinel()
	return {}
end
local function isPositiveZero(value)
	return value == 0 and 1 / value == math.huge
end
local DirectionHelperValidation
do
	DirectionHelperValidation = setmetatable({}, {
		__tostring = function()
			return "DirectionHelperValidation"
		end,
	})
	DirectionHelperValidation.__index = DirectionHelperValidation
	function DirectionHelperValidation.new(...)
		local self = setmetatable({}, DirectionHelperValidation)
		return self:constructor(...) or self
	end
	function DirectionHelperValidation:constructor()
	end
	function DirectionHelperValidation:resolvesLayout(direction, mirrorName, expected)
		local mirror = if mirrorName == "unset" then nil else mirrorName == "true"
		Assert:equal(DirectionHelper:resolveLayoutDirection(direction, mirror), expected, `resolveLayoutDirection({direction}, {mirrorName})`)
	end
	function DirectionHelperValidation:sideIdentityLtr(side)
		Assert:equal(DirectionHelper:flipSide(side, "ltr"), side)
	end
	function DirectionHelperValidation:sideFlipsRtl(side, expected)
		Assert:equal(DirectionHelper:flipSide(side, "rtl"), expected)
	end
	function DirectionHelperValidation:anchorIdentityLtr(x)
		Assert:equal(DirectionHelper:flipAnchorX(x, "ltr"), x)
	end
	function DirectionHelperValidation:anchorFlipsRtl(x, expected)
		Assert:equal(DirectionHelper:flipAnchorX(x, "rtl"), expected)
	end
	function DirectionHelperValidation:positionIdentityLtr(scale, offset)
		local _binding_1 = DirectionHelper:flipPositionX(scale, offset, "ltr")
		local flippedScale = _binding_1[1]
		local flippedOffset = _binding_1[2]
		Assert:equal(flippedScale, scale)
		Assert:equal(flippedOffset, offset)
	end
	function DirectionHelperValidation:positionFlipsRtl(scale, offset, expectedScale, expectedOffset)
		local _binding_1 = DirectionHelper:flipPositionX(scale, offset, "rtl")
		local flippedScale = _binding_1[1]
		local flippedOffset = _binding_1[2]
		Assert:equal(flippedScale, expectedScale)
		Assert:equal(flippedOffset, expectedOffset)
	end
	function DirectionHelperValidation:positionZeroOffset()
		local _binding_1 = DirectionHelper:flipPositionX(0, 0, "rtl")
		local offset = _binding_1[2]
		Assert["true"](Assert, isPositiveZero(offset), `Expected +0, got {offset} (1/x = {1 / offset})`)
	end
	function DirectionHelperValidation:cornerIdentityLtr(corner)
		Assert:equal(DirectionHelper:flipCorner(corner, "ltr"), corner)
	end
	function DirectionHelperValidation:cornerFlipsRtl(corner, expected)
		Assert:equal(DirectionHelper:flipCorner(corner, "rtl"), expected)
	end
	function DirectionHelperValidation:orderIdentityLtr(order)
		Assert:equal(DirectionHelper:flipLayoutOrder(order, "ltr"), order)
	end
	function DirectionHelperValidation:orderFlipsRtl(order, expected)
		Assert:equal(DirectionHelper:flipLayoutOrder(order, "rtl"), expected)
	end
	function DirectionHelperValidation:orderZeroStaysZero()
		local flipped = DirectionHelper:flipLayoutOrder(0, "rtl")
		Assert["true"](Assert, isPositiveZero(flipped), `Expected +0, got {flipped} (1/x = {1 / flipped})`)
	end
	function DirectionHelperValidation:iconPairsSwap(left, right)
		Assert:equal(DirectionHelper:flipIcon(left, "rtl"), right)
		Assert:equal(DirectionHelper:flipIcon(right, "rtl"), left)
	end
	function DirectionHelperValidation:iconPairsLtr(left, right)
		Assert:equal(DirectionHelper:flipIcon(left, "ltr"), left)
		Assert:equal(DirectionHelper:flipIcon(right, "ltr"), right)
	end
	function DirectionHelperValidation:iconUnpairedKept(name)
		Assert:equal(DirectionHelper:flipIcon(name, "rtl"), name)
	end
	function DirectionHelperValidation:datatypeIdentityLtr()
		local alignment = sentinel()
		local textAlignment = sentinel()
		local anchor = sentinel()
		local position = sentinel()
		local corner = sentinel()
		local scrollBar = sentinel()
		Assert["true"](Assert, DirectionHelper:flipHorizontalAlignment(alignment, "ltr") == alignment, "flipHorizontalAlignment")
		Assert["true"](Assert, DirectionHelper:flipTextXAlignment(textAlignment, "ltr") == textAlignment, "flipTextXAlignment")
		Assert["true"](Assert, DirectionHelper:flipAnchorPoint(anchor, "ltr") == anchor, "flipAnchorPoint")
		Assert["true"](Assert, DirectionHelper:flipPosition(position, "ltr") == position, "flipPosition")
		Assert["true"](Assert, DirectionHelper:flipStartCorner(corner, "ltr") == corner, "flipStartCorner")
		Assert["true"](Assert, DirectionHelper:flipVerticalScrollBarPosition(scrollBar, "ltr") == scrollBar, "flipVerticalScrollBarPosition")
	end
	function DirectionHelperValidation:scrollBarUnsetLtr()
		Assert:undefined(DirectionHelper:flipVerticalScrollBarPosition(nil, "ltr"))
	end
	local _decorator = Each({ { "ltr", "unset", "ltr" }, { "ltr", "true", "ltr" }, { "ltr", "false", "ltr" }, { "rtl", "unset", "rtl" }, { "rtl", "true", "rtl" }, { "rtl", "false", "ltr" } })
	local _decorator_1 = DisplayName("The layout direction is rtl only for an rtl direction whose mirror is not false")
	local _descriptor = Test(DirectionHelperValidation, "resolvesLayout", {
		value = DirectionHelperValidation.resolvesLayout,
	})
	if _descriptor then
		DirectionHelperValidation.resolvesLayout = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(DirectionHelperValidation, "resolvesLayout", {
		value = DirectionHelperValidation.resolvesLayout,
	})
	if _descriptor_1 then
		DirectionHelperValidation.resolvesLayout = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(DirectionHelperValidation, "resolvesLayout", {
		value = DirectionHelperValidation.resolvesLayout,
	})
	if _descriptor_2 then
		DirectionHelperValidation.resolvesLayout = _descriptor_2.value
	end
	local _decorator_2 = Each({ { "Left" }, { "Center" }, { "Right" } })
	local _decorator_3 = DisplayName("Under ltr a horizontal side comes back exactly as given")
	local _descriptor_3 = Test(DirectionHelperValidation, "sideIdentityLtr", {
		value = DirectionHelperValidation.sideIdentityLtr,
	})
	if _descriptor_3 then
		DirectionHelperValidation.sideIdentityLtr = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(DirectionHelperValidation, "sideIdentityLtr", {
		value = DirectionHelperValidation.sideIdentityLtr,
	})
	if _descriptor_4 then
		DirectionHelperValidation.sideIdentityLtr = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(DirectionHelperValidation, "sideIdentityLtr", {
		value = DirectionHelperValidation.sideIdentityLtr,
	})
	if _descriptor_5 then
		DirectionHelperValidation.sideIdentityLtr = _descriptor_5.value
	end
	local _decorator_4 = Each({ { "Left", "Right" }, { "Center", "Center" }, { "Right", "Left" } })
	local _decorator_5 = DisplayName("Under rtl Left and Right swap while Center stays put")
	local _descriptor_6 = Test(DirectionHelperValidation, "sideFlipsRtl", {
		value = DirectionHelperValidation.sideFlipsRtl,
	})
	if _descriptor_6 then
		DirectionHelperValidation.sideFlipsRtl = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(DirectionHelperValidation, "sideFlipsRtl", {
		value = DirectionHelperValidation.sideFlipsRtl,
	})
	if _descriptor_7 then
		DirectionHelperValidation.sideFlipsRtl = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(DirectionHelperValidation, "sideFlipsRtl", {
		value = DirectionHelperValidation.sideFlipsRtl,
	})
	if _descriptor_8 then
		DirectionHelperValidation.sideFlipsRtl = _descriptor_8.value
	end
	local _decorator_6 = Each({ { 0 }, { 0.25 }, { 0.5 }, { 1 } })
	local _decorator_7 = DisplayName("Under ltr an anchor X comes back unchanged")
	local _descriptor_9 = Test(DirectionHelperValidation, "anchorIdentityLtr", {
		value = DirectionHelperValidation.anchorIdentityLtr,
	})
	if _descriptor_9 then
		DirectionHelperValidation.anchorIdentityLtr = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(DirectionHelperValidation, "anchorIdentityLtr", {
		value = DirectionHelperValidation.anchorIdentityLtr,
	})
	if _descriptor_10 then
		DirectionHelperValidation.anchorIdentityLtr = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(DirectionHelperValidation, "anchorIdentityLtr", {
		value = DirectionHelperValidation.anchorIdentityLtr,
	})
	if _descriptor_11 then
		DirectionHelperValidation.anchorIdentityLtr = _descriptor_11.value
	end
	local _decorator_8 = Each({ { 0, 1 }, { 0.25, 0.75 }, { 0.5, 0.5 }, { 1, 0 } })
	local _decorator_9 = DisplayName("Under rtl an anchor X maps to one minus itself")
	local _descriptor_12 = Test(DirectionHelperValidation, "anchorFlipsRtl", {
		value = DirectionHelperValidation.anchorFlipsRtl,
	})
	if _descriptor_12 then
		DirectionHelperValidation.anchorFlipsRtl = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(DirectionHelperValidation, "anchorFlipsRtl", {
		value = DirectionHelperValidation.anchorFlipsRtl,
	})
	if _descriptor_13 then
		DirectionHelperValidation.anchorFlipsRtl = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(DirectionHelperValidation, "anchorFlipsRtl", {
		value = DirectionHelperValidation.anchorFlipsRtl,
	})
	if _descriptor_14 then
		DirectionHelperValidation.anchorFlipsRtl = _descriptor_14.value
	end
	local _decorator_10 = Each({ { 0, 0 }, { 0.25, 10 }, { 1, -5 } })
	local _decorator_11 = DisplayName("Under ltr a position X pair keeps both its scale and offset")
	local _descriptor_15 = Test(DirectionHelperValidation, "positionIdentityLtr", {
		value = DirectionHelperValidation.positionIdentityLtr,
	})
	if _descriptor_15 then
		DirectionHelperValidation.positionIdentityLtr = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_11(DirectionHelperValidation, "positionIdentityLtr", {
		value = DirectionHelperValidation.positionIdentityLtr,
	})
	if _descriptor_16 then
		DirectionHelperValidation.positionIdentityLtr = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_10(DirectionHelperValidation, "positionIdentityLtr", {
		value = DirectionHelperValidation.positionIdentityLtr,
	})
	if _descriptor_17 then
		DirectionHelperValidation.positionIdentityLtr = _descriptor_17.value
	end
	local _decorator_12 = Each({ { 0.25, 10, 0.75, -10 }, { 1, -5, 0, 5 }, { 0.5, 0, 0.5, 0 } })
	local _decorator_13 = DisplayName("Under rtl a position X becomes one minus the scale with the offset negated")
	local _descriptor_18 = Test(DirectionHelperValidation, "positionFlipsRtl", {
		value = DirectionHelperValidation.positionFlipsRtl,
	})
	if _descriptor_18 then
		DirectionHelperValidation.positionFlipsRtl = _descriptor_18.value
	end
	local _descriptor_19 = _decorator_13(DirectionHelperValidation, "positionFlipsRtl", {
		value = DirectionHelperValidation.positionFlipsRtl,
	})
	if _descriptor_19 then
		DirectionHelperValidation.positionFlipsRtl = _descriptor_19.value
	end
	local _descriptor_20 = _decorator_12(DirectionHelperValidation, "positionFlipsRtl", {
		value = DirectionHelperValidation.positionFlipsRtl,
	})
	if _descriptor_20 then
		DirectionHelperValidation.positionFlipsRtl = _descriptor_20.value
	end
	local _decorator_14 = DisplayName("Under rtl a zero position offset stays positive zero instead of becoming negative zero")
	local _descriptor_21 = Test(DirectionHelperValidation, "positionZeroOffset", {
		value = DirectionHelperValidation.positionZeroOffset,
	})
	if _descriptor_21 then
		DirectionHelperValidation.positionZeroOffset = _descriptor_21.value
	end
	local _descriptor_22 = _decorator_14(DirectionHelperValidation, "positionZeroOffset", {
		value = DirectionHelperValidation.positionZeroOffset,
	})
	if _descriptor_22 then
		DirectionHelperValidation.positionZeroOffset = _descriptor_22.value
	end
	local _decorator_15 = Each({ { "TopLeft" }, { "TopRight" }, { "BottomLeft" }, { "BottomRight" } })
	local _decorator_16 = DisplayName("Under ltr a corner name comes back unchanged")
	local _descriptor_23 = Test(DirectionHelperValidation, "cornerIdentityLtr", {
		value = DirectionHelperValidation.cornerIdentityLtr,
	})
	if _descriptor_23 then
		DirectionHelperValidation.cornerIdentityLtr = _descriptor_23.value
	end
	local _descriptor_24 = _decorator_16(DirectionHelperValidation, "cornerIdentityLtr", {
		value = DirectionHelperValidation.cornerIdentityLtr,
	})
	if _descriptor_24 then
		DirectionHelperValidation.cornerIdentityLtr = _descriptor_24.value
	end
	local _descriptor_25 = _decorator_15(DirectionHelperValidation, "cornerIdentityLtr", {
		value = DirectionHelperValidation.cornerIdentityLtr,
	})
	if _descriptor_25 then
		DirectionHelperValidation.cornerIdentityLtr = _descriptor_25.value
	end
	local _decorator_17 = Each({ { "TopLeft", "TopRight" }, { "TopRight", "TopLeft" }, { "BottomLeft", "BottomRight" }, { "BottomRight", "BottomLeft" } })
	local _decorator_18 = DisplayName("Under rtl a corner swaps left and right but keeps top and bottom")
	local _descriptor_26 = Test(DirectionHelperValidation, "cornerFlipsRtl", {
		value = DirectionHelperValidation.cornerFlipsRtl,
	})
	if _descriptor_26 then
		DirectionHelperValidation.cornerFlipsRtl = _descriptor_26.value
	end
	local _descriptor_27 = _decorator_18(DirectionHelperValidation, "cornerFlipsRtl", {
		value = DirectionHelperValidation.cornerFlipsRtl,
	})
	if _descriptor_27 then
		DirectionHelperValidation.cornerFlipsRtl = _descriptor_27.value
	end
	local _descriptor_28 = _decorator_17(DirectionHelperValidation, "cornerFlipsRtl", {
		value = DirectionHelperValidation.cornerFlipsRtl,
	})
	if _descriptor_28 then
		DirectionHelperValidation.cornerFlipsRtl = _descriptor_28.value
	end
	local _decorator_19 = Each({ { 0 }, { 1 }, { 2 }, { -3 }, { 7 } })
	local _decorator_20 = DisplayName("Under ltr a LayoutOrder comes back unchanged")
	local _descriptor_29 = Test(DirectionHelperValidation, "orderIdentityLtr", {
		value = DirectionHelperValidation.orderIdentityLtr,
	})
	if _descriptor_29 then
		DirectionHelperValidation.orderIdentityLtr = _descriptor_29.value
	end
	local _descriptor_30 = _decorator_20(DirectionHelperValidation, "orderIdentityLtr", {
		value = DirectionHelperValidation.orderIdentityLtr,
	})
	if _descriptor_30 then
		DirectionHelperValidation.orderIdentityLtr = _descriptor_30.value
	end
	local _descriptor_31 = _decorator_19(DirectionHelperValidation, "orderIdentityLtr", {
		value = DirectionHelperValidation.orderIdentityLtr,
	})
	if _descriptor_31 then
		DirectionHelperValidation.orderIdentityLtr = _descriptor_31.value
	end
	local _decorator_21 = Each({ { 1, -1 }, { 2, -2 }, { -3, 3 } })
	local _decorator_22 = DisplayName("Under rtl a LayoutOrder is negated so a horizontal list reverses")
	local _descriptor_32 = Test(DirectionHelperValidation, "orderFlipsRtl", {
		value = DirectionHelperValidation.orderFlipsRtl,
	})
	if _descriptor_32 then
		DirectionHelperValidation.orderFlipsRtl = _descriptor_32.value
	end
	local _descriptor_33 = _decorator_22(DirectionHelperValidation, "orderFlipsRtl", {
		value = DirectionHelperValidation.orderFlipsRtl,
	})
	if _descriptor_33 then
		DirectionHelperValidation.orderFlipsRtl = _descriptor_33.value
	end
	local _descriptor_34 = _decorator_21(DirectionHelperValidation, "orderFlipsRtl", {
		value = DirectionHelperValidation.orderFlipsRtl,
	})
	if _descriptor_34 then
		DirectionHelperValidation.orderFlipsRtl = _descriptor_34.value
	end
	local _decorator_23 = DisplayName("Under rtl a LayoutOrder of zero stays positive zero")
	local _descriptor_35 = Test(DirectionHelperValidation, "orderZeroStaysZero", {
		value = DirectionHelperValidation.orderZeroStaysZero,
	})
	if _descriptor_35 then
		DirectionHelperValidation.orderZeroStaysZero = _descriptor_35.value
	end
	local _descriptor_36 = _decorator_23(DirectionHelperValidation, "orderZeroStaysZero", {
		value = DirectionHelperValidation.orderZeroStaysZero,
	})
	if _descriptor_36 then
		DirectionHelperValidation.orderZeroStaysZero = _descriptor_36.value
	end
	local _decorator_24 = Each(ICON_PAIRS)
	local _decorator_25 = DisplayName("Under rtl each directional icon swaps with its partner in both directions")
	local _descriptor_37 = Test(DirectionHelperValidation, "iconPairsSwap", {
		value = DirectionHelperValidation.iconPairsSwap,
	})
	if _descriptor_37 then
		DirectionHelperValidation.iconPairsSwap = _descriptor_37.value
	end
	local _descriptor_38 = _decorator_25(DirectionHelperValidation, "iconPairsSwap", {
		value = DirectionHelperValidation.iconPairsSwap,
	})
	if _descriptor_38 then
		DirectionHelperValidation.iconPairsSwap = _descriptor_38.value
	end
	local _descriptor_39 = _decorator_24(DirectionHelperValidation, "iconPairsSwap", {
		value = DirectionHelperValidation.iconPairsSwap,
	})
	if _descriptor_39 then
		DirectionHelperValidation.iconPairsSwap = _descriptor_39.value
	end
	local _decorator_26 = Each(ICON_PAIRS)
	local _decorator_27 = DisplayName("Under ltr directional icons keep their own name")
	local _descriptor_40 = Test(DirectionHelperValidation, "iconPairsLtr", {
		value = DirectionHelperValidation.iconPairsLtr,
	})
	if _descriptor_40 then
		DirectionHelperValidation.iconPairsLtr = _descriptor_40.value
	end
	local _descriptor_41 = _decorator_27(DirectionHelperValidation, "iconPairsLtr", {
		value = DirectionHelperValidation.iconPairsLtr,
	})
	if _descriptor_41 then
		DirectionHelperValidation.iconPairsLtr = _descriptor_41.value
	end
	local _descriptor_42 = _decorator_26(DirectionHelperValidation, "iconPairsLtr", {
		value = DirectionHelperValidation.iconPairsLtr,
	})
	if _descriptor_42 then
		DirectionHelperValidation.iconPairsLtr = _descriptor_42.value
	end
	local _decorator_28 = Each({ { "chevron-up" }, { "chevron-down" }, { "arrow-up" }, { "caret-down" }, { "rotate-left" }, { "rotate-right" }, { "undo" }, { "refresh" }, { "step-forward" }, { "fast-backward" }, { "align-left" }, { "align-right" }, { "quote-left" }, { "quote-right" }, { "toggle-left" }, { "toggle-right" }, { "check" }, { "bars" }, { "" } })
	local _decorator_29 = DisplayName("Under rtl non-directional, vertical and deliberately unpaired icons come back unchanged")
	local _descriptor_43 = Test(DirectionHelperValidation, "iconUnpairedKept", {
		value = DirectionHelperValidation.iconUnpairedKept,
	})
	if _descriptor_43 then
		DirectionHelperValidation.iconUnpairedKept = _descriptor_43.value
	end
	local _descriptor_44 = _decorator_29(DirectionHelperValidation, "iconUnpairedKept", {
		value = DirectionHelperValidation.iconUnpairedKept,
	})
	if _descriptor_44 then
		DirectionHelperValidation.iconUnpairedKept = _descriptor_44.value
	end
	local _descriptor_45 = _decorator_28(DirectionHelperValidation, "iconUnpairedKept", {
		value = DirectionHelperValidation.iconUnpairedKept,
	})
	if _descriptor_45 then
		DirectionHelperValidation.iconUnpairedKept = _descriptor_45.value
	end
	local _decorator_30 = DisplayName("Under ltr the enum, Vector2 and UDim2 helpers return the very value they were given")
	local _descriptor_46 = Test(DirectionHelperValidation, "datatypeIdentityLtr", {
		value = DirectionHelperValidation.datatypeIdentityLtr,
	})
	if _descriptor_46 then
		DirectionHelperValidation.datatypeIdentityLtr = _descriptor_46.value
	end
	local _descriptor_47 = _decorator_30(DirectionHelperValidation, "datatypeIdentityLtr", {
		value = DirectionHelperValidation.datatypeIdentityLtr,
	})
	if _descriptor_47 then
		DirectionHelperValidation.datatypeIdentityLtr = _descriptor_47.value
	end
	local _decorator_31 = DisplayName("Under ltr an unset scroll bar position stays unset so the engine default applies")
	local _descriptor_48 = Test(DirectionHelperValidation, "scrollBarUnsetLtr", {
		value = DirectionHelperValidation.scrollBarUnsetLtr,
	})
	if _descriptor_48 then
		DirectionHelperValidation.scrollBarUnsetLtr = _descriptor_48.value
	end
	local _descriptor_49 = _decorator_31(DirectionHelperValidation, "scrollBarUnsetLtr", {
		value = DirectionHelperValidation.scrollBarUnsetLtr,
	})
	if _descriptor_49 then
		DirectionHelperValidation.scrollBarUnsetLtr = _descriptor_49.value
	end
	DirectionHelperValidation = Tag("Lune")(DirectionHelperValidation) or DirectionHelperValidation
end
return DirectionHelperValidation
