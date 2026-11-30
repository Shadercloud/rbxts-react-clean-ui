-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local _lunit = TS.import(script, TS.getModule(script, "@rbxts", "lunit").out)
local Test = _lunit.Test
local Assert = _lunit.Assert
local Decorators = _lunit.Decorators
local Tag = _lunit.Tag
local DisplayName = _lunit.DisplayName
local _binding = Decorators
local Each = _binding.Each
local _Input_scroll = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Input.scroll")
local resolveInputCaretText = _Input_scroll.resolveInputCaretText
local resolveInputRightToLeftRun = _Input_scroll.resolveInputRightToLeftRun
local resolveInputScroll = _Input_scroll.resolveInputScroll
local resolveInputScrollAnchor = _Input_scroll.resolveInputScrollAnchor
local ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}"
local function metrics(overrides)
	local _object = {
		viewWidth = 100,
		textWidth = 300,
		margin = 2,
		alignment = "Left",
		anchor = "Left",
		focused = true,
		rightToLeft = false,
	}
	for _k, _v in overrides do
		_object[_k] = _v
	end
	return _object
end
local InputScrollValidation
do
	InputScrollValidation = setmetatable({}, {
		__tostring = function()
			return "InputScrollValidation"
		end,
	})
	InputScrollValidation.__index = InputScrollValidation
	function InputScrollValidation.new(...)
		local self = setmetatable({}, InputScrollValidation)
		return self:constructor(...) or self
	end
	function InputScrollValidation:constructor()
	end
	function InputScrollValidation:fitsUnchanged()
		Assert:undefined(resolveInputScroll(metrics({
			textWidth = 100,
			focused = false,
		})))
		Assert:undefined(resolveInputScroll(metrics({
			textWidth = 98,
			focused = true,
		})))
		Assert:notUndefined(resolveInputScroll(metrics({
			textWidth = 99,
			focused = true,
		})))
		Assert:undefined(resolveInputScroll(metrics({
			textWidth = 0,
		})))
		Assert:undefined(resolveInputScroll(metrics({
			viewWidth = 0,
		})))
	end
	function InputScrollValidation:unfocusedAnchors()
		local left = resolveInputScroll(metrics({
			focused = false,
			previous = 50,
		}))
		Assert:equal(left.boxWidth, 302)
		Assert:equal(left.windowLeft, 0)
		local right = resolveInputScroll(metrics({
			focused = false,
			anchor = "Right",
			alignment = "Right",
		}))
		Assert:equal(right.windowLeft, 202)
	end
	function InputScrollValidation:followsCaretRight()
		Assert:equal(resolveInputScroll(metrics({
			caretWidth = 300,
		})).windowLeft, 202)
		Assert:equal(resolveInputScroll(metrics({
			caretWidth = 150,
		})).windowLeft, 52)
	end
	function InputScrollValidation:keepsPreviousWindow()
		Assert:equal(resolveInputScroll(metrics({
			caretWidth = 150,
			previous = 100,
		})).windowLeft, 100)
		Assert:equal(resolveInputScroll(metrics({
			caretWidth = 60,
			previous = 100,
		})).windowLeft, 58)
		Assert:equal(resolveInputScroll(metrics({
			caretWidth = 0,
			previous = 100,
		})).windowLeft, 0)
	end
	function InputScrollValidation:rightToLeftRun()
		local atEnd = resolveInputScroll(metrics({
			alignment = "Right",
			anchor = "Right",
			rightToLeft = true,
			caretWidth = 300,
		}))
		Assert:equal(atEnd.windowLeft, 0)
		local atStart = resolveInputScroll(metrics({
			alignment = "Right",
			anchor = "Right",
			rightToLeft = true,
			caretWidth = 0,
		}))
		Assert:equal(atStart.windowLeft, 202)
	end
	function InputScrollValidation:anchors(rightToLeft, expected)
		Assert:equal(resolveInputScrollAnchor(rightToLeft), expected)
	end
	function InputScrollValidation:caretText()
		Assert:equal(resolveInputCaretText("Hello", 1), "")
		Assert:equal(resolveInputCaretText("Hello", 3), "He")
		Assert:equal(resolveInputCaretText("Hello", 99), "Hello")
		Assert:undefined(resolveInputCaretText("Hello", -1))
		Assert:equal(resolveInputCaretText(ARABIC, 5), "\u{645}\u{631}")
	end
	function InputScrollValidation:runDirection()
		Assert["true"](Assert, resolveInputRightToLeftRun(ARABIC, "Auto"))
		Assert["true"](Assert, resolveInputRightToLeftRun(`12 {ARABIC} abc`, "Auto"))
		Assert["false"](Assert, resolveInputRightToLeftRun(`abc {ARABIC}`, "Auto"))
		Assert["false"](Assert, resolveInputRightToLeftRun("Hello", "Auto"))
		Assert["true"](Assert, resolveInputRightToLeftRun("Hello", "RightToLeft"))
		Assert["false"](Assert, resolveInputRightToLeftRun(ARABIC, "LeftToRight"))
	end
	local _decorator = DisplayName("Text no wider than the field gives no scroll layout, with the caret margin only reserved while focused")
	local _descriptor = Test(InputScrollValidation, "fitsUnchanged", {
		value = InputScrollValidation.fitsUnchanged,
	})
	if _descriptor then
		InputScrollValidation.fitsUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator(InputScrollValidation, "fitsUnchanged", {
		value = InputScrollValidation.fitsUnchanged,
	})
	if _descriptor_1 then
		InputScrollValidation.fitsUnchanged = _descriptor_1.value
	end
	local _decorator_1 = DisplayName("Unfocused overflowing text shows the anchored end: the left end for Left and the right end for Right")
	local _descriptor_2 = Test(InputScrollValidation, "unfocusedAnchors", {
		value = InputScrollValidation.unfocusedAnchors,
	})
	if _descriptor_2 then
		InputScrollValidation.unfocusedAnchors = _descriptor_2.value
	end
	local _descriptor_3 = _decorator_1(InputScrollValidation, "unfocusedAnchors", {
		value = InputScrollValidation.unfocusedAnchors,
	})
	if _descriptor_3 then
		InputScrollValidation.unfocusedAnchors = _descriptor_3.value
	end
	local _decorator_2 = DisplayName("A focused left-to-right caret past the right edge scrolls so the caret plus its margin touches the right edge")
	local _descriptor_4 = Test(InputScrollValidation, "followsCaretRight", {
		value = InputScrollValidation.followsCaretRight,
	})
	if _descriptor_4 then
		InputScrollValidation.followsCaretRight = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(InputScrollValidation, "followsCaretRight", {
		value = InputScrollValidation.followsCaretRight,
	})
	if _descriptor_5 then
		InputScrollValidation.followsCaretRight = _descriptor_5.value
	end
	local _decorator_3 = DisplayName("A caret already inside the window keeps the previous scroll, and one left of it scrolls back by the margin")
	local _descriptor_6 = Test(InputScrollValidation, "keepsPreviousWindow", {
		value = InputScrollValidation.keepsPreviousWindow,
	})
	if _descriptor_6 then
		InputScrollValidation.keepsPreviousWindow = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_3(InputScrollValidation, "keepsPreviousWindow", {
		value = InputScrollValidation.keepsPreviousWindow,
	})
	if _descriptor_7 then
		InputScrollValidation.keepsPreviousWindow = _descriptor_7.value
	end
	local _decorator_4 = DisplayName("A right-to-left run measures the caret from the right end, so the end of the text is on the left")
	local _descriptor_8 = Test(InputScrollValidation, "rightToLeftRun", {
		value = InputScrollValidation.rightToLeftRun,
	})
	if _descriptor_8 then
		InputScrollValidation.rightToLeftRun = _descriptor_8.value
	end
	local _descriptor_9 = _decorator_4(InputScrollValidation, "rightToLeftRun", {
		value = InputScrollValidation.rightToLeftRun,
	})
	if _descriptor_9 then
		InputScrollValidation.rightToLeftRun = _descriptor_9.value
	end
	local _decorator_5 = DisplayName("The unfocused anchor is the logical start of the run: the right end for right-to-left, else the left end")
	local _decorator_6 = Each({ { false, "Left" }, { true, "Right" } })
	local _descriptor_10 = Test(InputScrollValidation, "anchors", {
		value = InputScrollValidation.anchors,
	})
	if _descriptor_10 then
		InputScrollValidation.anchors = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(InputScrollValidation, "anchors", {
		value = InputScrollValidation.anchors,
	})
	if _descriptor_11 then
		InputScrollValidation.anchors = _descriptor_11.value
	end
	local _descriptor_12 = _decorator_5(InputScrollValidation, "anchors", {
		value = InputScrollValidation.anchors,
	})
	if _descriptor_12 then
		InputScrollValidation.anchors = _descriptor_12.value
	end
	local _decorator_7 = DisplayName("The caret text is the byte prefix before CursorPosition, and a cursor of -1 measures nothing")
	local _descriptor_13 = Test(InputScrollValidation, "caretText", {
		value = InputScrollValidation.caretText,
	})
	if _descriptor_13 then
		InputScrollValidation.caretText = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_7(InputScrollValidation, "caretText", {
		value = InputScrollValidation.caretText,
	})
	if _descriptor_14 then
		InputScrollValidation.caretText = _descriptor_14.value
	end
	local _decorator_8 = DisplayName("Auto direction follows the first strong letter, and explicit directions are taken as given")
	local _descriptor_15 = Test(InputScrollValidation, "runDirection", {
		value = InputScrollValidation.runDirection,
	})
	if _descriptor_15 then
		InputScrollValidation.runDirection = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_8(InputScrollValidation, "runDirection", {
		value = InputScrollValidation.runDirection,
	})
	if _descriptor_16 then
		InputScrollValidation.runDirection = _descriptor_16.value
	end
	InputScrollValidation = Tag("Lune")(InputScrollValidation) or InputScrollValidation
end
return InputScrollValidation
