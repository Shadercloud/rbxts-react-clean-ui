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
local findDescendant = _layout.findDescendant
local settleFrames = _layout.settleFrames
local waitForDescendant = _layout.waitForDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local withDirection = _direction.withDirection
local ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}"
local HEBREW = "\u{5E9}\u{5DC}\u{5D5}\u{5DD}"
local NAME_THEN_ARABIC = `Ahmed {ARABIC}`
local function column(children)
	return React.createElement("frame", {
		key = "Column",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(400, 300),
	}, React.createElement("uilistlayout", {
		key = "ColumnLayout",
		SortOrder = Enum.SortOrder.LayoutOrder,
	}), children)
end
local function texts(mirror)
	return column(React.createElement(React.Fragment, nil, React.createElement(Text, {
		name = "Plain",
		text = "Hello there",
		mirror = mirror,
		LayoutOrder = 1,
	}), React.createElement(Text, {
		name = "AlignedRight",
		text = "Right aligned",
		align = "Right",
		mirror = mirror,
		LayoutOrder = 2,
	}), React.createElement(Text, {
		name = "EnumCenter",
		text = "Centred",
		TextXAlignment = Enum.TextXAlignment.Center,
		mirror = mirror,
		LayoutOrder = 3,
	}), React.createElement(Text, {
		name = "Spaced",
		text = "Spaced",
		letterSpacing = 2,
		mirror = mirror,
		LayoutOrder = 4,
	})))
end
local function single(text, options)
	if options == nil then
		options = {}
	end
	return column(React.createElement(Text, {
		name = "Label",
		text = text,
		align = options.align,
		letterSpacing = options.letterSpacing,
		mirror = options.mirror,
	}))
end
local function label(host, name)
	if name == nil then
		name = "Label"
	end
	return waitForDescendant(host, name, function()
		return true
	end)
