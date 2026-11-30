-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local TextHelper = TS.import(script, script.Parent.Parent.Parent, "Helpers", "text.helper").TextHelper
local utf8Length = utf8.len
local INPUT_CARET_MARGIN = 2
local function isLatinLetter(codepoint)
	return (codepoint >= 0x41 and codepoint <= 0x5a) or (codepoint >= 0x61 and codepoint <= 0x7a) or (codepoint >= 0xc0 and codepoint <= 0x24f and codepoint ~= 0xd7 and codepoint ~= 0xf7)
end
local function resolveInputCaretText(text, cursorPosition)
	if cursorPosition < 1 then
		return nil
	end
	local _text = text
	local _arg1 = math.min(cursorPosition, #text + 1) - 1
	return string.sub(_text, 1, _arg1)
end
local function resolveInputRightToLeftRun(text, direction)
	if direction ~= "Auto" then
		return direction == "RightToLeft"
	end
	local _arg0 = utf8Length(text)
	if not (type(_arg0) == "number") then
		return false
	end
	for _, codepoint in utf8.codes(text) do
		if isLatinLetter(codepoint) then
			return false
		end
		if codepoint >= 0x80 and TextHelper:hasRightToLeftText(utf8.char(codepoint)) then
			return true
		end
	end
	return false
end
local function resolveInputScrollAnchor(rightToLeft)
	return if rightToLeft then "Right" else "Left"
end
local function resolveInputCaretX(alignment, boxWidth, textWidth, caretWidth, rightToLeft)
	local free = boxWidth - textWidth
	local runStart = if alignment == "Left" then 0 elseif alignment == "Right" then free else free / 2
	return runStart + (if rightToLeft then textWidth - caretWidth else caretWidth)
end
local function resolveInputScroll(metrics)
	local _binding = metrics
	local viewWidth = _binding.viewWidth
	local textWidth = _binding.textWidth
	local margin = _binding.margin
	if not (viewWidth > 0) or not (textWidth > 0) then
		return nil
	end
	if textWidth + (if metrics.focused then margin else 0) <= viewWidth then
		return nil
	end
	local boxWidth = textWidth + margin
	local maxLeft = math.max(0, boxWidth - viewWidth)
	local start = if metrics.anchor == "Right" then maxLeft else 0
	if not metrics.focused then
		return {
			boxWidth = boxWidth,
			windowLeft = start,
		}
	end
	local _condition = metrics.previous
	if _condition == nil then
		_condition = start
	end
	local left = math.clamp(_condition, 0, maxLeft)
	if metrics.caretWidth ~= nil then
		local caretX = resolveInputCaretX(metrics.alignment, boxWidth, textWidth, metrics.caretWidth, metrics.rightToLeft)
		if caretX + margin > left + viewWidth then
			left = caretX + margin - viewWidth
		end
		if caretX - margin < left then
			left = caretX - margin
		end
	end
	return {
		boxWidth = boxWidth,
		windowLeft = math.clamp(left, 0, maxLeft),
	}
end
return {
	resolveInputCaretText = resolveInputCaretText,
	resolveInputRightToLeftRun = resolveInputRightToLeftRun,
	resolveInputScrollAnchor = resolveInputScrollAnchor,
	resolveInputCaretX = resolveInputCaretX,
	resolveInputScroll = resolveInputScroll,
	INPUT_CARET_MARGIN = INPUT_CARET_MARGIN,
}
