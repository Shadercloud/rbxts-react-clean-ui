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
local Checkbox = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Checkbox").Checkbox
local Input = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Input").Input
local Select = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Select").Select
local Switch = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Switch").Switch
local Textarea = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Textarea").Textarea
local _Fieldset = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Fieldset")
local Fieldset = _Fieldset.Fieldset
local FieldsetContext = _Fieldset.FieldsetContext
local VStack = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "VStack").VStack
local Text = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Typography", "Text").Text
local OverlayProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "overlay.provider").OverlayProvider
local activateButton = TS.import(script, script.Parent.Parent.Parent, "Helpers", "fiber").activateButton
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local settleFrames = _layout.settleFrames
local waitForDescendant = _layout.waitForDescendant
local waitForGuiObject = _layout.waitForGuiObject
local withMounted = _layout.withMounted
local probe = {
	fires = 0,
}
local function LabelProbe()
	local context = React.useContext(FieldsetContext)
	React.useEffect(function()
		local _connection = context
		if _connection ~= nil then
			_connection = _connection.labelActivated.Event:Connect(function()
				probe.fires += 1
			end)
		end
		local connection = _connection
		return function()
			local _result = connection
			if _result ~= nil then
				_result = _result:Disconnect()
			end
			return _result
		end
	end, { context })
	return React.createElement("frame", {
		key = "Probe",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(20, 20),
	})
end
local function recorder(values)
	return function(value)
		local _values = values
		local _value = value
		table.insert(_values, _value)
	end
end
local function fieldsetWith(disabled, control)
	return React.createElement(OverlayProvider, nil, React.createElement("frame", {
		key = "Form",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}, React.createElement(VStack, nil, React.createElement(Fieldset, {
		disabled = disabled,
	}, React.createElement(Fieldset.Label, nil, React.createElement(Text, {
		text = "Label",
	})), React.createElement(Fieldset.Control, nil, control)))))
end
local function clickLabel(mounted)
	activateButton(mounted, waitForGuiObject(mounted.host, "FieldsetLabelButton"))
end
local function waitForTextBox(host, rootName)
	local root = waitForGuiObject(host, rootName)
	return waitForDescendant(root, "TextBox", function(box)
		return box:IsA("TextBox")
	end)
