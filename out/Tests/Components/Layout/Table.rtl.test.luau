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
local Table = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Table").Table
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local settleFrames = _layout.settleFrames
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local assertOrderedLeftToRight = _direction.assertOrderedLeftToRight
local assertOrderedRightToLeft = _direction.assertOrderedRightToLeft
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local WIDTH = 600
local HEIGHT = 300
local HEADS = { "Name", "Role", "Level" }
local function tableFixture(mirror)
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#HEADS)
	local _callback = function(text)
		return React.createElement(Table.Head, {
			text = text,
		})
	end
	for _k, _v in HEADS do
		_newValue[_k] = _callback(_v, _k - 1, HEADS)
	end
	-- ▲ ReadonlyArray.map ▲
	return React.createElement(Table, {
		mirror = mirror,
	}, React.createElement(Table.Header, nil, React.createElement(Table.Row, nil, _newValue)), React.createElement(Table.Body, nil, React.createElement(Table.Row, nil, React.createElement(Table.Cell, {
		text = "Ada",
	}), React.createElement(Table.Cell, {
		text = "Pilot",
	}), React.createElement(Table.Cell, {
		text = "7",
	}))))
end
local function labelWithText(root, text)
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("TextLabel") and descendant.Text == text and descendant.AbsoluteSize.X > 0 then
			return descendant
		end
	end
	return Assert:fail(`Expected a laid-out TextLabel reading "{text}" under {root:GetFullName()}`)
end
local function heads(host)
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#HEADS)
	local _callback = function(text)
		return labelWithText(host, text)
	end
	for _k, _v in HEADS do
		_newValue[_k] = _callback(_v, _k - 1, HEADS)
	end
	-- ▲ ReadonlyArray.map ▲
	return _newValue
end
local function containerOf(label)
	local current = label
	while current ~= nil and current.Name ~= "TableHead" and current.Name ~= "TableCell" do
		current = current.Parent
	end
	return current
end
local function ready(host)
	guiNamed(host, "TableBody")
	labelWithText(host, "Level")
	settleFrames(5)
end
local TableRightToLeft
do
	TableRightToLeft = setmetatable({}, {
		__tostring = function()
			return "TableRightToLeft"
		end,
	})
	TableRightToLeft.__index = TableRightToLeft
	function TableRightToLeft.new(...)
		local self = setmetatable({}, TableRightToLeft)
		return self:constructor(...) or self
	end
	function TableRightToLeft:constructor()
	end
	function TableRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = WIDTH,
			height = HEIGHT,
			build = function(mirror)
				return tableFixture(mirror)
			end,
			ready = function(mounted)
				return ready(mounted.host)
			end,
			settle = 10,
			verify = function(host)
				local name = containerOf(labelWithText(host, "Name"))
				local layout = name:FindFirstChild("TableCellLayout")
				Assert:equal(name.LayoutOrder, 0, "cell container LayoutOrder stays unset")
				Assert:equal(layout.HorizontalAlignment, Enum.HorizontalAlignment.Left)
				assertOrderedLeftToRight(heads(host), "ltr columns")
			end,
		})
	end
	function TableRightToLeft:columnsReversed()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", tableFixture()), function(mounted)
			ready(mounted.host)
			local headLabels = heads(mounted.host)
			local _exp = { "Ada", "Pilot", "7" }
			-- ▼ ReadonlyArray.map ▼
			local _newValue = table.create(#_exp)
			local _callback = function(text)
				return labelWithText(mounted.host, text)
			end
			for _k, _v in _exp do
				_newValue[_k] = _callback(_v, _k - 1, _exp)
			end
			-- ▲ ReadonlyArray.map ▲
			local cellLabels = _newValue
			-- ▼ ReadonlyArray.map ▼
			local _newValue_1 = table.create(#headLabels)
			for _k, _v in headLabels do
				_newValue_1[_k] = containerOf(_v, _k - 1, headLabels)
			end
			-- ▲ ReadonlyArray.map ▲
			local containers = _newValue_1
			assertOrderedRightToLeft(headLabels, "header")
			assertOrderedRightToLeft(cellLabels, "body")
			Assert:equal(containers[1].LayoutOrder, 0)
			Assert:equal(containers[2].LayoutOrder, -1)
			Assert:equal(containers[3].LayoutOrder, -2)
			Assert:equal((containers[1]:FindFirstChild("TableCellLayout")).HorizontalAlignment, Enum.HorizontalAlignment.Right)
			Assert["true"](Assert, math.abs(cellLabels[1].AbsolutePosition.X - headLabels[1].AbsolutePosition.X) <= containers[1].AbsoluteSize.X, "Ada stays under the Name column")
		end)
	end
	function TableRightToLeft:mirrorOffReverts()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", tableFixture(false)), function(mounted)
			ready(mounted.host)
			assertOrderedLeftToRight(heads(mounted.host), "mirror off")
		end)
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", tableFixture())), function(mounted)
			ready(mounted.host)
			assertOrderedLeftToRight(heads(mounted.host), "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the table is identical")
	local _descriptor = Test(TableRightToLeft, "ltrUnchanged", {
		value = TableRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		TableRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(TableRightToLeft, "ltrUnchanged", {
		value = TableRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		TableRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(TableRightToLeft, "ltrUnchanged", {
		value = TableRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		TableRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl column 1 is rightmost in both the header and the body, and cells align to the right")
	local _descriptor_3 = Test(TableRightToLeft, "columnsReversed", {
		value = TableRightToLeft.columnsReversed,
	})
	if _descriptor_3 then
		TableRightToLeft.columnsReversed = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(TableRightToLeft, "columnsReversed", {
		value = TableRightToLeft.columnsReversed,
	})
	if _descriptor_4 then
		TableRightToLeft.columnsReversed = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(TableRightToLeft, "columnsReversed", {
		value = TableRightToLeft.columnsReversed,
	})
	if _descriptor_5 then
		TableRightToLeft.columnsReversed = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("With mirror off, or under a nested ltr provider, column 1 stays leftmost")
	local _descriptor_6 = Test(TableRightToLeft, "mirrorOffReverts", {
		value = TableRightToLeft.mirrorOffReverts,
	})
	if _descriptor_6 then
		TableRightToLeft.mirrorOffReverts = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(TableRightToLeft, "mirrorOffReverts", {
		value = TableRightToLeft.mirrorOffReverts,
	})
	if _descriptor_7 then
		TableRightToLeft.mirrorOffReverts = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(TableRightToLeft, "mirrorOffReverts", {
		value = TableRightToLeft.mirrorOffReverts,
	})
	if _descriptor_8 then
		TableRightToLeft.mirrorOffReverts = _descriptor_8.value
	end
	TableRightToLeft = Tag("Studio")(TableRightToLeft) or TableRightToLeft
end
return TableRightToLeft
