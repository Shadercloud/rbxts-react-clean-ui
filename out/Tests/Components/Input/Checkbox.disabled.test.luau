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
local Fieldset = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Fieldset").Fieldset
local ThemeProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "theme.provider").ThemeProvider
local _Theme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme")
local DefaultTheme = _Theme.DefaultTheme
local extendTheme = _Theme.extendTheme
local activateButton = TS.import(script, script.Parent.Parent.Parent, "Helpers", "fiber").activateButton
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local settleFrames = _layout.settleFrames
local waitForGuiObject = _layout.waitForGuiObject
local withMounted = _layout.withMounted
local LABEL = "Accept"
local NO_DIM_THEME = extendTheme(DefaultTheme, {
	components = {
		checkbox = {
			disabledTransparency = 0,
		},
	},
})
local function recorder(values)
	return function(value)
		local _values = values
		local _value = value
		table.insert(_values, _value)
	end
end
local function labelled(disabled, values, theme)
	if theme == nil then
		theme = DefaultTheme
	end
	return React.createElement(ThemeProvider, {
		theme = theme,
	}, React.createElement(Checkbox, {
		label = LABEL,
		defaultChecked = true,
		disabled = disabled,
		onChange = recorder(values),
	}))
end
local function inFieldset(values)
	return React.createElement("frame", {
		key = "Form",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}, React.createElement(Fieldset, {
		disabled = true,
		checkbox = true,
	}, React.createElement(Fieldset.Control, nil, React.createElement(Checkbox, {
		label = LABEL,
		defaultChecked = true,
		onChange = recorder(values),
	}))))
end
local function fixtureFor(source, values)
	return if source == "fieldset" then inFieldset(values) else labelled(true, values)
end
local function readLook(host)
	local box = waitForGuiObject(host, "CheckboxBox")
	local stroke = box:FindFirstChild("Stroke")
	Assert:notUndefined(stroke, "Expected a Stroke UIStroke directly under CheckboxBox")
	return {
		fill = box.BackgroundTransparency,
		stroke = stroke.Transparency,
		icon = findDescendant(box, "CheckboxIcon").ImageTransparency,
		label = findDescendant(host, "CheckboxLabelText").TextTransparency,
	}
end
local function assertLook(look, expected, label)
	Assert:equal(look.fill, expected.fill, `{label}: fill transparency`)
	Assert:equal(look.stroke, expected.stroke, `{label}: stroke transparency`)
	Assert:equal(look.icon, expected.icon, `{label}: icon transparency`)
	Assert:equal(look.label, expected.label, `{label}: label transparency`)
end
local function baseFill(theme)
	local _condition = theme.components.checkbox.backgroundTransparency
	if _condition == nil then
		_condition = theme.components.button.backgroundTransparency
	end
	return _condition
end
local function dimmed(transparency, amount)
	return 1 - (1 - transparency) * (1 - amount)
