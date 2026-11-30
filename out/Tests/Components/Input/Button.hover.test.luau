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
local Button = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Button").Button
local HoverButtonContext = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "HoverButton").HoverButtonContext
local ThemeProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "theme.provider").ThemeProvider
local _Theme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme")
local DefaultTheme = _Theme.DefaultTheme
local extendTheme = _Theme.extendTheme
local fireHostEvent = TS.import(script, script.Parent.Parent.Parent, "Helpers", "fiber").fireHostEvent
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local settleFrames = _layout.settleFrames
local waitForGuiObject = _layout.waitForGuiObject
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
local DEFAULT_FILL = Color3.fromRGB(20, 60, 120)
local HOVER_FILL = Color3.fromRGB(40, 140, 220)
local DISABLED_FILL = Color3.fromRGB(128, 128, 128)
local DEFAULT_BORDER = Color3.fromRGB(10, 10, 10)
local HOVER_BORDER = Color3.fromRGB(240, 200, 40)
local DISABLED_BORDER = Color3.fromRGB(200, 200, 200)
local STATE_THEME = extendTheme(DefaultTheme, {
	components = {
		button = {
			intents = {
				primary = {
					default = {
						backgroundColor = DEFAULT_FILL,
						borderColor = DEFAULT_BORDER,
					},
					hover = {
						backgroundColor = HOVER_FILL,
						borderColor = HOVER_BORDER,
					},
					disabled = {
						backgroundColor = DISABLED_FILL,
						borderColor = DISABLED_BORDER,
					},
				},
			},
		},
	},
})
local function HoverProbe()
	local context = React.useContext(HoverButtonContext)
	local name = if context == nil then "ProbeNoContext" elseif context.hover then "ProbeHover" else "ProbeIdle"
	return React.createElement("frame", {
		key = name,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(10, 10),
	})
end
local function stateButton(disabled, log)
	return React.createElement(ThemeProvider, {
		theme = STATE_THEME,
	}, React.createElement(Button, {
		text = "Hover me",
		disabled = disabled,
		Event = {
			MouseEnter = function()
				table.insert(log, "enter")
				return #log
			end,
		},
	}, React.createElement(HoverProbe)))
end
local function strokeOf(button)
	local stroke = button:FindFirstChild("Stroke")
	Assert:notUndefined(stroke, "Expected a Stroke UIStroke directly under the Button")
	return stroke
end
local function waitForLook(button, fill, border, label)
	waitForLayout(function()
		return if button.BackgroundColor3 == fill and strokeOf(button).Color == border then true else nil
	end, `{label}: timed out waiting for fill {fill} and border {border}, got {button.BackgroundColor3} and {strokeOf(button).Color}`)
