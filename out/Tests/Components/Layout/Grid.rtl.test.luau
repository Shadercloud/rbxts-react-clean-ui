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
local Grid = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Grid").Grid
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local assertAlignedLeft = _layout.assertAlignedLeft
local assertAlignedRight = _layout.assertAlignedRight
local waitForDescendant = _layout.waitForDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local assertLtrUnchanged = _direction.assertLtrUnchanged
local assertOrderedLeftToRight = _direction.assertOrderedLeftToRight
local assertOrderedRightToLeft = _direction.assertOrderedRightToLeft
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local WIDTH = 300
local HEIGHT = 400
local NAMES = { "Cell1", "Cell2", "Cell3", "Cell4", "Cell5" }
local function grid(mirror)
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#NAMES)
	local _callback = function(name)
		return React.createElement("frame", {
			key = name,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 30),
		})
	end
	for _k, _v in NAMES do
		_newValue[_k] = _callback(_v, _k - 1, NAMES)
	end
	-- ▲ ReadonlyArray.map ▲
	return React.createElement(Grid, {
		cols = 3,
		mirror = mirror,
	}, _newValue)
end
local function waitForLock(mounted)
	return waitForDescendant(mounted.host, "GridLayout", function(layout)
		return layout.FillDirectionMaxCells == 3
	end)
end
local function cells(root)
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#NAMES)
	local _callback = function(name)
		return guiNamed(root, name)
	end
	for _k, _v in NAMES do
		_newValue[_k] = _callback(_v, _k - 1, NAMES)
	end
	-- ▲ ReadonlyArray.map ▲
	return _newValue
end
local function cellOf(content)
	return content.Parent
