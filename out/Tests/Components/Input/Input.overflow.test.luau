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
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local settleFrames = _layout.settleFrames
local waitForGuiObject = _layout.waitForGuiObject
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
local withDirection = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction").withDirection
local AREA_WIDTH = 300
local TOLERANCE = 1
local ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}"
local LONG_LATIN = string.rep("The quick brown fox jumps over the lazy dog. ", 3)
local LONG_ARABIC = string.rep(`{ARABIC} `, 24)
local function field(value, scale, clips, icon)
	if scale == nil then
		scale = 1
	end
	return React.createElement("frame", {
		key = "Area",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(AREA_WIDTH, 60),
	}, React.createElement("uiscale", {
		key = "TestScale",
		Scale = scale,
	}), React.createElement(Input, {
		name = "Subject",
		value = value,
		placeholder = "Name",
		ClipsDescendants = clips,
		icon = icon,
	}))
end
local function typeText(box, text)
	box:CaptureFocus()
	waitForLayout(function()
		return if box:IsFocused() then true else nil
	end, "Timed out waiting for CaptureFocus to focus the TextBox")
	for index = 1, #text do
		local _text = text
		local _index = index
		box.Text = string.sub(_text, 1, _index)
		box.CursorPosition = index + 1
		task.wait()
	end
	settleFrames(4)
end
local function contentBox(root)
	local padding = root:FindFirstChildWhichIsA("UIPadding")
	local width = root.AbsoluteSize.X
	local left = if padding ~= nil then padding.PaddingLeft.Scale * width + padding.PaddingLeft.Offset * (width / AREA_WIDTH) else 0
	local right = if padding ~= nil then padding.PaddingRight.Scale * width + padding.PaddingRight.Offset * (width / AREA_WIDTH) else 0
	return { root.AbsolutePosition.X + left, root.AbsolutePosition.X + width - right }
end
local function mount(layout, element)
	return if layout == "rtl" then withDirection("rtl", element) else element
end
local function parts(host)
	local root = waitForGuiObject(host, "Subject")
	local clip = waitForGuiObject(root, "TextClip")
	local box = findDescendant(clip, "TextBox")
	waitForLayout(function()
		return if box.TextBounds.X > 0 or box.Text == "" then true else nil
	end, "Timed out waiting for the TextBox text to lay out")
	settleFrames(3)
	return {
		root = root,
		clip = clip,
		box = box,
	}
end
local function textRun(box)
	local width = box.TextBounds.X
	local left = box.AbsolutePosition.X
	local right = left + box.AbsoluteSize.X
	if box.TextXAlignment == Enum.TextXAlignment.Right then
		return { right - width, right }
	end
	if box.TextXAlignment == Enum.TextXAlignment.Center then
		local middle = (left + right) / 2
		return { middle - width / 2, middle + width / 2 }
	end
	return { left, left + width }
end
local function clipEdges(clip)
	return { clip.AbsolutePosition.X, clip.AbsolutePosition.X + clip.AbsoluteSize.X }
end
local function describe(p)
	local _binding_1 = textRun(p.box)
	local runLeft = _binding_1[1]
	local runRight = _binding_1[2]
	local _binding_2 = clipEdges(p.clip)
	local clipLeft = _binding_2[1]
	local clipRight = _binding_2[2]
	return `text {runLeft}..{runRight}, clip {clipLeft}..{clipRight}, box x {p.box.AbsolutePosition.X} w {p.box.AbsoluteSize.X}, cursor {p.box.CursorPosition}`
end
local function focusAtEnd(box)
	box:CaptureFocus()
	waitForLayout(function()
		return if box:IsFocused() then true else nil
	end, "Timed out waiting for CaptureFocus to focus the TextBox")
	box.CursorPosition = #box.Text + 1
	settleFrames(4)
end
local function blur(box)
	box:ReleaseFocus()
	waitForLayout(function()
		return if not box:IsFocused() then true else nil
	end, "Timed out waiting for ReleaseFocus to blur the TextBox")
	settleFrames(4)
end
local function assertStartShown(p, rightToLeftRun, label)
	local _binding_1 = clipEdges(p.clip)
	local clipLeft = _binding_1[1]
	local clipRight = _binding_1[2]
	if rightToLeftRun then
		Assert["true"](Assert, math.abs(p.box.AbsolutePosition.X + p.box.AbsoluteSize.X - clipRight) <= TOLERANCE, `{label}: expected the right end of the text at the field's right edge ({describe(p)})`)
	else
		Assert["true"](Assert, math.abs(p.box.AbsolutePosition.X - clipLeft) <= TOLERANCE, `{label}: expected the left end of the text at the field's left edge ({describe(p)})`)
	end
