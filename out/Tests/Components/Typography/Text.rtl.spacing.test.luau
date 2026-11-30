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
local Card = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Surface", "Card").Card
local ThemeProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "theme.provider").ThemeProvider
local WoodenTheme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme").WoodenTheme
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local settleFrames = _layout.settleFrames
local waitForDescendant = _layout.waitForDescendant
local withMounted = _layout.withMounted
local withDirection = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction").withDirection
local ARABIC_TITLE = "\u{627}\u{644}\u{625}\u{639}\u{62F}\u{627}\u{62F}\u{627}\u{62A}"
local HEBREW_TITLE = "\u{5D4}\u{5D2}\u{5D3}\u{5E8}\u{5D5}\u{5EA}"
local MIXED_TITLE = `Settings {ARABIC_TITLE}`
local LATIN_TITLE = "Settings"
local function wooden(direction, child)
	return withDirection(direction, React.createElement(ThemeProvider, {
		theme = WoodenTheme,
	}, React.createElement("frame", {
		key = "Column",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(500, 300),
	}, React.createElement("uilistlayout", {
		key = "ColumnLayout",
		SortOrder = Enum.SortOrder.LayoutOrder,
	}), child)))
end
local function heading(text)
	return React.createElement(Text, {
		name = "Title",
		variant = "heading",
		text = text,
	})
end
local function inCardHeader(text)
	return React.createElement(Card, {
		width = "100%",
	}, React.createElement(Card.Header, nil, React.createElement(Text, {
		name = "Title",
		variant = "heading",
		text = text,
	})))
end
local function textLabels(host)
	local found = {}
	for _, descendant in host:GetDescendants() do
		if descendant:IsA("TextLabel") then
			table.insert(found, descendant)
		end
	end
	return found
