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
local Text = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Typography", "Text").Text
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local rect = _layout.rect
local settleFrames = _layout.settleFrames
local waitForDescendant = _layout.waitForDescendant
local waitForGuiObject = _layout.waitForGuiObject
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
local TITLE = "SHRINK THIS TITLE"
local WIDE_SLOT = 600
local SCALE_EPSILON = 0.01
local WIDTH_EPSILON = 1
local SETTLE_FRAMES = 20
local QUIET_FRAMES = 10
local MAX_SCALE_WRITES_PER_RESIZE = 8
local MAX_SIZE_CHANGES_PER_RESIZE = 16
local MIN_FILL = 0.7
local LABEL_NAMES = { "Short", "Long", "Spaced" }
local SLOT_PREFIXES = { "Fixed", "Auto" }
local RESIZE_STEPS = { { 140, 180 }, { 90, 120 }, { 220, 260 }, { 110, 150 } }
local FOLLOW_STEPS = { 120, 70, 100, WIDE_SLOT }
local function slotTexts(prefix)
	return React.createElement(React.Fragment, nil, React.createElement(Text, {
		name = `{prefix}Short`,
		text = "Profile",
		TextWrap = false,
		shrinkToFit = true,
		LayoutOrder = 1,
	}), React.createElement(Text, {
		name = `{prefix}Long`,
		text = "Inventory and equipment overview",
		TextWrap = false,
		shrinkToFit = true,
		LayoutOrder = 2,
	}), React.createElement(Text, {
		name = `{prefix}Spaced`,
		text = "SETTINGS AND OPTIONS",
		TextWrap = false,
		letterSpacing = 2,
		shrinkToFit = true,
		LayoutOrder = 3,
	}))
