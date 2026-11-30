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
local BarChart = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Chart", "BarChart").BarChart
local DefaultTheme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme").DefaultTheme
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local rect = _layout.rect
local waitForGuiObject = _layout.waitForGuiObject
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local assertLtrUnchanged = _direction.assertLtrUnchanged
local assertNear = _direction.assertNear
local assertOrderedLeftToRight = _direction.assertOrderedLeftToRight
local assertOrderedRightToLeft = _direction.assertOrderedRightToLeft
local withDirection = _direction.withDirection
local VALUES = { 10, 30, 20 }
local DATA = {
	labels = { "A", "B", "C" },
	datasets = { {
		values = VALUES,
	} },
}
local function chart(mirror)
	return React.createElement(BarChart, {
		data = DATA,
		mirror = mirror,
	})
end
local function settle(host)
	local barsContainer = waitForGuiObject(host, "BarsContainer")
	task.wait(DefaultTheme.components.charts.bar.tweenTime + 0.25)
	waitForGuiObject(findDescendant(barsContainer, "BarGroup-1"), "Segment-0", function(segment)
		return math.abs(segment.AbsoluteSize.Y - barsContainer.AbsoluteSize.Y) <= 1
	end, "Timed out waiting for the bars to finish their mount animation")
	return barsContainer
end
local function groups(barsContainer)
	local _exp = { 0, 1, 2 }
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#_exp)
	local _callback = function(index)
		return findDescendant(barsContainer, `BarGroup-{index}`)
	end
	for _k, _v in _exp do
		_newValue[_k] = _callback(_v, _k - 1, _exp)
	end
	-- ▲ ReadonlyArray.map ▲
	return _newValue
end
local function ticks(host)
	local _exp = { 0, 1, 2 }
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#_exp)
	local _callback = function(index)
		return findDescendant(host, `XAxisTick-{index}`)
	end
	for _k, _v in _exp do
		_newValue[_k] = _callback(_v, _k - 1, _exp)
	end
	-- ▲ ReadonlyArray.map ▲
	return _newValue
end
local BarChartRightToLeft
do
	BarChartRightToLeft = setmetatable({}, {
		__tostring = function()
			return "BarChartRightToLeft"
		end,
	})
	BarChartRightToLeft.__index = BarChartRightToLeft
	function BarChartRightToLeft.new(...)
		local self = setmetatable({}, BarChartRightToLeft)
		return self:constructor(...) or self
	end
	function BarChartRightToLeft:constructor()
	end
	function BarChartRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 400,
			height = 300,
			build = function(mirror)
				return chart(mirror)
			end,
			ready = function(mounted)
				return settle(mounted.host)
			end,
			verify = function(host)
				local barsContainer = findDescendant(host, "BarsContainer")
				assertOrderedLeftToRight(groups(barsContainer), "ltr bars")
				assertLeftOf(findDescendant(host, "YAxisContainer"), barsContainer, "ltr y-axis on the left")
				Assert:equal(groups(barsContainer)[1].LayoutOrder, 0)
				Assert:equal(findDescendant(host, "YAxisContainer").LayoutOrder, 0)
			end,
		})
	end
	function BarChartRightToLeft:categoriesFromRight()
		withMounted(400, 300, withDirection("rtl", chart()), function(mounted)
			local barsContainer = settle(mounted.host)
			local bars = groups(barsContainer)
			local xTicks = ticks(mounted.host)
			assertOrderedRightToLeft(bars, "rtl bars")
			assertOrderedRightToLeft(xTicks, "rtl ticks")
			for index = 0, 2 do
				assertNear(rect(xTicks[index + 1]).centerX, rect(bars[index + 1]).centerX, 2, `tick {index} under its bar`)
			end
		end)
	end
	function BarChartRightToLeft:axisOnRight()
		withMounted(400, 300, withDirection("rtl", chart()), function(mounted)
			local barsContainer = settle(mounted.host)
			local segment = findDescendant(groups(barsContainer)[2], "Segment-0")
			assertLeftOf(barsContainer, findDescendant(mounted.host, "YAxisContainer"), "y-axis right of the bars")
			assertNear(rect(segment).bottom, rect(barsContainer).bottom, 1, "bar grows from the bottom")
		end)
	end
	function BarChartRightToLeft:mirrorOffReverts()
		withMounted(400, 300, withDirection("rtl", chart(false)), function(mounted)
			local barsContainer = settle(mounted.host)
			assertOrderedLeftToRight(groups(barsContainer), "mirror off")
			assertLeftOf(findDescendant(mounted.host, "YAxisContainer"), barsContainer, "mirror off axis")
		end)
		withMounted(400, 300, withDirection("rtl", withDirection("ltr", chart())), function(mounted)
			assertOrderedLeftToRight(groups(settle(mounted.host)), "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the chart is identical")
	local _descriptor = Test(BarChartRightToLeft, "ltrUnchanged", {
		value = BarChartRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		BarChartRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(BarChartRightToLeft, "ltrUnchanged", {
		value = BarChartRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		BarChartRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(BarChartRightToLeft, "ltrUnchanged", {
		value = BarChartRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		BarChartRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the first category is the rightmost bar and each x-axis label stays under its bar")
	local _descriptor_3 = Test(BarChartRightToLeft, "categoriesFromRight", {
		value = BarChartRightToLeft.categoriesFromRight,
	})
	if _descriptor_3 then
		BarChartRightToLeft.categoriesFromRight = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(BarChartRightToLeft, "categoriesFromRight", {
		value = BarChartRightToLeft.categoriesFromRight,
	})
	if _descriptor_4 then
		BarChartRightToLeft.categoriesFromRight = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(BarChartRightToLeft, "categoriesFromRight", {
		value = BarChartRightToLeft.categoriesFromRight,
	})
	if _descriptor_5 then
		BarChartRightToLeft.categoriesFromRight = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl the y-axis moves to the right of the plot and bars still grow upwards")
	local _descriptor_6 = Test(BarChartRightToLeft, "axisOnRight", {
		value = BarChartRightToLeft.axisOnRight,
	})
	if _descriptor_6 then
		BarChartRightToLeft.axisOnRight = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(BarChartRightToLeft, "axisOnRight", {
		value = BarChartRightToLeft.axisOnRight,
	})
	if _descriptor_7 then
		BarChartRightToLeft.axisOnRight = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(BarChartRightToLeft, "axisOnRight", {
		value = BarChartRightToLeft.axisOnRight,
	})
	if _descriptor_8 then
		BarChartRightToLeft.axisOnRight = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("With mirror off, or under a nested ltr provider, categories run left to right with the axis on the left")
	local _descriptor_9 = Test(BarChartRightToLeft, "mirrorOffReverts", {
		value = BarChartRightToLeft.mirrorOffReverts,
	})
	if _descriptor_9 then
		BarChartRightToLeft.mirrorOffReverts = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(BarChartRightToLeft, "mirrorOffReverts", {
		value = BarChartRightToLeft.mirrorOffReverts,
	})
	if _descriptor_10 then
		BarChartRightToLeft.mirrorOffReverts = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(BarChartRightToLeft, "mirrorOffReverts", {
		value = BarChartRightToLeft.mirrorOffReverts,
	})
	if _descriptor_11 then
		BarChartRightToLeft.mirrorOffReverts = _descriptor_11.value
	end
	BarChartRightToLeft = Tag("Studio")(BarChartRightToLeft) or BarChartRightToLeft
end
return BarChartRightToLeft
