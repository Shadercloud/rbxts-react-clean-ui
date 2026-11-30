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
local Draggable = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Draggable").Draggable
local RegistryProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "registry.provider").RegistryProvider
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local settleFrames = _layout.settleFrames
local waitForGuiObject = _layout.waitForGuiObject
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
local function draggableWith(ref)
	return React.createElement(RegistryProvider, nil, React.createElement(Draggable, {
		id = "item",
		ref = ref,
	}, React.createElement("frame", {
		key = "DragItem",
		Size = UDim2.fromOffset(120, 60),
		BackgroundTransparency = 1,
	})))
end
local DraggableRefValidation
do
	DraggableRefValidation = setmetatable({}, {
		__tostring = function()
			return "DraggableRefValidation"
		end,
	})
	DraggableRefValidation.__index = DraggableRefValidation
	function DraggableRefValidation.new(...)
		local self = setmetatable({}, DraggableRefValidation)
		return self:constructor(...) or self
	end
	function DraggableRefValidation:constructor()
	end
	function DraggableRefValidation:refObjectResolves()
		local ref = React.createRef()
		withMounted(300, 200, draggableWith(ref), function(mounted)
			local dragItem = waitForGuiObject(mounted.host, "DragItem")
			waitForLayout(function()
				return ref.current
			end, "Timed out waiting for the Draggable ref to be set")
			Assert:equal(ref.current, dragItem)
		end)
	end
	function DraggableRefValidation:callbackRefResolves()
		local state = {
			log = {},
		}
		local callback = function(instance)
			state.current = instance
			local _log = state.log
			local _arg0 = if instance == nil then "nil" else instance.Name
			table.insert(_log, _arg0)
		end
		withMounted(300, 200, draggableWith(callback), function(mounted)
			local dragItem = waitForGuiObject(mounted.host, "DragItem")
			settleFrames(2)
			Assert:equal(state.current, dragItem, `Expected the callback ref to hold the DragItem frame, log: {table.concat(state.log, ",")}`)
			mounted.update(React.createElement(RegistryProvider, nil, nil))
			settleFrames(2)
			Assert:undefined(state.current, `Expected the callback ref to be cleared after unmount, log: {table.concat(state.log, ",")}`)
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("A ref object passed to Draggable resolves to the rendered child Frame")
	local _descriptor = Test(DraggableRefValidation, "refObjectResolves", {
		value = DraggableRefValidation.refObjectResolves,
	})
	if _descriptor then
		DraggableRefValidation.refObjectResolves = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(DraggableRefValidation, "refObjectResolves", {
		value = DraggableRefValidation.refObjectResolves,
	})
	if _descriptor_1 then
		DraggableRefValidation.refObjectResolves = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(DraggableRefValidation, "refObjectResolves", {
		value = DraggableRefValidation.refObjectResolves,
	})
	if _descriptor_2 then
		DraggableRefValidation.refObjectResolves = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("A callback ref passed to Draggable receives the child instance and is cleared on unmount")
	local _descriptor_3 = Test(DraggableRefValidation, "callbackRefResolves", {
		value = DraggableRefValidation.callbackRefResolves,
	})
	if _descriptor_3 then
		DraggableRefValidation.callbackRefResolves = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(DraggableRefValidation, "callbackRefResolves", {
		value = DraggableRefValidation.callbackRefResolves,
	})
	if _descriptor_4 then
		DraggableRefValidation.callbackRefResolves = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(DraggableRefValidation, "callbackRefResolves", {
		value = DraggableRefValidation.callbackRefResolves,
	})
	if _descriptor_5 then
		DraggableRefValidation.callbackRefResolves = _descriptor_5.value
	end
	DraggableRefValidation = Tag("Studio")(DraggableRefValidation) or DraggableRefValidation
end
return DraggableRefValidation
