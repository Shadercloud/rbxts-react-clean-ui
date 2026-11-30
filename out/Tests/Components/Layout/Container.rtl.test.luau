-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local _lunit = TS.import(script, TS.getModule(script, "@rbxts", "lunit").out)
local Test = _lunit.Test
local Assert = _lunit.Assert
local Decorators = _lunit.Decorators
local Runtime = _lunit.Runtime
local Tag = _lunit.Tag
local DisplayName = _lunit.DisplayName
local _binding = Decorators
local Skip = _binding.Skip
local Container = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Container").Container
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local assertAlignedLeft = _layout.assertAlignedLeft
local assertAlignedRight = _layout.assertAlignedRight
local findDescendant = _layout.findDescendant
local rect = _layout.rect
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local assertNear = _direction.assertNear
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local WIDTH = 400
local HEIGHT = 200
local function boxed(mirror, placement)
	if placement == nil then
		placement = {}
	end
	return React.createElement("frame", {
		key = "Area",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(WIDTH, HEIGHT),
	}, React.createElement(Container, {
		name = "Box",
		mirror = mirror,
		Size = UDim2.fromOffset(100, 50),
		left = placement.left,
		right = placement.right,
		top = 4,
		center = placement.center,
		Position = placement.Position,
		AnchorPoint = placement.AnchorPoint,
		padding = if placement.padding then "2px 16px 2px 4px" else nil,
	}))
end
local function box(host)
	return guiNamed(host, "Box")
