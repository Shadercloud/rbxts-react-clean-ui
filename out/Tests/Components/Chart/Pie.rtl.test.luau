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
local Pie = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Chart", "Pie").Pie
local ThemeProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "theme.provider").ThemeProvider
local _Theme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme")
local DefaultTheme = _Theme.DefaultTheme
local extendTheme = _Theme.extendTheme
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local waitForGuiObject = _layout.waitForGuiObject
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local assertSnapshotsEqual = _direction.assertSnapshotsEqual
local captureVariant = _direction.captureVariant
local withDirection = _direction.withDirection
local VALUES = { {
	value = 25,
	label = "Alpha",
}, {
	value = 25,
	label = "Beta",
}, {
	value = 50,
	label = "Gamma",
} }
local OFFSET_THEME = extendTheme(DefaultTheme, {
	components = {
		charts = {
			pie = {
				boxShadow = {
					shadow = "6px 2px 8px 3px",
					color = Color3.fromRGB(0, 0, 0),
					transparency = 0.5,
				},
			},
		},
	},
})
local function pie(mirror)
	return React.createElement(Pie, {
		values = VALUES,
		mirror = mirror,
	})
end
local function ready(host)
	local hitArea = waitForGuiObject(host, "HitArea")
	waitForLayout(function()
		local count = 0
		for _, child in hitArea:GetChildren() do
			if child.Name == "SegmentWedge" then
				count += 1
			end
		end
		return if count == #VALUES then true else nil
	end, "Timed out waiting for the pie wedges")
end
local SPEC = {
	width = 300,
	height = 300,
	build = function(mirror)
		return pie(mirror)
	end,
	ready = function(mounted)
		return ready(mounted.host)
	end,
	settle = 10,
}
local PieRightToLeft
do
	PieRightToLeft = setmetatable({}, {
		__tostring = function()
			return "PieRightToLeft"
		end,
	})
	PieRightToLeft.__index = PieRightToLeft
	function PieRightToLeft.new(...)
		local self = setmetatable({}, PieRightToLeft)
		return self:constructor(...) or self
	end
	function PieRightToLeft:constructor()
	end
	function PieRightToLeft:ltrUnchanged()
		local _object = table.clone(SPEC)
		setmetatable(_object, nil)
		_object.rtlDiffers = false
		assertLtrUnchanged(_object)
	end
	function PieRightToLeft:geometryNotMirrored()
		local ignore = {
			ignore = { "TextXAlignment", "TextDirection", "PaddingLeft", "PaddingRight", "Offset" },
		}
		local _object = table.clone(SPEC)
		setmetatable(_object, nil)
		_object.options = ignore
		local ltr = captureVariant("none", _object)
		local _object_1 = table.clone(SPEC)
		setmetatable(_object_1, nil)
		_object_1.options = ignore
		local rtl = captureVariant("rtl", _object_1)
		assertSnapshotsEqual(ltr, rtl, "rtl pie")
	end
	function PieRightToLeft:shadowMirrors()
		withMounted(300, 300, withDirection("rtl", React.createElement(ThemeProvider, {
			theme = OFFSET_THEME,
		}, pie())), function(mounted)
			ready(mounted.host)
			Assert:equal(findDescendant(mounted.host, "BoxShadow").Offset, UDim2.fromOffset(-6, 2))
		end)
		withMounted(300, 300, withDirection("rtl", React.createElement(ThemeProvider, {
			theme = OFFSET_THEME,
		}, pie(false))), function(mounted)
			ready(mounted.host)
			Assert:equal(findDescendant(mounted.host, "BoxShadow").Offset, UDim2.fromOffset(6, 2))
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the pie is identical")
	local _descriptor = Test(PieRightToLeft, "ltrUnchanged", {
		value = PieRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		PieRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(PieRightToLeft, "ltrUnchanged", {
		value = PieRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		PieRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(PieRightToLeft, "ltrUnchanged", {
		value = PieRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		PieRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the wedges, their angles and the label positions are exactly the same as under ltr")
	local _descriptor_3 = Test(PieRightToLeft, "geometryNotMirrored", {
		value = PieRightToLeft.geometryNotMirrored,
	})
	if _descriptor_3 then
		PieRightToLeft.geometryNotMirrored = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(PieRightToLeft, "geometryNotMirrored", {
		value = PieRightToLeft.geometryNotMirrored,
	})
	if _descriptor_4 then
		PieRightToLeft.geometryNotMirrored = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(PieRightToLeft, "geometryNotMirrored", {
		value = PieRightToLeft.geometryNotMirrored,
	})
	if _descriptor_5 then
		PieRightToLeft.geometryNotMirrored = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl a themed shadow with a horizontal offset is cast the other way, and mirror off keeps it")
	local _descriptor_6 = Test(PieRightToLeft, "shadowMirrors", {
		value = PieRightToLeft.shadowMirrors,
	})
	if _descriptor_6 then
		PieRightToLeft.shadowMirrors = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(PieRightToLeft, "shadowMirrors", {
		value = PieRightToLeft.shadowMirrors,
	})
	if _descriptor_7 then
		PieRightToLeft.shadowMirrors = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(PieRightToLeft, "shadowMirrors", {
		value = PieRightToLeft.shadowMirrors,
	})
	if _descriptor_8 then
		PieRightToLeft.shadowMirrors = _descriptor_8.value
	end
	PieRightToLeft = Tag("Studio")(PieRightToLeft) or PieRightToLeft
end
return PieRightToLeft
