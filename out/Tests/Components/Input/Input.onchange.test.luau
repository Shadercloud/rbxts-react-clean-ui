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
local Input = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Input").Input
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local settleFrames = _layout.settleFrames
local waitForGuiObject = _layout.waitForGuiObject
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
local HOST_WIDTH = 400
local HOST_HEIGHT = 200
local WATCH_FRAMES = 10
local function recorder()
	local result
	result = {
		changes = {},
		onChange = function(value)
			local _changes = result.changes
			local _value = value
			table.insert(_changes, _value)
		end,
	}
	return result
end
local function input(changes, props)
	local _attributes = table.clone(props)
	setmetatable(_attributes, nil)
	_attributes.onChange = changes.onChange
	return React.createElement(Input, _attributes)
end
local function waitForTextBox(mounted)
	return findDescendant(waitForGuiObject(mounted.host, "Input"), "TextBox")
end
local function focus(textBox)
	textBox:CaptureFocus()
	waitForLayout(function()
		return if textBox:IsFocused() then true else nil
	end, "Timed out waiting for CaptureFocus to focus the TextBox")
	settleFrames(2)
end
local function blur(textBox)
	textBox:ReleaseFocus()
	waitForLayout(function()
		return if not textBox:IsFocused() then true else nil
	end, "Timed out waiting for ReleaseFocus to blur the TextBox")
end
local function waitForText(textBox, expected, message)
	waitForLayout(function()
		return if textBox.Text == expected then true else nil
	end, `{message} (Text="{textBox.Text}")`)
end
local function formatChanges(changes)
	local _exp = changes.changes
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#_exp)
	local _callback = function(change)
		return `"{change}"`
	end
	for _k, _v in _exp do
		_newValue[_k] = _callback(_v, _k - 1, _exp)
	end
	-- ▲ ReadonlyArray.map ▲
	return `[{table.concat(_newValue, ", ")}]`
end
local function assertChanges(changes, expected, label)
	local actual = formatChanges(changes)
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#expected)
	local _callback = function(change)
		return `"{change}"`
	end
	for _k, _v in expected do
		_newValue[_k] = _callback(_v, _k - 1, expected)
	end
	-- ▲ ReadonlyArray.map ▲
	local wanted = `[{table.concat(_newValue, ", ")}]`
	Assert:equal(actual, wanted, `{label}: expected onChange calls {wanted}, got {actual}`)
