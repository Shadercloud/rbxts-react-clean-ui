-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local _lunit = TS.import(script, TS.getModule(script, "@rbxts", "lunit").out)
local Test = _lunit.Test
local Assert = _lunit.Assert
local Decorators = _lunit.Decorators
local Tag = _lunit.Tag
local DisplayName = _lunit.DisplayName
local _Tooltip_placement = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Interaction", "Tooltip.placement")
local computeTooltipLayout = _Tooltip_placement.computeTooltipLayout
local getTooltipSafeArea = _Tooltip_placement.getTooltipSafeArea
local mirrorTooltipPlacement = _Tooltip_placement.mirrorTooltipPlacement
local _binding = Decorators
local Each = _binding.Each
local NO_SHADOW = {
	top = 0,
	bottom = 0,
	left = 0,
	right = 0,
}
local OFFSET_SHADOW = {
	top = 2,
	bottom = 6,
	left = 3,
	right = 9,
}
local BOUNDS = getTooltipSafeArea({
	width = 400,
	height = 300,
}, 8, 0)
local function targetAt(left, top, width, height)
	if width == nil then
		width = 30
	end
	if height == nil then
		height = 20
	end
	return {
		left = left,
		top = top,
		right = left + width,
		bottom = top + height,
	}
end
local function input(target, placement, direction, overrides)
	if overrides == nil then
		overrides = {}
	end
	local _object = {
		target = target,
		content = {
			width = 80,
			height = 20,
		},
		bounds = BOUNDS,
		placement = placement,
		pointerSize = 10,
		shadow = NO_SHADOW,
		cornerRadius = 8,
		direction = direction,
	}
	for _k, _v in overrides do
		_object[_k] = _v
	end
	return _object
end
local function describeLayout(layout)
	local pointer = layout.pointer
	local pointerText = if pointer == nil then "none" else `anchor({pointer.anchor.x},{pointer.anchor.y}) scale({pointer.scale.x},{pointer.scale.y}) offset({pointer.offset.x},{pointer.offset.y}) rot {pointer.rotation}`
	return `side {layout.side} anchor({layout.anchor.x},{layout.anchor.y}) position({layout.position.x},{layout.position.y}) ` .. `size({layout.size.width}x{layout.size.height}) padding({layout.padding.top},{layout.padding.bottom},{layout.padding.left},{layout.padding.right}) pointer {pointerText}`
end
local function popupLeft(layout)
	return layout.position.x - layout.anchor.x * layout.size.width
