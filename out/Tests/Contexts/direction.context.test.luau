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
local _direction_context = TS.import(script, script.Parent.Parent.Parent, "Contexts", "direction.context")
local getDirectionValue = _direction_context.getDirectionValue
local useDirection = _direction_context.useDirection
local CleanUiProvider = TS.import(script, script.Parent.Parent.Parent, "Providers", "app.provider").CleanUiProvider
local DefaultTheme = TS.import(script, script.Parent.Parent.Parent, "Theme").DefaultTheme
local _layout = TS.import(script, script.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local settleFrames = _layout.settleFrames
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
local withDirection = TS.import(script, script.Parent.Parent, "Helpers", "direction").withDirection
local ARABIC = "\u{645}\u{631}\u{62D}\u{628}\u{627}"
local seen = {}
local function Probe(props)
	local _id = props.id
	local _arg1 = useDirection(props.mirror)
	seen[_id] = _arg1
	return nil
end
local function read(id)
	return waitForLayout(function()
		local _id = id
		return seen[_id]
	end, `Timed out waiting for probe {id} to render`)
end
local DirectionContextValidation
do
	DirectionContextValidation = setmetatable({}, {
		__tostring = function()
			return "DirectionContextValidation"
		end,
	})
	DirectionContextValidation.__index = DirectionContextValidation
	function DirectionContextValidation.new(...)
		local self = setmetatable({}, DirectionContextValidation)
		return self:constructor(...) or self
	end
	function DirectionContextValidation:constructor()
	end
	function DirectionContextValidation:defaultsLtr()
		table.clear(seen)
		withMounted(100, 100, React.createElement(Probe, {
			id = "bare",
		}), function()
			local value = read("bare")
			Assert:equal(value.direction, "ltr")
			Assert["false"](Assert, value.isRtl)
			Assert["false"](Assert, value.mirrored)
			Assert:undefined(value.getTextDirection(ARABIC))
		end)
		withMounted(100, 100, React.createElement(CleanUiProvider, {
			theme = DefaultTheme,
			toasts = false,
		}, React.createElement(Probe, {
			id = "clean",
		})), function()
			Assert:equal(read("clean").direction, "ltr")
		end)
	end
	function DirectionContextValidation:cleanUiRtl()
		table.clear(seen)
		withMounted(100, 100, React.createElement(CleanUiProvider, {
			theme = DefaultTheme,
			toasts = false,
			direction = "rtl",
		}, React.createElement(Probe, {
			id = "on",
		}), React.createElement(Probe, {
			id = "off",
			mirror = false,
		})), function()
			local on = read("on")
			local off = read("off")
			Assert["true"](Assert, on.isRtl)
			Assert["true"](Assert, on.mirrored)
			Assert:equal(on.layoutDirection, "rtl")
			Assert["true"](Assert, off.isRtl)
			Assert["false"](Assert, off.mirrored)
			Assert:equal(off.layoutDirection, "ltr")
			Assert:equal(off.flipLayoutOrder(2), 2)
			Assert:equal(off.getTextDirection(ARABIC), Enum.TextDirection.RightToLeft)
		end)
	end
	function DirectionContextValidation:nestedProviders()
		table.clear(seen)
		withMounted(100, 100, withDirection("rtl", React.createElement(React.Fragment, nil, React.createElement(Probe, {
			id = "outer",
		}), withDirection("ltr", React.createElement(Probe, {
			id = "inner",
		})))), function()
			Assert:equal(read("outer").direction, "rtl")
			Assert:equal(read("inner").direction, "ltr")
			Assert["false"](Assert, read("inner").mirrored)
		end)
	end
	function DirectionContextValidation:cachedValues()
		table.clear(seen)
		withMounted(100, 100, withDirection("rtl", React.createElement(Probe, {
			id = "first",
		})), function(mounted)
			local first = read("first")
			mounted.update(withDirection("rtl", React.createElement(Probe, {
				id = "first",
			})))
			settleFrames(2)
			Assert["true"](Assert, read("first") == first, "Expected the same DirectionValue object after a re-render")
			Assert["true"](Assert, getDirectionValue("rtl") == first)
			Assert["true"](Assert, getDirectionValue("rtl", false) == getDirectionValue("rtl", false))
			Assert:equal(getDirectionValue("sideways").direction, "ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider useDirection reports ltr, not mirrored, and the default CleanUiProvider is ltr too")
	local _descriptor = Test(DirectionContextValidation, "defaultsLtr", {
		value = DirectionContextValidation.defaultsLtr,
	})
	if _descriptor then
		DirectionContextValidation.defaultsLtr = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(DirectionContextValidation, "defaultsLtr", {
		value = DirectionContextValidation.defaultsLtr,
	})
	if _descriptor_1 then
		DirectionContextValidation.defaultsLtr = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(DirectionContextValidation, "defaultsLtr", {
		value = DirectionContextValidation.defaultsLtr,
	})
	if _descriptor_2 then
		DirectionContextValidation.defaultsLtr = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("CleanUiProvider direction rtl reaches its children and mirror false keeps layout but not text direction")
	local _descriptor_3 = Test(DirectionContextValidation, "cleanUiRtl", {
		value = DirectionContextValidation.cleanUiRtl,
	})
	if _descriptor_3 then
		DirectionContextValidation.cleanUiRtl = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(DirectionContextValidation, "cleanUiRtl", {
		value = DirectionContextValidation.cleanUiRtl,
	})
	if _descriptor_4 then
		DirectionContextValidation.cleanUiRtl = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(DirectionContextValidation, "cleanUiRtl", {
		value = DirectionContextValidation.cleanUiRtl,
	})
	if _descriptor_5 then
		DirectionContextValidation.cleanUiRtl = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("A nested ltr DirectionProvider inside an rtl root restores ltr for its subtree only")
	local _descriptor_6 = Test(DirectionContextValidation, "nestedProviders", {
		value = DirectionContextValidation.nestedProviders,
	})
	if _descriptor_6 then
		DirectionContextValidation.nestedProviders = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(DirectionContextValidation, "nestedProviders", {
		value = DirectionContextValidation.nestedProviders,
	})
	if _descriptor_7 then
		DirectionContextValidation.nestedProviders = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(DirectionContextValidation, "nestedProviders", {
		value = DirectionContextValidation.nestedProviders,
	})
	if _descriptor_8 then
		DirectionContextValidation.nestedProviders = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("useDirection hands back the same cached object across renders and getDirectionValue treats anything but rtl as ltr")
	local _descriptor_9 = Test(DirectionContextValidation, "cachedValues", {
		value = DirectionContextValidation.cachedValues,
	})
	if _descriptor_9 then
		DirectionContextValidation.cachedValues = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(DirectionContextValidation, "cachedValues", {
		value = DirectionContextValidation.cachedValues,
	})
	if _descriptor_10 then
		DirectionContextValidation.cachedValues = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(DirectionContextValidation, "cachedValues", {
		value = DirectionContextValidation.cachedValues,
	})
	if _descriptor_11 then
		DirectionContextValidation.cachedValues = _descriptor_11.value
	end
	DirectionContextValidation = Tag("Studio")(DirectionContextValidation) or DirectionContextValidation
end
return DirectionContextValidation