end
local CheckboxDisabledValidation
do
	CheckboxDisabledValidation = setmetatable({}, {
		__tostring = function()
			return "CheckboxDisabledValidation"
		end,
	})
	CheckboxDisabledValidation.__index = CheckboxDisabledValidation
	function CheckboxDisabledValidation.new(...)
		local self = setmetatable({}, CheckboxDisabledValidation)
		return self:constructor(...) or self
	end
	function CheckboxDisabledValidation:constructor()
	end
	function CheckboxDisabledValidation:blocksToggles()
		local values = {}
		withMounted(300, 200, labelled(true, values), function(mounted)
			local box = waitForGuiObject(mounted.host, "CheckboxBox")
			local label = waitForGuiObject(mounted.host, "CheckboxLabel")
			activateButton(mounted, box)
			activateButton(mounted, label)
			settleFrames(3)
			Assert:deepEqual(values, {}, "Expected no onChange from a disabled Checkbox")
			Assert["true"](Assert, findDescendant(box, "CheckboxIcon").Image ~= "", "Expected the box to stay checked")
			Assert["false"](Assert, box.Active, "Expected the disabled box to have Active=false")
		end)
	end
	function CheckboxDisabledValidation:reenableToggles()
		local values = {}
		withMounted(300, 200, labelled(true, values), function(mounted)
			local box = waitForGuiObject(mounted.host, "CheckboxBox")
			mounted.update(labelled(false, values))
			settleFrames(2)
			activateButton(mounted, box)
			Assert["true"](Assert, box.Active, "Expected the enabled box to be Active")
			Assert:deepEqual(values, { false })
		end)
	end
	function CheckboxDisabledValidation:dimsDisabled(source)
		local values = {}
		withMounted(400, 200, fixtureFor(source, values), function(mounted)
			local _condition = DefaultTheme.components.checkbox.disabledTransparency
			if _condition == nil then
				_condition = 0.5
			end
			local amount = _condition
			assertLook(readLook(mounted.host), {
				fill = dimmed(baseFill(DefaultTheme), amount),
				stroke = 0.5,
				icon = 0.5,
				label = 0.5,
			}, source)
		end)
	end
	function CheckboxDisabledValidation:enabledUndimmed()
		local values = {}
		withMounted(300, 200, labelled(nil, values), function(mounted)
			local _exp = readLook(mounted.host)
			local _object = {
				fill = baseFill(DefaultTheme),
			}
			local _left = "stroke"
			local _condition = DefaultTheme.components.checkbox.borderTransparency
			if _condition == nil then
				_condition = 0
			end
			_object[_left] = _condition
			_object.icon = 0
			_object.label = 0
			assertLook(_exp, _object, "enabled")
		end)
	end
	function CheckboxDisabledValidation:zeroNoDim()
		local values = {}
		withMounted(300, 200, labelled(true, values, NO_DIM_THEME), function(mounted)
			local _exp = readLook(mounted.host)
			local _object = {
				fill = baseFill(NO_DIM_THEME),
			}
			local _left = "stroke"
			local _condition = NO_DIM_THEME.components.checkbox.borderTransparency
			if _condition == nil then
				_condition = 0
			end
			_object[_left] = _condition
			_object.icon = 0
			_object.label = 0
			assertLook(_exp, _object, "disabledTransparency 0")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("A disabled Checkbox ignores box and label clicks, keeps its state and reports nothing")
	local _descriptor = Test(CheckboxDisabledValidation, "blocksToggles", {
		value = CheckboxDisabledValidation.blocksToggles,
	})
	if _descriptor then
		CheckboxDisabledValidation.blocksToggles = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(CheckboxDisabledValidation, "blocksToggles", {
		value = CheckboxDisabledValidation.blocksToggles,
	})
	if _descriptor_1 then
		CheckboxDisabledValidation.blocksToggles = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(CheckboxDisabledValidation, "blocksToggles", {
		value = CheckboxDisabledValidation.blocksToggles,
	})
	if _descriptor_2 then
		CheckboxDisabledValidation.blocksToggles = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Re-enabling a disabled Checkbox restores Active and lets a click report the flipped value")
	local _descriptor_3 = Test(CheckboxDisabledValidation, "reenableToggles", {
		value = CheckboxDisabledValidation.reenableToggles,
	})
	if _descriptor_3 then
		CheckboxDisabledValidation.reenableToggles = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(CheckboxDisabledValidation, "reenableToggles", {
		value = CheckboxDisabledValidation.reenableToggles,
	})
	if _descriptor_4 then
		CheckboxDisabledValidation.reenableToggles = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(CheckboxDisabledValidation, "reenableToggles", {
		value = CheckboxDisabledValidation.reenableToggles,
	})
	if _descriptor_5 then
		CheckboxDisabledValidation.reenableToggles = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = Each({ { "prop" }, { "fieldset" } })
	local _decorator_6 = DisplayName("Disabled by its own prop or by a disabled Fieldset, the fill, stroke, icon and label fade to 0.5 under DefaultTheme")
	local _descriptor_6 = Test(CheckboxDisabledValidation, "dimsDisabled", {
		value = CheckboxDisabledValidation.dimsDisabled,
	})
	if _descriptor_6 then
		CheckboxDisabledValidation.dimsDisabled = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_6(CheckboxDisabledValidation, "dimsDisabled", {
		value = CheckboxDisabledValidation.dimsDisabled,
	})
	if _descriptor_7 then
		CheckboxDisabledValidation.dimsDisabled = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_5(CheckboxDisabledValidation, "dimsDisabled", {
		value = CheckboxDisabledValidation.dimsDisabled,
	})
	if _descriptor_8 then
		CheckboxDisabledValidation.dimsDisabled = _descriptor_8.value
	end
	local _descriptor_9 = _decorator_4(CheckboxDisabledValidation, "dimsDisabled", {
		value = CheckboxDisabledValidation.dimsDisabled,
	})
	if _descriptor_9 then
		CheckboxDisabledValidation.dimsDisabled = _descriptor_9.value
	end
	local _decorator_7 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_8 = DisplayName("An enabled Checkbox keeps the undimmed theme transparencies")
	local _descriptor_10 = Test(CheckboxDisabledValidation, "enabledUndimmed", {
		value = CheckboxDisabledValidation.enabledUndimmed,
	})
	if _descriptor_10 then
		CheckboxDisabledValidation.enabledUndimmed = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_8(CheckboxDisabledValidation, "enabledUndimmed", {
		value = CheckboxDisabledValidation.enabledUndimmed,
	})
	if _descriptor_11 then
		CheckboxDisabledValidation.enabledUndimmed = _descriptor_11.value
	end
	local _descriptor_12 = _decorator_7(CheckboxDisabledValidation, "enabledUndimmed", {
		value = CheckboxDisabledValidation.enabledUndimmed,
	})
	if _descriptor_12 then
		CheckboxDisabledValidation.enabledUndimmed = _descriptor_12.value
	end
	local _decorator_9 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_10 = DisplayName("A theme with checkbox.disabledTransparency 0 leaves a disabled Checkbox undimmed")
	local _descriptor_13 = Test(CheckboxDisabledValidation, "zeroNoDim", {
		value = CheckboxDisabledValidation.zeroNoDim,
	})
	if _descriptor_13 then
		CheckboxDisabledValidation.zeroNoDim = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_10(CheckboxDisabledValidation, "zeroNoDim", {
		value = CheckboxDisabledValidation.zeroNoDim,
	})
	if _descriptor_14 then
		CheckboxDisabledValidation.zeroNoDim = _descriptor_14.value
	end
	local _descriptor_15 = _decorator_9(CheckboxDisabledValidation, "zeroNoDim", {
		value = CheckboxDisabledValidation.zeroNoDim,
	})
	if _descriptor_15 then
		CheckboxDisabledValidation.zeroNoDim = _descriptor_15.value
	end
	CheckboxDisabledValidation = Tag("Studio")(CheckboxDisabledValidation) or CheckboxDisabledValidation
end
return CheckboxDisabledValidation