end
local function resizeApp(slot, cap)
	return React.createElement("frame", {
		key = "Board",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, React.createElement("frame", {
		key = "FixedSlot",
		Size = UDim2.fromOffset(slot, 120),
		BackgroundTransparency = 1,
	}, React.createElement("uilistlayout", {
		key = "FixedList",
		SortOrder = Enum.SortOrder.LayoutOrder,
	}), slotTexts("Fixed")), React.createElement("frame", {
		key = "AutoSlot",
		Position = UDim2.fromOffset(0, 140),
		Size = UDim2.fromOffset(cap, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, React.createElement("uilistlayout", {
		key = "AutoList",
		SortOrder = Enum.SortOrder.LayoutOrder,
	}), slotTexts("Auto")))
end
local function followApp(slot, spaced, showText)
	if showText == nil then
		showText = true
	end
	return React.createElement("frame", {
		key = "Slot",
		Size = UDim2.fromOffset(slot, 40),
		BackgroundTransparency = 1,
	}, showText and (React.createElement(Text, {
		text = TITLE,
		TextWrap = false,
		letterSpacing = if spaced then 2 else nil,
		shrinkToFit = true,
	})))
end
local function signalsDeferred()
	local event = Instance.new("BindableEvent")
	local fired = false
	event.Event:Connect(function()
		fired = true
	end)
	event:Fire()
	local deferred = not fired
	event:Destroy()
	return deferred
end
local function signalMode()
	return if signalsDeferred() then "Deferred" else "Immediate"
end
local function shrinkScaleIn(root)
	return waitForDescendant(root, "ShrinkScale", function()
		return true
	end)
end
local function spyOn(host, name)
	local root = waitForGuiObject(host, name)
	local spy = {
		name = name,
		root = root,
		scale = shrinkScaleIn(root),
		natural = 0,
		scaleWrites = 0,
		sizeChanges = 0,
		connections = {},
	}
	local _connections = spy.connections
	local _arg0 = spy.scale:GetPropertyChangedSignal("Scale"):Connect(function()
		spy.scaleWrites += 1
	end)
	table.insert(_connections, _arg0)
	local _connections_1 = spy.connections
	local _arg0_1 = root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		spy.sizeChanges += 1
	end)
	table.insert(_connections_1, _arg0_1)
	return spy
end
local function resetSpies(spies)
	for _, spy in spies do
		spy.scaleWrites = 0
		spy.sizeChanges = 0
	end
end
local function watchReentrancy(messages)
	return game:GetService("LogService").MessageOut:Connect(function(message)
		if (string.find(message, "re-entrancy", 1, true)) ~= nil then
			local _messages = messages
			local _message = message
			table.insert(_messages, _message)
		end
	end)
end
local function limitFor(spy, slot, cap)
	return if string.sub(spy.name, 1, 5) == "Fixed" then slot else cap
end
local function parentWidthOf(spy)
	local parent = spy.root.Parent
	return if parent ~= nil and parent:IsA("GuiObject") then parent.AbsoluteSize.X else -1
end
local function spacedFor(kind)
	return kind == "spaced"
end
local TextShrinkResize
do
	TextShrinkResize = setmetatable({}, {
		__tostring = function()
			return "TextShrinkResize"
		end,
	})
	TextShrinkResize.__index = TextShrinkResize
	function TextShrinkResize.new(...)
		local self = setmetatable({}, TextShrinkResize)
		return self:constructor(...) or self
	end
	function TextShrinkResize:constructor()
	end
	function TextShrinkResize:boundedResizeWork()
		local mode = signalMode()
		local messages = {}
		local spies = {}
		local logConnection
		withMounted(WIDE_SLOT, 300, resizeApp(WIDE_SLOT, WIDE_SLOT), function(mounted)
			TS.try(function()
				logConnection = watchReentrancy(messages)
				for _, prefix in SLOT_PREFIXES do
					for _1, label in LABEL_NAMES do
						local _arg0 = spyOn(mounted.host, `{prefix}{label}`)
						table.insert(spies, _arg0)
					end
				end
				settleFrames(SETTLE_FRAMES)
				for _, spy in spies do
					Assert["true"](Assert, math.abs(spy.scale.Scale - 1) <= 0.001, `{spy.name}: expected scale 1 in a {WIDE_SLOT}px parent, got {spy.scale.Scale}`)
					spy.natural = rect(spy.root).width
				end
				for _, _binding_1 in RESIZE_STEPS do
					local slot = _binding_1[1]
					local cap = _binding_1[2]
					resetSpies(spies)
					mounted.update(resizeApp(slot, cap))
					settleFrames(SETTLE_FRAMES)
					for _1, spy in spies do
						Assert["true"](Assert, spy.scaleWrites <= MAX_SCALE_WRITES_PER_RESIZE, `{spy.name} ({mode} signals): resizing to {slot}/{cap}px wrote ShrinkScale {spy.scaleWrites} times, expected at most {MAX_SCALE_WRITES_PER_RESIZE}`)
						Assert["true"](Assert, spy.sizeChanges <= MAX_SIZE_CHANGES_PER_RESIZE, `{spy.name} ({mode} signals): resizing to {slot}/{cap}px fired AbsoluteSize {spy.sizeChanges} times, expected at most {MAX_SIZE_CHANGES_PER_RESIZE}`)
					end
					resetSpies(spies)
					settleFrames(QUIET_FRAMES)
					for _1, spy in spies do
						Assert:equal(spy.scaleWrites + spy.sizeChanges, 0, `{spy.name} ({mode} signals): expected no ShrinkScale writes or AbsoluteSize changes once settled at {slot}/{cap}px, got {spy.scaleWrites} writes and {spy.sizeChanges} size changes`)
						local limit = limitFor(spy, slot, cap)
						local width = rect(spy.root).width
						local target = math.min(spy.natural, limit)
						Assert["true"](Assert, width <= limit + WIDTH_EPSILON, `{spy.name}: expected the visual width {width} to fit within {limit}px (scale {spy.scale.Scale}, parent width {parentWidthOf(spy)})`)
						Assert["true"](Assert, width >= target * MIN_FILL, `{spy.name}: expected the visual width {width} to fill at least {MIN_FILL * 100}% of {target}px, the scale {spy.scale.Scale} collapsed`)
					end
				end
			end, nil, function()
				local _result = logConnection
				if _result ~= nil then
					_result:Disconnect()
				end
				for _, spy in spies do
					for _1, connection in spy.connections do
						connection:Disconnect()
					end
				end
			end)
		end)
		local _exp = #messages
		local _exp_1 = #messages
		local _condition = messages[1]
		if _condition == nil then
			_condition = ""
		end
		Assert:equal(_exp, 0, `Expected no re-entrancy warnings under {mode} signals, got {_exp_1}: {_condition}`)
	end
	function TextShrinkResize:followsResizes(kind)
		local spaced = spacedFor(kind)
		withMounted(800, 200, followApp(WIDE_SLOT, spaced), function(mounted)
			local root = waitForGuiObject(mounted.host, "Text")
			local scale = shrinkScaleIn(root)
			settleFrames(5)
			local previous = scale.Scale
			local previousSlot = WIDE_SLOT
			Assert["true"](Assert, math.abs(previous - 1) <= 0.001, `Expected scale 1 in the {WIDE_SLOT}px slot, got {previous}`)
			for _, slot in FOLLOW_STEPS do
				local narrower = slot < previousSlot
				local before = previous
				mounted.update(followApp(slot, spaced))
				previous = waitForLayout(function()
					local value = scale.Scale
					local fits = rect(root).width <= slot + WIDTH_EPSILON
					local moved = if narrower then value < before - SCALE_EPSILON else value > before + SCALE_EPSILON
					return if fits and moved then value else nil
				end, `Timed out waiting for {kind} text to {if narrower then "shrink" else "grow"} from scale {before} and fit {slot}px (scale {scale.Scale}, width {rect(root).width})`)
				settleFrames(3)
				local settled = scale.Scale
				Assert["true"](Assert, settled <= 1, `Expected the scale never to exceed 1, got {settled}`)
				Assert["true"](Assert, rect(root).width <= slot + WIDTH_EPSILON, `Expected {kind} text {rect(root).width}px to still fit {slot}px after settling`)
				previous = settled
				previousSlot = slot
			end
			Assert["true"](Assert, math.abs(previous - 1) <= 0.001, `Expected the scale back at 1 in the {WIDE_SLOT}px slot, got {previous}`)
		end)
	end
	function TextShrinkResize:quietAfterRemoval(kind)
		local spaced = spacedFor(kind)
		local messages = {}
		local connection
		withMounted(400, 200, followApp(60, spaced), function(mounted)
			local root = waitForGuiObject(mounted.host, "Text")
			waitForLayout(function()
				return if shrinkScaleIn(root).Scale < 1 - SCALE_EPSILON then true else nil
			end, `Timed out waiting for {kind} text to shrink into 60px`)
			settleFrames(3)
			TS.try(function()
				connection = game:GetService("LogService").MessageOut:Connect(function(message, messageType)
					if messageType == Enum.MessageType.MessageError or (string.find(message, "re-entrancy", 1, true)) ~= nil then
						local _message = message
						table.insert(messages, _message)
					end
				end)
				mounted.update(followApp(60, spaced, false))
				settleFrames(2)
				Assert:undefined(mounted.host:FindFirstChild("Text", true), "Expected the Text to be removed from the slot")
				for _, slot in { 40, 120, 80 } do
					mounted.update(followApp(slot, spaced, false))
					settleFrames(3)
				end
			end, nil, function()
				local _result = connection
				if _result ~= nil then
					_result:Disconnect()
				end
			end)
		end)
		local _exp = #messages
		local _exp_1 = kind
		local _exp_2 = #messages
		local _condition = messages[1]
		if _condition == nil then
			_condition = ""
		end
		Assert:equal(_exp, 0, `Expected no errors or re-entrancy warnings after removing {_exp_1} text, got {_exp_2}: {_condition}`)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("Resizing fixed and auto-sized parents of several shrinking texts settles in bounded work that fits each width")
	local _descriptor = Test(TextShrinkResize, "boundedResizeWork", {
		value = TextShrinkResize.boundedResizeWork,
	})
	if _descriptor then
		TextShrinkResize.boundedResizeWork = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(TextShrinkResize, "boundedResizeWork", {
		value = TextShrinkResize.boundedResizeWork,
	})
	if _descriptor_1 then
		TextShrinkResize.boundedResizeWork = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(TextShrinkResize, "boundedResizeWork", {
		value = TextShrinkResize.boundedResizeWork,
	})
	if _descriptor_2 then
		TextShrinkResize.boundedResizeWork = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Narrowing the slot shrinks the scale further and widening it grows the scale back, fitting at every width")
	local _decorator_4 = Each({ { "spaced" }, { "plain" } })
	local _descriptor_3 = Test(TextShrinkResize, "followsResizes", {
		value = TextShrinkResize.followsResizes,
	})
	if _descriptor_3 then
		TextShrinkResize.followsResizes = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_4(TextShrinkResize, "followsResizes", {
		value = TextShrinkResize.followsResizes,
	})
	if _descriptor_4 then
		TextShrinkResize.followsResizes = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_3(TextShrinkResize, "followsResizes", {
		value = TextShrinkResize.followsResizes,
	})
	if _descriptor_5 then
		TextShrinkResize.followsResizes = _descriptor_5.value
	end
	local _descriptor_6 = _decorator_2(TextShrinkResize, "followsResizes", {
		value = TextShrinkResize.followsResizes,
	})
	if _descriptor_6 then
		TextShrinkResize.followsResizes = _descriptor_6.value
	end
	local _decorator_5 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_6 = DisplayName("After the text is removed, resizing its old slot logs no errors or re-entrancy warnings")
	local _decorator_7 = Each({ { "spaced" }, { "plain" } })
	local _descriptor_7 = Test(TextShrinkResize, "quietAfterRemoval", {
		value = TextShrinkResize.quietAfterRemoval,
	})
	if _descriptor_7 then
		TextShrinkResize.quietAfterRemoval = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_7(TextShrinkResize, "quietAfterRemoval", {
		value = TextShrinkResize.quietAfterRemoval,
	})
	if _descriptor_8 then
		TextShrinkResize.quietAfterRemoval = _descriptor_8.value
	end
	local _descriptor_9 = _decorator_6(TextShrinkResize, "quietAfterRemoval", {
		value = TextShrinkResize.quietAfterRemoval,
	})
	if _descriptor_9 then
		TextShrinkResize.quietAfterRemoval = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_5(TextShrinkResize, "quietAfterRemoval", {
		value = TextShrinkResize.quietAfterRemoval,
	})
	if _descriptor_10 then
		TextShrinkResize.quietAfterRemoval = _descriptor_10.value
	end
	TextShrinkResize = Tag("Studio")(TextShrinkResize) or TextShrinkResize
end
return TextShrinkResize
