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
local Slider = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Slider").Slider
local Container = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Container").Container
local Group = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Group").Group
local VStack = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "VStack").VStack
local RegistryProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "registry.provider").RegistryProvider
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local settleFrames = _layout.settleFrames
local waitForGuiObject = _layout.waitForGuiObject
local withMounted = _layout.withMounted
local HOST_WIDTH = 400
local HOST_HEIGHT = 200
local MEMBER_WIDTH = 150
local function groupFixture(slider, withMember)
	if withMember == nil then
		withMember = true
	end
	return React.createElement(RegistryProvider, nil, React.createElement("frame", {
		key = "Stack",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}, React.createElement(VStack, {
		spacing = "None",
		HorizontalFlex = Enum.UIFlexAlignment.None,
	}, React.createElement(Group, nil, withMember and (React.createElement(Container, {
		name = "Member",
		group = true,
		LayoutOrder = 1,
	}, React.createElement("frame", {
		key = "MemberContent",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(MEMBER_WIDTH, 20),
	}))), slider))))
end
local function sliderFor(variant)
	if variant == "width" then
		return React.createElement(Slider, {
			["max-value"] = 100,
			value = 50,
			group = true,
			width = 90,
			LayoutOrder = 2,
		})
	end
	return React.createElement(Slider, {
		["max-value"] = 100,
		value = 50,
		group = true,
		Size = UDim2.fromOffset(70, 20),
		LayoutOrder = 2,
	})
end
local function waitForSliderWidth(host, width, label)
	return waitForGuiObject(host, "Slider", function(gui)
		return math.abs(gui.AbsoluteSize.X - width) <= 1
	end, `{label}: timed out waiting for the Slider to be {width}px wide`)
end
local SliderGroupValidation
do
	SliderGroupValidation = setmetatable({}, {
		__tostring = function()
			return "SliderGroupValidation"
		end,
	})
	SliderGroupValidation.__index = SliderGroupValidation
	function SliderGroupValidation.new(...)
		local self = setmetatable({}, SliderGroupValidation)
		return self:constructor(...) or self
	end
	function SliderGroupValidation:constructor()
	end
	function SliderGroupValidation:adoptsGroupWidth()
		withMounted(HOST_WIDTH, HOST_HEIGHT, groupFixture(React.createElement(Slider, {
			["max-value"] = 100,
			value = 50,
			group = true,
			LayoutOrder = 2,
		})), function(mounted)
			waitForSliderWidth(mounted.host, MEMBER_WIDTH, "grouped slider")
		end)
	end
	function SliderGroupValidation:zeroFallsBack()
		withMounted(HOST_WIDTH, HOST_HEIGHT, groupFixture(React.createElement(Slider, {
			["max-value"] = 100,
			value = 50,
			group = true,
		}), false), function(mounted)
			local slider = waitForSliderWidth(mounted.host, HOST_WIDTH, "lone grouped slider")
			settleFrames(3)
			Assert:equal(slider.AbsoluteSize.X, HOST_WIDTH, "Expected the width to stay at 100% after settling")
		end)
	end
	function SliderGroupValidation:explicitWins(variant, expected)
		withMounted(HOST_WIDTH, HOST_HEIGHT, groupFixture(sliderFor(variant)), function(mounted)
			waitForGuiObject(mounted.host, "Member", function(gui)
				return gui.AbsoluteSize.X == MEMBER_WIDTH
			end, "Timed out waiting for the grouped Container to report its width")
			settleFrames(3)
			local slider = waitForSliderWidth(mounted.host, expected, variant)
			Assert:equal(slider.AbsoluteSize.X, expected)
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("A group Slider next to a 150px grouped Container takes the Group's shared 150px width")
	local _descriptor = Test(SliderGroupValidation, "adoptsGroupWidth", {
		value = SliderGroupValidation.adoptsGroupWidth,
	})
	if _descriptor then
		SliderGroupValidation.adoptsGroupWidth = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(SliderGroupValidation, "adoptsGroupWidth", {
		value = SliderGroupValidation.adoptsGroupWidth,
	})
	if _descriptor_1 then
		SliderGroupValidation.adoptsGroupWidth = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(SliderGroupValidation, "adoptsGroupWidth", {
		value = SliderGroupValidation.adoptsGroupWidth,
	})
	if _descriptor_2 then
		SliderGroupValidation.adoptsGroupWidth = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("A group Slider alone in a Group, where the shared width stays 0, keeps the full 100% width")
	local _descriptor_3 = Test(SliderGroupValidation, "zeroFallsBack", {
		value = SliderGroupValidation.zeroFallsBack,
	})
	if _descriptor_3 then
		SliderGroupValidation.zeroFallsBack = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(SliderGroupValidation, "zeroFallsBack", {
		value = SliderGroupValidation.zeroFallsBack,
	})
	if _descriptor_4 then
		SliderGroupValidation.zeroFallsBack = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(SliderGroupValidation, "zeroFallsBack", {
		value = SliderGroupValidation.zeroFallsBack,
	})
	if _descriptor_5 then
		SliderGroupValidation.zeroFallsBack = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = Each({ { "width", 90 }, { "Size", 70 } })
	local _decorator_6 = DisplayName("An explicit width or Size on a group Slider wins over the Group's shared width")
	local _descriptor_6 = Test(SliderGroupValidation, "explicitWins", {
		value = SliderGroupValidation.explicitWins,
	})
	if _descriptor_6 then
		SliderGroupValidation.explicitWins = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_6(SliderGroupValidation, "explicitWins", {
		value = SliderGroupValidation.explicitWins,
	})
	if _descriptor_7 then
		SliderGroupValidation.explicitWins = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_5(SliderGroupValidation, "explicitWins", {
		value = SliderGroupValidation.explicitWins,
	})
	if _descriptor_8 then
		SliderGroupValidation.explicitWins = _descriptor_8.value
	end
	local _descriptor_9 = _decorator_4(SliderGroupValidation, "explicitWins", {
		value = SliderGroupValidation.explicitWins,
	})
	if _descriptor_9 then
		SliderGroupValidation.explicitWins = _descriptor_9.value
	end
	SliderGroupValidation = Tag("Studio")(SliderGroupValidation) or SliderGroupValidation
end
return SliderGroupValidation