end
local TextRightToLeft
do
	TextRightToLeft = setmetatable({}, {
		__tostring = function()
			return "TextRightToLeft"
		end,
	})
	TextRightToLeft.__index = TextRightToLeft
	function TextRightToLeft.new(...)
		local self = setmetatable({}, TextRightToLeft)
		return self:constructor(...) or self
	end
	function TextRightToLeft:constructor()
	end
	function TextRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 500,
			height = 400,
			build = function(mirror)
				return texts(mirror)
			end,
			ready = function(mounted)
				return waitForDescendant(mounted.host, "Spaced", function()
					return true
				end)
			end,
			verify = function(host)
				Assert:equal(label(host, "Plain").TextXAlignment, Enum.TextXAlignment.Left)
				Assert:equal(label(host, "AlignedRight").TextXAlignment, Enum.TextXAlignment.Right)
				Assert:equal(label(host, "Plain").TextDirection, Enum.TextDirection.Auto)
				Assert:equal(findDescendant(host, "LetterSpacing").HorizontalAlignment, Enum.HorizontalAlignment.Left)
			end,
		})
	end
	function TextRightToLeft:ltrArabicUnset()
		withMounted(500, 300, single(ARABIC), function(mounted)
			local text = label(mounted.host)
			Assert:equal(text.TextDirection, Enum.TextDirection.Auto)
			Assert:equal(text.TextXAlignment, Enum.TextXAlignment.Left)
		end)
	end
	function TextRightToLeft:alignmentSwaps(align, expected)
		withMounted(500, 300, withDirection("rtl", single("Hello", {
			align = align,
		})), function(mounted)
			Assert:equal(label(mounted.host).TextXAlignment.Name, expected)
		end)
	end
	function TextRightToLeft:defaultAndEnum()
		withMounted(500, 300, withDirection("rtl", texts()), function(mounted)
			Assert:equal(label(mounted.host, "Plain").TextXAlignment, Enum.TextXAlignment.Right)
			Assert:equal(label(mounted.host, "EnumCenter").TextXAlignment, Enum.TextXAlignment.Center)
		end)
		withMounted(500, 300, withDirection("rtl", column(React.createElement(Text, {
			name = "Label",
			text = "Enum",
			TextXAlignment = Enum.TextXAlignment.Right,
		}))), function(mounted)
			Assert:equal(label(mounted.host).TextXAlignment, Enum.TextXAlignment.Left)
		end)
	end
	function TextRightToLeft:rtlTextDirection(text)
		withMounted(500, 300, withDirection("rtl", single(text)), function(mounted)
			Assert:equal(label(mounted.host).TextDirection, Enum.TextDirection.RightToLeft)
		end)
	end
	function TextRightToLeft:latinAuto()
		withMounted(500, 300, withDirection("rtl", single("Hello World")), function(mounted)
			Assert:equal(label(mounted.host).TextDirection, Enum.TextDirection.Auto)
		end)
	end
	function TextRightToLeft:mirrorOffKeepsDirection()
		withMounted(500, 300, withDirection("rtl", single(ARABIC, {
			mirror = false,
		})), function(mounted)
			local text = label(mounted.host)
			Assert:equal(text.TextXAlignment, Enum.TextXAlignment.Left)
			Assert:equal(text.TextDirection, Enum.TextDirection.RightToLeft)
		end)
	end
	function TextRightToLeft:nestedLtrRestores()
		withMounted(500, 300, withDirection("rtl", withDirection("ltr", single(ARABIC))), function(mounted)
			local text = label(mounted.host)
			Assert:equal(text.TextXAlignment, Enum.TextXAlignment.Left)
			Assert:equal(text.TextDirection, Enum.TextDirection.Auto)
		end)
	end
	function TextRightToLeft:spacedArabicWhole(text)
		withMounted(500, 300, withDirection("rtl", single(text, {
			letterSpacing = 4,
		})), function(mounted)
			local root = waitForDescendant(mounted.host, "Label", function()
				return true
			end)
			settleFrames(3)
			Assert["true"](Assert, root:IsA("TextLabel"), `Expected a single TextLabel, got a {root.ClassName}`)
			Assert:equal(root.Text, text)
			Assert:equal(root.TextDirection, Enum.TextDirection.RightToLeft)
			Assert:undefined(root:FindFirstChild("LetterSpacing"), "Expected no per-letter layout")
		end)
	end
	function TextRightToLeft:spacedLatinRight()
		withMounted(500, 300, withDirection("rtl", single("abc", {
			letterSpacing = 4,
		})), function(mounted)
			local root = waitForDescendant(mounted.host, "Label", function()
				return true
			end)
			local layout = findDescendant(root, "LetterSpacing")
			local letters = {}
			for _, child in root:GetChildren() do
				if child:IsA("TextLabel") then
					table.insert(letters, child)
				end
			end
			table.sort(letters, function(a, b)
				return a.LayoutOrder < b.LayoutOrder
			end)
			Assert:equal(layout.HorizontalAlignment, Enum.HorizontalAlignment.Right)
			-- ▼ ReadonlyArray.map ▼
			local _newValue = table.create(#letters)
			local _callback = function(letter)
				return letter.Text
			end
			for _k, _v in letters do
				_newValue[_k] = _callback(_v, _k - 1, letters)
			end
			-- ▲ ReadonlyArray.map ▲
			Assert:equal(table.concat(_newValue, ""), "abc")
			for _, letter in letters do
				Assert:equal(letter.TextDirection, Enum.TextDirection.Auto, "per-letter labels get no TextDirection")
			end
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off Latin text is identical")
	local _descriptor = Test(TextRightToLeft, "ltrUnchanged", {
		value = TextRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		TextRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(TextRightToLeft, "ltrUnchanged", {
		value = TextRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		TextRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(TextRightToLeft, "ltrUnchanged", {
		value = TextRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		TextRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under ltr Arabic text keeps the engine default TextDirection and left alignment")
	local _descriptor_3 = Test(TextRightToLeft, "ltrArabicUnset", {
		value = TextRightToLeft.ltrArabicUnset,
	})
	if _descriptor_3 then
		TextRightToLeft.ltrArabicUnset = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(TextRightToLeft, "ltrArabicUnset", {
		value = TextRightToLeft.ltrArabicUnset,
	})
	if _descriptor_4 then
		TextRightToLeft.ltrArabicUnset = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(TextRightToLeft, "ltrArabicUnset", {
		value = TextRightToLeft.ltrArabicUnset,
	})
	if _descriptor_5 then
		TextRightToLeft.ltrArabicUnset = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = Each({ { "Left", "Right" }, { "Right", "Left" }, { "Center", "Center" } })
	local _decorator_6 = DisplayName("Under rtl align is read as start and end, so Left and Right swap and Center stays")
	local _descriptor_6 = Test(TextRightToLeft, "alignmentSwaps", {
		value = TextRightToLeft.alignmentSwaps,
	})
	if _descriptor_6 then
		TextRightToLeft.alignmentSwaps = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_6(TextRightToLeft, "alignmentSwaps", {
		value = TextRightToLeft.alignmentSwaps,
	})
	if _descriptor_7 then
		TextRightToLeft.alignmentSwaps = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_5(TextRightToLeft, "alignmentSwaps", {
		value = TextRightToLeft.alignmentSwaps,
	})
	if _descriptor_8 then
		TextRightToLeft.alignmentSwaps = _descriptor_8.value
	end
	local _descriptor_9 = _decorator_4(TextRightToLeft, "alignmentSwaps", {
		value = TextRightToLeft.alignmentSwaps,
	})
	if _descriptor_9 then
		TextRightToLeft.alignmentSwaps = _descriptor_9.value
	end
	local _decorator_7 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_8 = DisplayName("Under rtl an unset alignment becomes Right and an enum TextXAlignment Right becomes Left")
	local _descriptor_10 = Test(TextRightToLeft, "defaultAndEnum", {
		value = TextRightToLeft.defaultAndEnum,
	})
	if _descriptor_10 then
		TextRightToLeft.defaultAndEnum = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_8(TextRightToLeft, "defaultAndEnum", {
		value = TextRightToLeft.defaultAndEnum,
	})
	if _descriptor_11 then
		TextRightToLeft.defaultAndEnum = _descriptor_11.value
	end
	local _descriptor_12 = _decorator_7(TextRightToLeft, "defaultAndEnum", {
		value = TextRightToLeft.defaultAndEnum,
	})
	if _descriptor_12 then
		TextRightToLeft.defaultAndEnum = _descriptor_12.value
	end
	local _decorator_9 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_10 = Each({ { ARABIC }, { HEBREW }, { NAME_THEN_ARABIC } })
	local _decorator_11 = DisplayName("Under rtl a line with an Arabic or Hebrew letter, even one opening with a Latin name, is drawn RightToLeft")
	local _descriptor_13 = Test(TextRightToLeft, "rtlTextDirection", {
		value = TextRightToLeft.rtlTextDirection,
	})
	if _descriptor_13 then
		TextRightToLeft.rtlTextDirection = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_11(TextRightToLeft, "rtlTextDirection", {
		value = TextRightToLeft.rtlTextDirection,
	})
	if _descriptor_14 then
		TextRightToLeft.rtlTextDirection = _descriptor_14.value
	end
	local _descriptor_15 = _decorator_10(TextRightToLeft, "rtlTextDirection", {
		value = TextRightToLeft.rtlTextDirection,
	})
	if _descriptor_15 then
		TextRightToLeft.rtlTextDirection = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_9(TextRightToLeft, "rtlTextDirection", {
		value = TextRightToLeft.rtlTextDirection,
	})
	if _descriptor_16 then
		TextRightToLeft.rtlTextDirection = _descriptor_16.value
	end
	local _decorator_12 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_13 = DisplayName("Under rtl a Latin-only line gets TextDirection Auto")
	local _descriptor_17 = Test(TextRightToLeft, "latinAuto", {
		value = TextRightToLeft.latinAuto,
	})
	if _descriptor_17 then
		TextRightToLeft.latinAuto = _descriptor_17.value
	end
	local _descriptor_18 = _decorator_13(TextRightToLeft, "latinAuto", {
		value = TextRightToLeft.latinAuto,
	})
	if _descriptor_18 then
		TextRightToLeft.latinAuto = _descriptor_18.value
	end
	local _descriptor_19 = _decorator_12(TextRightToLeft, "latinAuto", {
		value = TextRightToLeft.latinAuto,
	})
	if _descriptor_19 then
		TextRightToLeft.latinAuto = _descriptor_19.value
	end
	local _decorator_14 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_15 = DisplayName("With mirror off under rtl the alignment stays Left but Arabic still gets RightToLeft")
	local _descriptor_20 = Test(TextRightToLeft, "mirrorOffKeepsDirection", {
		value = TextRightToLeft.mirrorOffKeepsDirection,
	})
	if _descriptor_20 then
		TextRightToLeft.mirrorOffKeepsDirection = _descriptor_20.value
	end
	local _descriptor_21 = _decorator_15(TextRightToLeft, "mirrorOffKeepsDirection", {
		value = TextRightToLeft.mirrorOffKeepsDirection,
	})
	if _descriptor_21 then
		TextRightToLeft.mirrorOffKeepsDirection = _descriptor_21.value
	end
	local _descriptor_22 = _decorator_14(TextRightToLeft, "mirrorOffKeepsDirection", {
		value = TextRightToLeft.mirrorOffKeepsDirection,
	})
	if _descriptor_22 then
		TextRightToLeft.mirrorOffKeepsDirection = _descriptor_22.value
	end
	local _decorator_16 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_17 = DisplayName("A nested ltr provider inside an rtl root restores left alignment and the default TextDirection")
	local _descriptor_23 = Test(TextRightToLeft, "nestedLtrRestores", {
		value = TextRightToLeft.nestedLtrRestores,
	})
	if _descriptor_23 then
		TextRightToLeft.nestedLtrRestores = _descriptor_23.value
	end
	local _descriptor_24 = _decorator_17(TextRightToLeft, "nestedLtrRestores", {
		value = TextRightToLeft.nestedLtrRestores,
	})
	if _descriptor_24 then
		TextRightToLeft.nestedLtrRestores = _descriptor_24.value
	end
	local _descriptor_25 = _decorator_16(TextRightToLeft, "nestedLtrRestores", {
		value = TextRightToLeft.nestedLtrRestores,
	})
	if _descriptor_25 then
		TextRightToLeft.nestedLtrRestores = _descriptor_25.value
	end
	local _decorator_18 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_19 = Each({ { ARABIC }, { NAME_THEN_ARABIC } })
	local _decorator_20 = DisplayName("Under rtl letter-spaced Arabic is still drawn as one RightToLeft label, never split per letter")
	local _descriptor_26 = Test(TextRightToLeft, "spacedArabicWhole", {
		value = TextRightToLeft.spacedArabicWhole,
	})
	if _descriptor_26 then
		TextRightToLeft.spacedArabicWhole = _descriptor_26.value
	end
	local _descriptor_27 = _decorator_20(TextRightToLeft, "spacedArabicWhole", {
		value = TextRightToLeft.spacedArabicWhole,
	})
	if _descriptor_27 then
		TextRightToLeft.spacedArabicWhole = _descriptor_27.value
	end
	local _descriptor_28 = _decorator_19(TextRightToLeft, "spacedArabicWhole", {
		value = TextRightToLeft.spacedArabicWhole,
	})
	if _descriptor_28 then
		TextRightToLeft.spacedArabicWhole = _descriptor_28.value
	end
	local _descriptor_29 = _decorator_18(TextRightToLeft, "spacedArabicWhole", {
		value = TextRightToLeft.spacedArabicWhole,
	})
	if _descriptor_29 then
		TextRightToLeft.spacedArabicWhole = _descriptor_29.value
	end
	local _decorator_21 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_22 = DisplayName("Under rtl letter-spaced Latin keeps its letter order but its row hugs the right")
	local _descriptor_30 = Test(TextRightToLeft, "spacedLatinRight", {
		value = TextRightToLeft.spacedLatinRight,
	})
	if _descriptor_30 then
		TextRightToLeft.spacedLatinRight = _descriptor_30.value
	end
	local _descriptor_31 = _decorator_22(TextRightToLeft, "spacedLatinRight", {
		value = TextRightToLeft.spacedLatinRight,
	})
	if _descriptor_31 then
		TextRightToLeft.spacedLatinRight = _descriptor_31.value
	end
	local _descriptor_32 = _decorator_21(TextRightToLeft, "spacedLatinRight", {
		value = TextRightToLeft.spacedLatinRight,
	})
	if _descriptor_32 then
		TextRightToLeft.spacedLatinRight = _descriptor_32.value
	end
	TextRightToLeft = Tag("Studio")(TextRightToLeft) or TextRightToLeft
end
return TextRightToLeft