end
local function assertWhole(host, text, direction)
	local root = waitForDescendant(host, "Title", function()
		return true
	end)
	settleFrames(3)
	Assert["true"](Assert, root:IsA("TextLabel"), `Expected a single TextLabel for {direction} text, got a {root.ClassName}`)
	Assert:equal(root.Text, text, "Expected the label to hold the whole string")
	Assert:equal(root.TextDirection, if direction == "rtl" then Enum.TextDirection.RightToLeft else Enum.TextDirection.Auto)
	Assert:undefined(root:FindFirstChild("LetterSpacing"), "Expected no per-letter layout")
	Assert:equal(#textLabels(host), 1, "Expected exactly one TextLabel in the mount, with no per-character labels")
end
local function assertLatinSplit(host, direction)
	local root = waitForDescendant(host, "Title", function()
		return true
	end)
	settleFrames(3)
	Assert["true"](Assert, root:IsA("Frame"), `Expected letter-spaced Latin to render a Frame, got a {root.ClassName}`)
	local layout = root:FindFirstChild("LetterSpacing")
	Assert:notUndefined(layout, "Expected a LetterSpacing layout")
	Assert:equal(layout.Padding, UDim.new(0, 2), "Expected the Wooden heading letterSpacing of 2")
	Assert:equal(layout.HorizontalAlignment, if direction == "rtl" then Enum.HorizontalAlignment.Right else Enum.HorizontalAlignment.Left)
	local letters = {}
	for _, child in root:GetChildren() do
		if child:IsA("TextLabel") then
			table.insert(letters, child)
		end
	end
	table.sort(letters, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	Assert:equal(#letters, #LATIN_TITLE)
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#letters)
	local _callback = function(letter)
		return letter.Text
	end
	for _k, _v in letters do
		_newValue[_k] = _callback(_v, _k - 1, letters)
	end
	-- ▲ ReadonlyArray.map ▲
	Assert:equal(table.concat(_newValue, ""), LATIN_TITLE, "Expected the letters in reading order")
	for index = 1, #letters - 1 do
		Assert["true"](Assert, letters[index + 1].AbsolutePosition.X > letters[index].AbsolutePosition.X, `Expected letter {index} to sit right of letter {index - 1}`)
	end
end
local TextRightToLeftSpacing
do
	TextRightToLeftSpacing = setmetatable({}, {
		__tostring = function()
			return "TextRightToLeftSpacing"
		end,
	})
	TextRightToLeftSpacing.__index = TextRightToLeftSpacing
	function TextRightToLeftSpacing.new(...)
		local self = setmetatable({}, TextRightToLeftSpacing)
		return self:constructor(...) or self
	end
	function TextRightToLeftSpacing:constructor()
	end
	function TextRightToLeftSpacing:woodenRtlWhole(text, direction)
		withMounted(600, 400, wooden(direction, heading(text)), function(mounted)
			assertWhole(mounted.host, text, direction)
		end)
	end
	function TextRightToLeftSpacing:woodenCardHeader(text)
		withMounted(600, 400, wooden("rtl", inCardHeader(text)), function(mounted)
			assertWhole(mounted.host, text, "rtl")
		end)
	end
	function TextRightToLeftSpacing:woodenLatinSplits(direction)
		withMounted(600, 400, wooden(direction, heading(LATIN_TITLE)), function(mounted)
			assertLatinSplit(mounted.host, direction)
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = Each({ { ARABIC_TITLE, "rtl" }, { HEBREW_TITLE, "rtl" }, { MIXED_TITLE, "rtl" }, { ARABIC_TITLE, "ltr" }, { HEBREW_TITLE, "ltr" }, { MIXED_TITLE, "ltr" } })
	local _decorator_2 = DisplayName("A Wooden heading with Arabic, Hebrew or mixed text stays one whole label in either direction, RightToLeft under rtl")
	local _descriptor = Test(TextRightToLeftSpacing, "woodenRtlWhole", {
		value = TextRightToLeftSpacing.woodenRtlWhole,
	})
	if _descriptor then
		TextRightToLeftSpacing.woodenRtlWhole = _descriptor.value
	end
	local _descriptor_1 = _decorator_2(TextRightToLeftSpacing, "woodenRtlWhole", {
		value = TextRightToLeftSpacing.woodenRtlWhole,
	})
	if _descriptor_1 then
		TextRightToLeftSpacing.woodenRtlWhole = _descriptor_1.value
	end
	local _descriptor_2 = _decorator_1(TextRightToLeftSpacing, "woodenRtlWhole", {
		value = TextRightToLeftSpacing.woodenRtlWhole,
	})
	if _descriptor_2 then
		TextRightToLeftSpacing.woodenRtlWhole = _descriptor_2.value
	end
	local _descriptor_3 = _decorator(TextRightToLeftSpacing, "woodenRtlWhole", {
		value = TextRightToLeftSpacing.woodenRtlWhole,
	})
	if _descriptor_3 then
		TextRightToLeftSpacing.woodenRtlWhole = _descriptor_3.value
	end
	local _decorator_3 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_4 = Each({ { ARABIC_TITLE }, { MIXED_TITLE } })
	local _decorator_5 = DisplayName("The rtl settings card's Arabic header title under Wooden is one RightToLeft label, as in the RightToLeft scene")
	local _descriptor_4 = Test(TextRightToLeftSpacing, "woodenCardHeader", {
		value = TextRightToLeftSpacing.woodenCardHeader,
	})
	if _descriptor_4 then
		TextRightToLeftSpacing.woodenCardHeader = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_5(TextRightToLeftSpacing, "woodenCardHeader", {
		value = TextRightToLeftSpacing.woodenCardHeader,
	})
	if _descriptor_5 then
		TextRightToLeftSpacing.woodenCardHeader = _descriptor_5.value
	end
	local _descriptor_6 = _decorator_4(TextRightToLeftSpacing, "woodenCardHeader", {
		value = TextRightToLeftSpacing.woodenCardHeader,
	})
	if _descriptor_6 then
		TextRightToLeftSpacing.woodenCardHeader = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_3(TextRightToLeftSpacing, "woodenCardHeader", {
		value = TextRightToLeftSpacing.woodenCardHeader,
	})
	if _descriptor_7 then
		TextRightToLeftSpacing.woodenCardHeader = _descriptor_7.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = Each({ { "rtl" }, { "ltr" } })
	local _decorator_8 = DisplayName("A Latin Wooden heading still splits per letter, in reading order, with the row right-aligned only under rtl")
	local _descriptor_8 = Test(TextRightToLeftSpacing, "woodenLatinSplits", {
		value = TextRightToLeftSpacing.woodenLatinSplits,
	})
	if _descriptor_8 then
		TextRightToLeftSpacing.woodenLatinSplits = _descriptor_8.value
	end
	local _descriptor_9 = _decorator_8(TextRightToLeftSpacing, "woodenLatinSplits", {
		value = TextRightToLeftSpacing.woodenLatinSplits,
	})
	if _descriptor_9 then
		TextRightToLeftSpacing.woodenLatinSplits = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(TextRightToLeftSpacing, "woodenLatinSplits", {
		value = TextRightToLeftSpacing.woodenLatinSplits,
	})
	if _descriptor_10 then
		TextRightToLeftSpacing.woodenLatinSplits = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(TextRightToLeftSpacing, "woodenLatinSplits", {
		value = TextRightToLeftSpacing.woodenLatinSplits,
	})
	if _descriptor_11 then
		TextRightToLeftSpacing.woodenLatinSplits = _descriptor_11.value
	end
	TextRightToLeftSpacing = Tag("Studio")(TextRightToLeftSpacing) or TextRightToLeftSpacing
end
return TextRightToLeftSpacing
