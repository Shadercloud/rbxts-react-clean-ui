-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local ORDERABLE_HOST_TYPES = {
	["frame"] = true,
	["textlabel"] = true,
	["textbutton"] = true,
	["textbox"] = true,
	["imagelabel"] = true,
	["imagebutton"] = true,
	["scrollingframe"] = true,
	["viewportframe"] = true,
	["videoframe"] = true,
	["canvasgroup"] = true,
}
local function isOrderable(element)
	if element.type == React.Fragment then
		return false
	end
	local _type = element.type
	if type(_type) == "string" then
		local _arg0 = string.lower(element.type)
		return ORDERABLE_HOST_TYPES[_arg0] ~= nil
	end
	return true
end
local function sortEntries(entries)
	table.sort(entries, function(_param, _param_1)
		local a = _param[1]
		local b = _param_1[1]
		if type(a) == "number" and type(b) == "number" then
			return a < b
		end
		if type(a) == "number" then
			return true
		end
		if type(b) == "number" then
			return false
		end
		return tostring(a) < tostring(b)
	end)
end
local function mapOrderable(children, transform)
	local index = 0
	local visit
	visit = function(node)
		if React.isValidElement(node) then
			if not isOrderable(node) then
				return node
			end
			local _fn = transform
			local _exp = node
			local _original = index
			index += 1
			return _fn(_exp, _original)
		end
		local _node = node
		if not (type(_node) == "table") then
			return node
		end
		local source = node
		local entries = {}
		for key, value in pairs(source) do
			local _arg0 = { key, value }
			table.insert(entries, _arg0)
		end
		sortEntries(entries)
		local result = table.clone(source)
		local list = result
		for _, _binding in entries do
			local key = _binding[1]
			local value = _binding[2]
			local mapped = visit(value)
			if type(key) == "number" and list[key] == value then
				list[key] = mapped
			else
				result[key] = mapped
			end
		end
		return result
	end
	return visit(children)
end
local function countOrderable(children)
	local count = 0
	mapOrderable(children, function(element)
		count += 1
		return element
	end)
	return count
end
local SINGLE_LINE = { 0 }
local function lineEnd(index, count, lineStarts)
	local start = 0
	local finish = count - 1
	for _, lineStart in lineStarts do
		if lineStart <= index then
			start = lineStart
		else
			finish = lineStart - 1
			break
		end
	end
	return { start, finish }
end
local function lineOrder(index, count, lineStarts)
	local _binding = lineEnd(index, count, lineStarts)
	local start = _binding[1]
	local finish = _binding[2]
	local _binding_1 = lineEnd(0, count, lineStarts)
	local firstFinish = _binding_1[2]
	return start + finish - index - firstFinish
end
local function shouldReorder(children, count, lineStarts)
	local explicit = {}
	local injected = {}
	mapOrderable(children, function(element, index)
		local order = (element.props).LayoutOrder
		if order == nil then
			local _arg0 = lineOrder(index, count, lineStarts)
			injected[_arg0] = true
		elseif type(order) == "number" then
			table.insert(explicit, order)
		end
		return element
	end)
	-- ▼ ReadonlySet.size ▼
	local _size = 0
	for _ in injected do
		_size += 1
	end
	-- ▲ ReadonlySet.size ▲
	if _size == 0 then
		return false
	end
	for _, order in explicit do
		if injected[order] ~= nil then
			return false
		end
	end
	return true
end
local function ownsHost(layout, count)
	local host = layout.Parent
	if host == nil then
		return false
	end
	local items = 0
	for _, child in host:GetChildren() do
		if child ~= layout and child:IsA("UIGridStyleLayout") then
			return false
		end
		if child:IsA("GuiObject") then
			items += 1
		end
	end
	return items <= count
end
local function mirrorChildOrder(children, dir, lineStarts)
	if lineStarts == nil then
		lineStarts = SINGLE_LINE
	end
	if not dir.mirrored then
		return children
	end
	local count = countOrderable(children)
	return mapOrderable(children, function(element, index)
		local props = element.props
		if props.LayoutOrder ~= nil then
			return element
		end
		return React.cloneElement(element, {
			LayoutOrder = lineOrder(index, count, lineStarts),
		})
	end)