end
local function assertInside(x, p, label)
	local _binding_1 = clipEdges(p.clip)
	local clipLeft = _binding_1[1]
	local clipRight = _binding_1[2]
	Assert["true"](Assert, x >= clipLeft - TOLERANCE and x <= clipRight + TOLERANCE, `{label}: expected x {x} inside the field ({describe(p)})`)
end
local InputOverflow
do
	InputOverflow = setmetatable({}, {
		__tostring = function()
			return "InputOverflow"
		end,
	})
	InputOverflow.__index = InputOverflow
	function InputOverflow.new(...)
		local self = setmetatable({}, InputOverflow)
		return self:constructor(...) or self
	end
	function InputOverflow:constructor()
	end
	function InputOverflow:longTextClipped(layout)
		withMounted(400, 200, mount(layout, field(LONG_LATIN)), function(mounted)
			local p = parts(mounted.host)
			Assert["true"](Assert, p.clip.ClipsDescendants, "Expected the TextClip frame to clip by default")
			Assert["true"](Assert, p.box.TextBounds.X > p.clip.AbsoluteSize.X, `Expected the long text to be wider than the field ({describe(p)})`)
			Assert["true"](Assert, p.clip.AbsolutePosition.X >= p.root.AbsolutePosition.X and p.clip.AbsolutePosition.X + p.clip.AbsoluteSize.X <= p.root.AbsolutePosition.X + p.root.AbsoluteSize.X, `Expected the clip area inside the field ({describe(p)})`)
			Assert["true"](Assert, p.root.AbsoluteSize.X <= AREA_WIDTH + TOLERANCE, `Expected the field to keep its width, got {p.root.AbsoluteSize.X}`)
			assertStartShown(p, false, layout)
		end)
	end
	function InputOverflow:caretAtEndVisible(layout, alphabet, scale)
		local arabic = alphabet == "arabic"
		withMounted(600, 300, mount(layout, field(if arabic then LONG_ARABIC else LONG_LATIN, scale)), function(mounted)
			local p = parts(mounted.host)
			focusAtEnd(p.box)
			local endOnLeft = arabic
			waitForLayout(function()
				local _binding_1 = textRun(p.box)
				local runLeft = _binding_1[1]
				local runRight = _binding_1[2]
				local _binding_2 = clipEdges(p.clip)
				local clipLeft = _binding_2[1]
				local clipRight = _binding_2[2]
				local x = if endOnLeft then runLeft else runRight
				return if x >= clipLeft - TOLERANCE and x <= clipRight + TOLERANCE then true else nil
			end, `{layout}/{alphabet}@{scale}: timed out waiting for the text's end to scroll inside the field ({describe(p)})`)
			local _binding_1 = textRun(p.box)
			local runLeft = _binding_1[1]
			local runRight = _binding_1[2]
			assertInside(if endOnLeft then runLeft else runRight, p, `{layout}/{alphabet}@{scale} end`)
			Assert["true"](Assert, p.box.TextBounds.X > p.clip.AbsoluteSize.X, `Expected the text to still overflow ({describe(p)})`)
			blur(p.box)
			assertStartShown(p, arabic, `{layout}/{alphabet}@{scale} after blur`)
		end)
	end
	function InputOverflow:shortTextUnchanged(layout)
		withMounted(400, 200, mount(layout, field("Hello")), function(mounted)
			local p = parts(mounted.host)
			local check = function(label)
				Assert:equal(p.box.Size, UDim2.fromScale(1, 0), `{label}: Size`)
				Assert:equal(p.box.Position, UDim2.fromScale(0, 0), `{label}: Position`)
				Assert["true"](Assert, math.abs(p.box.AbsolutePosition.X - p.clip.AbsolutePosition.X) <= TOLERANCE, `{label}: x ({describe(p)})`)
				Assert["true"](Assert, math.abs(p.box.AbsoluteSize.X - p.clip.AbsoluteSize.X) <= TOLERANCE, `{label}: width ({describe(p)})`)
			end
			check("unfocused")
			focusAtEnd(p.box)
			check("focused")
			blur(p.box)
			check("blurred")
		end)
	end
	function InputOverflow:iconTypingStaysInside(layout, scale)
		withMounted(600, 300, mount(layout, field("", scale, nil, "search")), function(mounted)
			local p = parts(mounted.host)
			local icon = findDescendant(p.root, "InputIcon")
			local emptyX = p.root.AbsolutePosition.X
			local emptyWidth = p.root.AbsoluteSize.X
			local label = `{layout}@{scale}`
			local check = function(stage)
				local _binding_1 = contentBox(p.root)
				local contentLeft = _binding_1[1]
				local contentRight = _binding_1[2]
				local _binding_2 = clipEdges(p.clip)
				local clipLeft = _binding_2[1]
				local clipRight = _binding_2[2]
				local iconLeft = icon.AbsolutePosition.X
				local iconRight = iconLeft + icon.AbsoluteSize.X
				local where = `{label} {stage}: content {contentLeft}..{contentRight}, icon {iconLeft}..{iconRight}, {describe(p)}`
				Assert["true"](Assert, clipLeft >= contentLeft - TOLERANCE and clipRight <= contentRight + TOLERANCE, `Expected TextClip inside the padded content box ({where})`)
				Assert["true"](Assert, if layout == "rtl" then clipRight <= iconLeft + TOLERANCE else clipLeft >= iconRight - TOLERANCE, `Expected TextClip not to overlap the icon ({where})`)
				Assert["true"](Assert, math.abs(p.root.AbsoluteSize.X - emptyWidth) <= TOLERANCE, `Expected the field width to stay {emptyWidth} ({where})`)
				Assert["true"](Assert, math.abs(p.root.AbsolutePosition.X - emptyX) <= TOLERANCE, `Expected the field not to move ({where})`)
			end
			check("empty")
			typeText(p.box, string.rep("abcdefghij ", 6))
			Assert["true"](Assert, p.box.TextBounds.X > p.clip.AbsoluteSize.X, `Expected the typed text to overflow ({describe(p)})`)
			check("typed")
			blur(p.box)
			check("blurred")
		end)
	end
	function InputOverflow:iconGeometry(layout, scale)
		local label = `{layout}@{scale}`
		local check = function(p, stage, mode)
			local icon = findDescendant(p.root, "InputIcon")
			local flex = p.clip.Parent
			local list = p.root:FindFirstChildWhichIsA("UIListLayout")
			local gap = list.Padding.Offset * scale
			local _binding_1 = contentBox(p.root)
			local contentLeft = _binding_1[1]
			local contentRight = _binding_1[2]
			local iconLeft = icon.AbsolutePosition.X
			local iconRight = iconLeft + icon.AbsoluteSize.X
			local _binding_2 = clipEdges(p.clip)
			local clipLeft = _binding_2[1]
			local clipRight = _binding_2[2]
			local boxLeft = p.box.AbsolutePosition.X
			local boxRight = boxLeft + p.box.AbsoluteSize.X
			local where = `{label} {stage}: root {p.root.AbsolutePosition.X}+{p.root.AbsoluteSize.X}, content {contentLeft}..{contentRight}, icon {iconLeft}..{iconRight}, gap {gap}, flex {flex.AbsolutePosition.X}+{flex.AbsoluteSize.X}, {describe(p)}`
			local near = function(actual, expected, what)
				return Assert["true"](Assert, math.abs(actual - expected) <= TOLERANCE, `{what}: expected {expected}, got {actual} ({where})`)
			end
			near(p.root.AbsoluteSize.X, AREA_WIDTH * scale, "root width")
			near(icon.AbsoluteSize.X, 20 * scale, "icon width")
			if layout == "rtl" then
				near(iconRight, contentRight, "icon right")
				near(clipLeft, contentLeft, "clip left")
				near(clipRight, iconLeft - gap, "clip right")
			else
				near(iconLeft, contentLeft, "icon left")
				near(clipLeft, iconRight + gap, "clip left")
				near(clipRight, contentRight, "clip right")
			end
			near(flex.AbsolutePosition.X, p.clip.AbsolutePosition.X, "flex x")
			near(flex.AbsoluteSize.X, p.clip.AbsoluteSize.X, "flex width")
			near(p.box.AbsolutePosition.Y, p.clip.AbsolutePosition.Y, "box y")
			near(p.box.AbsoluteSize.Y, p.clip.AbsoluteSize.Y, "box height")
			if mode == "fit" then
				near(boxLeft, clipLeft, "box left")
				near(boxRight, clipRight, "box right")
			else
				Assert["true"](Assert, p.box.AbsoluteSize.X >= p.box.TextBounds.X - TOLERANCE and p.box.AbsoluteSize.X <= p.box.TextBounds.X + 2 * scale + TOLERANCE, `box width should be the text width plus the caret margin ({where})`)
				if mode == "start" then
					near(boxLeft, clipLeft, "box left at start")
				else
					near(boxRight, clipRight, "box right at end")
				end
			end
		end
		withMounted(600, 300, mount(layout, field("", scale, nil, "search")), function(mounted)
			local p = parts(mounted.host)
			check(p, "empty", "fit")
			typeText(p.box, "Hello")
			check(p, "short typed", "fit")
			blur(p.box)
			check(p, "short blurred", "fit")
			typeText(p.box, string.rep("abcdefghij ", 6))
			check(p, "long typed", "end")
			blur(p.box)
			check(p, "long blurred", "start")
		end)
		withMounted(600, 300, mount(layout, field(LONG_LATIN, scale, nil, "search")), function(mounted)
			local p = parts(mounted.host)
			check(p, "long mounted", "start")
		end)
	end
	function InputOverflow:optOut(layout)
		withMounted(400, 200, mount(layout, field(LONG_LATIN, 1, false)), function(mounted)
			local p = parts(mounted.host)
			Assert["false"](Assert, p.clip.ClipsDescendants, "Expected the TextClip frame not to clip")
			Assert["false"](Assert, p.box.ClipsDescendants, "Expected the TextBox not to clip")
			focusAtEnd(p.box)
			Assert:equal(p.box.Size, UDim2.fromScale(1, 0), "Expected the TextBox to stay at the field width")
			Assert:equal(p.box.Position, UDim2.fromScale(0, 0), "Expected no scroll offset")
			blur(p.box)
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = Each({ { "ltr" }, { "rtl" } })
	local _decorator_2 = DisplayName("Unfocused long Latin text is clipped to the field's content area and shows its left end, in an rtl field too")
	local _descriptor = Test(InputOverflow, "longTextClipped", {
		value = InputOverflow.longTextClipped,
	})
	if _descriptor then
		InputOverflow.longTextClipped = _descriptor.value
	end
	local _descriptor_1 = _decorator_2(InputOverflow, "longTextClipped", {
		value = InputOverflow.longTextClipped,
	})
	if _descriptor_1 then
		InputOverflow.longTextClipped = _descriptor_1.value
	end
	local _descriptor_2 = _decorator_1(InputOverflow, "longTextClipped", {
		value = InputOverflow.longTextClipped,
	})
	if _descriptor_2 then
		InputOverflow.longTextClipped = _descriptor_2.value
	end
	local _descriptor_3 = _decorator(InputOverflow, "longTextClipped", {
		value = InputOverflow.longTextClipped,
	})
	if _descriptor_3 then
		InputOverflow.longTextClipped = _descriptor_3.value
	end
	local _decorator_3 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_4 = Each({ { "ltr", "latin", 1 }, { "ltr", "latin", 1.5 }, { "rtl", "latin", 1 }, { "rtl", "latin", 1.5 }, { "rtl", "arabic", 1 }, { "rtl", "arabic", 1.5 } })
	local _decorator_5 = DisplayName("While focused with the caret at the end the end of the text is scrolled inside the field, and blur returns to the text's logical start")
	local _descriptor_4 = Test(InputOverflow, "caretAtEndVisible", {
		value = InputOverflow.caretAtEndVisible,
	})
	if _descriptor_4 then
		InputOverflow.caretAtEndVisible = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_5(InputOverflow, "caretAtEndVisible", {
		value = InputOverflow.caretAtEndVisible,
	})
	if _descriptor_5 then
		InputOverflow.caretAtEndVisible = _descriptor_5.value
	end
	local _descriptor_6 = _decorator_4(InputOverflow, "caretAtEndVisible", {
		value = InputOverflow.caretAtEndVisible,
	})
	if _descriptor_6 then
		InputOverflow.caretAtEndVisible = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_3(InputOverflow, "caretAtEndVisible", {
		value = InputOverflow.caretAtEndVisible,
	})
	if _descriptor_7 then
		InputOverflow.caretAtEndVisible = _descriptor_7.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = Each({ { "ltr" }, { "rtl" } })
	local _decorator_8 = DisplayName("Short text keeps the TextBox at the full field width with no offset, focused or not")
	local _descriptor_8 = Test(InputOverflow, "shortTextUnchanged", {
		value = InputOverflow.shortTextUnchanged,
	})
	if _descriptor_8 then
		InputOverflow.shortTextUnchanged = _descriptor_8.value
	end
	local _descriptor_9 = _decorator_8(InputOverflow, "shortTextUnchanged", {
		value = InputOverflow.shortTextUnchanged,
	})
	if _descriptor_9 then
		InputOverflow.shortTextUnchanged = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(InputOverflow, "shortTextUnchanged", {
		value = InputOverflow.shortTextUnchanged,
	})
	if _descriptor_10 then
		InputOverflow.shortTextUnchanged = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(InputOverflow, "shortTextUnchanged", {
		value = InputOverflow.shortTextUnchanged,
	})
	if _descriptor_11 then
		InputOverflow.shortTextUnchanged = _descriptor_11.value
	end
	local _decorator_9 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_10 = Each({ { "ltr", 1 }, { "ltr", 1.5 }, { "rtl", 1 }, { "rtl", 1.5 } })
	local _decorator_11 = DisplayName("With an icon, typing long text keeps TextClip inside the padded content box beside the icon and the field width unchanged")
	local _descriptor_12 = Test(InputOverflow, "iconTypingStaysInside", {
		value = InputOverflow.iconTypingStaysInside,
	})
	if _descriptor_12 then
		InputOverflow.iconTypingStaysInside = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_11(InputOverflow, "iconTypingStaysInside", {
		value = InputOverflow.iconTypingStaysInside,
	})
	if _descriptor_13 then
		InputOverflow.iconTypingStaysInside = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_10(InputOverflow, "iconTypingStaysInside", {
		value = InputOverflow.iconTypingStaysInside,
	})
	if _descriptor_14 then
		InputOverflow.iconTypingStaysInside = _descriptor_14.value
	end
	local _descriptor_15 = _decorator_9(InputOverflow, "iconTypingStaysInside", {
		value = InputOverflow.iconTypingStaysInside,
	})
	if _descriptor_15 then
		InputOverflow.iconTypingStaysInside = _descriptor_15.value
	end
	local _decorator_12 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_13 = Each({ { "ltr", 1 }, { "ltr", 1.5 }, { "rtl", 1 }, { "rtl", 1.5 } })
	local _decorator_14 = DisplayName("With an icon the field, icon, flex item, clip and TextBox rects match the expected geometry empty, short, long, typed and blurred")
	local _descriptor_16 = Test(InputOverflow, "iconGeometry", {
		value = InputOverflow.iconGeometry,
	})
	if _descriptor_16 then
		InputOverflow.iconGeometry = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_14(InputOverflow, "iconGeometry", {
		value = InputOverflow.iconGeometry,
	})
	if _descriptor_17 then
		InputOverflow.iconGeometry = _descriptor_17.value
	end
	local _descriptor_18 = _decorator_13(InputOverflow, "iconGeometry", {
		value = InputOverflow.iconGeometry,
	})
	if _descriptor_18 then
		InputOverflow.iconGeometry = _descriptor_18.value
	end
	local _descriptor_19 = _decorator_12(InputOverflow, "iconGeometry", {
		value = InputOverflow.iconGeometry,
	})
	if _descriptor_19 then
		InputOverflow.iconGeometry = _descriptor_19.value
	end
	local _decorator_15 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_16 = Each({ { "ltr" }, { "rtl" } })
	local _decorator_17 = DisplayName("ClipsDescendants false keeps long text unclipped and unscrolled even with the caret at the end")
	local _descriptor_20 = Test(InputOverflow, "optOut", {
		value = InputOverflow.optOut,
	})
	if _descriptor_20 then
		InputOverflow.optOut = _descriptor_20.value
	end
	local _descriptor_21 = _decorator_17(InputOverflow, "optOut", {
		value = InputOverflow.optOut,
	})
	if _descriptor_21 then
		InputOverflow.optOut = _descriptor_21.value
	end
	local _descriptor_22 = _decorator_16(InputOverflow, "optOut", {
		value = InputOverflow.optOut,
	})
	if _descriptor_22 then
		InputOverflow.optOut = _descriptor_22.value
	end
	local _descriptor_23 = _decorator_15(InputOverflow, "optOut", {
		value = InputOverflow.optOut,
	})
	if _descriptor_23 then
		InputOverflow.optOut = _descriptor_23.value
	end
	InputOverflow = Tag("Studio")(InputOverflow) or InputOverflow
end
return InputOverflow
