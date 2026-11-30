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
local Input = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Input").Input
local DefaultIconSet = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme").DefaultIconSet
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local assertLtrUnchanged = _direction.assertLtrUnchanged
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}"
local function image(name)
	return `rbxassetid://{DefaultIconSet[name]}`
end
local function input(mirror, value, placeholder, alignment)
	if value == nil then
		value = "Hello"
	end
	if placeholder == nil then
		placeholder = "Name"
	end
	return React.createElement("frame", {
		key = "Area",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(300, 60),
	}, React.createElement(Input, {
		name = "Subject",
		value = value,
		placeholder = placeholder,
		icon = "arrow-right",
		TextXAlignment = alignment,
		mirror = mirror,
	}))
end
local function box(host)
	return findDescendant(guiNamed(host, "Subject"), "TextBox")
end
local InputRightToLeft
do
	InputRightToLeft = setmetatable({}, {
		__tostring = function()
			return "InputRightToLeft"
		end,
	})
	InputRightToLeft.__index = InputRightToLeft
	function InputRightToLeft.new(...)
		local self = setmetatable({}, InputRightToLeft)
		return self:constructor(...) or self
	end
	function InputRightToLeft:constructor()
	end
	function InputRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 400,
			height = 200,
			build = function(mirror)
				return input(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "InputIcon")
			end,
			verify = function(host)
				local icon = guiNamed(host, "InputIcon")
				Assert:equal(box(host).TextXAlignment, Enum.TextXAlignment.Left)
				Assert:equal(box(host).TextDirection, Enum.TextDirection.Auto)
				Assert:equal(icon.LayoutOrder, 0)
				Assert:equal(icon.Image, image("arrow-right"))
				assertLeftOf(icon, box(host), "ltr icon first")
			end,
		})
	end
	function InputRightToLeft:mirrored()
		withMounted(400, 200, withDirection("rtl", input()), function(mounted)
			local icon = guiNamed(mounted.host, "InputIcon")
			Assert:equal(box(mounted.host).TextXAlignment, Enum.TextXAlignment.Right)
			Assert:equal(icon.LayoutOrder, 1)
			assertLeftOf(box(mounted.host), icon, "field left of icon")
		end)
	end
	function InputRightToLeft:iconSwaps()
		withMounted(400, 200, withDirection("rtl", input()), function(mounted)
			Assert:equal(guiNamed(mounted.host, "InputIcon").Image, image("arrow-left"))
		end)
	end
	function InputRightToLeft:explicitAlignment(given, expected)
		local _exp = Enum.TextXAlignment:GetEnumItems()
		-- ▼ ReadonlyArray.find ▼
		local _callback = function(item)
			return item.Name == given
		end
		local _result
		for _i, _v in _exp do
			if _callback(_v, _i - 1, _exp) == true then
				_result = _v
				break
			end
		end
		-- ▲ ReadonlyArray.find ▲
		local alignment = _result
		withMounted(400, 200, withDirection("rtl", input(nil, "Hello", "Name", alignment)), function(mounted)
			Assert:equal(box(mounted.host).TextXAlignment.Name, expected)
		end)
	end
	function InputRightToLeft:textDirection()
		withMounted(400, 200, withDirection("rtl", input(nil, ARABIC)), function(mounted)
			Assert:equal(box(mounted.host).TextDirection, Enum.TextDirection.RightToLeft)
		end)
		withMounted(400, 200, withDirection("rtl", input(nil, "", ARABIC)), function(mounted)
			Assert:equal(box(mounted.host).TextDirection, Enum.TextDirection.RightToLeft)
		end)
		withMounted(400, 200, withDirection("rtl", input(nil, "Hello")), function(mounted)
			Assert:equal(box(mounted.host).TextDirection, Enum.TextDirection.Auto)
		end)
	end
	function InputRightToLeft:mirrorOffReverts()
		withMounted(400, 200, withDirection("rtl", input(false, ARABIC)), function(mounted)
			local icon = guiNamed(mounted.host, "InputIcon")
			Assert:equal(box(mounted.host).TextXAlignment, Enum.TextXAlignment.Left)
			Assert:equal(box(mounted.host).TextDirection, Enum.TextDirection.RightToLeft)
			Assert:equal(icon.Image, image("arrow-right"))
			assertLeftOf(icon, box(mounted.host), "icon first")
		end)
	end
	function InputRightToLeft:nestedLtrRestores()
		withMounted(400, 200, withDirection("rtl", withDirection("ltr", input(nil, ARABIC))), function(mounted)
			Assert:equal(box(mounted.host).TextXAlignment, Enum.TextXAlignment.Left)
			Assert:equal(box(mounted.host).TextDirection, Enum.TextDirection.Auto)
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the input is identical")
	local _descriptor = Test(InputRightToLeft, "ltrUnchanged", {
		value = InputRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		InputRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(InputRightToLeft, "ltrUnchanged", {
		value = InputRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		InputRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(InputRightToLeft, "ltrUnchanged", {
		value = InputRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		InputRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the text is right-aligned and the icon moves to the right of the field")
	local _descriptor_3 = Test(InputRightToLeft, "mirrored", {
		value = InputRightToLeft.mirrored,
	})
	if _descriptor_3 then
		InputRightToLeft.mirrored = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(InputRightToLeft, "mirrored", {
		value = InputRightToLeft.mirrored,
	})
	if _descriptor_4 then
		InputRightToLeft.mirrored = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(InputRightToLeft, "mirrored", {
		value = InputRightToLeft.mirrored,
	})
	if _descriptor_5 then
		InputRightToLeft.mirrored = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl a directional icon on the field is drawn as its partner")
	local _descriptor_6 = Test(InputRightToLeft, "iconSwaps", {
		value = InputRightToLeft.iconSwaps,
	})
	if _descriptor_6 then
		InputRightToLeft.iconSwaps = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(InputRightToLeft, "iconSwaps", {
		value = InputRightToLeft.iconSwaps,
	})
	if _descriptor_7 then
		InputRightToLeft.iconSwaps = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(InputRightToLeft, "iconSwaps", {
		value = InputRightToLeft.iconSwaps,
	})
	if _descriptor_8 then
		InputRightToLeft.iconSwaps = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = Each({ { "Left", "Right" }, { "Right", "Left" }, { "Center", "Center" } })
	local _decorator_8 = DisplayName("Under rtl an explicit TextXAlignment is read as start and end")
	local _descriptor_9 = Test(InputRightToLeft, "explicitAlignment", {
		value = InputRightToLeft.explicitAlignment,
	})
	if _descriptor_9 then
		InputRightToLeft.explicitAlignment = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_8(InputRightToLeft, "explicitAlignment", {
		value = InputRightToLeft.explicitAlignment,
	})
	if _descriptor_10 then
		InputRightToLeft.explicitAlignment = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_7(InputRightToLeft, "explicitAlignment", {
		value = InputRightToLeft.explicitAlignment,
	})
	if _descriptor_11 then
		InputRightToLeft.explicitAlignment = _descriptor_11.value
	end
	local _descriptor_12 = _decorator_6(InputRightToLeft, "explicitAlignment", {
		value = InputRightToLeft.explicitAlignment,
	})
	if _descriptor_12 then
		InputRightToLeft.explicitAlignment = _descriptor_12.value
	end
	local _decorator_9 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_10 = DisplayName("Under rtl Arabic text, or an Arabic placeholder on an empty field, is drawn RightToLeft and Latin is Auto")
	local _descriptor_13 = Test(InputRightToLeft, "textDirection", {
		value = InputRightToLeft.textDirection,
	})
	if _descriptor_13 then
		InputRightToLeft.textDirection = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_10(InputRightToLeft, "textDirection", {
		value = InputRightToLeft.textDirection,
	})
	if _descriptor_14 then
		InputRightToLeft.textDirection = _descriptor_14.value
	end
	local _descriptor_15 = _decorator_9(InputRightToLeft, "textDirection", {
		value = InputRightToLeft.textDirection,
	})
	if _descriptor_15 then
		InputRightToLeft.textDirection = _descriptor_15.value
	end
	local _decorator_11 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_12 = DisplayName("With mirror off under rtl the layout stays left to right but Arabic text is still RightToLeft")
	local _descriptor_16 = Test(InputRightToLeft, "mirrorOffReverts", {
		value = InputRightToLeft.mirrorOffReverts,
	})
	if _descriptor_16 then
		InputRightToLeft.mirrorOffReverts = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_12(InputRightToLeft, "mirrorOffReverts", {
		value = InputRightToLeft.mirrorOffReverts,
	})
	if _descriptor_17 then
		InputRightToLeft.mirrorOffReverts = _descriptor_17.value
	end
	local _descriptor_18 = _decorator_11(InputRightToLeft, "mirrorOffReverts", {
		value = InputRightToLeft.mirrorOffReverts,
	})
	if _descriptor_18 then
		InputRightToLeft.mirrorOffReverts = _descriptor_18.value
	end
	local _decorator_13 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_14 = DisplayName("A nested ltr provider inside an rtl root restores left alignment and leaves TextDirection unset")
	local _descriptor_19 = Test(InputRightToLeft, "nestedLtrRestores", {
		value = InputRightToLeft.nestedLtrRestores,
	})
	if _descriptor_19 then
		InputRightToLeft.nestedLtrRestores = _descriptor_19.value
	end
	local _descriptor_20 = _decorator_14(InputRightToLeft, "nestedLtrRestores", {
		value = InputRightToLeft.nestedLtrRestores,
	})
	if _descriptor_20 then
		InputRightToLeft.nestedLtrRestores = _descriptor_20.value
	end
	local _descriptor_21 = _decorator_13(InputRightToLeft, "nestedLtrRestores", {
		value = InputRightToLeft.nestedLtrRestores,
	})
	if _descriptor_21 then
		InputRightToLeft.nestedLtrRestores = _descriptor_21.value
	end
	InputRightToLeft = Tag("Studio")(InputRightToLeft) or InputRightToLeft
end
return InputRightToLeft