end
local function measureRows(items)
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#items)
	local _callback = function(entry)
		return {
			index = entry.index,
			top = entry.item.AbsolutePosition.Y,
			bottom = entry.item.AbsolutePosition.Y + entry.item.AbsoluteSize.Y,
		}
	end
	for _k, _v in items do
		_newValue[_k] = _callback(_v, _k - 1, items)
	end
	-- ▲ ReadonlyArray.map ▲
	local entries = _newValue
	table.sort(entries, function(a, b)
		return a.top < b.top
	end)
	local rows = {}
	for _, entry in entries do
		local row = rows[#rows]
		if row ~= nil and (entry.top <= row.top + 0.5 or entry.top < row.bottom - 0.5) then
			row.bottom = math.max(row.bottom, entry.bottom)
			row.first = math.min(row.first, entry.index)
		else
			local _arg0 = {
				top = entry.top,
				bottom = entry.bottom,
				first = entry.index,
			}
			table.insert(rows, _arg0)
		end
	end
	return rows
end
local function probeLineStarts(layout, count, lineStarts)
	local host = layout.Parent
	if host == nil then
		return nil
	end
	local indexByOrder = {}
	do
		local index = 0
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
			local _arg0 = lineOrder(index, count, lineStarts)
			local _index = index
			indexByOrder[_arg0] = _index
		end
	end
	local items = {}
	local seen = {}
	for _, child in host:GetChildren() do
		if not child:IsA("GuiObject") or not child.Visible then
			continue
		end
		local _layoutOrder = child.LayoutOrder
		local index = indexByOrder[_layoutOrder]
		if index == nil then
			continue
		end
		if seen[index] ~= nil then
			return nil
		end
		seen[index] = true
		local _arg0 = {
			item = child,
			index = index,
		}
		table.insert(items, _arg0)
	end
	if #items < 2 then
		return SINGLE_LINE
	end
	if #lineStarts == 1 and #measureRows(items) == 1 then
		return SINGLE_LINE
	end
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#items)
	local _callback = function(entry)
		return entry.item.LayoutOrder
	end
	for _k, _v in items do
		_newValue[_k] = _callback(_v, _k - 1, items)
	end
	-- ▲ ReadonlyArray.map ▲
	local orders = _newValue
	for _, entry in items do
		entry.item.LayoutOrder = entry.index - count
	end
	local rows
	TS.try(function()
		rows = measureRows(items)
	end, nil, function()
		-- ▼ ReadonlyArray.forEach ▼
		local _callback_1 = function(entry, position)
			entry.item.LayoutOrder = orders[position + 1]
		end
		for _k, _v in items do
			_callback_1(_v, _k - 1, items)
		end
		-- ▲ ReadonlyArray.forEach ▲
	end)
	-- ▼ ReadonlyArray.map ▼
	local _newValue_1 = table.create(#rows)
	local _callback_1 = function(row)
		return row.first
	end
	for _k, _v in rows do
		_newValue_1[_k] = _callback_1(_v, _k - 1, rows)
	end
	-- ▲ ReadonlyArray.map ▲
	local starts = _newValue_1
	table.sort(starts, function(a, b)
		return a < b
	end)
	starts[1] = 0
	return starts
end
local function sameLines(a, b)
	if #a ~= #b then
		return false
	end
	for index = 0, #a - 1 do
		if a[index + 1] ~= b[index + 1] then
			return false
		end
	end
	return true
end
local function hostSize(host)
	return if host:IsA("GuiObject") then host.AbsoluteSize else Vector2.zero
end
local PROBE_PASSES = 2
local function sameSize(a, b)
	return a == b or (a ~= nil and b ~= nil and a.X == b.X and a.Y == b.Y)
end
local function useMirroredChildOrder(children, dir, wraps)
	local layoutRef = React.useRef()
	local owned, setOwned = React.useState(false)
	local lineStarts, setLineStarts = React.useState(SINGLE_LINE)
	local count = if dir.mirrored then countOrderable(children) else 0
	local starts = if wraps then lineStarts else SINGLE_LINE
	local reorders = dir.mirrored and shouldReorder(children, count, starts)
	local active = reorders and owned
	local measuring = active and wraps
	local measured = React.useRef()
	local measure = React.useRef()
	local check = React.useRef()
	local probing = React.useRef(false)
	check.current = function()
		local layout = layoutRef.current
		local nextOwned = reorders and layout ~= nil and ownsHost(layout, count)
		if nextOwned ~= owned then
			setOwned(nextOwned)
		end
	end
	measure.current = function()
		local layout = layoutRef.current
		local _host = layout
		if _host ~= nil then
			_host = _host.Parent
		end
		local host = _host
		if probing.current or not measuring or layout == nil or host == nil then
			return nil
		end
		local nextStarts
		probing.current = true
		TS.try(function()
			for pass = 0, PROBE_PASSES - 1 do
				local contentBefore = layout.AbsoluteContentSize
				local hostBefore = hostSize(host)
				nextStarts = probeLineStarts(layout, count, starts)
				local recorded = { layout.AbsoluteContentSize, hostSize(host) }
				measured.current = recorded
				if sameSize(contentBefore, recorded[1]) and sameSize(hostBefore, recorded[2]) then
					break
				end
			end
		end, nil, function()
			probing.current = false
		end)
		if nextStarts ~= nil and not sameLines(nextStarts, lineStarts) then
			setLineStarts(nextStarts)
		end
	end
	React.useLayoutEffect(function()
		local _result = check.current
		if _result ~= nil then
			_result()
		end
		local _result_1 = measure.current
		if _result_1 ~= nil then
			_result_1()
		end
	end)
	React.useEffect(function()
		local _host = layoutRef.current
		if _host ~= nil then
			_host = _host.Parent
		end
		local host = _host
		if not reorders or host == nil then
			return nil
		end
		local recheck = function()
			local _result = check.current
			if _result ~= nil then
				_result = _result()
			end
			return _result
		end
		local connections = { host.ChildAdded:Connect(recheck), host.ChildRemoved:Connect(recheck) }
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { reorders })
	React.useEffect(function()
		local layout = layoutRef.current
		local _host = layout
		if _host ~= nil then
			_host = _host.Parent
		end
		local host = _host
		if not measuring or layout == nil or host == nil then
			return nil
		end
		local remeasure = function()
			if probing.current then
				return nil
			end
			local last = measured.current
			if last ~= nil and sameSize(last[1], layout.AbsoluteContentSize) and sameSize(last[2], hostSize(host)) then
				return nil
			end
			local _result = measure.current
			if _result ~= nil then
				_result()
			end
		end
		local connections = { layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(remeasure) }
		if host:IsA("GuiObject") then
			local _arg0 = host:GetPropertyChangedSignal("AbsoluteSize"):Connect(remeasure)
			table.insert(connections, _arg0)
		end
		remeasure()
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { measuring })
	return { if active then mirrorChildOrder(children, dir, starts) else children, layoutRef }
end
local function mirrorHorizontalAlignment(alignment, dir)
	if not dir.mirrored then
		return alignment
	end
	if alignment == nil then
		return dir.flipHorizontalAlignment(Enum.HorizontalAlignment.Left)
	end
	local _alignment = alignment
	if type(_alignment) == "string" then
		return dir.flipSide(alignment)
	end
	local _alignment_1 = alignment
	if typeof(_alignment_1) == "EnumItem" then
		return dir.flipHorizontalAlignment(alignment)
	end
	return alignment:map(function(value)
		return dir.flipHorizontalAlignment(value)
	end)
end
local function mirrorPositionProps(props, dir)
	if not dir.mirrored or props.Position ~= nil or props.AnchorPoint ~= nil or props.center ~= nil or (props.left == nil and props.right == nil) then
		return props
	end
	local _object = table.clone(props)
	setmetatable(_object, nil)
	_object.left = props.right
	_object.right = props.left
	return _object
end
return {
	mirrorChildOrder = mirrorChildOrder,
	useMirroredChildOrder = useMirroredChildOrder,
	mirrorHorizontalAlignment = mirrorHorizontalAlignment,
	mirrorPositionProps = mirrorPositionProps,
}