end
local InputOnChangeValidation
do
	InputOnChangeValidation = setmetatable({}, {
		__tostring = function()
			return "InputOnChangeValidation"
		end,
	})
	InputOnChangeValidation.__index = InputOnChangeValidation
	function InputOnChangeValidation.new(...)
		local self = setmetatable({}, InputOnChangeValidation)
		return self:constructor(...) or self
	end
	function InputOnChangeValidation:constructor()
	end
	function InputOnChangeValidation:noChangeOnMount()
		for _, controlled in { false, true } do
			local changes = recorder()
			withMounted(HOST_WIDTH, HOST_HEIGHT, input(changes, {
				value = "hello",
				controlled = controlled,
			}), function(mounted)
				local textBox = waitForTextBox(mounted)
				settleFrames(WATCH_FRAMES)
				Assert:equal(textBox.Text, "hello", `controlled={controlled}: expected the mount value in the TextBox`)
				assertChanges(changes, {}, `controlled={controlled} mount`)
			end)
		end
	end
	function InputOnChangeValidation:noChangeOnUpdate()
		local changes = recorder()
		withMounted(HOST_WIDTH, HOST_HEIGHT, input(changes, {
			value = "1",
			controlled = true,
		}), function(mounted)
			local textBox = waitForTextBox(mounted)
			settleFrames(WATCH_FRAMES)
			mounted.update(input(changes, {
				value = "2",
				controlled = true,
			}))
			waitForText(textBox, "2", "Expected the TextBox to follow the new value")
			settleFrames(WATCH_FRAMES)
			mounted.update(input(changes, {
				value = "",
				controlled = true,
			}))
			waitForText(textBox, "", "Expected the TextBox to follow an emptied value")
			settleFrames(WATCH_FRAMES)
			assertChanges(changes, {}, "Controlled updates")
		end)
	end
	function InputOnChangeValidation:typedEditsReport()
		local changes = recorder()
		withMounted(HOST_WIDTH, HOST_HEIGHT, input(changes, {
			value = "",
		}), function(mounted)
			local textBox = waitForTextBox(mounted)
			settleFrames(WATCH_FRAMES)
			focus(textBox)
			textBox.Text = "a"
			settleFrames(3)
			textBox.Text = "ab"
			settleFrames(3)
			blur(textBox)
			settleFrames(WATCH_FRAMES)
			Assert:equal(textBox.Text, "ab", "Expected the typed text to stay after the blur")
			assertChanges(changes, { "a", "ab" }, "Typed edits")
		end)
	end
	function InputOnChangeValidation:rejectedNoReport()
		local changes = recorder()
		withMounted(HOST_WIDTH, HOST_HEIGHT, input(changes, {
			value = "",
			validation = "Number",
		}), function(mounted)
			local textBox = waitForTextBox(mounted)
			settleFrames(WATCH_FRAMES)
			focus(textBox)
			textBox.Text = "12"
			settleFrames(3)
			textBox.Text = "12a"
			waitForText(textBox, "12", "Expected the rejected keystroke to revert to the last valid text")
			settleFrames(WATCH_FRAMES)
			textBox.Text = "123"
			settleFrames(3)
			assertChanges(changes, { "12", "123" }, "Rejected keystroke")
		end)
	end
	function InputOnChangeValidation:clampReportsOnce()
		local changes = recorder()
		withMounted(HOST_WIDTH, HOST_HEIGHT, input(changes, {
			value = "",
			validation = "Number",
			max = 10,
		}), function(mounted)
			local textBox = waitForTextBox(mounted)
			settleFrames(WATCH_FRAMES)
			focus(textBox)
			textBox.Text = "50"
			settleFrames(3)
			blur(textBox)
			waitForText(textBox, "10", "Expected the blur to clamp the text to max")
			settleFrames(WATCH_FRAMES)
			assertChanges(changes, { "50", "10" }, "Clamp on blur")
		end)
	end
	function InputOnChangeValidation:invalidValueReverts()
		local changes = recorder()
		withMounted(HOST_WIDTH, HOST_HEIGHT, input(changes, {
			value = "1",
			controlled = true,
			validation = "Number",
		}), function(mounted)
			local textBox = waitForTextBox(mounted)
			settleFrames(WATCH_FRAMES)
			mounted.update(input(changes, {
				value = "abc",
				controlled = true,
				validation = "Number",
			}))
			settleFrames(WATCH_FRAMES)
			Assert:equal(textBox.Text, "1", "Expected the invalid controlled value to be rejected")
			assertChanges(changes, { "1" }, "Invalid controlled value")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("Mounting an uncontrolled or controlled Input shows its value without calling onChange")
	local _descriptor = Test(InputOnChangeValidation, "noChangeOnMount", {
		value = InputOnChangeValidation.noChangeOnMount,
	})
	if _descriptor then
		InputOnChangeValidation.noChangeOnMount = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(InputOnChangeValidation, "noChangeOnMount", {
		value = InputOnChangeValidation.noChangeOnMount,
	})
	if _descriptor_1 then
		InputOnChangeValidation.noChangeOnMount = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(InputOnChangeValidation, "noChangeOnMount", {
		value = InputOnChangeValidation.noChangeOnMount,
	})
	if _descriptor_2 then
		InputOnChangeValidation.noChangeOnMount = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Controlled value updates while unfocused reach the TextBox without calling onChange")
	local _descriptor_3 = Test(InputOnChangeValidation, "noChangeOnUpdate", {
		value = InputOnChangeValidation.noChangeOnUpdate,
	})
	if _descriptor_3 then
		InputOnChangeValidation.noChangeOnUpdate = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(InputOnChangeValidation, "noChangeOnUpdate", {
		value = InputOnChangeValidation.noChangeOnUpdate,
	})
	if _descriptor_4 then
		InputOnChangeValidation.noChangeOnUpdate = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(InputOnChangeValidation, "noChangeOnUpdate", {
		value = InputOnChangeValidation.noChangeOnUpdate,
	})
	if _descriptor_5 then
		InputOnChangeValidation.noChangeOnUpdate = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Each edit typed into the focused TextBox calls onChange once, and blurring adds no echo")
	local _descriptor_6 = Test(InputOnChangeValidation, "typedEditsReport", {
		value = InputOnChangeValidation.typedEditsReport,
	})
	if _descriptor_6 then
		InputOnChangeValidation.typedEditsReport = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(InputOnChangeValidation, "typedEditsReport", {
		value = InputOnChangeValidation.typedEditsReport,
	})
	if _descriptor_7 then
		InputOnChangeValidation.typedEditsReport = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(InputOnChangeValidation, "typedEditsReport", {
		value = InputOnChangeValidation.typedEditsReport,
	})
	if _descriptor_8 then
		InputOnChangeValidation.typedEditsReport = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("A rejected keystroke under Number validation reverts the box and adds no onChange call")
	local _descriptor_9 = Test(InputOnChangeValidation, "rejectedNoReport", {
		value = InputOnChangeValidation.rejectedNoReport,
	})
	if _descriptor_9 then
		InputOnChangeValidation.rejectedNoReport = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(InputOnChangeValidation, "rejectedNoReport", {
		value = InputOnChangeValidation.rejectedNoReport,
	})
	if _descriptor_10 then
		InputOnChangeValidation.rejectedNoReport = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(InputOnChangeValidation, "rejectedNoReport", {
		value = InputOnChangeValidation.rejectedNoReport,
	})
	if _descriptor_11 then
		InputOnChangeValidation.rejectedNoReport = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("A Number value above max is clamped on blur and onChange gets the clamped text exactly once")
	local _descriptor_12 = Test(InputOnChangeValidation, "clampReportsOnce", {
		value = InputOnChangeValidation.clampReportsOnce,
	})
	if _descriptor_12 then
		InputOnChangeValidation.clampReportsOnce = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(InputOnChangeValidation, "clampReportsOnce", {
		value = InputOnChangeValidation.clampReportsOnce,
	})
	if _descriptor_13 then
		InputOnChangeValidation.clampReportsOnce = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(InputOnChangeValidation, "clampReportsOnce", {
		value = InputOnChangeValidation.clampReportsOnce,
	})
	if _descriptor_14 then
		InputOnChangeValidation.clampReportsOnce = _descriptor_14.value
	end
	local _decorator_10 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_11 = DisplayName("A controlled value that fails Number validation is replaced by the last valid text, which is reported")
	local _descriptor_15 = Test(InputOnChangeValidation, "invalidValueReverts", {
		value = InputOnChangeValidation.invalidValueReverts,
	})
	if _descriptor_15 then
		InputOnChangeValidation.invalidValueReverts = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_11(InputOnChangeValidation, "invalidValueReverts", {
		value = InputOnChangeValidation.invalidValueReverts,
	})
	if _descriptor_16 then
		InputOnChangeValidation.invalidValueReverts = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_10(InputOnChangeValidation, "invalidValueReverts", {
		value = InputOnChangeValidation.invalidValueReverts,
	})
	if _descriptor_17 then
		InputOnChangeValidation.invalidValueReverts = _descriptor_17.value
	end
	InputOnChangeValidation = Tag("Studio")(InputOnChangeValidation) or InputOnChangeValidation
end
return InputOnChangeValidation
