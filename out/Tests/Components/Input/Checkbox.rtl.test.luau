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
local Checkbox = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Checkbox").Checkbox
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local assertLtrUnchanged = _direction.assertLtrUnchanged
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local function checkbox(mirror, label)
	if label == nil then
		label = true
	end
	return React.createElement(Checkbox, {
		checked = true,
		label = if label then "Accept" else nil,
		mirror = mirror,
	})
end
local CheckboxRightToLeft
do
	CheckboxRightToLeft = setmetatable({}, {
		__tostring = function()
			return "CheckboxRightToLeft"
		end,
	})
	CheckboxRightToLeft.__index = CheckboxRightToLeft
	function CheckboxRightToLeft.new(...)
		local self = setmetatable({}, CheckboxRightToLeft)
		return self:constructor(...) or self
	end
	function CheckboxRightToLeft:constructor()
	end
	function CheckboxRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 400,
			height = 200,
			build = function(mirror)
				return checkbox(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "CheckboxLabel")
			end,
			verify = function(host)
				local box = guiNamed(host, "CheckboxBox")
				Assert:equal(box.LayoutOrder, 1)
				Assert:equal(guiNamed(host, "CheckboxLabel").LayoutOrder, 2)
				assertLeftOf(box, guiNamed(host, "CheckboxLabel"), "ltr box first")
			end,
		})
	end
	function CheckboxRightToLeft:ltrUnlabelled()
		assertLtrUnchanged({
			width = 400,
			height = 200,
			build = function(mirror)
				return checkbox(mirror, false)
			end,
			verify = function(host)
				return Assert:equal(guiNamed(host, "Checkbox").LayoutOrder, 0)
			end,
			rtlDiffers = false,
		})
	end
	function CheckboxRightToLeft:labelOnLeft()
		withMounted(400, 200, withDirection("rtl", checkbox()), function(mounted)
			local box = guiNamed(mounted.host, "CheckboxBox")
			local label = guiNamed(mounted.host, "CheckboxLabel")
			Assert:equal(box.LayoutOrder, -1)
			Assert:equal(label.LayoutOrder, -2)
			assertLeftOf(label, box, "label left of box")
		end)
	end
	function CheckboxRightToLeft:unlabelledUnset()
		withMounted(400, 200, withDirection("rtl", checkbox(nil, false)), function(mounted)
			Assert:equal(guiNamed(mounted.host, "Checkbox").LayoutOrder, 0)
		end)
	end
	function CheckboxRightToLeft:mirrorOffReverts()
		withMounted(400, 200, withDirection("rtl", checkbox(false)), function(mounted)
			assertLeftOf(guiNamed(mounted.host, "CheckboxBox"), guiNamed(mounted.host, "CheckboxLabel"), "mirror off")
		end)
		withMounted(400, 200, withDirection("rtl", withDirection("ltr", checkbox())), function(mounted)
			assertLeftOf(guiNamed(mounted.host, "CheckboxBox"), guiNamed(mounted.host, "CheckboxLabel"), "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off a labelled checkbox is identical")
	local _descriptor = Test(CheckboxRightToLeft, "ltrUnchanged", {
		value = CheckboxRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		CheckboxRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(CheckboxRightToLeft, "ltrUnchanged", {
		value = CheckboxRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		CheckboxRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(CheckboxRightToLeft, "ltrUnchanged", {
		value = CheckboxRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		CheckboxRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("With no provider, CleanUiProvider or an ltr provider an unlabelled checkbox is identical")
	local _descriptor_3 = Test(CheckboxRightToLeft, "ltrUnlabelled", {
		value = CheckboxRightToLeft.ltrUnlabelled,
	})
	if _descriptor_3 then
		CheckboxRightToLeft.ltrUnlabelled = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(CheckboxRightToLeft, "ltrUnlabelled", {
		value = CheckboxRightToLeft.ltrUnlabelled,
	})
	if _descriptor_4 then
		CheckboxRightToLeft.ltrUnlabelled = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(CheckboxRightToLeft, "ltrUnlabelled", {
		value = CheckboxRightToLeft.ltrUnlabelled,
	})
	if _descriptor_5 then
		CheckboxRightToLeft.ltrUnlabelled = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl the label sits on the left of the box")
	local _descriptor_6 = Test(CheckboxRightToLeft, "labelOnLeft", {
		value = CheckboxRightToLeft.labelOnLeft,
	})
	if _descriptor_6 then
		CheckboxRightToLeft.labelOnLeft = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(CheckboxRightToLeft, "labelOnLeft", {
		value = CheckboxRightToLeft.labelOnLeft,
	})
	if _descriptor_7 then
		CheckboxRightToLeft.labelOnLeft = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(CheckboxRightToLeft, "labelOnLeft", {
		value = CheckboxRightToLeft.labelOnLeft,
	})
	if _descriptor_8 then
		CheckboxRightToLeft.labelOnLeft = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("Under rtl an unlabelled checkbox leaves its LayoutOrder unset")
	local _descriptor_9 = Test(CheckboxRightToLeft, "unlabelledUnset", {
		value = CheckboxRightToLeft.unlabelledUnset,
	})
	if _descriptor_9 then
		CheckboxRightToLeft.unlabelledUnset = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(CheckboxRightToLeft, "unlabelledUnset", {
		value = CheckboxRightToLeft.unlabelledUnset,
	})
	if _descriptor_10 then
		CheckboxRightToLeft.unlabelledUnset = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(CheckboxRightToLeft, "unlabelledUnset", {
		value = CheckboxRightToLeft.unlabelledUnset,
	})
	if _descriptor_11 then
		CheckboxRightToLeft.unlabelledUnset = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("With mirror off, or under a nested ltr provider, the box stays before its label")
	local _descriptor_12 = Test(CheckboxRightToLeft, "mirrorOffReverts", {
		value = CheckboxRightToLeft.mirrorOffReverts,
	})
	if _descriptor_12 then
		CheckboxRightToLeft.mirrorOffReverts = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(CheckboxRightToLeft, "mirrorOffReverts", {
		value = CheckboxRightToLeft.mirrorOffReverts,
	})
	if _descriptor_13 then
		CheckboxRightToLeft.mirrorOffReverts = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(CheckboxRightToLeft, "mirrorOffReverts", {
		value = CheckboxRightToLeft.mirrorOffReverts,
	})
	if _descriptor_14 then
		CheckboxRightToLeft.mirrorOffReverts = _descriptor_14.value
	end
	CheckboxRightToLeft = Tag("Studio")(CheckboxRightToLeft) or CheckboxRightToLeft
end
return CheckboxRightToLeft