end
local ButtonHoverValidation
do
	ButtonHoverValidation = setmetatable({}, {
		__tostring = function()
			return "ButtonHoverValidation"
		end,
	})
	ButtonHoverValidation.__index = ButtonHoverValidation
	function ButtonHoverValidation.new(...)
		local self = setmetatable({}, ButtonHoverValidation)
		return self:constructor(...) or self
	end
	function ButtonHoverValidation:constructor()
	end
	function ButtonHoverValidation:labelWeight()
		withMounted(400, 200, React.createElement(Button, {
			text = "Heavy",
			fontWeight = Enum.FontWeight.Heavy,
		}), function(mounted)
			local label = waitForGuiObject(mounted.host, "ButtonText")
			Assert:equal(label.FontFace.Weight, Enum.FontWeight.Heavy)
		end)
	end
	function ButtonHoverValidation:childTextWeight()
		withMounted(400, 200, React.createElement(Button, nil, React.createElement(Button.Text, {
			text = "Custom",
			fontWeight = Enum.FontWeight.Heavy,
		})), function(mounted)
			local label = waitForGuiObject(mounted.host, "ButtonText")
			Assert:equal(label.FontFace.Weight, Enum.FontWeight.Heavy)
		end)
	end
	function ButtonHoverValidation:hoverColours()
		local log = {}
		withMounted(400, 200, stateButton(false, log), function(mounted)
			local button = waitForGuiObject(mounted.host, "Button")
			waitForLook(button, DEFAULT_FILL, DEFAULT_BORDER, "resting")
			fireHostEvent(mounted, button, "MouseEnter", 0, 0)
			waitForLook(button, HOVER_FILL, HOVER_BORDER, "hovered")
			Assert:deepEqual(log, { "enter" })
			fireHostEvent(mounted, button, "MouseLeave", 0, 0)
			waitForLook(button, DEFAULT_FILL, DEFAULT_BORDER, "after MouseLeave")
		end)
	end
	function ButtonHoverValidation:disabledColours()
		local log = {}
		withMounted(400, 200, stateButton(true, log), function(mounted)
			local button = waitForGuiObject(mounted.host, "Button")
			waitForLook(button, DISABLED_FILL, DISABLED_BORDER, "disabled")
			fireHostEvent(mounted, button, "MouseEnter", 0, 0)
			settleFrames(3)
			Assert:deepEqual(log, { "enter" }, "Expected the caller MouseEnter to run while disabled")
			Assert:equal(button.BackgroundColor3, DISABLED_FILL, "Expected no hover fill while disabled")
			Assert:equal(strokeOf(button).Color, DISABLED_BORDER, "Expected no hover border while disabled")
		end)
	end
	function ButtonHoverValidation:reenableNoStaleHover()
		local log = {}
		withMounted(400, 200, stateButton(false, log), function(mounted)
			local button = waitForGuiObject(mounted.host, "Button")
			fireHostEvent(mounted, button, "MouseEnter", 0, 0)
			waitForLook(button, HOVER_FILL, HOVER_BORDER, "hovered")
			mounted.update(stateButton(true, log))
			waitForLook(button, DISABLED_FILL, DISABLED_BORDER, "disabled while hovered")
			mounted.update(stateButton(false, log))
			settleFrames(3)
			waitForLook(button, DEFAULT_FILL, DEFAULT_BORDER, "re-enabled")
			fireHostEvent(mounted, button, "MouseEnter", 0, 0)
			waitForLook(button, HOVER_FILL, HOVER_BORDER, "fresh hover")
		end)
	end
	function ButtonHoverValidation:contextReachesChildren()
		local log = {}
		withMounted(400, 200, stateButton(false, log), function(mounted)
			local button = waitForGuiObject(mounted.host, "Button")
			findDescendant(button, "ProbeIdle")
			fireHostEvent(mounted, button, "MouseEnter", 0, 0)
			waitForLayout(function()
				return button:FindFirstChild("ProbeHover", true)
			end, "Timed out waiting for the probe to report hover")
			fireHostEvent(mounted, button, "MouseLeave", 0, 0)
			waitForLayout(function()
				return button:FindFirstChild("ProbeIdle", true)
			end, "Timed out waiting for the probe to report idle")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("fontWeight sets the weight of the automatic ButtonText label")
	local _descriptor = Test(ButtonHoverValidation, "labelWeight", {
		value = ButtonHoverValidation.labelWeight,
	})
	if _descriptor then
		ButtonHoverValidation.labelWeight = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(ButtonHoverValidation, "labelWeight", {
		value = ButtonHoverValidation.labelWeight,
	})
	if _descriptor_1 then
		ButtonHoverValidation.labelWeight = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(ButtonHoverValidation, "labelWeight", {
		value = ButtonHoverValidation.labelWeight,
	})
	if _descriptor_2 then
		ButtonHoverValidation.labelWeight = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Button.Text in children takes its own fontWeight")
	local _descriptor_3 = Test(ButtonHoverValidation, "childTextWeight", {
		value = ButtonHoverValidation.childTextWeight,
	})
	if _descriptor_3 then
		ButtonHoverValidation.childTextWeight = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(ButtonHoverValidation, "childTextWeight", {
		value = ButtonHoverValidation.childTextWeight,
	})
	if _descriptor_4 then
		ButtonHoverValidation.childTextWeight = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(ButtonHoverValidation, "childTextWeight", {
		value = ButtonHoverValidation.childTextWeight,
	})
	if _descriptor_5 then
		ButtonHoverValidation.childTextWeight = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("MouseEnter switches fill and border to the hover intent and still runs the caller handler, MouseLeave reverts")
	local _descriptor_6 = Test(ButtonHoverValidation, "hoverColours", {
		value = ButtonHoverValidation.hoverColours,
	})
	if _descriptor_6 then
		ButtonHoverValidation.hoverColours = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(ButtonHoverValidation, "hoverColours", {
		value = ButtonHoverValidation.hoverColours,
	})
	if _descriptor_7 then
		ButtonHoverValidation.hoverColours = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(ButtonHoverValidation, "hoverColours", {
		value = ButtonHoverValidation.hoverColours,
	})
	if _descriptor_8 then
		ButtonHoverValidation.hoverColours = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("A disabled Button shows the disabled intent, ignores hover from MouseEnter but still forwards it")
	local _descriptor_9 = Test(ButtonHoverValidation, "disabledColours", {
		value = ButtonHoverValidation.disabledColours,
	})
	if _descriptor_9 then
		ButtonHoverValidation.disabledColours = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(ButtonHoverValidation, "disabledColours", {
		value = ButtonHoverValidation.disabledColours,
	})
	if _descriptor_10 then
		ButtonHoverValidation.disabledColours = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(ButtonHoverValidation, "disabledColours", {
		value = ButtonHoverValidation.disabledColours,
	})
	if _descriptor_11 then
		ButtonHoverValidation.disabledColours = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("Disabling a hovered Button and re-enabling it shows the resting colours until a fresh MouseEnter")
	local _descriptor_12 = Test(ButtonHoverValidation, "reenableNoStaleHover", {
		value = ButtonHoverValidation.reenableNoStaleHover,
	})
	if _descriptor_12 then
		ButtonHoverValidation.reenableNoStaleHover = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(ButtonHoverValidation, "reenableNoStaleHover", {
		value = ButtonHoverValidation.reenableNoStaleHover,
	})
	if _descriptor_13 then
		ButtonHoverValidation.reenableNoStaleHover = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(ButtonHoverValidation, "reenableNoStaleHover", {
		value = ButtonHoverValidation.reenableNoStaleHover,
	})
	if _descriptor_14 then
		ButtonHoverValidation.reenableNoStaleHover = _descriptor_14.value
	end
	local _decorator_10 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_11 = DisplayName("Children of a Button read its hover flag through HoverButtonContext")
	local _descriptor_15 = Test(ButtonHoverValidation, "contextReachesChildren", {
		value = ButtonHoverValidation.contextReachesChildren,
	})
	if _descriptor_15 then
		ButtonHoverValidation.contextReachesChildren = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_11(ButtonHoverValidation, "contextReachesChildren", {
		value = ButtonHoverValidation.contextReachesChildren,
	})
	if _descriptor_16 then
		ButtonHoverValidation.contextReachesChildren = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_10(ButtonHoverValidation, "contextReachesChildren", {
		value = ButtonHoverValidation.contextReachesChildren,
	})
	if _descriptor_17 then
		ButtonHoverValidation.contextReachesChildren = _descriptor_17.value
	end
	ButtonHoverValidation = Tag("Studio")(ButtonHoverValidation) or ButtonHoverValidation
end
return ButtonHoverValidation
