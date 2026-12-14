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
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local settleFrames = _layout.settleFrames
local withMounted = _layout.withMounted
local guiNamed = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction").guiNamed
local _mirror = TS.import(script, script.Parent.Parent.Parent, "Helpers", "mirror")
local CELL_NAMES = _mirror.CELL_NAMES
local HOST_HEIGHT = _mirror.HOST_HEIGHT
local MAX_ORDER_WRITES = _mirror.MAX_ORDER_WRITES
local MOUNT_WIDTH = _mirror.MOUNT_WIDTH
local QUIET_FRAMES = _mirror.QUIET_FRAMES
local RESIZE_WIDTHS = _mirror.RESIZE_WIDTHS
local SETTLE_FRAMES = _mirror.SETTLE_FRAMES
local cells = _mirror.cells
local layoutOrders = _mirror.layoutOrders
local stackApp = _mirror.stackApp
local walkWidths = _mirror.walkWidths
local function emptyApp()
	return React.createElement("frame", {
		key = "Empty",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(10, 10),
	})
end
local function signalMode()
	local event = Instance.new("BindableEvent")
	local fired = false
	event.Event:Connect(function()
		fired = true
	end)
	event:Fire()
	event:Destroy()
	return if fired then "Immediate" else "Deferred"
end
local function watchStack(host)
	local writes = {}
	local messages = {}
	local connections = {}
	local watched = {}
	local attach = function(instance)
		local _condition = not instance:IsA("GuiObject")
		if not _condition then
			local _instance = instance
			_condition = watched[_instance] ~= nil
			if not _condition then
				local _name = instance.Name
				_condition = not (table.find(CELL_NAMES, _name) ~= nil)
			end
		end
		if _condition then
			return nil
		end
		local _instance = instance
		watched[_instance] = true
		local _arg0 = instance:GetPropertyChangedSignal("LayoutOrder"):Connect(function()
			local _exp = instance.Name
			local _name = instance.Name
			local _condition_1 = writes[_name]
			if _condition_1 == nil then
				_condition_1 = 0
			end
			writes[_exp] = _condition_1 + 1
		end)
		table.insert(connections, _arg0)
	end
	for _, descendant in host:GetDescendants() do
		attach(descendant)
	end
	local _arg0 = host.DescendantAdded:Connect(attach)
	table.insert(connections, _arg0)
	local _arg0_1 = game:GetService("LogService").MessageOut:Connect(function(message)
		if (string.find(message, "re-entrancy", 1, true)) ~= nil then
			local _message = message
			table.insert(messages, _message)
		end
	end)
	table.insert(connections, _arg0_1)
	return {
		writes = writes,
		messages = messages,
		reset = function()
			table.clear(writes)
			return nil
		end,
		stop = function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end,
	}
end
local function totalWrites(watch)
	local total = 0
	for _, count in watch.writes do
		total += count
	end
	return total
end
local function describeWrites(watch)
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#CELL_NAMES)
	local _callback = function(name)
		local _exp = name
		local _writes = watch.writes
		local _name = name
		local _condition = _writes[_name]
		if _condition == nil then
			_condition = 0
		end
		return `{_exp}={_condition}`
	end
	for _k, _v in CELL_NAMES do
		_newValue[_k] = _callback(_v, _k - 1, CELL_NAMES)
	end
	-- ▲ ReadonlyArray.map ▲
	return table.concat(_newValue, ", ")
end
local function assertNoStorm(watch, label)
	local _exp = #watch.messages
	local _exp_1 = label
	local _exp_2 = #watch.messages
	local _exp_3 = describeWrites(watch)
	local _condition = watch.messages[1]
	if _condition == nil then
		_condition = ""
	end
	Assert:equal(_exp, 0, `{_exp_1}: expected no re-entrancy warnings, got {_exp_2} (LayoutOrder writes {_exp_3}): {_condition}`)
	for _, name in CELL_NAMES do
		local _condition_1 = watch.writes[name]
		if _condition_1 == nil then
			_condition_1 = 0
		end
		local count = _condition_1
		Assert["true"](Assert, count <= MAX_ORDER_WRITES, `{label}: LayoutOrder of {name} was rewritten {count} times, expected at most {MAX_ORDER_WRITES} ({describeWrites(watch)})`)
	end
