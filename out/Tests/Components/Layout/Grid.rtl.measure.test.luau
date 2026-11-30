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
local Each = _binding.Each
local Grid = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Grid").Grid
local CleanUiProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "app.provider").CleanUiProvider
local DefaultTheme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme").DefaultTheme
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local mountInScreenGui = _layout.mountInScreenGui
local settleFrames = _layout.settleFrames
local waitForDescendant = _layout.waitForDescendant
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertSnapshotsEqual = _direction.assertSnapshotsEqual
local snapshotTree = _direction.snapshotTree
local WIDTH = 360
local HEIGHT = 600
local CELL_HEIGHT = 30
local PASS_BUDGET_FRAMES = 240
local LOCK_SETTLE_FRAMES = 5
local QUIET_FRAMES = 30
local TOLERANCE = 1
local function cellNames(count)
	local names = {}
	do
		local index = 1
		local _shouldIncrement = false
		while true do
			if _shouldIncrement then
				index += 1
			else
				_shouldIncrement = true
			end
			if not (index <= count) then
				break
			end
			local _arg0 = `Cell{index}`
			table.insert(names, _arg0)
		end
	end
	return names
end
local function fixture(direction, cols, count)
	local _exp = cellNames(count)
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#_exp)
	local _callback = function(name)
		return React.createElement("frame", {
			key = name,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, CELL_HEIGHT),
		})
	end
	for _k, _v in _exp do
		_newValue[_k] = _callback(_v, _k - 1, _exp)
	end
	-- ▲ ReadonlyArray.map ▲
	return React.createElement(CleanUiProvider, {
		theme = DefaultTheme,
		toasts = false,
		direction = direction,
	}, React.createElement("frame", {
		key = "AutoParent",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, React.createElement(Grid, {
		cols = cols,
	}, _newValue)))
end
local function gridLayoutOf(gridFrame)
	return gridFrame:FindFirstChildWhichIsA("UIGridStyleLayout")
end
local function readStartCorner(layout)
	local ok, value = pcall(function()
		return layout.StartCorner
	end)
	return if ok then value else nil
end
local function capturePass(gridFrame, layout, count)
	local cells = {}
	for _, name in cellNames(count) do
		local content = gridFrame:FindFirstChild(name, true)
		if content == nil then
			return nil
		end
		local cell = content.Parent
		if cell == nil or not cell:IsA("GuiObject") or cell.AbsoluteSize.Y <= 0 then
			return nil
		end
		local _arg0 = {
			name = name,
			left = cell.AbsolutePosition.X,
			right = cell.AbsolutePosition.X + cell.AbsoluteSize.X,
			top = cell.AbsolutePosition.Y,
			centerX = cell.AbsolutePosition.X + cell.AbsoluteSize.X / 2,
		}
		table.insert(cells, _arg0)
	end
	return {
		layoutName = layout.Name,
		layoutClass = layout.ClassName,
		startCorner = readStartCorner(layout),
		horizontalAlignment = layout.HorizontalAlignment,
		verticalAlignment = layout.VerticalAlignment,
		gridLeft = gridFrame.AbsolutePosition.X,
		gridRight = gridFrame.AbsolutePosition.X + gridFrame.AbsoluteSize.X,
		cells = cells,
	}
end
local function capturePasses(direction, cols, count)
	local mounted = mountInScreenGui(WIDTH, HEIGHT, React.createElement("frame", {
		key = "Empty",
		BackgroundTransparency = 1,
	}))
	local result = {}
	TS.try(function()
		mounted.update(fixture(direction, cols, count))
		for frame = 0, PASS_BUDGET_FRAMES - 1 do
			local gridFrame = mounted.host:FindFirstChild("Grid", true)
			if gridFrame ~= nil and gridFrame:IsA("GuiObject") then
				local measureLayout = gridFrame:FindFirstChild("GridMeasureLayout")
				if measureLayout ~= nil then
					local capture = capturePass(gridFrame, measureLayout, count)
					if capture ~= nil then
						result.measure = capture
					end
				end
				local lockLayout = gridFrame:FindFirstChild("GridLayout")
				if lockLayout ~= nil and lockLayout.FillDirectionMaxCells == cols then
					settleFrames(LOCK_SETTLE_FRAMES)
					local settledLayout = gridLayoutOf(gridFrame)
					if settledLayout ~= nil then
						result.locked = capturePass(gridFrame, settledLayout, count)
					end
					break
				end
			end
			task.wait()
		end
	end, nil, function()
		mounted.unmount()
	end)
	return result
end
local function describeCells(pass)
	local _exp = pass.cells
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#_exp)
	local _callback = function(cell)
		return string.format("%s(%.0f,%.0f)", cell.name, cell.left, cell.top)
	end
	for _k, _v in _exp do
		_newValue[_k] = _callback(_v, _k - 1, _exp)
	end
	-- ▲ ReadonlyArray.map ▲
	return table.concat(_newValue, " ")
end
local function assertReadingOrder(pass, cols, direction, label)
	local cells = pass.cells
	local layout = `{label} via {pass.layoutName}:{pass.layoutClass} [{describeCells(pass)}]`
	if direction == "rtl" then
		Assert["true"](Assert, math.abs(cells[1].right - pass.gridRight) <= TOLERANCE, `{layout}: expected {cells[1].name} in the top-right cell (right edge {cells[1].right} vs grid {pass.gridRight})`)
	else
		Assert["true"](Assert, math.abs(cells[1].left - pass.gridLeft) <= TOLERANCE, `{layout}: expected {cells[1].name} in the top-left cell (left edge {cells[1].left} vs grid {pass.gridLeft})`)
	end
	for index = 1, #cells - 1 do
		local previous = cells[index]
		local current = cells[index + 1]
		if index % cols == 0 then
			Assert["true"](Assert, current.top > previous.top + TOLERANCE, `{layout}: expected {current.name} to start a row below {previous.name}`)
		else
			Assert["true"](Assert, math.abs(current.top - previous.top) <= TOLERANCE, `{layout}: expected {current.name} on the same row as {previous.name}`)
			local inOrder = if direction == "rtl" then current.centerX < previous.centerX - 0.5 else current.centerX > previous.centerX + 0.5
			Assert["true"](Assert, inOrder, `{layout}: expected {current.name} {if direction == "rtl" then "left" else "right"} of {previous.name}`)
		end
	end
end
local function assertStartCorner(pass, direction, label)
	local layout = `{label} via {pass.layoutName}:{pass.layoutClass}`
	local rtl = direction == "rtl"
	if pass.startCorner ~= nil then
		Assert:equal(pass.startCorner, if rtl then Enum.StartCorner.TopRight else Enum.StartCorner.TopLeft, `{layout}: StartCorner`)
	else
		Assert:equal(pass.horizontalAlignment, if rtl then Enum.HorizontalAlignment.Right else Enum.HorizontalAlignment.Left, `{layout}: HorizontalAlignment of a layout without a StartCorner`)
		Assert:equal(pass.verticalAlignment, Enum.VerticalAlignment.Top, `{layout}: VerticalAlignment of a layout without a StartCorner`)
	end
end
local function waitForSettledLock(host, cols)
	waitForDescendant(host, "GridLayout", function(layout)
		return layout.FillDirectionMaxCells == cols
	end, `Timed out waiting for the Grid to lock with cols={cols}`)
	settleFrames(QUIET_FRAMES)
	local gridFrame = host:FindFirstChild("Grid", true)
	Assert:notUndefined(gridFrame, "Expected to find the Grid's root frame")
	return gridFrame
end
local function layoutSnapshot(host)
	local gridFrame = host:FindFirstChild("Grid", true)
	Assert:notUndefined(gridFrame, "Expected to find the Grid's root frame")
	local layout = gridLayoutOf(gridFrame)
	Assert:notUndefined(layout, "Expected the Grid to render a layout object")
	return snapshotTree(layout, {
		geometry = false,
	})
end
local GridRightToLeftMeasure
do
	GridRightToLeftMeasure = setmetatable({}, {
		__tostring = function()
			return "GridRightToLeftMeasure"
		end,
	})
	GridRightToLeftMeasure.__index = GridRightToLeftMeasure
	function GridRightToLeftMeasure.new(...)
		local self = setmetatable({}, GridRightToLeftMeasure)
		return self:constructor(...) or self
	end
	function GridRightToLeftMeasure:constructor()
	end
	function GridRightToLeftMeasure:passesAgree(direction, cols, count)
		local result = capturePasses(direction, cols, count)
		local label = `{direction} cols={cols} cells={count}`
		Assert:notUndefined(result.measure, `{label}: never observed a laid-out measure pass before the lock`)
		Assert:notUndefined(result.locked, `{label}: the grid never locked`)
		assertStartCorner(result.measure, direction, `{label} measure pass`)
		assertStartCorner(result.locked, direction, `{label} locked pass`)
		assertReadingOrder(result.measure, cols, direction, `{label} measure pass`)
		assertReadingOrder(result.locked, cols, direction, `{label} locked pass`)
	end
	function GridRightToLeftMeasure:switchMatchesFresh(from, to)
		local cols = 3
		local count = 5
		local label = `{from} -> {to}`
		local fresh = mountInScreenGui(WIDTH, HEIGHT, fixture(to, cols, count))
		local freshFirst = {}
		local freshSettled = {}
		TS.try(function()
			freshFirst = layoutSnapshot(fresh.host)
			freshSettled = snapshotTree(waitForSettledLock(fresh.host, cols))
		end, nil, function()
			fresh.unmount()
		end)
		local switched = mountInScreenGui(WIDTH, HEIGHT, fixture(from, cols, count))
		local added = {}
		local connection
		TS.try(function()
			waitForSettledLock(switched.host, cols)
			connection = switched.host.DescendantAdded:Connect(function(descendant)
				if descendant:IsA("UIGridStyleLayout") then
					local _name = descendant.Name
					table.insert(added, _name)
				end
			end)
			switched.update(fixture(to, cols, count))
			local switchedFirst = layoutSnapshot(switched.host)
			local switchedSettled = snapshotTree(waitForSettledLock(switched.host, cols))
			assertSnapshotsEqual(freshFirst, switchedFirst, `{label} layout object one frame after the switch`)
			Assert["true"](Assert, table.find(added, "GridMeasureLayout") ~= nil, `{label}: a fresh mount starts with a GridMeasureLayout but the switched grid never re-measured (layouts added: {if #added > 0 then table.concat(added, ", ") else "none"})`)
			assertSnapshotsEqual(freshSettled, switchedSettled, `{label} settled grid`)
		end, nil, function()
			local _result = connection
			if _result ~= nil then
				_result:Disconnect()
			end
			switched.unmount()
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("In a content-sized parent the measure pass and the lock place cells in the same reading order")
	local _decorator_2 = Each({ { "rtl", 1, 4 }, { "rtl", 2, 4 }, { "rtl", 3, 5 }, { "ltr", 1, 4 }, { "ltr", 3, 5 } })
	local _descriptor = Test(GridRightToLeftMeasure, "passesAgree", {
		value = GridRightToLeftMeasure.passesAgree,
	})
	if _descriptor then
		GridRightToLeftMeasure.passesAgree = _descriptor.value
	end
	local _descriptor_1 = _decorator_2(GridRightToLeftMeasure, "passesAgree", {
		value = GridRightToLeftMeasure.passesAgree,
	})
	if _descriptor_1 then
		GridRightToLeftMeasure.passesAgree = _descriptor_1.value
	end
	local _descriptor_2 = _decorator_1(GridRightToLeftMeasure, "passesAgree", {
		value = GridRightToLeftMeasure.passesAgree,
	})
	if _descriptor_2 then
		GridRightToLeftMeasure.passesAgree = _descriptor_2.value
	end
	local _descriptor_3 = _decorator(GridRightToLeftMeasure, "passesAgree", {
		value = GridRightToLeftMeasure.passesAgree,
	})
	if _descriptor_3 then
		GridRightToLeftMeasure.passesAgree = _descriptor_3.value
	end
	local _decorator_3 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_4 = DisplayName("Switching direction on a locked grid re-measures and settles like a fresh mount in the new direction")
	local _decorator_5 = Each({ { "rtl", "ltr" }, { "ltr", "rtl" } })
	local _descriptor_4 = Test(GridRightToLeftMeasure, "switchMatchesFresh", {
		value = GridRightToLeftMeasure.switchMatchesFresh,
	})
	if _descriptor_4 then
		GridRightToLeftMeasure.switchMatchesFresh = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_5(GridRightToLeftMeasure, "switchMatchesFresh", {
		value = GridRightToLeftMeasure.switchMatchesFresh,
	})
	if _descriptor_5 then
		GridRightToLeftMeasure.switchMatchesFresh = _descriptor_5.value
	end
	local _descriptor_6 = _decorator_4(GridRightToLeftMeasure, "switchMatchesFresh", {
		value = GridRightToLeftMeasure.switchMatchesFresh,
	})
	if _descriptor_6 then
		GridRightToLeftMeasure.switchMatchesFresh = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_3(GridRightToLeftMeasure, "switchMatchesFresh", {
		value = GridRightToLeftMeasure.switchMatchesFresh,
	})
	if _descriptor_7 then
		GridRightToLeftMeasure.switchMatchesFresh = _descriptor_7.value
	end
	GridRightToLeftMeasure = Tag("Studio")(GridRightToLeftMeasure) or GridRightToLeftMeasure
end
return GridRightToLeftMeasure
