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
local HStack = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "HStack").HStack
local Container = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Container").Container
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local assertAlignedLeft = _layout.assertAlignedLeft
local assertAlignedRight = _layout.assertAlignedRight
local findDescendant = _layout.findDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local assertOrderedLeftToRight = _direction.assertOrderedLeftToRight
local assertOrderedRightToLeft = _direction.assertOrderedRightToLeft
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local WIDTH = 400
local HEIGHT = 200
local function child(name, order)
	return React.createElement("frame", {
		key = name,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(60, 30),
		LayoutOrder = order,
	})
end
local function stack(mirror, props)
	if props == nil then
		props = {}
	end
	return React.createElement("frame", {
		key = "Stack",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(WIDTH, 100),
	}, React.createElement(HStack, {
		mirror = mirror,
		HorizontalAlignment = props.HorizontalAlignment,
	}, React.createElement("uipadding", {
		key = "StackPadding",
	}), child("First", if props.orders then 1 else nil), child("Second", if props.orders then 2 else nil), React.createElement("textlabel", {
		key = "Third",
		Text = "Third",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(60, 30),
		LayoutOrder = if props.orders then 3 else nil,
	})))
end
local function componentStack()
	return React.createElement("frame", {
		key = "Stack",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(WIDTH, 100),
	}, React.createElement(HStack, nil, React.createElement(Container, {
		name = "First",
		Size = UDim2.fromOffset(60, 30),
	}), React.createElement(Container, {
		name = "Second",
		Size = UDim2.fromOffset(60, 30),
	}), React.createElement(Container, {
		name = "Third",
		Size = UDim2.fromOffset(60, 30),
	})))
end
local function wrapping()
	local _exp = { "A", "B", "C", "D", "E", "F", "G", "H" }
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#_exp)
	local _callback = function(name)
		return React.createElement(Container, {
			name = name,
			Size = UDim2.fromOffset(60, 30),
		})
	end
	for _k, _v in _exp do
		_newValue[_k] = _callback(_v, _k - 1, _exp)
	end
	-- ▲ ReadonlyArray.map ▲
	return React.createElement("frame", {
		key = "Stack",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(WIDTH, 200),
	}, React.createElement(HStack, {
		Wraps = true,
		Padding = UDim.new(0, 0),
	}, _newValue))
end
local function items(root, names)
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#names)
	local _callback = function(name)
		return guiNamed(root, name)
	end
	for _k, _v in names do
		_newValue[_k] = _callback(_v, _k - 1, names)
	end
	-- ▲ ReadonlyArray.map ▲
	return _newValue
