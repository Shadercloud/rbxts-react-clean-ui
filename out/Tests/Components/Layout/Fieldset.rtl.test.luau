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
local Fieldset = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Fieldset").Fieldset
local VStack = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "VStack").VStack
local Text = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Typography", "Text").Text
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local assertAlignedRight = _layout.assertAlignedRight
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local assertLtrUnchanged = _direction.assertLtrUnchanged
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local WIDTH = 600
local HEIGHT = 200
local function fieldset(mirror, options)
	if options == nil then
		options = {}
	end
	local label = (React.createElement(Fieldset.Label, nil, React.createElement(Text, {
		name = "LabelText",
		text = "Label",
		mirror = mirror,
	})))
	local control = (React.createElement(Fieldset.Control, nil, React.createElement("frame", {
		key = "ControlContent",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(120, 32),
	})))
	return React.createElement("frame", {
		key = "Form",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}, React.createElement(VStack, {
		mirror = mirror,
	}, React.createElement(Fieldset, {
		mirror = mirror,
		checkbox = options.checkbox,
		wrap = options.wrap or "sm",
	}, if options.checkbox then control else label, if options.checkbox then label else control)))
end
local FieldsetRightToLeft
do
	FieldsetRightToLeft = setmetatable({}, {
		__tostring = function()
			return "FieldsetRightToLeft"
		end,
	})
	FieldsetRightToLeft.__index = FieldsetRightToLeft
	function FieldsetRightToLeft.new(...)
		local self = setmetatable({}, FieldsetRightToLeft)
		return self:constructor(...) or self
	end
	function FieldsetRightToLeft:constructor()
	end
	function FieldsetRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = WIDTH,
			height = HEIGHT,
			build = function(mirror)
				return fieldset(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "ControlContent")
			end,
			verify = function(host)
				return assertLeftOf(guiNamed(host, "LabelText"), guiNamed(host, "ControlContent"), "ltr label first")
			end,
		})
	end
	function FieldsetRightToLeft:labelOnRight()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", fieldset()), function(mounted)
			local label = guiNamed(mounted.host, "LabelText")
			local control = guiNamed(mounted.host, "ControlContent")
			assertLeftOf(control, label, "control left of label")
			assertAlignedRight(label.Parent.Parent, guiNamed(mounted.host, "Fieldset"), 1, "label slot at the right edge")
		end)
	end
	function FieldsetRightToLeft:checkboxVariant()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", fieldset(nil, {
			checkbox = true,
		})), function(mounted)
			assertLeftOf(guiNamed(mounted.host, "LabelText"), guiNamed(mounted.host, "ControlContent"), "label left of box")
		end)
	end
	function FieldsetRightToLeft:wrapsTopToBottom()
		withMounted(150, 300, withDirection("rtl", fieldset(nil, {
			wrap = "lg",
		})), function(mounted)
			local label = guiNamed(mounted.host, "LabelText")
			local control = guiNamed(mounted.host, "ControlContent")
			Assert["true"](Assert, label.AbsolutePosition.Y + label.AbsoluteSize.Y <= control.AbsolutePosition.Y + 0.5, `expected the label (y={label.AbsolutePosition.Y}) above the control (y={control.AbsolutePosition.Y})`)
		end)
	end
	function FieldsetRightToLeft:mirrorOffReverts()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", fieldset(false)), function(mounted)
			assertLeftOf(guiNamed(mounted.host, "LabelText"), guiNamed(mounted.host, "ControlContent"), "mirror off")
		end)
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", fieldset())), function(mounted)
			assertLeftOf(guiNamed(mounted.host, "LabelText"), guiNamed(mounted.host, "ControlContent"), "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the fieldset row is identical")
	local _descriptor = Test(FieldsetRightToLeft, "ltrUnchanged", {
		value = FieldsetRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		FieldsetRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(FieldsetRightToLeft, "ltrUnchanged", {
		value = FieldsetRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		FieldsetRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(FieldsetRightToLeft, "ltrUnchanged", {
		value = FieldsetRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		FieldsetRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the label sits on the right with the control to its left, and the row hugs the right edge")
	local _descriptor_3 = Test(FieldsetRightToLeft, "labelOnRight", {
		value = FieldsetRightToLeft.labelOnRight,
	})
	if _descriptor_3 then
		FieldsetRightToLeft.labelOnRight = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(FieldsetRightToLeft, "labelOnRight", {
		value = FieldsetRightToLeft.labelOnRight,
	})
	if _descriptor_4 then
		FieldsetRightToLeft.labelOnRight = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(FieldsetRightToLeft, "labelOnRight", {
		value = FieldsetRightToLeft.labelOnRight,
	})
	if _descriptor_5 then
		FieldsetRightToLeft.labelOnRight = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl the checkbox variant puts the box on the right and its label to the left")
	local _descriptor_6 = Test(FieldsetRightToLeft, "checkboxVariant", {
		value = FieldsetRightToLeft.checkboxVariant,
	})
	if _descriptor_6 then
		FieldsetRightToLeft.checkboxVariant = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(FieldsetRightToLeft, "checkboxVariant", {
		value = FieldsetRightToLeft.checkboxVariant,
	})
	if _descriptor_7 then
		FieldsetRightToLeft.checkboxVariant = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(FieldsetRightToLeft, "checkboxVariant", {
		value = FieldsetRightToLeft.checkboxVariant,
	})
	if _descriptor_8 then
		FieldsetRightToLeft.checkboxVariant = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("Under rtl a fieldset that wraps at a narrow width still puts the label above the control")
	local _descriptor_9 = Test(FieldsetRightToLeft, "wrapsTopToBottom", {
		value = FieldsetRightToLeft.wrapsTopToBottom,
	})
	if _descriptor_9 then
		FieldsetRightToLeft.wrapsTopToBottom = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(FieldsetRightToLeft, "wrapsTopToBottom", {
		value = FieldsetRightToLeft.wrapsTopToBottom,
	})
	if _descriptor_10 then
		FieldsetRightToLeft.wrapsTopToBottom = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(FieldsetRightToLeft, "wrapsTopToBottom", {
		value = FieldsetRightToLeft.wrapsTopToBottom,
	})
	if _descriptor_11 then
		FieldsetRightToLeft.wrapsTopToBottom = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("With mirror off, or under a nested ltr provider, the label stays on the left")
	local _descriptor_12 = Test(FieldsetRightToLeft, "mirrorOffReverts", {
		value = FieldsetRightToLeft.mirrorOffReverts,
	})
	if _descriptor_12 then
		FieldsetRightToLeft.mirrorOffReverts = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(FieldsetRightToLeft, "mirrorOffReverts", {
		value = FieldsetRightToLeft.mirrorOffReverts,
	})
	if _descriptor_13 then
		FieldsetRightToLeft.mirrorOffReverts = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(FieldsetRightToLeft, "mirrorOffReverts", {
		value = FieldsetRightToLeft.mirrorOffReverts,
	})
	if _descriptor_14 then
		FieldsetRightToLeft.mirrorOffReverts = _descriptor_14.value
	end
	FieldsetRightToLeft = Tag("Studio")(FieldsetRightToLeft) or FieldsetRightToLeft
end
return FieldsetRightToLeft