end
local TooltipPlacementRightToLeft
do
	TooltipPlacementRightToLeft = setmetatable({}, {
		__tostring = function()
			return "TooltipPlacementRightToLeft"
		end,
	})
	TooltipPlacementRightToLeft.__index = TooltipPlacementRightToLeft
	function TooltipPlacementRightToLeft.new(...)
		local self = setmetatable({}, TooltipPlacementRightToLeft)
		return self:constructor(...) or self
	end
	function TooltipPlacementRightToLeft:constructor()
	end
	function TooltipPlacementRightToLeft:mirrorsPlacement(placement, expected)
		Assert:equal(mirrorTooltipPlacement(placement, "rtl"), expected)
	end
	function TooltipPlacementRightToLeft:keepsPlacementLtr(placement)
		Assert:equal(mirrorTooltipPlacement(placement, "ltr"), placement)
		Assert:equal(mirrorTooltipPlacement(placement, nil), placement)
	end
	function TooltipPlacementRightToLeft:sideSwapsPhysical(placement, physical)
		local rtl = computeTooltipLayout(input(targetAt(185, 140), placement, "rtl"))
		local ltr = computeTooltipLayout(input(targetAt(185, 140), physical, "ltr"))
		Assert:equal(rtl.side, physical)
		Assert:equal(describeLayout(rtl), describeLayout(ltr))
	end
	function TooltipPlacementRightToLeft:leftOpensRight()
		local layout = computeTooltipLayout(input(targetAt(185, 140), "Left", "rtl"))
		Assert:equal(layout.side, "Right")
		Assert:equal(layout.anchor.x, 0)
		Assert:equal(layout.anchor.y, 0.5)
		Assert:equal(layout.position.x, 215)
		Assert:notUndefined(layout.pointer)
		Assert:equal(layout.pointer.anchor.x, 0)
		Assert:equal(layout.pointer.rotation, 135)
	end
	function TooltipPlacementRightToLeft:verticalUnchanged(placement)
		local rtl = computeTooltipLayout(input(targetAt(185, 140), placement, "rtl"))
		local ltr = computeTooltipLayout(input(targetAt(185, 140), placement, "ltr"))
		Assert:equal(describeLayout(rtl), describeLayout(ltr))
	end
	function TooltipPlacementRightToLeft:leftFallsBack()
		local layout = computeTooltipLayout(input(targetAt(355, 140), "Left", "rtl"))
		Assert:equal(layout.side, "Left")
		Assert:equal(layout.anchor.x, 1)
	end
	function TooltipPlacementRightToLeft:rightFallsBack()
		local layout = computeTooltipLayout(input(targetAt(15, 140), "Right", "rtl"))
		Assert:equal(layout.side, "Right")
		Assert:equal(layout.anchor.x, 0)
	end
	function TooltipPlacementRightToLeft:autoTieBreak()
		local tallTarget = targetAt(185, 10, 30, 280)
		local ltr = computeTooltipLayout(input(tallTarget, "Auto", "ltr"))
		local rtl = computeTooltipLayout(input(tallTarget, "Auto", "rtl"))
		Assert:equal(ltr.side, "Right")
		Assert:equal(rtl.side, "Left")
	end
	function TooltipPlacementRightToLeft:oversizeAlignsEnd()
		local wide = {
			content = {
				width = 500,
				height = 20,
			},
		}
		local ltr = computeTooltipLayout(input(targetAt(185, 140), "Top", "ltr", wide))
		local rtl = computeTooltipLayout(input(targetAt(185, 140), "Top", "rtl", wide))
		Assert:equal(popupLeft(ltr), BOUNDS.left)
		Assert:equal(popupLeft(rtl) + rtl.size.width, BOUNDS.right)
	end
	function TooltipPlacementRightToLeft:clampUnchanged(left)
		local rtl = computeTooltipLayout(input(targetAt(left, 140), "Top", "rtl"))
		local ltr = computeTooltipLayout(input(targetAt(left, 140), "Top", "ltr"))
		Assert:equal(describeLayout(rtl), describeLayout(ltr))
	end
	function TooltipPlacementRightToLeft:omittedIsLtr()
		for _, placement in { "Top", "Bottom", "Left", "Right", "Center", "Auto" } do
			local omitted = computeTooltipLayout(input(targetAt(185, 140), placement, nil, {
				shadow = OFFSET_SHADOW,
			}))
			local ltr = computeTooltipLayout(input(targetAt(185, 140), placement, "ltr", {
				shadow = OFFSET_SHADOW,
			}))
			Assert:equal(describeLayout(omitted), describeLayout(ltr), `placement {placement}`)
		end
	end
	local _decorator = Each({ { "Left", "Right" }, { "Right", "Left" }, { "Top", "Top" }, { "Bottom", "Bottom" }, { "Center", "Center" }, { "Auto", "Auto" } })
	local _decorator_1 = DisplayName("Under rtl only Left and Right placements swap")
	local _descriptor = Test(TooltipPlacementRightToLeft, "mirrorsPlacement", {
		value = TooltipPlacementRightToLeft.mirrorsPlacement,
	})
	if _descriptor then
		TooltipPlacementRightToLeft.mirrorsPlacement = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(TooltipPlacementRightToLeft, "mirrorsPlacement", {
		value = TooltipPlacementRightToLeft.mirrorsPlacement,
	})
	if _descriptor_1 then
		TooltipPlacementRightToLeft.mirrorsPlacement = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(TooltipPlacementRightToLeft, "mirrorsPlacement", {
		value = TooltipPlacementRightToLeft.mirrorsPlacement,
	})
	if _descriptor_2 then
		TooltipPlacementRightToLeft.mirrorsPlacement = _descriptor_2.value
	end
	local _decorator_2 = Each({ { "Left" }, { "Right" }, { "Top" }, { "Bottom" }, { "Center" }, { "Auto" } })
	local _decorator_3 = DisplayName("Under ltr or with no direction every placement is kept")
	local _descriptor_3 = Test(TooltipPlacementRightToLeft, "keepsPlacementLtr", {
		value = TooltipPlacementRightToLeft.keepsPlacementLtr,
	})
	if _descriptor_3 then
		TooltipPlacementRightToLeft.keepsPlacementLtr = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(TooltipPlacementRightToLeft, "keepsPlacementLtr", {
		value = TooltipPlacementRightToLeft.keepsPlacementLtr,
	})
	if _descriptor_4 then
		TooltipPlacementRightToLeft.keepsPlacementLtr = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(TooltipPlacementRightToLeft, "keepsPlacementLtr", {
		value = TooltipPlacementRightToLeft.keepsPlacementLtr,
	})
	if _descriptor_5 then
		TooltipPlacementRightToLeft.keepsPlacementLtr = _descriptor_5.value
	end
	local _decorator_4 = Each({ { "Left", "Right" }, { "Right", "Left" } })
	local _decorator_5 = DisplayName("With room on both sides an rtl Left or Right tooltip is laid out exactly like the opposite ltr side")
	local _descriptor_6 = Test(TooltipPlacementRightToLeft, "sideSwapsPhysical", {
		value = TooltipPlacementRightToLeft.sideSwapsPhysical,
	})
	if _descriptor_6 then
		TooltipPlacementRightToLeft.sideSwapsPhysical = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(TooltipPlacementRightToLeft, "sideSwapsPhysical", {
		value = TooltipPlacementRightToLeft.sideSwapsPhysical,
	})
	if _descriptor_7 then
		TooltipPlacementRightToLeft.sideSwapsPhysical = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(TooltipPlacementRightToLeft, "sideSwapsPhysical", {
		value = TooltipPlacementRightToLeft.sideSwapsPhysical,
	})
	if _descriptor_8 then
		TooltipPlacementRightToLeft.sideSwapsPhysical = _descriptor_8.value
	end
	local _decorator_6 = DisplayName("An rtl Left tooltip opens on the right with its anchor and pointer on the left edge")
	local _descriptor_9 = Test(TooltipPlacementRightToLeft, "leftOpensRight", {
		value = TooltipPlacementRightToLeft.leftOpensRight,
	})
	if _descriptor_9 then
		TooltipPlacementRightToLeft.leftOpensRight = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_6(TooltipPlacementRightToLeft, "leftOpensRight", {
		value = TooltipPlacementRightToLeft.leftOpensRight,
	})
	if _descriptor_10 then
		TooltipPlacementRightToLeft.leftOpensRight = _descriptor_10.value
	end
	local _decorator_7 = Each({ { "Top" }, { "Bottom" }, { "Center" } })
	local _decorator_8 = DisplayName("Top, Bottom and Center tooltips that fit are identical under rtl and ltr")
	local _descriptor_11 = Test(TooltipPlacementRightToLeft, "verticalUnchanged", {
		value = TooltipPlacementRightToLeft.verticalUnchanged,
	})
	if _descriptor_11 then
		TooltipPlacementRightToLeft.verticalUnchanged = _descriptor_11.value
	end
	local _descriptor_12 = _decorator_8(TooltipPlacementRightToLeft, "verticalUnchanged", {
		value = TooltipPlacementRightToLeft.verticalUnchanged,
	})
	if _descriptor_12 then
		TooltipPlacementRightToLeft.verticalUnchanged = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_7(TooltipPlacementRightToLeft, "verticalUnchanged", {
		value = TooltipPlacementRightToLeft.verticalUnchanged,
	})
	if _descriptor_13 then
		TooltipPlacementRightToLeft.verticalUnchanged = _descriptor_13.value
	end
	local _decorator_9 = DisplayName("An rtl Left tooltip with no room on the right falls back to the left side")
	local _descriptor_14 = Test(TooltipPlacementRightToLeft, "leftFallsBack", {
		value = TooltipPlacementRightToLeft.leftFallsBack,
	})
	if _descriptor_14 then
		TooltipPlacementRightToLeft.leftFallsBack = _descriptor_14.value
	end
	local _descriptor_15 = _decorator_9(TooltipPlacementRightToLeft, "leftFallsBack", {
		value = TooltipPlacementRightToLeft.leftFallsBack,
	})
	if _descriptor_15 then
		TooltipPlacementRightToLeft.leftFallsBack = _descriptor_15.value
	end
	local _decorator_10 = DisplayName("An rtl Right tooltip with no room on the left falls back to the right side")
	local _descriptor_16 = Test(TooltipPlacementRightToLeft, "rightFallsBack", {
		value = TooltipPlacementRightToLeft.rightFallsBack,
	})
	if _descriptor_16 then
		TooltipPlacementRightToLeft.rightFallsBack = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_10(TooltipPlacementRightToLeft, "rightFallsBack", {
		value = TooltipPlacementRightToLeft.rightFallsBack,
	})
	if _descriptor_17 then
		TooltipPlacementRightToLeft.rightFallsBack = _descriptor_17.value
	end
	local _decorator_11 = DisplayName("When Left and Right tie for Auto, ltr picks Right and rtl picks Left")
	local _descriptor_18 = Test(TooltipPlacementRightToLeft, "autoTieBreak", {
		value = TooltipPlacementRightToLeft.autoTieBreak,
	})
	if _descriptor_18 then
		TooltipPlacementRightToLeft.autoTieBreak = _descriptor_18.value
	end
	local _descriptor_19 = _decorator_11(TooltipPlacementRightToLeft, "autoTieBreak", {
		value = TooltipPlacementRightToLeft.autoTieBreak,
	})
	if _descriptor_19 then
		TooltipPlacementRightToLeft.autoTieBreak = _descriptor_19.value
	end
	local _decorator_12 = DisplayName("A popup wider than the safe area aligns to the left edge under ltr and the right edge under rtl")
	local _descriptor_20 = Test(TooltipPlacementRightToLeft, "oversizeAlignsEnd", {
		value = TooltipPlacementRightToLeft.oversizeAlignsEnd,
	})
	if _descriptor_20 then
		TooltipPlacementRightToLeft.oversizeAlignsEnd = _descriptor_20.value
	end
	local _descriptor_21 = _decorator_12(TooltipPlacementRightToLeft, "oversizeAlignsEnd", {
		value = TooltipPlacementRightToLeft.oversizeAlignsEnd,
	})
	if _descriptor_21 then
		TooltipPlacementRightToLeft.oversizeAlignsEnd = _descriptor_21.value
	end
	local _decorator_13 = Each({ { 10 }, { 360 } })
	local _decorator_14 = DisplayName("A popup that fits but needs clamping near an edge is clamped exactly as under ltr")
	local _descriptor_22 = Test(TooltipPlacementRightToLeft, "clampUnchanged", {
		value = TooltipPlacementRightToLeft.clampUnchanged,
	})
	if _descriptor_22 then
		TooltipPlacementRightToLeft.clampUnchanged = _descriptor_22.value
	end
	local _descriptor_23 = _decorator_14(TooltipPlacementRightToLeft, "clampUnchanged", {
		value = TooltipPlacementRightToLeft.clampUnchanged,
	})
	if _descriptor_23 then
		TooltipPlacementRightToLeft.clampUnchanged = _descriptor_23.value
	end
	local _descriptor_24 = _decorator_13(TooltipPlacementRightToLeft, "clampUnchanged", {
		value = TooltipPlacementRightToLeft.clampUnchanged,
	})
	if _descriptor_24 then
		TooltipPlacementRightToLeft.clampUnchanged = _descriptor_24.value
	end
	local _decorator_15 = DisplayName("Omitting the direction gives the same layout as ltr for every placement")
	local _descriptor_25 = Test(TooltipPlacementRightToLeft, "omittedIsLtr", {
		value = TooltipPlacementRightToLeft.omittedIsLtr,
	})
	if _descriptor_25 then
		TooltipPlacementRightToLeft.omittedIsLtr = _descriptor_25.value
	end
	local _descriptor_26 = _decorator_15(TooltipPlacementRightToLeft, "omittedIsLtr", {
		value = TooltipPlacementRightToLeft.omittedIsLtr,
	})
	if _descriptor_26 then
		TooltipPlacementRightToLeft.omittedIsLtr = _descriptor_26.value
	end
	TooltipPlacementRightToLeft = Tag("Lune")(TooltipPlacementRightToLeft) or TooltipPlacementRightToLeft
end
return TooltipPlacementRightToLeft