end
local FieldsetDisabledValidation
do
	FieldsetDisabledValidation = setmetatable({}, {
		__tostring = function()
			return "FieldsetDisabledValidation"
		end,
	})
	FieldsetDisabledValidation.__index = FieldsetDisabledValidation
	function FieldsetDisabledValidation.new(...)
		local self = setmetatable({}, FieldsetDisabledValidation)
		return self:constructor(...) or self
	end
	function FieldsetDisabledValidation:constructor()
	end
	function FieldsetDisabledValidation:checkboxInert()
		local values = {}
		withMounted(500, 200, fieldsetWith(true, React.createElement(Checkbox, {
			onChange = recorder(values),
		})), function(mounted)
			local box = waitForGuiObject(mounted.host, "Checkbox")
			activateButton(mounted, box)
			clickLabel(mounted)
			settleFrames(3)
			Assert:deepEqual(values, {})
			Assert["false"](Assert, box.Active, "Expected Active=false on the Checkbox box")
		end)
	end
	function FieldsetDisabledValidation:switchInert()
		local values = {}
		withMounted(500, 200, fieldsetWith(true, React.createElement(Switch, {
			onChange = recorder(values),
		})), function(mounted)
			local track = waitForGuiObject(mounted.host, "Switch")
			activateButton(mounted, track)
			clickLabel(mounted)
			settleFrames(3)
			Assert:deepEqual(values, {})
			Assert["false"](Assert, track.Active, "Expected Active=false on the Switch")
		end)
	end
	function FieldsetDisabledValidation:inputInert()
		withMounted(500, 200, fieldsetWith(true, React.createElement(Input, {
			value = "Hello",
		})), function(mounted)
			local box = waitForTextBox(mounted.host, "Input")
			Assert["false"](Assert, box.TextEditable, "Expected TextEditable=false")
			Assert["false"](Assert, box.Interactable, "Expected Interactable=false")
		end)
	end
	function FieldsetDisabledValidation:textareaInert()
		withMounted(500, 300, fieldsetWith(true, React.createElement(Textarea, {
			value = "Hello",
		})), function(mounted)
			local box = waitForTextBox(mounted.host, "Textarea")
			Assert["false"](Assert, box.TextEditable, "Expected TextEditable=false")
			Assert["false"](Assert, box.Interactable, "Expected Interactable=false")
		end)
	end
	function FieldsetDisabledValidation:selectInert()
		withMounted(500, 300, fieldsetWith(true, React.createElement(Select, nil, React.createElement(Select.Option, {
			text = "Alpha",
		}), React.createElement(Select.Option, {
			text = "Beta",
		}))), function(mounted)
			waitForGuiObject(mounted.host, "OverlayProvider")
			local selectRoot = waitForGuiObject(mounted.host, "Select")
			activateButton(mounted, findDescendant(selectRoot, "SelectButton"))
			clickLabel(mounted)
			settleFrames(3)
			Assert:undefined(mounted.host:FindFirstChild("SelectDropdown", true), "Expected no SelectDropdown")
		end)
	end
	function FieldsetDisabledValidation:labelGated(variant, disabled, expected)
		probe.fires = 0
		withMounted(500, 200, fieldsetWith(disabled, React.createElement(LabelProbe)), function(mounted)
			waitForGuiObject(mounted.host, "Probe")
			settleFrames(1)
			clickLabel(mounted)
			settleFrames(3)
			Assert:equal(probe.fires, expected, `{variant}: labelActivated fires`)
		end)
	end
	function FieldsetDisabledValidation:eitherDisables(variant, own, fieldset, enabled)
		local values = {}
		withMounted(500, 200, fieldsetWith(fieldset, React.createElement(Switch, {
			disabled = own,
			onChange = recorder(values),
		})), function(mounted)
			local track = waitForGuiObject(mounted.host, "Switch")
			activateButton(mounted, track)
			settleFrames(2)
			Assert:equal(track.Active, enabled, `{variant}: Active`)
			Assert:deepEqual(values, if enabled then { true } else {}, `{variant}: onChange calls`)
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("A Checkbox inside a disabled Fieldset ignores its own click and the label, and is inactive")
	local _descriptor = Test(FieldsetDisabledValidation, "checkboxInert", {
		value = FieldsetDisabledValidation.checkboxInert,
	})
	if _descriptor then
		FieldsetDisabledValidation.checkboxInert = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(FieldsetDisabledValidation, "checkboxInert", {
		value = FieldsetDisabledValidation.checkboxInert,
	})
	if _descriptor_1 then
		FieldsetDisabledValidation.checkboxInert = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(FieldsetDisabledValidation, "checkboxInert", {
		value = FieldsetDisabledValidation.checkboxInert,
	})
	if _descriptor_2 then
		FieldsetDisabledValidation.checkboxInert = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("A Switch inside a disabled Fieldset ignores its own click and the label, and is inactive")
	local _descriptor_3 = Test(FieldsetDisabledValidation, "switchInert", {
		value = FieldsetDisabledValidation.switchInert,
	})
	if _descriptor_3 then
		FieldsetDisabledValidation.switchInert = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(FieldsetDisabledValidation, "switchInert", {
		value = FieldsetDisabledValidation.switchInert,
	})
	if _descriptor_4 then
		FieldsetDisabledValidation.switchInert = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(FieldsetDisabledValidation, "switchInert", {
		value = FieldsetDisabledValidation.switchInert,
	})
	if _descriptor_5 then
		FieldsetDisabledValidation.switchInert = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("An Input inside a disabled Fieldset has a non-editable, non-interactable TextBox")
	local _descriptor_6 = Test(FieldsetDisabledValidation, "inputInert", {
		value = FieldsetDisabledValidation.inputInert,
	})
	if _descriptor_6 then
		FieldsetDisabledValidation.inputInert = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(FieldsetDisabledValidation, "inputInert", {
		value = FieldsetDisabledValidation.inputInert,
	})
	if _descriptor_7 then
		FieldsetDisabledValidation.inputInert = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(FieldsetDisabledValidation, "inputInert", {
		value = FieldsetDisabledValidation.inputInert,
	})
	if _descriptor_8 then
		FieldsetDisabledValidation.inputInert = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("A Textarea inside a disabled Fieldset has a non-editable, non-interactable TextBox")
	local _descriptor_9 = Test(FieldsetDisabledValidation, "textareaInert", {
		value = FieldsetDisabledValidation.textareaInert,
	})
	if _descriptor_9 then
		FieldsetDisabledValidation.textareaInert = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(FieldsetDisabledValidation, "textareaInert", {
		value = FieldsetDisabledValidation.textareaInert,
	})
	if _descriptor_10 then
		FieldsetDisabledValidation.textareaInert = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(FieldsetDisabledValidation, "textareaInert", {
		value = FieldsetDisabledValidation.textareaInert,
	})
	if _descriptor_11 then
		FieldsetDisabledValidation.textareaInert = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("A Select inside a disabled Fieldset opens no dropdown from its button or from the label")
	local _descriptor_12 = Test(FieldsetDisabledValidation, "selectInert", {
		value = FieldsetDisabledValidation.selectInert,
	})
	if _descriptor_12 then
		FieldsetDisabledValidation.selectInert = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(FieldsetDisabledValidation, "selectInert", {
		value = FieldsetDisabledValidation.selectInert,
	})
	if _descriptor_13 then
		FieldsetDisabledValidation.selectInert = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(FieldsetDisabledValidation, "selectInert", {
		value = FieldsetDisabledValidation.selectInert,
	})
	if _descriptor_14 then
		FieldsetDisabledValidation.selectInert = _descriptor_14.value
	end
	local _decorator_10 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_11 = Each({ { "enabled", false, 1 }, { "disabled", true, 0 } })
	local _decorator_12 = DisplayName("Fieldset.Label fires labelActivated only while the Fieldset is enabled")
	local _descriptor_15 = Test(FieldsetDisabledValidation, "labelGated", {
		value = FieldsetDisabledValidation.labelGated,
	})
	if _descriptor_15 then
		FieldsetDisabledValidation.labelGated = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_12(FieldsetDisabledValidation, "labelGated", {
		value = FieldsetDisabledValidation.labelGated,
	})
	if _descriptor_16 then
		FieldsetDisabledValidation.labelGated = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_11(FieldsetDisabledValidation, "labelGated", {
		value = FieldsetDisabledValidation.labelGated,
	})
	if _descriptor_17 then
		FieldsetDisabledValidation.labelGated = _descriptor_17.value
	end
	local _descriptor_18 = _decorator_10(FieldsetDisabledValidation, "labelGated", {
		value = FieldsetDisabledValidation.labelGated,
	})
	if _descriptor_18 then
		FieldsetDisabledValidation.labelGated = _descriptor_18.value
	end
	local _decorator_13 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_14 = Each({ { "neither", false, false, true }, { "own", true, false, false }, { "fieldset", false, true, false }, { "both", true, true, false } })
	local _decorator_15 = DisplayName("A control is disabled when its own disabled prop or the Fieldset's is set, and enabled only when neither is")
	local _descriptor_19 = Test(FieldsetDisabledValidation, "eitherDisables", {
		value = FieldsetDisabledValidation.eitherDisables,
	})
	if _descriptor_19 then
		FieldsetDisabledValidation.eitherDisables = _descriptor_19.value
	end
	local _descriptor_20 = _decorator_15(FieldsetDisabledValidation, "eitherDisables", {
		value = FieldsetDisabledValidation.eitherDisables,
	})
	if _descriptor_20 then
		FieldsetDisabledValidation.eitherDisables = _descriptor_20.value
	end
	local _descriptor_21 = _decorator_14(FieldsetDisabledValidation, "eitherDisables", {
		value = FieldsetDisabledValidation.eitherDisables,
	})
	if _descriptor_21 then
		FieldsetDisabledValidation.eitherDisables = _descriptor_21.value
	end
	local _descriptor_22 = _decorator_13(FieldsetDisabledValidation, "eitherDisables", {
		value = FieldsetDisabledValidation.eitherDisables,
	})
	if _descriptor_22 then
		FieldsetDisabledValidation.eitherDisables = _descriptor_22.value
	end
	FieldsetDisabledValidation = Tag("Studio")(FieldsetDisabledValidation) or FieldsetDisabledValidation
end
return FieldsetDisabledValidation
