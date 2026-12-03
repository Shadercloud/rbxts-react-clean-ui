-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local _lunit = TS.import(script, TS.getModule(script, "@rbxts", "lunit").out)
local Assert = _lunit.Assert
local Decorators = _lunit.Decorators
local DisplayName = _lunit.DisplayName
local Runtime = _lunit.Runtime
local Tag = _lunit.Tag
local Test = _lunit.Test
local Slider = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Slider").Slider
local SliderInputContext = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Slider.drag").SliderInputContext
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertNear = _direction.assertNear
local withDirection = _direction.withDirection
local fireHostEvent = TS.import(script, script.Parent.Parent.Parent, "Helpers", "fiber").fireHostEvent
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local rect = _layout.rect
local waitForGuiObject = _layout.waitForGuiObject
local withMounted = _layout.withMounted
local hostHandler = TS.import(script, script.Parent.Parent.Parent, "Helpers", "press").hostHandler
local _binding = Decorators
local Each = _binding.Each
local Skip = _binding.Skip
local InputSignal
do
	InputSignal = setmetatable({}, {
		__tostring = function()
			return "InputSignal"
		end,
	})
	InputSignal.__index = InputSignal
	function InputSignal.new(...)
		local self = setmetatable({}, InputSignal)
		return self:constructor(...) or self
	end
	function InputSignal:constructor()
		self.listeners = {}
	end
	function InputSignal:Connect(listener)
		local _listeners = self.listeners
		local _listener = listener
		_listeners[_listener] = true
		return {
			Disconnect = function()
				local _listeners_1 = self.listeners
				local _listener_1 = listener
				-- ▼ Set.delete ▼
				local _valueExisted = _listeners_1[_listener_1] ~= nil
				_listeners_1[_listener_1] = nil
				-- ▲ Set.delete ▲
				return _valueExisted
			end,
		}
	end
	function InputSignal:fire(input)
		for listener in self.listeners do
			listener(input, false)
		end
		task.wait()
	end
end
local function point(track, percent)
	local bounds = rect(track)
	return Vector3.new(bounds.left + (bounds.width * percent) / 100, bounds.centerY, 0)
end
local function pointer(kind, position)
	local fields = {
		UserInputType = kind,
		Position = position,
		UserInputState = Enum.UserInputState.Begin,
	}
	return {
		input = fields,
		move = function(position)
			fields.Position = position
			fields.UserInputState = Enum.UserInputState.Change
		end,
		["end"] = function()
			fields.UserInputState = Enum.UserInputState.End
		end,
	}
end
local function sliderFixture(props, rtl)
	if props == nil then
		props = {}
	end
	if rtl == nil then
		rtl = false
	end
	local signals = {
		InputChanged = InputSignal.new(),
		InputEnded = InputSignal.new(),
	}
	local dragged = {}
	local committed = {}
	local render = function(enabled)
		if enabled == nil then
			enabled = true
		end
		local _attributes = {
			["max-value"] = 100,
			step = 1,
		}
		for _k, _v in props do
			_attributes[_k] = _v
		end
		_attributes.Interactable = enabled
		_attributes.onDragged = function(value)
			local _value = value
			table.insert(dragged, _value)
			return #dragged
		end
		_attributes.onChanged = function(value)
			local _value = value
			table.insert(committed, _value)
			return #committed
		end
		local slider = (React.createElement(SliderInputContext.Provider, {
			value = signals,
		}, React.createElement(Slider, _attributes)))
		return if rtl then withDirection("rtl", slider) else slider
	end
	return {
		signals = signals,
		dragged = dragged,
		committed = committed,
		render = render,
	}
end
local function begin(mounted, name, input)
	fireHostEvent(mounted, waitForGuiObject(mounted.host, name), "InputBegan", input)