end
local HStackRightToLeft
do
	HStackRightToLeft = setmetatable({}, {
		__tostring = function()
			return "HStackRightToLeft"
		end,
	})
	HStackRightToLeft.__index = HStackRightToLeft
	function HStackRightToLeft.new(...)
		local self = setmetatable({}, HStackRightToLeft)
		return self:constructor(...) or self
	end
	function HStackRightToLeft:constructor()
	end
	function HStackRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = WIDTH,
			height = HEIGHT,
			build = function(mirror)
				return stack(mirror)
			end,
			verify = function(host)
				local layout = findDescendant(host, "HStack")
				Assert:equal(layout.HorizontalAlignment, Enum.HorizontalAlignment.Left, "HorizontalAlignment stays the engine default")
				Assert:equal(findDescendant(host, "First").LayoutOrder, 0)
				Assert:equal(findDescendant(host, "Second").LayoutOrder, 0)
				Assert:equal(findDescendant(host, "Third").LayoutOrder, 0)
			end,
		})
	end
	function HStackRightToLeft:ordersFromRight()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack()), function(mounted)
			local stackFrame = guiNamed(mounted.host, "Stack")
			local _binding_1 = items(mounted.host, { "First", "Second", "Third" })
			local first = _binding_1[1]
			local second = _binding_1[2]
			local third = _binding_1[3]
			assertOrderedRightToLeft({ first, second, third }, "rtl order")
			assertAlignedRight(first, stackFrame, 1, "first child hugs the right edge")
			Assert:equal(findDescendant(mounted.host, "HStack").HorizontalAlignment, Enum.HorizontalAlignment.Right)
			Assert:equal(first.LayoutOrder, 0)
			Assert:equal(second.LayoutOrder, -1)
			Assert:equal(third.LayoutOrder, -2)
		end)
	end
	function HStackRightToLeft:componentsFromRight()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", componentStack()), function(mounted)
			local stackFrame = guiNamed(mounted.host, "Stack")
			local _binding_1 = items(mounted.host, { "First", "Second", "Third" })
			local first = _binding_1[1]
			local second = _binding_1[2]
			local third = _binding_1[3]
			assertOrderedRightToLeft({ first, second, third }, "rtl component order")
			assertAlignedRight(first, stackFrame, 1, "first component hugs the right edge")
			Assert:equal(first.LayoutOrder, 0)
			Assert:equal(second.LayoutOrder, -1)
			Assert:equal(third.LayoutOrder, -2)
		end)
	end
	function HStackRightToLeft:explicitOrderKept()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(nil, {
			orders = true,
		})), function(mounted)
			local stackFrame = guiNamed(mounted.host, "Stack")
			local _binding_1 = items(mounted.host, { "First", "Second", "Third" })
			local first = _binding_1[1]
			local second = _binding_1[2]
			local third = _binding_1[3]
			Assert:equal(first.LayoutOrder, 1)
			Assert:equal(second.LayoutOrder, 2)
			Assert:equal(third.LayoutOrder, 3)
			assertOrderedLeftToRight({ first, second, third }, "explicit order")
			assertAlignedRight(third, stackFrame, 1, "the row still hugs the right edge")
		end)
	end
	function HStackRightToLeft:explicitAlignmentFlips()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(nil, {
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
		})), function(mounted)
			local stackFrame = guiNamed(mounted.host, "Stack")
			local _binding_1 = items(mounted.host, { "First", "Second", "Third" })
			local first = _binding_1[1]
			local second = _binding_1[2]
			local third = _binding_1[3]
			Assert:equal(findDescendant(mounted.host, "HStack").HorizontalAlignment, Enum.HorizontalAlignment.Right)
			assertOrderedRightToLeft({ first, second, third }, "children reversed")
			assertAlignedRight(first, stackFrame, 1, "row starts at the right edge")
		end)
	end
	function HStackRightToLeft:explicitRightAndCenter()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(nil, {
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
		})), function(mounted)
			Assert:equal(findDescendant(mounted.host, "HStack").HorizontalAlignment, Enum.HorizontalAlignment.Left)
		end)
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(nil, {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		})), function(mounted)
			Assert:equal(findDescendant(mounted.host, "HStack").HorizontalAlignment, Enum.HorizontalAlignment.Center)
		end)
	end
	function HStackRightToLeft:explicitMirrorOff()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(false, {
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
		})), function(mounted)
			Assert:equal(findDescendant(mounted.host, "HStack").HorizontalAlignment, Enum.HorizontalAlignment.Left)
		end)
	end
	function HStackRightToLeft:mirrorOffReverts()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(false)), function(mounted)
			local stackFrame = guiNamed(mounted.host, "Stack")
			local _binding_1 = items(mounted.host, { "First", "Second", "Third" })
			local first = _binding_1[1]
			local second = _binding_1[2]
			local third = _binding_1[3]
			assertOrderedLeftToRight({ first, second, third }, "mirror off")
			assertAlignedLeft(first, stackFrame, 1, "first child at the left edge")
		end)
	end
	function HStackRightToLeft:nestedLtrRestores()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", stack())), function(mounted)
			local stackFrame = guiNamed(mounted.host, "Stack")
			local _binding_1 = items(mounted.host, { "First", "Second", "Third" })
			local first = _binding_1[1]
			local second = _binding_1[2]
			local third = _binding_1[3]
			assertOrderedLeftToRight({ first, second, third }, "nested ltr")
			assertAlignedLeft(first, stackFrame, 1, "first child at the left edge")
			Assert:equal(first.LayoutOrder, 0)
			Assert:equal(third.LayoutOrder, 0)
		end)
	end
	function HStackRightToLeft:wrapsFromRight()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", wrapping()), function(mounted)
			local stackFrame = guiNamed(mounted.host, "Stack")
			local cells = items(mounted.host, { "A", "B", "C", "D", "E", "F", "G", "H" })
			local top = math.huge
			for _, cell in cells do
				top = math.min(top, cell.AbsolutePosition.Y)
			end
			Assert:equal(cells[1].AbsolutePosition.Y, top, "A (the first child) must be on the top line")
			assertAlignedRight(cells[1], stackFrame, 1, "A starts the top line at the right edge")
			-- ▼ ReadonlyArray.filter ▼
			local _newValue = {}
			local _callback = function(cell)
				return cell.AbsolutePosition.Y == top
			end
			local _length = 0
			for _k, _v in cells do
				if _callback(_v, _k - 1, cells) == true then
					_length += 1
					_newValue[_length] = _v
				end
			end
			-- ▲ ReadonlyArray.filter ▲
			assertOrderedRightToLeft(_newValue, "top line")
			Assert["true"](Assert, cells[8].AbsolutePosition.Y > top, "H (the last child) wraps below")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the stack tree is identical")
	local _descriptor = Test(HStackRightToLeft, "ltrUnchanged", {
		value = HStackRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		HStackRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(HStackRightToLeft, "ltrUnchanged", {
		value = HStackRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		HStackRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(HStackRightToLeft, "ltrUnchanged", {
		value = HStackRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		HStackRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the first child sits at the right edge and the rest follow leftwards")
	local _descriptor_3 = Test(HStackRightToLeft, "ordersFromRight", {
		value = HStackRightToLeft.ordersFromRight,
	})
	if _descriptor_3 then
		HStackRightToLeft.ordersFromRight = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(HStackRightToLeft, "ordersFromRight", {
		value = HStackRightToLeft.ordersFromRight,
	})
	if _descriptor_4 then
		HStackRightToLeft.ordersFromRight = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(HStackRightToLeft, "ordersFromRight", {
		value = HStackRightToLeft.ordersFromRight,
	})
	if _descriptor_5 then
		HStackRightToLeft.ordersFromRight = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl library component children are reversed so the first one sits at the right edge")
	local _descriptor_6 = Test(HStackRightToLeft, "componentsFromRight", {
		value = HStackRightToLeft.componentsFromRight,
	})
	if _descriptor_6 then
		HStackRightToLeft.componentsFromRight = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(HStackRightToLeft, "componentsFromRight", {
		value = HStackRightToLeft.componentsFromRight,
	})
	if _descriptor_7 then
		HStackRightToLeft.componentsFromRight = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(HStackRightToLeft, "componentsFromRight", {
		value = HStackRightToLeft.componentsFromRight,
	})
	if _descriptor_8 then
		HStackRightToLeft.componentsFromRight = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("Children that set their own LayoutOrder keep it under rtl and are not flipped twice")
	local _descriptor_9 = Test(HStackRightToLeft, "explicitOrderKept", {
		value = HStackRightToLeft.explicitOrderKept,
	})
	if _descriptor_9 then
		HStackRightToLeft.explicitOrderKept = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(HStackRightToLeft, "explicitOrderKept", {
		value = HStackRightToLeft.explicitOrderKept,
	})
	if _descriptor_10 then
		HStackRightToLeft.explicitOrderKept = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(HStackRightToLeft, "explicitOrderKept", {
		value = HStackRightToLeft.explicitOrderKept,
	})
	if _descriptor_11 then
		HStackRightToLeft.explicitOrderKept = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("Under rtl an explicit Left alignment is read as start and flips to Right")
	local _descriptor_12 = Test(HStackRightToLeft, "explicitAlignmentFlips", {
		value = HStackRightToLeft.explicitAlignmentFlips,
	})
	if _descriptor_12 then
		HStackRightToLeft.explicitAlignmentFlips = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(HStackRightToLeft, "explicitAlignmentFlips", {
		value = HStackRightToLeft.explicitAlignmentFlips,
	})
	if _descriptor_13 then
		HStackRightToLeft.explicitAlignmentFlips = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(HStackRightToLeft, "explicitAlignmentFlips", {
		value = HStackRightToLeft.explicitAlignmentFlips,
	})
	if _descriptor_14 then
		HStackRightToLeft.explicitAlignmentFlips = _descriptor_14.value
	end
	local _decorator_10 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_11 = DisplayName("Under rtl an explicit Right alignment flips to Left and Center stays Center")
	local _descriptor_15 = Test(HStackRightToLeft, "explicitRightAndCenter", {
		value = HStackRightToLeft.explicitRightAndCenter,
	})
	if _descriptor_15 then
		HStackRightToLeft.explicitRightAndCenter = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_11(HStackRightToLeft, "explicitRightAndCenter", {
		value = HStackRightToLeft.explicitRightAndCenter,
	})
	if _descriptor_16 then
		HStackRightToLeft.explicitRightAndCenter = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_10(HStackRightToLeft, "explicitRightAndCenter", {
		value = HStackRightToLeft.explicitRightAndCenter,
	})
	if _descriptor_17 then
		HStackRightToLeft.explicitRightAndCenter = _descriptor_17.value
	end
	local _decorator_12 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_13 = DisplayName("With mirror off under rtl an explicit Left alignment is kept as Left")
	local _descriptor_18 = Test(HStackRightToLeft, "explicitMirrorOff", {
		value = HStackRightToLeft.explicitMirrorOff,
	})
	if _descriptor_18 then
		HStackRightToLeft.explicitMirrorOff = _descriptor_18.value
	end
	local _descriptor_19 = _decorator_13(HStackRightToLeft, "explicitMirrorOff", {
		value = HStackRightToLeft.explicitMirrorOff,
	})
	if _descriptor_19 then
		HStackRightToLeft.explicitMirrorOff = _descriptor_19.value
	end
	local _descriptor_20 = _decorator_12(HStackRightToLeft, "explicitMirrorOff", {
		value = HStackRightToLeft.explicitMirrorOff,
	})
	if _descriptor_20 then
		HStackRightToLeft.explicitMirrorOff = _descriptor_20.value
	end
	local _decorator_14 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_15 = DisplayName("With mirror off under rtl children run left to right from the left edge")
	local _descriptor_21 = Test(HStackRightToLeft, "mirrorOffReverts", {
		value = HStackRightToLeft.mirrorOffReverts,
	})
	if _descriptor_21 then
		HStackRightToLeft.mirrorOffReverts = _descriptor_21.value
	end
	local _descriptor_22 = _decorator_15(HStackRightToLeft, "mirrorOffReverts", {
		value = HStackRightToLeft.mirrorOffReverts,
	})
	if _descriptor_22 then
		HStackRightToLeft.mirrorOffReverts = _descriptor_22.value
	end
	local _descriptor_23 = _decorator_14(HStackRightToLeft, "mirrorOffReverts", {
		value = HStackRightToLeft.mirrorOffReverts,
	})
	if _descriptor_23 then
		HStackRightToLeft.mirrorOffReverts = _descriptor_23.value
	end
	local _decorator_16 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_17 = DisplayName("A nested ltr DirectionProvider inside an rtl root lays its stack out left to right again")
	local _descriptor_24 = Test(HStackRightToLeft, "nestedLtrRestores", {
		value = HStackRightToLeft.nestedLtrRestores,
	})
	if _descriptor_24 then
		HStackRightToLeft.nestedLtrRestores = _descriptor_24.value
	end
	local _descriptor_25 = _decorator_17(HStackRightToLeft, "nestedLtrRestores", {
		value = HStackRightToLeft.nestedLtrRestores,
	})
	if _descriptor_25 then
		HStackRightToLeft.nestedLtrRestores = _descriptor_25.value
	end
	local _descriptor_26 = _decorator_16(HStackRightToLeft, "nestedLtrRestores", {
		value = HStackRightToLeft.nestedLtrRestores,
	})
	if _descriptor_26 then
		HStackRightToLeft.nestedLtrRestores = _descriptor_26.value
	end
	local _decorator_18 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_19 = DisplayName("Under rtl a wrapping stack fills each line from the right and still stacks lines top to bottom")
	local _descriptor_27 = Test(HStackRightToLeft, "wrapsFromRight", {
		value = HStackRightToLeft.wrapsFromRight,
	})
	if _descriptor_27 then
		HStackRightToLeft.wrapsFromRight = _descriptor_27.value
	end
	local _descriptor_28 = _decorator_19(HStackRightToLeft, "wrapsFromRight", {
		value = HStackRightToLeft.wrapsFromRight,
	})
	if _descriptor_28 then
		HStackRightToLeft.wrapsFromRight = _descriptor_28.value
	end
	local _descriptor_29 = _decorator_18(HStackRightToLeft, "wrapsFromRight", {
		value = HStackRightToLeft.wrapsFromRight,
	})
	if _descriptor_29 then
		HStackRightToLeft.wrapsFromRight = _descriptor_29.value
	end
	HStackRightToLeft = Tag("Studio")(HStackRightToLeft) or HStackRightToLeft
end
return HStackRightToLeft
