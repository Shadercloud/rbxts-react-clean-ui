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
local function sortKeys(keys)
	table.sort(keys, function(a, b)
		local _a = a
		local _condition = type(_a) == "number"
		if _condition then
			local _b = b
			_condition = type(_b) == "number"
		end
		if _condition then
			return a < b
		end
		local _a_1 = a
		if type(_a_1) == "number" then
			return true
		end
		local _b = b
		if type(_b) == "number" then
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
		local result = {}
		local keys = {}
		for key, value in source do
			result[key] = value
			table.insert(keys, key)
		end
		sortKeys(keys)
		for _, key in keys do
			local _arg1 = visit(source[key])
			result[key] = _arg1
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
local function lineOrder(index, count, lineStarts)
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
	return start + finish - index - (count - 1)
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
	local rows = measureRows(items)
	-- ▼ ReadonlyArray.forEach ▼
	local _callback_1 = function(entry, position)
		entry.item.LayoutOrder = orders[position + 1]
	end
	for _k, _v in items do
		_callback_1(_v, _k - 1, items)
	end
	-- ▲ ReadonlyArray.forEach ▲
	-- ▼ ReadonlyArray.map ▼
	local _newValue_1 = table.create(#rows)
	local _callback_2 = function(row)
		return row.first
	end
	for _k, _v in rows do
		_newValue_1[_k] = _callback_2(_v, _k - 1, rows)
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
local function useMirroredChildOrder(children, dir, wraps)
	local layoutRef = React.useRef()
	local lineStarts, setLineStarts = React.useState(SINGLE_LINE)
	local active = dir.mirrored and wraps
	local starts = if active then lineStarts else SINGLE_LINE
	local count = if active then countOrderable(children) else 0
	local measured = React.useRef()
	local measure = React.useRef()
	measure.current = function()
		local layout = layoutRef.current
		local _host = layout
		if _host ~= nil then
			_host = _host.Parent
		end
		local host = _host
		if not active or layout == nil or host == nil then
			return nil
		end
		local nextStarts = probeLineStarts(layout, count, starts)
		measured.current = { layout.AbsoluteContentSize, hostSize(host) }
		if nextStarts ~= nil and not sameLines(nextStarts, starts) then
			setLineStarts(nextStarts)
		end
	end
	React.useLayoutEffect(function()
		local _result = measure.current
		if _result ~= nil then
			_result()
		end
	end)
	React.useEffect(function()
		local layout = layoutRef.current
		local _host = layout
		if _host ~= nil then
			_host = _host.Parent
		end
		local host = _host
		if not active or layout == nil or host == nil then
			return nil
		end
		local remeasure = function()
			local last = measured.current
			if last ~= nil and last[1] == layout.AbsoluteContentSize and last[2] == hostSize(host) then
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
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { active })
	return { mirrorChildOrder(children, dir, starts), layoutRef }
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
	if not dir.mirrored or props.Position ~= nil or props.AnchorPoint ~= nil or props.center ~= nil then
		return props
	end
	local _object = table.clone(props)
	setmetatable(_object, nil)
	_object.left = props.right
	local _left = "right"
	local _condition = props.left
	if _condition == nil then
		_condition = (if props.right == nil then 0 else nil)
	end
	_object[_left] = _condition
	return _object
end
return {
	mirrorChildOrder = mirrorChildOrder,
	useMirroredChildOrder = useMirroredChildOrder,
	mirrorHorizontalAlignment = mirrorHorizontalAlignment,
	mirrorPositionProps = mirrorPositionProps,
}
