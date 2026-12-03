-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local _lunit = TS.import(script, TS.getModule(script, "@rbxts", "lunit").out)
local Assert = _lunit.Assert
local Decorators = _lunit.Decorators
local DisplayName = _lunit.DisplayName
local Runtime = _lunit.Runtime
local Tag = _lunit.Tag
local Test = _lunit.Test
local UserInputService = TS.import(script, TS.getModule(script, "@rbxts", "services")).UserInputService
local Input = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Input").Input
local fireHostEvent = TS.import(script, script.Parent.Parent.Parent, "Helpers", "fiber").fireHostEvent
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local rect = _layout.rect
local settleFrames = _layout.settleFrames
local waitForGuiObject = _layout.waitForGuiObject
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
local hostHandler = TS.import(script, script.Parent.Parent.Parent, "Helpers", "press").hostHandler
local _binding = Decorators
local Skip = _binding.Skip
local Each = _binding.Each
local function field(mode)
	if mode == nil then
		mode = "editable"
	end
	return React.createElement("scrollingframe", {
		key = "Scroller",
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.fromOffset(0, 600),
	}, React.createElement(Input, {
		value = "Field text",
		spacing = "xl",
		Position = UDim2.fromOffset(0, 60),
		disabled = mode == "disabled",
		TextEditable = mode ~= "readOnly",
	}))
end
local function paddingPoint(root, box)
	local bounds = rect(root)
	local content = rect(box)
	local point = Vector2.new(bounds.centerX, bounds.top + 2)
	Assert["true"](Assert, point.Y < content.top, "Expected the contact to lie in the padding above the text")
	return point
end
local function touchPreferred()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end
local function dispatch(mounted, surface, event, ...)
	local args = { ... }
	if hostHandler(mounted, surface, event) ~= nil then
		fireHostEvent(mounted, surface, event, unpack(args))
	end