end
local GridRightToLeft
do
	GridRightToLeft = setmetatable({}, {
		__tostring = function()
			return "GridRightToLeft"
		end,
	})
	GridRightToLeft.__index = GridRightToLeft
	function GridRightToLeft.new(...)
		local self = setmetatable({}, GridRightToLeft)
		return self:constructor(...) or self
	end
	function GridRightToLeft:constructor()
	end
	function GridRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = WIDTH,
			height = HEIGHT,
			build = function(mirror)
				return grid(mirror)
			end,
			ready = function(mounted)
				return waitForLock(mounted)
			end,
			settle = 15,
			verify = function(host)
				local layout = waitForDescendant(host, "GridLayout", function()
					return true
				end)
				local _exp = cells(host)
				-- ▼ ReadonlyArray.map ▼
				local _newValue = table.create(#_exp)
				local _callback = function(content)
					return cellOf(content).LayoutOrder
				end
				for _k, _v in _exp do
					_newValue[_k] = _callback(_v, _k - 1, _exp)
				end
				-- ▲ ReadonlyArray.map ▲
				local orders = _newValue
				Assert:equal(layout.StartCorner, Enum.StartCorner.TopLeft)
				Assert:equal(layout.HorizontalAlignment, Enum.HorizontalAlignment.Left)
				Assert:equal(table.concat(orders, ","), "0,1,2,3,4", "cell LayoutOrder is the 0-based index")
			end,
		})
	end
	function GridRightToLeft:startsTopRight()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", grid()), function(mounted)
			local layout = waitForLock(mounted)
			local gridFrame = guiNamed(mounted.host, "Grid")
			local _binding_1 = cells(mounted.host)
			local c1 = _binding_1[1]
			local c2 = _binding_1[2]
			local c3 = _binding_1[3]
			local c4 = _binding_1[4]
			Assert:equal(layout.StartCorner, Enum.StartCorner.TopRight)
			Assert:equal(layout.HorizontalAlignment, Enum.HorizontalAlignment.Right)
			assertAlignedRight(cellOf(c1), gridFrame, 1, "Cell1 in the top-right cell")
			assertOrderedRightToLeft({ c1, c2, c3 }, "first row")
			Assert["true"](Assert, c4.AbsolutePosition.Y > c1.AbsolutePosition.Y, "rows still go top to bottom")
		end)
	end
	function GridRightToLeft:shortRowHugsRight()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", grid()), function(mounted)
			waitForLock(mounted)
			local gridFrame = guiNamed(mounted.host, "Grid")
			local _binding_1 = cells(mounted.host)
			local c1 = _binding_1[1]
			local c4 = _binding_1[4]
			local c5 = _binding_1[5]
			assertAlignedRight(cellOf(c4), gridFrame, 1, "Cell4 starts the last row at the right edge")
			assertLeftOf(c5, c4, "Cell5 left of Cell4")
			Assert["true"](Assert, math.abs(c4.AbsolutePosition.X - c1.AbsolutePosition.X) <= 1, "Cell4 sits under Cell1")
		end)
	end
	function GridRightToLeft:mirrorOffReverts()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", grid(false)), function(mounted)
			local layout = waitForLock(mounted)
			local gridFrame = guiNamed(mounted.host, "Grid")
			local _binding_1 = cells(mounted.host)
			local c1 = _binding_1[1]
			local c2 = _binding_1[2]
			local c3 = _binding_1[3]
			Assert:equal(layout.StartCorner, Enum.StartCorner.TopLeft)
			assertAlignedLeft(cellOf(c1), gridFrame, 1, "Cell1 in the top-left cell")
			assertOrderedLeftToRight({ c1, c2, c3 }, "first row")
		end)
	end
	function GridRightToLeft:nestedLtrRestores()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", grid())), function(mounted)
			waitForLock(mounted)
			local _binding_1 = cells(mounted.host)
			local c1 = _binding_1[1]
			local c2 = _binding_1[2]
			local c3 = _binding_1[3]
			assertOrderedLeftToRight({ c1, c2, c3 }, "first row")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the locked grid is identical")
	local _descriptor = Test(GridRightToLeft, "ltrUnchanged", {
		value = GridRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		GridRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(GridRightToLeft, "ltrUnchanged", {
		value = GridRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		GridRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(GridRightToLeft, "ltrUnchanged", {
		value = GridRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		GridRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the grid starts at the top right corner and each row reads right to left")
	local _descriptor_3 = Test(GridRightToLeft, "startsTopRight", {
		value = GridRightToLeft.startsTopRight,
	})
	if _descriptor_3 then
		GridRightToLeft.startsTopRight = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(GridRightToLeft, "startsTopRight", {
		value = GridRightToLeft.startsTopRight,
	})
	if _descriptor_4 then
		GridRightToLeft.startsTopRight = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(GridRightToLeft, "startsTopRight", {
		value = GridRightToLeft.startsTopRight,
	})
	if _descriptor_5 then
		GridRightToLeft.startsTopRight = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl a short last row hugs the right edge")
	local _descriptor_6 = Test(GridRightToLeft, "shortRowHugsRight", {
		value = GridRightToLeft.shortRowHugsRight,
	})
	if _descriptor_6 then
		GridRightToLeft.shortRowHugsRight = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(GridRightToLeft, "shortRowHugsRight", {
		value = GridRightToLeft.shortRowHugsRight,
	})
	if _descriptor_7 then
		GridRightToLeft.shortRowHugsRight = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(GridRightToLeft, "shortRowHugsRight", {
		value = GridRightToLeft.shortRowHugsRight,
	})
	if _descriptor_8 then
		GridRightToLeft.shortRowHugsRight = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("With mirror off under rtl the grid fills from the top left again")
	local _descriptor_9 = Test(GridRightToLeft, "mirrorOffReverts", {
		value = GridRightToLeft.mirrorOffReverts,
	})
	if _descriptor_9 then
		GridRightToLeft.mirrorOffReverts = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(GridRightToLeft, "mirrorOffReverts", {
		value = GridRightToLeft.mirrorOffReverts,
	})
	if _descriptor_10 then
		GridRightToLeft.mirrorOffReverts = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(GridRightToLeft, "mirrorOffReverts", {
		value = GridRightToLeft.mirrorOffReverts,
	})
	if _descriptor_11 then
		GridRightToLeft.mirrorOffReverts = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("A nested ltr provider inside an rtl root fills the grid from the top left")
	local _descriptor_12 = Test(GridRightToLeft, "nestedLtrRestores", {
		value = GridRightToLeft.nestedLtrRestores,
	})
	if _descriptor_12 then
		GridRightToLeft.nestedLtrRestores = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(GridRightToLeft, "nestedLtrRestores", {
		value = GridRightToLeft.nestedLtrRestores,
	})
	if _descriptor_13 then
		GridRightToLeft.nestedLtrRestores = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(GridRightToLeft, "nestedLtrRestores", {
		value = GridRightToLeft.nestedLtrRestores,
	})
	if _descriptor_14 then
		GridRightToLeft.nestedLtrRestores = _descriptor_14.value
	end
	GridRightToLeft = Tag("Studio")(GridRightToLeft) or GridRightToLeft
end
return GridRightToLeft
