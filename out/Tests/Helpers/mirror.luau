-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local Assert = TS.import(script, TS.getModule(script, "@rbxts", "lunit").out).Assert
local HStack = TS.import(script, script.Parent.Parent.Parent, "Components", "Layout", "HStack").HStack
local _layout = TS.import(script, script.Parent, "layout")
local settleFrames = _layout.settleFrames
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent, "direction")
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local HOST_HEIGHT = 600
local MOUNT_WIDTH = 300
local RESIZE_WIDTHS = { 400, 200, 500, 250, 300 }
local SETTLE_FRAMES = 20
local WALK_FRAMES = 8
local QUIET_FRAMES = 10
local DRIFT_FRAMES = 5
local MAX_ORDER_WRITES = 16
local CELLS = { { "A", 100, 20 }, { "B", 100, 60 }, { "C", 200, 60 }, { "D", 200, 20 }, { "E", 100, 40 }, { "F", 150, 20 } }
local UNIFORM_CELLS = { { "A", 100, 20 }, { "B", 100, 60 }, { "C", 100, 60 }, { "D", 100, 20 }, { "E", 100, 40 }, { "F", 100, 20 } }
-- ▼ ReadonlyArray.map ▼
local _newValue = table.create(#CELLS)
local _callback = function(_param)
	local name = _param[1]
	return name
end
for _k, _v in CELLS do
	_newValue[_k] = _callback(_v, _k - 1, CELLS)
end
-- ▲ ReadonlyArray.map ▲
local CELL_NAMES = _newValue
local function stackApp(direction, shape, wraps, sizes)
	if wraps == nil then
		wraps = true
	end
	if sizes == nil then
		sizes = CELLS
	end
	local auto = shape == "auto"
	local _exp = direction
	-- ▼ ReadonlyArray.map ▼
	local _newValue_1 = table.create(#sizes)
	local _callback_1 = function(_param)
		local name = _param[1]
		local width = _param[2]
		local height = _param[3]
		return React.createElement("frame", {
			key = name,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(width, height),
		})
	end
	for _k, _v in sizes do
		_newValue_1[_k] = _callback_1(_v, _k - 1, sizes)
	end
	-- ▲ ReadonlyArray.map ▲
	return withDirection(_exp, React.createElement("frame", {
		key = "Stack",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, if auto then 0 else 400),
		AutomaticSize = if auto then Enum.AutomaticSize.Y else Enum.AutomaticSize.None,
	}, React.createElement(HStack, {
		Wraps = wraps,
		Padding = UDim.new(0, 0),
	}, _newValue_1)))
end
local function cells(host)
	-- ▼ ReadonlyArray.map ▼
	local _newValue_1 = table.create(#CELL_NAMES)
	local _callback_1 = function(name)
		return guiNamed(host, name)
	end
	for _k, _v in CELL_NAMES do
		_newValue_1[_k] = _callback_1(_v, _k - 1, CELL_NAMES)
	end
	-- ▲ ReadonlyArray.map ▲
	return _newValue_1
end
local function lineTops(host)
	local origin = guiNamed(host, "Stack").AbsolutePosition.Y
	local _exp = cells(host)
	-- ▼ ReadonlyArray.map ▼
	local _newValue_1 = table.create(#_exp)
	local _callback_1 = function(cell)
		return math.round(cell.AbsolutePosition.Y - origin)
	end
	for _k, _v in _exp do
		_newValue_1[_k] = _callback_1(_v, _k - 1, _exp)
	end
	-- ▲ ReadonlyArray.map ▲
	return _newValue_1
end
local function describeTops(tops)
	-- ▼ ReadonlyArray.map ▼
	local _newValue_1 = table.create(#CELL_NAMES)
	local _callback_1 = function(name, index)
		return `{name}={tops[index + 1]}`
	end
	for _k, _v in CELL_NAMES do
		_newValue_1[_k] = _callback_1(_v, _k - 1, CELL_NAMES)
	end
	-- ▲ ReadonlyArray.map ▲
	return table.concat(_newValue_1, "|")
end
local function mirroredOrders(tops)
	local count = #tops
	local starts = { 0 }
	do
		local index = 1
		local _shouldIncrement = false
		while true do
			if _shouldIncrement then
				index += 1
			else
				_shouldIncrement = true
			end
			if not (index < count) then
				break
			end
			if tops[index + 1] ~= tops[index] then
				local _index = index
				table.insert(starts, _index)
			end
		end
	end
	local firstFinish = if #starts > 1 then starts[2] - 1 else count - 1
	-- ▼ ReadonlyArray.map ▼
	local _newValue_1 = table.create(#CELL_NAMES)
	local _callback_1 = function(name, index)
		local start = 0
		local finish = count - 1
		for _, lineStart in starts do
			if lineStart <= index then
				start = lineStart
			else
				finish = lineStart - 1
				break
			end
		end
		return `{name}={start + finish - index - firstFinish}`
	end
	for _k, _v in CELL_NAMES do
		_newValue_1[_k] = _callback_1(_v, _k - 1, CELL_NAMES)
	end
	-- ▲ ReadonlyArray.map ▲
	return table.concat(_newValue_1, "|")
end
local function layoutOrders(host)
	local _exp = cells(host)
	-- ▼ ReadonlyArray.map ▼
	local _newValue_1 = table.create(#_exp)
	local _callback_1 = function(cell)
		return `{cell.Name}={cell.LayoutOrder}`
	end
	for _k, _v in _exp do
		_newValue_1[_k] = _callback_1(_v, _k - 1, _exp)
	end
	-- ▲ ReadonlyArray.map ▲
	return table.concat(_newValue_1, "|")
end
local function walkWidths(mounted, frames, visit)
	visit(MOUNT_WIDTH)
	for _, width in RESIZE_WIDTHS do
		mounted.resize(width, HOST_HEIGHT)
		settleFrames(frames)
		visit(width)
	end
end
local function ltrLineTops(shape, sizes)
	local tops = {}
	withMounted(MOUNT_WIDTH, HOST_HEIGHT, stackApp("ltr", shape, true, sizes), function(mounted)
		guiNamed(mounted.host, "F")
		settleFrames(WALK_FRAMES)
		walkWidths(mounted, WALK_FRAMES, function()
			local _arg0 = lineTops(mounted.host)
			table.insert(tops, _arg0)
			return #tops
		end)
	end)
	return tops
end
local function assertSettled(mounted, width, orders, tops)
	settleFrames(DRIFT_FRAMES)
	Assert:equal(layoutOrders(mounted.host), orders, `LayoutOrder values drifted once settled at {width}px`)
	Assert:equal(describeTops(lineTops(mounted.host)), tops, `line tops drifted once settled at {width}px`)
end
return {
	stackApp = stackApp,
	cells = cells,
	lineTops = lineTops,
	describeTops = describeTops,
	mirroredOrders = mirroredOrders,
	layoutOrders = layoutOrders,
	walkWidths = walkWidths,
	ltrLineTops = ltrLineTops,
	assertSettled = assertSettled,
	HOST_HEIGHT = HOST_HEIGHT,
	MOUNT_WIDTH = MOUNT_WIDTH,
	RESIZE_WIDTHS = RESIZE_WIDTHS,
	SETTLE_FRAMES = SETTLE_FRAMES,
	WALK_FRAMES = WALK_FRAMES,
	QUIET_FRAMES = QUIET_FRAMES,
	DRIFT_FRAMES = DRIFT_FRAMES,
	MAX_ORDER_WRITES = MAX_ORDER_WRITES,
	CELLS = CELLS,
	UNIFORM_CELLS = UNIFORM_CELLS,
	CELL_NAMES = CELL_NAMES,
}