end
local LayoutMirrorReentrancy
do
	LayoutMirrorReentrancy = setmetatable({}, {
		__tostring = function()
			return "LayoutMirrorReentrancy"
		end,
	})
	LayoutMirrorReentrancy.__index = LayoutMirrorReentrancy
	function LayoutMirrorReentrancy.new(...)
		local self = setmetatable({}, LayoutMirrorReentrancy)
		return self:constructor(...) or self
	end
	function LayoutMirrorReentrancy:constructor()
	end
	function LayoutMirrorReentrancy:quietMount(shape)
		local mode = signalMode()
		withMounted(MOUNT_WIDTH, HOST_HEIGHT, emptyApp(), function(mounted)
			local watch = watchStack(mounted.host)
			TS.try(function()
				mounted.update(stackApp("rtl", shape))
				guiNamed(mounted.host, "F")
				settleFrames(SETTLE_FRAMES)
				assertNoStorm(watch, `mounting the {shape} stack ({mode} signals)`)
			end, nil, function()
				watch.stop()
			end)
		end)
	end
	function LayoutMirrorReentrancy:quietResize(shape)
		local mode = signalMode()
		withMounted(MOUNT_WIDTH, HOST_HEIGHT, stackApp("rtl", shape), function(mounted)
			guiNamed(mounted.host, "F")
			settleFrames(SETTLE_FRAMES)
			local watch = watchStack(mounted.host)
			TS.try(function()
				for _, width in RESIZE_WIDTHS do
					watch.reset()
					mounted.resize(width, HOST_HEIGHT)
					settleFrames(SETTLE_FRAMES)
					assertNoStorm(watch, `resizing the {shape} stack to {width}px ({mode} signals)`)
					watch.reset()
					settleFrames(QUIET_FRAMES)
					Assert:equal(totalWrites(watch), 0, `the {shape} stack kept rewriting LayoutOrder once settled at {width}px ({mode} signals): {describeWrites(watch)}`)
				end
			end, nil, function()
				watch.stop()
			end)
		end)
	end
	function LayoutMirrorReentrancy:ltrNeverReorders()
		withMounted(MOUNT_WIDTH, HOST_HEIGHT, emptyApp(), function(mounted)
			local watch = watchStack(mounted.host)
			TS.try(function()
				mounted.update(stackApp("ltr", "auto"))
				guiNamed(mounted.host, "F")
				settleFrames(SETTLE_FRAMES)
				walkWidths(mounted, SETTLE_FRAMES, function(width)
					Assert:equal(totalWrites(watch), 0, `LayoutOrder writes under ltr at {width}px: {describeWrites(watch)}`)
					local _exp = #watch.messages
					local _exp_1 = width
					local _condition = watch.messages[1]
					if _condition == nil then
						_condition = ""
					end
					Assert:equal(_exp, 0, `re-entrancy warnings under ltr at {_exp_1}px: {_condition}`)
				end)
				for _, cell in cells(mounted.host) do
					Assert:equal(cell.LayoutOrder, 0, `{cell.Name} keeps the engine default LayoutOrder under ltr`)
				end
			end, nil, function()
				watch.stop()
			end)
		end)
	end
	function LayoutMirrorReentrancy:singleLineNeverProbes(shape)
		withMounted(MOUNT_WIDTH, HOST_HEIGHT, stackApp("rtl", shape, false), function(mounted)
			guiNamed(mounted.host, "F")
			settleFrames(SETTLE_FRAMES)
			local orders = layoutOrders(mounted.host)
			local watch = watchStack(mounted.host)
			TS.try(function()
				Assert:equal(orders, "A=0|B=-1|C=-2|D=-3|E=-4|F=-5", "single-line rtl orders after mount")
				walkWidths(mounted, SETTLE_FRAMES, function(width)
					Assert:equal(totalWrites(watch), 0, `LayoutOrder writes in the single-line stack at {width}px: {describeWrites(watch)}`)
					local _exp = #watch.messages
					local _exp_1 = width
					local _condition = watch.messages[1]
					if _condition == nil then
						_condition = ""
					end
					Assert:equal(_exp, 0, `re-entrancy warnings at {_exp_1}px: {_condition}`)
					Assert:equal(layoutOrders(mounted.host), orders, `single-line orders at {width}px`)
				end)
			end, nil, function()
				watch.stop()
			end)
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("Mounting an rtl wrapping stack with uneven children measures its lines without a re-entrancy storm")
	local _decorator_2 = Each({ { "fixed" }, { "auto" } })
	local _descriptor = Test(LayoutMirrorReentrancy, "quietMount", {
		value = LayoutMirrorReentrancy.quietMount,
	})
	if _descriptor then
		LayoutMirrorReentrancy.quietMount = _descriptor.value
	end
	local _descriptor_1 = _decorator_2(LayoutMirrorReentrancy, "quietMount", {
		value = LayoutMirrorReentrancy.quietMount,
	})
	if _descriptor_1 then
		LayoutMirrorReentrancy.quietMount = _descriptor_1.value
	end
	local _descriptor_2 = _decorator_1(LayoutMirrorReentrancy, "quietMount", {
		value = LayoutMirrorReentrancy.quietMount,
	})
	if _descriptor_2 then
		LayoutMirrorReentrancy.quietMount = _descriptor_2.value
	end
	local _descriptor_3 = _decorator(LayoutMirrorReentrancy, "quietMount", {
		value = LayoutMirrorReentrancy.quietMount,
	})
	if _descriptor_3 then
		LayoutMirrorReentrancy.quietMount = _descriptor_3.value
	end
	local _decorator_3 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_4 = DisplayName("Resizing the host of an rtl wrapping stack re-measures in bounded work and logs no re-entrancy warning")
	local _decorator_5 = Each({ { "fixed" }, { "auto" } })
	local _descriptor_4 = Test(LayoutMirrorReentrancy, "quietResize", {
		value = LayoutMirrorReentrancy.quietResize,
	})
	if _descriptor_4 then
		LayoutMirrorReentrancy.quietResize = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_5(LayoutMirrorReentrancy, "quietResize", {
		value = LayoutMirrorReentrancy.quietResize,
	})
	if _descriptor_5 then
		LayoutMirrorReentrancy.quietResize = _descriptor_5.value
	end
	local _descriptor_6 = _decorator_4(LayoutMirrorReentrancy, "quietResize", {
		value = LayoutMirrorReentrancy.quietResize,
	})
	if _descriptor_6 then
		LayoutMirrorReentrancy.quietResize = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_3(LayoutMirrorReentrancy, "quietResize", {
		value = LayoutMirrorReentrancy.quietResize,
	})
	if _descriptor_7 then
		LayoutMirrorReentrancy.quietResize = _descriptor_7.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("An ltr wrapping stack never touches LayoutOrder on mount or resize")
	local _descriptor_8 = Test(LayoutMirrorReentrancy, "ltrNeverReorders", {
		value = LayoutMirrorReentrancy.ltrNeverReorders,
	})
	if _descriptor_8 then
		LayoutMirrorReentrancy.ltrNeverReorders = _descriptor_8.value
	end
	local _descriptor_9 = _decorator_7(LayoutMirrorReentrancy, "ltrNeverReorders", {
		value = LayoutMirrorReentrancy.ltrNeverReorders,
	})
	if _descriptor_9 then
		LayoutMirrorReentrancy.ltrNeverReorders = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_6(LayoutMirrorReentrancy, "ltrNeverReorders", {
		value = LayoutMirrorReentrancy.ltrNeverReorders,
	})
	if _descriptor_10 then
		LayoutMirrorReentrancy.ltrNeverReorders = _descriptor_10.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("An rtl stack that does not wrap keeps its mounted orders through every resize without probing")
	local _decorator_10 = Each({ { "fixed" }, { "auto" } })
	local _descriptor_11 = Test(LayoutMirrorReentrancy, "singleLineNeverProbes", {
		value = LayoutMirrorReentrancy.singleLineNeverProbes,
	})
	if _descriptor_11 then
		LayoutMirrorReentrancy.singleLineNeverProbes = _descriptor_11.value
	end
	local _descriptor_12 = _decorator_10(LayoutMirrorReentrancy, "singleLineNeverProbes", {
		value = LayoutMirrorReentrancy.singleLineNeverProbes,
	})
	if _descriptor_12 then
		LayoutMirrorReentrancy.singleLineNeverProbes = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(LayoutMirrorReentrancy, "singleLineNeverProbes", {
		value = LayoutMirrorReentrancy.singleLineNeverProbes,
	})
	if _descriptor_13 then
		LayoutMirrorReentrancy.singleLineNeverProbes = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(LayoutMirrorReentrancy, "singleLineNeverProbes", {
		value = LayoutMirrorReentrancy.singleLineNeverProbes,
	})
	if _descriptor_14 then
		LayoutMirrorReentrancy.singleLineNeverProbes = _descriptor_14.value
	end
	LayoutMirrorReentrancy = Tag("Studio")(LayoutMirrorReentrancy) or LayoutMirrorReentrancy
end
return LayoutMirrorReentrancy