end
local ContainerRightToLeft
do
	ContainerRightToLeft = setmetatable({}, {
		__tostring = function()
			return "ContainerRightToLeft"
		end,
	})
	ContainerRightToLeft.__index = ContainerRightToLeft
	function ContainerRightToLeft.new(...)
		local self = setmetatable({}, ContainerRightToLeft)
		return self:constructor(...) or self
	end
	function ContainerRightToLeft:constructor()
	end
	function ContainerRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = WIDTH,
			height = HEIGHT,
			build = function(mirror)
				return boxed(mirror, {
					left = 8,
					padding = true,
				})
			end,
			verify = function(host)
				local container = box(host)
				local padding = findDescendant(container, "Padding")
				Assert:equal(container.AnchorPoint, Vector2.new(0, 0))
				Assert:equal(container.Position, UDim2.new(0, 8, 0, 4))
				Assert:equal(padding.PaddingLeft, UDim.new(0, 4))
				Assert:equal(padding.PaddingRight, UDim.new(0, 16))
			end,
		})
	end
	function ContainerRightToLeft:leftIsStart()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", boxed(nil, {
			left = 8,
		})), function(mounted)
			local container = box(mounted.host)
			Assert:equal(container.AnchorPoint, Vector2.new(1, 0))
			Assert:equal(container.Position, UDim2.new(1, -8, 0, 4))
			assertNear(rect(container).right, rect(guiNamed(mounted.host, "Area")).right - 8, 1, "right edge 8px in")
		end)
	end
	function ContainerRightToLeft:rightIsEnd()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", boxed(nil, {
			right = 8,
		})), function(mounted)
			local container = box(mounted.host)
			assertNear(rect(container).left, rect(guiNamed(mounted.host, "Area")).left + 8, 1, "left edge 8px in")
		end)
	end
	function ContainerRightToLeft:defaultTopRight()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", boxed()), function(mounted)
			assertAlignedRight(box(mounted.host), guiNamed(mounted.host, "Area"), 1, "default placement")
		end)
	end
	function ContainerRightToLeft:explicitNotFlipped()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", boxed(nil, {
			Position = UDim2.fromOffset(20, 10),
			AnchorPoint = Vector2.new(0, 0),
		})), function(mounted)
			local container = box(mounted.host)
			Assert:equal(container.Position, UDim2.fromOffset(20, 10))
			Assert:equal(container.AnchorPoint, Vector2.new(0, 0))
		end)
		withMounted(WIDTH, HEIGHT, withDirection("rtl", boxed(nil, {
			center = true,
		})), function(mounted)
			local container = box(mounted.host)
			Assert:equal(container.AnchorPoint, Vector2.new(0.5, 0.5))
			Assert:equal(container.Position, UDim2.fromScale(0.5, 0.5))
		end)
	end
	function ContainerRightToLeft:paddingSwaps()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", boxed(nil, {
			padding = true,
		})), function(mounted)
			local padding = findDescendant(box(mounted.host), "Padding")
			Assert:equal(padding.PaddingLeft, UDim.new(0, 16))
			Assert:equal(padding.PaddingRight, UDim.new(0, 4))
		end)
	end
	function ContainerRightToLeft:mirrorOffReverts()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", boxed(false, {
			left = 8,
		})), function(mounted)
			local container = box(mounted.host)
			Assert:equal(container.Position, UDim2.new(0, 8, 0, 4))
			assertNear(rect(container).left, rect(guiNamed(mounted.host, "Area")).left + 8, 1, "left edge 8px in")
		end)
	end
	function ContainerRightToLeft:nestedLtrRestores()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", boxed())), function(mounted)
			assertAlignedLeft(box(mounted.host), guiNamed(mounted.host, "Area"), 1, "default placement")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off placement and padding are identical")
	local _descriptor = Test(ContainerRightToLeft, "ltrUnchanged", {
		value = ContainerRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		ContainerRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(ContainerRightToLeft, "ltrUnchanged", {
		value = ContainerRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		ContainerRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(ContainerRightToLeft, "ltrUnchanged", {
		value = ContainerRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		ContainerRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl left is read as start, so left 8 places the box 8px from the right edge")
	local _descriptor_3 = Test(ContainerRightToLeft, "leftIsStart", {
		value = ContainerRightToLeft.leftIsStart,
	})
	if _descriptor_3 then
		ContainerRightToLeft.leftIsStart = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(ContainerRightToLeft, "leftIsStart", {
		value = ContainerRightToLeft.leftIsStart,
	})
	if _descriptor_4 then
		ContainerRightToLeft.leftIsStart = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(ContainerRightToLeft, "leftIsStart", {
		value = ContainerRightToLeft.leftIsStart,
	})
	if _descriptor_5 then
		ContainerRightToLeft.leftIsStart = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl right is read as end, so right 8 places the box 8px from the left edge")
	local _descriptor_6 = Test(ContainerRightToLeft, "rightIsEnd", {
		value = ContainerRightToLeft.rightIsEnd,
	})
	if _descriptor_6 then
		ContainerRightToLeft.rightIsEnd = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(ContainerRightToLeft, "rightIsEnd", {
		value = ContainerRightToLeft.rightIsEnd,
	})
	if _descriptor_7 then
		ContainerRightToLeft.rightIsEnd = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(ContainerRightToLeft, "rightIsEnd", {
		value = ContainerRightToLeft.rightIsEnd,
	})
	if _descriptor_8 then
		ContainerRightToLeft.rightIsEnd = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("Under rtl a container with no horizontal placement sits at the top right")
	local _descriptor_9 = Test(ContainerRightToLeft, "defaultTopRight", {
		value = ContainerRightToLeft.defaultTopRight,
	})
	if _descriptor_9 then
		ContainerRightToLeft.defaultTopRight = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(ContainerRightToLeft, "defaultTopRight", {
		value = ContainerRightToLeft.defaultTopRight,
	})
	if _descriptor_10 then
		ContainerRightToLeft.defaultTopRight = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(ContainerRightToLeft, "defaultTopRight", {
		value = ContainerRightToLeft.defaultTopRight,
	})
	if _descriptor_11 then
		ContainerRightToLeft.defaultTopRight = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("Under rtl an explicit Position with AnchorPoint, or center, is physical and not flipped")
	local _descriptor_12 = Test(ContainerRightToLeft, "explicitNotFlipped", {
		value = ContainerRightToLeft.explicitNotFlipped,
	})
	if _descriptor_12 then
		ContainerRightToLeft.explicitNotFlipped = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(ContainerRightToLeft, "explicitNotFlipped", {
		value = ContainerRightToLeft.explicitNotFlipped,
	})
	if _descriptor_13 then
		ContainerRightToLeft.explicitNotFlipped = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(ContainerRightToLeft, "explicitNotFlipped", {
		value = ContainerRightToLeft.explicitNotFlipped,
	})
	if _descriptor_14 then
		ContainerRightToLeft.explicitNotFlipped = _descriptor_14.value
	end
	local _decorator_10 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_11 = DisplayName("Under rtl the padding prop swaps its left and right sides")
	local _descriptor_15 = Test(ContainerRightToLeft, "paddingSwaps", {
		value = ContainerRightToLeft.paddingSwaps,
	})
	if _descriptor_15 then
		ContainerRightToLeft.paddingSwaps = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_11(ContainerRightToLeft, "paddingSwaps", {
		value = ContainerRightToLeft.paddingSwaps,
	})
	if _descriptor_16 then
		ContainerRightToLeft.paddingSwaps = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_10(ContainerRightToLeft, "paddingSwaps", {
		value = ContainerRightToLeft.paddingSwaps,
	})
	if _descriptor_17 then
		ContainerRightToLeft.paddingSwaps = _descriptor_17.value
	end
	local _decorator_12 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_13 = DisplayName("With mirror off under rtl left 8 stays 8px from the left edge")
	local _descriptor_18 = Test(ContainerRightToLeft, "mirrorOffReverts", {
		value = ContainerRightToLeft.mirrorOffReverts,
	})
	if _descriptor_18 then
		ContainerRightToLeft.mirrorOffReverts = _descriptor_18.value
	end
	local _descriptor_19 = _decorator_13(ContainerRightToLeft, "mirrorOffReverts", {
		value = ContainerRightToLeft.mirrorOffReverts,
	})
	if _descriptor_19 then
		ContainerRightToLeft.mirrorOffReverts = _descriptor_19.value
	end
	local _descriptor_20 = _decorator_12(ContainerRightToLeft, "mirrorOffReverts", {
		value = ContainerRightToLeft.mirrorOffReverts,
	})
	if _descriptor_20 then
		ContainerRightToLeft.mirrorOffReverts = _descriptor_20.value
	end
	local _decorator_14 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_15 = DisplayName("A nested ltr provider inside an rtl root keeps the default placement at the top left")
	local _descriptor_21 = Test(ContainerRightToLeft, "nestedLtrRestores", {
		value = ContainerRightToLeft.nestedLtrRestores,
	})
	if _descriptor_21 then
		ContainerRightToLeft.nestedLtrRestores = _descriptor_21.value
	end
	local _descriptor_22 = _decorator_15(ContainerRightToLeft, "nestedLtrRestores", {
		value = ContainerRightToLeft.nestedLtrRestores,
	})
	if _descriptor_22 then
		ContainerRightToLeft.nestedLtrRestores = _descriptor_22.value
	end
	local _descriptor_23 = _decorator_14(ContainerRightToLeft, "nestedLtrRestores", {
		value = ContainerRightToLeft.nestedLtrRestores,
	})
	if _descriptor_23 then
		ContainerRightToLeft.nestedLtrRestores = _descriptor_23.value
	end
	ContainerRightToLeft = Tag("Studio")(ContainerRightToLeft) or ContainerRightToLeft
end
return ContainerRightToLeft
