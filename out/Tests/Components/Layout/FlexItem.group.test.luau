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
local FlexItem = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "FlexItem").FlexItem
local Group = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Group").Group
local HStack = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "HStack").HStack
local RegistryProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "registry.provider").RegistryProvider
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local assertAlignedLeft = _layout.assertAlignedLeft
local assertAlignedRight = _layout.assertAlignedRight
local assertAlignedTop = _layout.assertAlignedTop
local assertCenteredIn = _layout.assertCenteredIn
local waitForGuiObject = _layout.waitForGuiObject
local withMounted = _layout.withMounted
local STACK_WIDTH = 400
local STACK_HEIGHT = 100
local FIXED_WIDTH = 100
local REMAINING_WIDTH = STACK_WIDTH - FIXED_WIDTH
local function groupedStack(align)
	return React.createElement(RegistryProvider, nil, React.createElement("frame", {
		key = "Stack",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}, React.createElement(HStack, {
		spacing = "None",
		Wraps = false,
	}, React.createElement("frame", {
		key = "Fixed",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(FIXED_WIDTH, 40),
		LayoutOrder = 1,
	}), React.createElement(Group, nil, React.createElement(FlexItem, {
		group = true,
		align = align,
		LayoutOrder = 2,
	}, React.createElement("frame", {
		key = "Child",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(50, 20),
	}))))))
end
local function waitForGrown(host)
	return waitForGuiObject(host, "FlexItem", function(gui)
		return math.abs(gui.AbsoluteSize.X - REMAINING_WIDTH) <= 1
	end, `Timed out waiting for the grouped FlexItem to grow to the remaining {REMAINING_WIDTH}px`)
end
local FlexItemGroupValidation
do
	FlexItemGroupValidation = setmetatable({}, {
		__tostring = function()
			return "FlexItemGroupValidation"
		end,
	})
	FlexItemGroupValidation.__index = FlexItemGroupValidation
	function FlexItemGroupValidation.new(...)
		local self = setmetatable({}, FlexItemGroupValidation)
		return self:constructor(...) or self
	end
	function FlexItemGroupValidation:constructor()
	end
	function FlexItemGroupValidation:growsInGroup()
		withMounted(STACK_WIDTH, STACK_HEIGHT, groupedStack(), function(mounted)
			local flexItem = waitForGrown(mounted.host)
			local constraint = flexItem:FindFirstChild("FlexItemConstraint")
			Assert:notUndefined(constraint, "Expected FlexItemConstraint as a direct child of the FlexItem")
			Assert["true"](Assert, constraint:IsA("UIFlexItem"), "Expected FlexItemConstraint to be a UIFlexItem")
			assertAlignedRight(flexItem, waitForGuiObject(mounted.host, "Stack"), 1, "grown flex item")
		end)
	end
	function FlexItemGroupValidation:alignInGroup(align)
		withMounted(STACK_WIDTH, STACK_HEIGHT, groupedStack(align), function(mounted)
			local flexItem = waitForGrown(mounted.host)
			local inner = waitForGuiObject(flexItem, "Child")
			assertAlignedTop(inner, flexItem, 1, `align={align}`)
			if align == "Left" then
				assertAlignedLeft(inner, flexItem, 1, "align=Left")
			elseif align == "Right" then
				assertAlignedRight(inner, flexItem, 1, "align=Right")
			else
				assertCenteredIn(inner, flexItem, "x", 1, "align=Center")
			end
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("A group FlexItem in an HStack grows into the free space and keeps its UIFlexItem on the root")
	local _descriptor = Test(FlexItemGroupValidation, "growsInGroup", {
		value = FlexItemGroupValidation.growsInGroup,
	})
	if _descriptor then
		FlexItemGroupValidation.growsInGroup = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(FlexItemGroupValidation, "growsInGroup", {
		value = FlexItemGroupValidation.growsInGroup,
	})
	if _descriptor_1 then
		FlexItemGroupValidation.growsInGroup = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(FlexItemGroupValidation, "growsInGroup", {
		value = FlexItemGroupValidation.growsInGroup,
	})
	if _descriptor_2 then
		FlexItemGroupValidation.growsInGroup = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = Each({ { "Left" }, { "Center" }, { "Right" } })
	local _decorator_4 = DisplayName("align still places the grouped content at the matching edge or centre of the grown item")
	local _descriptor_3 = Test(FlexItemGroupValidation, "alignInGroup", {
		value = FlexItemGroupValidation.alignInGroup,
	})
	if _descriptor_3 then
		FlexItemGroupValidation.alignInGroup = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_4(FlexItemGroupValidation, "alignInGroup", {
		value = FlexItemGroupValidation.alignInGroup,
	})
	if _descriptor_4 then
		FlexItemGroupValidation.alignInGroup = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_3(FlexItemGroupValidation, "alignInGroup", {
		value = FlexItemGroupValidation.alignInGroup,
	})
	if _descriptor_5 then
		FlexItemGroupValidation.alignInGroup = _descriptor_5.value
	end
	local _descriptor_6 = _decorator_2(FlexItemGroupValidation, "alignInGroup", {
		value = FlexItemGroupValidation.alignInGroup,
	})
	if _descriptor_6 then
		FlexItemGroupValidation.alignInGroup = _descriptor_6.value
	end
	FlexItemGroupValidation = Tag("Studio")(FlexItemGroupValidation) or FlexItemGroupValidation
end
return FlexItemGroupValidation