end
local SliderGestures
do
	SliderGestures = setmetatable({}, {
		__tostring = function()
			return "SliderGestures"
		end,
	})
	SliderGestures.__index = SliderGestures
	function SliderGestures.new(...)
		local self = setmetatable({}, SliderGestures)
		return self:constructor(...) or self
	end
	function SliderGestures:constructor()
	end
	function SliderGestures:ownsFinger()
		local _binding_1 = sliderFixture({
			range = true,
			value = Vector2.new(20, 80),
		})
		local signals = _binding_1.signals
		local dragged = _binding_1.dragged
		local committed = _binding_1.committed
		local render = _binding_1.render
		withMounted(400, 100, render(), function(mounted)
			local track = waitForGuiObject(mounted.host, "HandleContainer")
			local first = pointer(Enum.UserInputType.Touch, point(track, 20))
			local second = pointer(Enum.UserInputType.Touch, point(track, 80))
			begin(mounted, "Handle-0", first.input)
			begin(mounted, "Handle-1", second.input)
			second.move(point(track, 95))
			signals.InputChanged:fire(second.input)
			second["end"]()
			signals.InputEnded:fire(second.input)
			Assert:deepEqual(dragged, { Vector2.new(20, 80) })
			Assert:equal(#committed, 0)
			assertNear(waitForGuiObject(mounted.host, "Handle-0").Position.X.Scale, 0.2, 0.001, "lower handle after another touch")
			first.move(point(track, 40))
			signals.InputChanged:fire(first.input)
			first["end"]()
			signals.InputEnded:fire(first.input)
			signals.InputEnded:fire(first.input)
			Assert:deepEqual(dragged, { Vector2.new(20, 80), Vector2.new(40, 80) })
			Assert:deepEqual(committed, { Vector2.new(40, 80) })
		end)
	end
	function SliderGestures:mouseDrag()
		local _binding_1 = sliderFixture()
		local signals = _binding_1.signals
		local dragged = _binding_1.dragged
		local committed = _binding_1.committed
		local render = _binding_1.render
		withMounted(400, 100, render(), function(mounted)
			local track = waitForGuiObject(mounted.host, "HandleContainer")
			begin(mounted, "Handle-0", pointer(Enum.UserInputType.MouseButton1, point(track, 0)).input)
			local finger = pointer(Enum.UserInputType.Touch, point(track, 80))
			signals.InputChanged:fire(finger.input)
			finger["end"]()
			signals.InputEnded:fire(finger.input)
			local movement = pointer(Enum.UserInputType.MouseMovement, point(track, 45))
			signals.InputChanged:fire(movement.input)
			local release = pointer(Enum.UserInputType.MouseButton1, point(track, 50))
			release["end"]()
			signals.InputEnded:fire(release.input)
			signals.InputChanged:fire(movement.input)
			Assert:deepEqual(dragged, { 0, 45 })
			Assert:deepEqual(committed, { 50 })
		end)
	end
	function SliderGestures:seekNearest(rtl)
		local _binding_1 = sliderFixture({
			range = true,
			value = Vector2.new(20, 80),
			tapToSeek = true,
			trackPressHeight = 60,
			height = 18,
		}, rtl)
		local signals = _binding_1.signals
		local dragged = _binding_1.dragged
		local committed = _binding_1.committed
		local render = _binding_1.render
		withMounted(400, 100, render(), function(mounted)
			local track = waitForGuiObject(mounted.host, "HandleContainer")
			local hit = waitForGuiObject(mounted.host, "TrackPress")
			Assert:equal(hit.AbsoluteSize.Y, 60)
			Assert:equal(waitForGuiObject(mounted.host, "Slider").AbsoluteSize.Y, 18)
			local _exp = Enum.UserInputType.Touch
			local _exp_1 = point(track, 70)
			local _vector3 = Vector3.new(0, 20, 0)
			local contact = pointer(_exp, _exp_1 + _vector3)
			fireHostEvent(mounted, hit, "InputBegan", contact.input)
			local expected = if rtl then Vector2.new(30, 80) else Vector2.new(20, 70)
			Assert:deepEqual(dragged, { expected })
			Assert:equal(#committed, 0)
			contact["end"]()
			signals.InputEnded:fire(contact.input)
			Assert:deepEqual(committed, { expected })
		end)
	end
	function SliderGestures:trackOff()
		local _binding_1 = sliderFixture({
			value = 25,
			trackPressHeight = 60,
		})
		local signals = _binding_1.signals
		local dragged = _binding_1.dragged
		local committed = _binding_1.committed
		local render = _binding_1.render
		withMounted(400, 100, render(), function(mounted)
			local track = waitForGuiObject(mounted.host, "HandleContainer")
			local contact = pointer(Enum.UserInputType.Touch, point(track, 75))
			Assert:undefined(mounted.host:FindFirstChild("TrackPress", true))
			for _, name in { "Bar", "HandleContainer", "Slider" } do
				local part = waitForGuiObject(mounted.host, name)
				if hostHandler(mounted, part, "InputBegan") ~= nil then
					fireHostEvent(mounted, part, "InputBegan", contact.input)
				end
			end
			contact["end"]()
			signals.InputEnded:fire(contact.input)
			Assert:equal(#dragged, 0)
			Assert:equal(#committed, 0)
		end)
	end
	function SliderGestures:cancelsDrag(reason)
		local _binding_1 = sliderFixture()
		local signals = _binding_1.signals
		local dragged = _binding_1.dragged
		local committed = _binding_1.committed
		local render = _binding_1.render
		withMounted(400, 100, render(), function(mounted)
			local track = waitForGuiObject(mounted.host, "HandleContainer")
			local first = pointer(Enum.UserInputType.Touch, point(track, 0))
			begin(mounted, "Handle-0", first.input)
			first.move(point(track, 75))
			mounted.update(if reason == "disable" then render(false) else React.createElement("frame"))
			if reason == "disable" then
				mounted.update(render(true))
			end
			signals.InputChanged:fire(first.input)
			first["end"]()
			signals.InputEnded:fire(first.input)
			Assert:deepEqual(dragged, { 0 })
			Assert:equal(#committed, 0)
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("Another finger can press the opposite handle, move and lift without stealing or committing a range drag")
	local _descriptor = Test(SliderGestures, "ownsFinger", {
		value = SliderGestures.ownsFinger,
	})
	if _descriptor then
		SliderGestures.ownsFinger = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(SliderGestures, "ownsFinger", {
		value = SliderGestures.ownsFinger,
	})
	if _descriptor_1 then
		SliderGestures.ownsFinger = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(SliderGestures, "ownsFinger", {
		value = SliderGestures.ownsFinger,
	})
	if _descriptor_2 then
		SliderGestures.ownsFinger = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Mouse movement drives a button-one drag until release even if a finger moves and lifts")
	local _descriptor_3 = Test(SliderGestures, "mouseDrag", {
		value = SliderGestures.mouseDrag,
	})
	if _descriptor_3 then
		SliderGestures.mouseDrag = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(SliderGestures, "mouseDrag", {
		value = SliderGestures.mouseDrag,
	})
	if _descriptor_4 then
		SliderGestures.mouseDrag = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(SliderGestures, "mouseDrag", {
		value = SliderGestures.mouseDrag,
	})
	if _descriptor_5 then
		SliderGestures.mouseDrag = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = Each({ { false }, { true } })
	local _decorator_6 = DisplayName("An extended track press seeks the nearest range handle and commits its mirrored or left-to-right value")
	local _descriptor_6 = Test(SliderGestures, "seekNearest", {
		value = SliderGestures.seekNearest,
	})
	if _descriptor_6 then
		SliderGestures.seekNearest = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_6(SliderGestures, "seekNearest", {
		value = SliderGestures.seekNearest,
	})
	if _descriptor_7 then
		SliderGestures.seekNearest = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_5(SliderGestures, "seekNearest", {
		value = SliderGestures.seekNearest,
	})
	if _descriptor_8 then
		SliderGestures.seekNearest = _descriptor_8.value
	end
	local _descriptor_9 = _decorator_4(SliderGestures, "seekNearest", {
		value = SliderGestures.seekNearest,
	})
	if _descriptor_9 then
		SliderGestures.seekNearest = _descriptor_9.value
	end
	local _decorator_7 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_8 = DisplayName("With track seeking off, pressing and releasing the bar leaves the value alone")
	local _descriptor_10 = Test(SliderGestures, "trackOff", {
		value = SliderGestures.trackOff,
	})
	if _descriptor_10 then
		SliderGestures.trackOff = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_8(SliderGestures, "trackOff", {
		value = SliderGestures.trackOff,
	})
	if _descriptor_11 then
		SliderGestures.trackOff = _descriptor_11.value
	end
	local _descriptor_12 = _decorator_7(SliderGestures, "trackOff", {
		value = SliderGestures.trackOff,
	})
	if _descriptor_12 then
		SliderGestures.trackOff = _descriptor_12.value
	end
	local _decorator_9 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_10 = Each({ { "disable" }, { "unmount" } })
	local _decorator_11 = DisplayName("Disabling or removing a slider abandons its held touch without committing")
	local _descriptor_13 = Test(SliderGestures, "cancelsDrag", {
		value = SliderGestures.cancelsDrag,
	})
	if _descriptor_13 then
		SliderGestures.cancelsDrag = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_11(SliderGestures, "cancelsDrag", {
		value = SliderGestures.cancelsDrag,
	})
	if _descriptor_14 then
		SliderGestures.cancelsDrag = _descriptor_14.value
	end
	local _descriptor_15 = _decorator_10(SliderGestures, "cancelsDrag", {
		value = SliderGestures.cancelsDrag,
	})
	if _descriptor_15 then
		SliderGestures.cancelsDrag = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_9(SliderGestures, "cancelsDrag", {
		value = SliderGestures.cancelsDrag,
	})
	if _descriptor_16 then
		SliderGestures.cancelsDrag = _descriptor_16.value
	end
	SliderGestures = Tag("Studio")(SliderGestures) or SliderGestures
end
return SliderGestures
