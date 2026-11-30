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
local Row = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Row").Row
local Column = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Column").Column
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
local WIDTH = 600
local HEIGHT = 300
local function column(name, span)
	return React.createElement(Column, {
		name = name,
		span = span,
	}, React.createElement("frame", {
		key = `{name}Content`,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 40),
	}))
end
local function row(mirror, span)
	if span == nil then
		span = 3
	end
	return React.createElement(Row, {
		mirror = mirror,
	}, column("First", span), column("Second", span), column("Third", span))
end
local function columns(root)
	local _exp = { "First", "Second", "Third" }
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#_exp)
	local _callback = function(name)
		return guiNamed(root, name)
	end
	for _k, _v in _exp do
		_newValue[_k] = _callback(_v, _k - 1, _exp)
	end
	-- ▲ ReadonlyArray.map ▲
	return _newValue
end
local RowRightToLeft
do
	RowRightToLeft = setmetatable({}, {
		__tostring = function()
			return "RowRightToLeft"
		end,
	})
	RowRightToLeft.__index = RowRightToLeft
	function RowRightToLeft.new(...)
		local self = setmetatable({}, RowRightToLeft)
		return self:constructor(...) or self
	end
	function RowRightToLeft:constructor()
	end
	function RowRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = WIDTH,
			height = HEIGHT,
			build = function(mirror)
				return row(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "Third")
			end,
			verify = function(host)
				Assert:equal(findDescendant(host, "RowLayout").HorizontalAlignment, Enum.HorizontalAlignment.Left)
				for _, item in columns(host) do
					Assert:equal(item.LayoutOrder, 0, `{item.Name} LayoutOrder`)
				end
			end,
		})
	end
	function RowRightToLeft:columnsFromRight()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row()), function(mounted)
			local rowFrame = guiNamed(mounted.host, "Row")
			local _binding_1 = columns(mounted.host)
			local first = _binding_1[1]
			local second = _binding_1[2]
			local third = _binding_1[3]
			assertOrderedRightToLeft({ first, second, third }, "rtl columns")
			assertAlignedRight(first, rowFrame, 1, "first column at the right edge")
			Assert:equal(findDescendant(mounted.host, "RowLayout").HorizontalAlignment, Enum.HorizontalAlignment.Right)
			Assert:equal(first.LayoutOrder, 0)
			Assert:equal(second.LayoutOrder, -1)
			Assert:equal(third.LayoutOrder, -2)
		end)
	end
	function RowRightToLeft:wrapsFromRight()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row(nil, 6)), function(mounted)
			local rowFrame = guiNamed(mounted.host, "Row")
			local _binding_1 = columns(mounted.host)
			local first = _binding_1[1]
			local second = _binding_1[2]
			local third = _binding_1[3]
			Assert["true"](Assert, first.AbsolutePosition.Y <= second.AbsolutePosition.Y and first.AbsolutePosition.Y < third.AbsolutePosition.Y, `the first column must be on the top line (First y={first.AbsolutePosition.Y}, Second y={second.AbsolutePosition.Y}, Third y={third.AbsolutePosition.Y})`)
			assertAlignedRight(first, rowFrame, 1, "the top line starts at the right edge")
			assertOrderedRightToLeft({ first, second }, "top line")
			assertAlignedRight(third, rowFrame, 1, "the wrapped line starts at the right edge")
		end)
	end
	function RowRightToLeft:mirrorOffReverts()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", row(false)), function(mounted)
			local rowFrame = guiNamed(mounted.host, "Row")
			local _binding_1 = columns(mounted.host)
			local first = _binding_1[1]
			local second = _binding_1[2]
			local third = _binding_1[3]
			assertOrderedLeftToRight({ first, second, third }, "mirror off")
			assertAlignedLeft(first, rowFrame, 1, "first column at the left edge")
		end)
	end
	function RowRightToLeft:nestedLtrRestores()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", row())), function(mounted)
			assertOrderedLeftToRight(columns(mounted.host), "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the row is identical")
	local _descriptor = Test(RowRightToLeft, "ltrUnchanged", {
		value = RowRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		RowRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(RowRightToLeft, "ltrUnchanged", {
		value = RowRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		RowRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(RowRightToLeft, "ltrUnchanged", {
		value = RowRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		RowRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the first column is rightmost and a row short of 12 spans hugs the right edge")
	local _descriptor_3 = Test(RowRightToLeft, "columnsFromRight", {
		value = RowRightToLeft.columnsFromRight,
	})
	if _descriptor_3 then
		RowRightToLeft.columnsFromRight = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(RowRightToLeft, "columnsFromRight", {
		value = RowRightToLeft.columnsFromRight,
	})
	if _descriptor_4 then
		RowRightToLeft.columnsFromRight = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(RowRightToLeft, "columnsFromRight", {
		value = RowRightToLeft.columnsFromRight,
	})
	if _descriptor_5 then
		RowRightToLeft.columnsFromRight = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl columns that wrap start each line from the right and lines still go downwards")
	local _descriptor_6 = Test(RowRightToLeft, "wrapsFromRight", {
		value = RowRightToLeft.wrapsFromRight,
	})
	if _descriptor_6 then
		RowRightToLeft.wrapsFromRight = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(RowRightToLeft, "wrapsFromRight", {
		value = RowRightToLeft.wrapsFromRight,
	})
	if _descriptor_7 then
		RowRightToLeft.wrapsFromRight = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(RowRightToLeft, "wrapsFromRight", {
		value = RowRightToLeft.wrapsFromRight,
	})
	if _descriptor_8 then
		RowRightToLeft.wrapsFromRight = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("With mirror off under rtl columns run left to right from the left edge")
	local _descriptor_9 = Test(RowRightToLeft, "mirrorOffReverts", {
		value = RowRightToLeft.mirrorOffReverts,
	})
	if _descriptor_9 then
		RowRightToLeft.mirrorOffReverts = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(RowRightToLeft, "mirrorOffReverts", {
		value = RowRightToLeft.mirrorOffReverts,
	})
	if _descriptor_10 then
		RowRightToLeft.mirrorOffReverts = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(RowRightToLeft, "mirrorOffReverts", {
		value = RowRightToLeft.mirrorOffReverts,
	})
	if _descriptor_11 then
		RowRightToLeft.mirrorOffReverts = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("A nested ltr provider inside an rtl root lays columns out left to right")
	local _descriptor_12 = Test(RowRightToLeft, "nestedLtrRestores", {
		value = RowRightToLeft.nestedLtrRestores,
	})
	if _descriptor_12 then
		RowRightToLeft.nestedLtrRestores = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(RowRightToLeft, "nestedLtrRestores", {
		value = RowRightToLeft.nestedLtrRestores,
	})
	if _descriptor_13 then
		RowRightToLeft.nestedLtrRestores = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(RowRightToLeft, "nestedLtrRestores", {
		value = RowRightToLeft.nestedLtrRestores,
	})
	if _descriptor_14 then
		RowRightToLeft.nestedLtrRestores = _descriptor_14.value
	end
	RowRightToLeft = Tag("Studio")(RowRightToLeft) or RowRightToLeft
end
return RowRightToLeft