end
local InputGestures
do
	InputGestures = setmetatable({}, {
		__tostring = function()
			return "InputGestures"
		end,
	})
	InputGestures.__index = InputGestures
	function InputGestures.new(...)
		local self = setmetatable({}, InputGestures)
		return self:constructor(...) or self
	end
	function InputGestures:constructor()
	end
	function InputGestures:paddingFocus(kind)
		withMounted(320, 200, field(), function(mounted)
			local root = waitForGuiObject(mounted.host, "Input")
			local box = waitForGuiObject(root, "TextBox")
			local point = paddingPoint(root, box)
			if kind == "mouse" then
				fireHostEvent(mounted, root, "InputBegan", {
					UserInputType = Enum.UserInputType.MouseButton1,
					Position = Vector3.new(point.X, point.Y, 0),
				})
			else
				fireHostEvent(mounted, root, "TouchTap", { point })
			end
			waitForLayout(function()
				return box:IsFocused() or nil
			end, "Expected a padding press to focus the field")
		end)
	end
	function InputGestures:ignoresPadding(mode)
		withMounted(320, 200, field(mode), function(mounted)
			local root = waitForGuiObject(mounted.host, "Input")
			local box = waitForGuiObject(root, "TextBox")
			local point = paddingPoint(root, box)
			dispatch(mounted, root, "TouchTap", { point })
			dispatch(mounted, root, "InputBegan", {
				UserInputType = Enum.UserInputType.MouseButton1,
				Position = Vector3.new(point.X, point.Y, 0),
			})
			settleFrames(2)
			Assert["false"](Assert, box:IsFocused())
		end)
	end
	function InputGestures:panWithoutFocus(origin)
		withMounted(320, 200, field(), function(mounted)
			local scroller = waitForGuiObject(mounted.host, "Scroller")
			local root = waitForGuiObject(scroller, "Input")
			local box = waitForGuiObject(root, "TextBox")
			local surface = if origin == "text" then findDescendant(root, "TextPress") else root
			local text = rect(box)
			local point = if origin == "text" then Vector2.new(text.centerX, text.centerY) else paddingPoint(root, box)
			if surface ~= root then
				Assert:equal(surface.Visible, touchPreferred())
				Assert:notUndefined(hostHandler(mounted, surface, "TouchTap"))
				surface.Visible = true
				settleFrames(2)
				local hit = rect(surface)
				Assert["true"](Assert, hit.left < point.X and point.X < hit.right and hit.top < point.Y and point.Y < hit.bottom, "Expected the touch target to cover the TextBox at the pan origin")
				Assert["true"](Assert, surface.ZIndex > box.ZIndex, "Expected the touch target to receive input above the text")
			end
			local touch = {
				Position = Vector3.new(point.X, point.Y, 0),
				UserInputState = Enum.UserInputState.Begin,
				UserInputType = Enum.UserInputType.Touch,
			}
			dispatch(mounted, surface, "InputBegan", touch)
			if surface ~= root then
				dispatch(mounted, root, "InputBegan", touch)
			end
			Assert["false"](Assert, box:IsFocused(), "Touch-down must leave focus available to the scroller")
			local _position = touch.Position
			local _vector3 = Vector3.new(0, 40, 0)
			touch.Position = _position - _vector3
			touch.UserInputState = Enum.UserInputState.Change
			dispatch(mounted, surface, "InputChanged", touch)
			if surface ~= root then
				dispatch(mounted, root, "InputChanged", touch)
			end
			touch.UserInputState = Enum.UserInputState.End
			dispatch(mounted, surface, "InputEnded", touch)
			if surface ~= root then
				dispatch(mounted, root, "InputEnded", touch)
			end
			settleFrames(2)
			Assert["false"](Assert, box:IsFocused())
		end)
	end
	function InputGestures:mouseOnText()
		withMounted(320, 200, field(), function(mounted)
			local root = waitForGuiObject(mounted.host, "Input")
			local box = waitForGuiObject(root, "TextBox")
			local text = rect(box)
			local expected = touchPreferred()
			Assert:equal(findDescendant(root, "TextPress").Visible, expected)
			fireHostEvent(mounted, root, "InputBegan", {
				UserInputType = Enum.UserInputType.MouseButton1,
				Position = Vector3.new(text.centerX, text.centerY, 0),
			})
			if expected then
				waitForLayout(function()
					return box:IsFocused() or nil
				end, "Expected a touch-preferred click on the text to focus")
				return nil
			end
			settleFrames(2)
			Assert["false"](Assert, box:IsFocused(), "Expected the root to leave a text click to the TextBox")
			local point = paddingPoint(root, box)
			fireHostEvent(mounted, root, "InputBegan", {
				UserInputType = Enum.UserInputType.MouseButton1,
				Position = Vector3.new(point.X, point.Y, 0),
			})
			waitForLayout(function()
				return box:IsFocused() or nil
			end, "Expected the same root handler to focus from the padding")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = Each({ { "touch" }, { "mouse" } })
	local _decorator_2 = DisplayName("A tap or click above the text in the field padding focuses the TextBox")
	local _descriptor = Test(InputGestures, "paddingFocus", {
		value = InputGestures.paddingFocus,
	})
	if _descriptor then
		InputGestures.paddingFocus = _descriptor.value
	end
	local _descriptor_1 = _decorator_2(InputGestures, "paddingFocus", {
		value = InputGestures.paddingFocus,
	})
	if _descriptor_1 then
		InputGestures.paddingFocus = _descriptor_1.value
	end
	local _descriptor_2 = _decorator_1(InputGestures, "paddingFocus", {
		value = InputGestures.paddingFocus,
	})
	if _descriptor_2 then
		InputGestures.paddingFocus = _descriptor_2.value
	end
	local _descriptor_3 = _decorator(InputGestures, "paddingFocus", {
		value = InputGestures.paddingFocus,
	})
	if _descriptor_3 then
		InputGestures.paddingFocus = _descriptor_3.value
	end
	local _decorator_3 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_4 = Each({ { "disabled" }, { "readOnly" } })
	local _decorator_5 = DisplayName("A disabled or read-only field ignores both touch and mouse presses on its padding")
	local _descriptor_4 = Test(InputGestures, "ignoresPadding", {
		value = InputGestures.ignoresPadding,
	})
	if _descriptor_4 then
		InputGestures.ignoresPadding = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_5(InputGestures, "ignoresPadding", {
		value = InputGestures.ignoresPadding,
	})
	if _descriptor_5 then
		InputGestures.ignoresPadding = _descriptor_5.value
	end
	local _descriptor_6 = _decorator_4(InputGestures, "ignoresPadding", {
		value = InputGestures.ignoresPadding,
	})
	if _descriptor_6 then
		InputGestures.ignoresPadding = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_3(InputGestures, "ignoresPadding", {
		value = InputGestures.ignoresPadding,
	})
	if _descriptor_7 then
		InputGestures.ignoresPadding = _descriptor_7.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = Each({ { "padding" }, { "text" } })
	local _decorator_8 = DisplayName("Input leaves the TextBox unfocused when a pan begins on its padding or text inside a scroller")
	local _descriptor_8 = Test(InputGestures, "panWithoutFocus", {
		value = InputGestures.panWithoutFocus,
	})
	if _descriptor_8 then
		InputGestures.panWithoutFocus = _descriptor_8.value
	end
	local _descriptor_9 = _decorator_8(InputGestures, "panWithoutFocus", {
		value = InputGestures.panWithoutFocus,
	})
	if _descriptor_9 then
		InputGestures.panWithoutFocus = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(InputGestures, "panWithoutFocus", {
		value = InputGestures.panWithoutFocus,
	})
	if _descriptor_10 then
		InputGestures.panWithoutFocus = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(InputGestures, "panWithoutFocus", {
		value = InputGestures.panWithoutFocus,
	})
	if _descriptor_11 then
		InputGestures.panWithoutFocus = _descriptor_11.value
	end
	local _decorator_9 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_10 = DisplayName("A mouse click on the text focuses through the root only when touch is the preferred input")
	local _descriptor_12 = Test(InputGestures, "mouseOnText", {
		value = InputGestures.mouseOnText,
	})
	if _descriptor_12 then
		InputGestures.mouseOnText = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_10(InputGestures, "mouseOnText", {
		value = InputGestures.mouseOnText,
	})
	if _descriptor_13 then
		InputGestures.mouseOnText = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_9(InputGestures, "mouseOnText", {
		value = InputGestures.mouseOnText,
	})
	if _descriptor_14 then
		InputGestures.mouseOnText = _descriptor_14.value
	end
	InputGestures = Tag("Studio")(InputGestures) or InputGestures
end
return InputGestures
