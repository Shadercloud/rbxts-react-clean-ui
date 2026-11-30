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
local Pie = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Chart", "Pie").Pie
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local assertContained = _layout.assertContained
local assertNonZeroSize = _layout.assertNonZeroSize
local findDescendant = _layout.findDescendant
local settleFrames = _layout.settleFrames
local waitForGuiObject = _layout.waitForGuiObject
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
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
local function getWedges(hitArea)
	local wedges = {}
	for _, child in hitArea:GetChildren() do
		if child:IsA("Frame") and child.Name == "SegmentWedge" then
			table.insert(wedges, child)
		end
	end
	return wedges
end
local function waitForHitArea(host)
	return waitForGuiObject(host, "HitArea")
end
local function waitForWedges(host, count)
	local hitArea = waitForHitArea(host)
	waitForLayout(function()
		return if #getWedges(hitArea) == count then true else nil
	end, `Timed out waiting for {count} SegmentWedge frames`)
	return hitArea
end
local function labelCount(pie)
	local count = 0
	for _, descendant in pie:GetDescendants() do
		if string.sub(descendant.Name, 1, 9) == "PieLabel-" then
			count += 1
		end
	end
	return count
end
local function hiddenPie(variant)
	if variant == "lowercase" then
		return React.createElement(Pie, {
			values = VALUES,
			["label-hidden"] = true,
		})
	end
	return React.createElement(Pie, {
		values = VALUES,
		["Label-hidden"] = true,
	})
end
local function emptyValues(variant)
	return if variant == "empty" then {} else { {
		value = 0,
		label = "Zero",
	}, {
		value = 0,
		label = "Nil",
	} }
end
local PieMountValidation
do
	PieMountValidation = setmetatable({}, {
		__tostring = function()
			return "PieMountValidation"
		end,
	})
	PieMountValidation.__index = PieMountValidation
	function PieMountValidation.new(...)
		local self = setmetatable({}, PieMountValidation)
		return self:constructor(...) or self
	end
	function PieMountValidation:constructor()
	end
	function PieMountValidation:slicePerDataPoint()
		withMounted(300, 300, React.createElement(Pie, {
			values = VALUES,
		}), function(mounted)
			local pie = waitForGuiObject(mounted.host, "Pie")
			assertNonZeroSize(pie, "mounted pie")
			local wedges = getWedges(waitForHitArea(pie))
			Assert:equal(#wedges, #VALUES, `Expected one SegmentWedge per value, got {#wedges} for {#VALUES} values`)
			for _, wedge in wedges do
				findDescendant(wedge, "SegmentFill")
			end
		end)
	end
	function PieMountValidation:rootIsFrame()
		withMounted(300, 300, React.createElement(Pie, {
			values = VALUES,
		}), function(mounted)
			local pie = waitForGuiObject(mounted.host, "Pie")
			Assert:equal(pie.ClassName, "Frame", `Expected the Pie root to be a Frame, got {pie.ClassName}`)
		end)
	end
	function PieMountValidation:slicesContained()
		withMounted(300, 300, React.createElement(Pie, {
			values = VALUES,
		}), function(mounted)
			local pie = waitForGuiObject(mounted.host, "Pie")
			local hitArea = waitForHitArea(pie)
			assertContained(hitArea, pie, "hit area")
			local wedges = getWedges(hitArea)
			for index = 0, #wedges - 1 do
				assertContained(wedges[index + 1], hitArea, `wedge {index}`)
			end
		end)
	end
	function PieMountValidation:labelPerValue()
		withMounted(300, 300, React.createElement(Pie, {
			values = VALUES,
		}), function(mounted)
			local pie = waitForGuiObject(mounted.host, "Pie")
			for index = 0, #VALUES - 1 do
				local label = waitForGuiObject(pie, `PieLabel-{index}`)
				local text = findDescendant(label, "PieLabelText")
				Assert:equal(text.Text, VALUES[index + 1].label, `Expected PieLabel-{index} to show "{VALUES[index + 1].label}"`)
				assertContained(label, pie, `pie label {index}`)
			end
		end)
	end
	function PieMountValidation:labelsHidden(variant)
		withMounted(300, 300, hiddenPie(variant), function(mounted)
			local pie = waitForGuiObject(mounted.host, "Pie")
			waitForWedges(pie, #VALUES)
			settleFrames(2)
			Assert:equal(labelCount(pie), 0, `{variant}: expected no PieLabel-N frames`)
		end)
	end
	function PieMountValidation:lowercaseWins()
		withMounted(300, 300, React.createElement(Pie, {
			values = VALUES,
			["label-hidden"] = false,
			["Label-hidden"] = true,
		}), function(mounted)
			local pie = waitForGuiObject(mounted.host, "Pie")
			for index = 0, #VALUES - 1 do
				waitForGuiObject(pie, `PieLabel-{index}`)
			end
		end)
	end
	function PieMountValidation:zeroTotalEmpty(variant)
		withMounted(300, 300, React.createElement(Pie, {
			values = emptyValues(variant),
		}), function(mounted)
			local pie = waitForGuiObject(mounted.host, "Pie")
			local hitArea = waitForHitArea(pie)
			settleFrames(2)
			Assert:equal(#getWedges(hitArea), 0, `{variant}: expected no SegmentWedge`)
			Assert:equal(labelCount(pie), 0, `{variant}: expected no PieLabel-N`)
			Assert:notUndefined(mounted.host:FindFirstChild("Pie", true), `{variant}: expected the Pie to stay mounted`)
		end)
	end
	function PieMountValidation:exportedTypes()
		local label = {
			text = "Typed",
		}
		local values = { {
			value = 1,
			label = label,
		} }
		local props = {
			values = values,
		}
		local _attributes = table.clone(props)
		setmetatable(_attributes, nil)
		withMounted(300, 300, React.createElement(Pie, _attributes), function(mounted)
			local pieLabel = waitForGuiObject(mounted.host, "PieLabel-0")
			Assert:equal(findDescendant(pieLabel, "PieLabelText").Text, "Typed")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("Mounts a Pie root with a non-zero size and exactly one SegmentWedge (with a SegmentFill) per value")
	local _descriptor = Test(PieMountValidation, "slicePerDataPoint", {
		value = PieMountValidation.slicePerDataPoint,
	})
	if _descriptor then
		PieMountValidation.slicePerDataPoint = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(PieMountValidation, "slicePerDataPoint", {
		value = PieMountValidation.slicePerDataPoint,
	})
	if _descriptor_1 then
		PieMountValidation.slicePerDataPoint = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(PieMountValidation, "slicePerDataPoint", {
		value = PieMountValidation.slicePerDataPoint,
	})
	if _descriptor_2 then
		PieMountValidation.slicePerDataPoint = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("The Pie root renders as a plain Frame rather than an off-screen CanvasGroup")
	local _descriptor_3 = Test(PieMountValidation, "rootIsFrame", {
		value = PieMountValidation.rootIsFrame,
	})
	if _descriptor_3 then
		PieMountValidation.rootIsFrame = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(PieMountValidation, "rootIsFrame", {
		value = PieMountValidation.rootIsFrame,
	})
	if _descriptor_4 then
		PieMountValidation.rootIsFrame = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(PieMountValidation, "rootIsFrame", {
		value = PieMountValidation.rootIsFrame,
	})
	if _descriptor_5 then
		PieMountValidation.rootIsFrame = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("The HitArea stays inside the Pie root and every SegmentWedge stays inside the HitArea")
	local _descriptor_6 = Test(PieMountValidation, "slicesContained", {
		value = PieMountValidation.slicesContained,
	})
	if _descriptor_6 then
		PieMountValidation.slicesContained = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(PieMountValidation, "slicesContained", {
		value = PieMountValidation.slicesContained,
	})
	if _descriptor_7 then
		PieMountValidation.slicesContained = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(PieMountValidation, "slicesContained", {
		value = PieMountValidation.slicesContained,
	})
	if _descriptor_8 then
		PieMountValidation.slicesContained = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("String labels render one PieLabel-N frame per value, each with text and inside the Pie root")
	local _descriptor_9 = Test(PieMountValidation, "labelPerValue", {
		value = PieMountValidation.labelPerValue,
	})
	if _descriptor_9 then
		PieMountValidation.labelPerValue = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(PieMountValidation, "labelPerValue", {
		value = PieMountValidation.labelPerValue,
	})
	if _descriptor_10 then
		PieMountValidation.labelPerValue = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(PieMountValidation, "labelPerValue", {
		value = PieMountValidation.labelPerValue,
	})
	if _descriptor_11 then
		PieMountValidation.labelPerValue = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = Each({ { "lowercase" }, { "legacy" } })
	local _decorator_10 = DisplayName("label-hidden, and the deprecated Label-hidden, render the slices with no PieLabel frames")
	local _descriptor_12 = Test(PieMountValidation, "labelsHidden", {
		value = PieMountValidation.labelsHidden,
	})
	if _descriptor_12 then
		PieMountValidation.labelsHidden = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_10(PieMountValidation, "labelsHidden", {
		value = PieMountValidation.labelsHidden,
	})
	if _descriptor_13 then
		PieMountValidation.labelsHidden = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_9(PieMountValidation, "labelsHidden", {
		value = PieMountValidation.labelsHidden,
	})
	if _descriptor_14 then
		PieMountValidation.labelsHidden = _descriptor_14.value
	end
	local _descriptor_15 = _decorator_8(PieMountValidation, "labelsHidden", {
		value = PieMountValidation.labelsHidden,
	})
	if _descriptor_15 then
		PieMountValidation.labelsHidden = _descriptor_15.value
	end
	local _decorator_11 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_12 = DisplayName("label-hidden={false} wins over Label-hidden, so every label is shown")
	local _descriptor_16 = Test(PieMountValidation, "lowercaseWins", {
		value = PieMountValidation.lowercaseWins,
	})
	if _descriptor_16 then
		PieMountValidation.lowercaseWins = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_12(PieMountValidation, "lowercaseWins", {
		value = PieMountValidation.lowercaseWins,
	})
	if _descriptor_17 then
		PieMountValidation.lowercaseWins = _descriptor_17.value
	end
	local _descriptor_18 = _decorator_11(PieMountValidation, "lowercaseWins", {
		value = PieMountValidation.lowercaseWins,
	})
	if _descriptor_18 then
		PieMountValidation.lowercaseWins = _descriptor_18.value
	end
	local _decorator_13 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_14 = Each({ { "empty" }, { "zero" } })
	local _decorator_15 = DisplayName("Empty or all-zero values mount an empty Pie with no slices or labels and no error")
	local _descriptor_19 = Test(PieMountValidation, "zeroTotalEmpty", {
		value = PieMountValidation.zeroTotalEmpty,
	})
	if _descriptor_19 then
		PieMountValidation.zeroTotalEmpty = _descriptor_19.value
	end
	local _descriptor_20 = _decorator_15(PieMountValidation, "zeroTotalEmpty", {
		value = PieMountValidation.zeroTotalEmpty,
	})
	if _descriptor_20 then
		PieMountValidation.zeroTotalEmpty = _descriptor_20.value
	end
	local _descriptor_21 = _decorator_14(PieMountValidation, "zeroTotalEmpty", {
		value = PieMountValidation.zeroTotalEmpty,
	})
	if _descriptor_21 then
		PieMountValidation.zeroTotalEmpty = _descriptor_21.value
	end
	local _descriptor_22 = _decorator_13(PieMountValidation, "zeroTotalEmpty", {
		value = PieMountValidation.zeroTotalEmpty,
	})
	if _descriptor_22 then
		PieMountValidation.zeroTotalEmpty = _descriptor_22.value
	end
	local _decorator_16 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_17 = DisplayName("Props typed with the exported PieProps, PieValue and PieLabel render a labelled slice")
	local _descriptor_23 = Test(PieMountValidation, "exportedTypes", {
		value = PieMountValidation.exportedTypes,
	})
	if _descriptor_23 then
		PieMountValidation.exportedTypes = _descriptor_23.value
	end
	local _descriptor_24 = _decorator_17(PieMountValidation, "exportedTypes", {
		value = PieMountValidation.exportedTypes,
	})
	if _descriptor_24 then
		PieMountValidation.exportedTypes = _descriptor_24.value
	end
	local _descriptor_25 = _decorator_16(PieMountValidation, "exportedTypes", {
		value = PieMountValidation.exportedTypes,
	})
	if _descriptor_25 then
		PieMountValidation.exportedTypes = _descriptor_25.value
	end
	PieMountValidation = Tag("Studio")(PieMountValidation) or PieMountValidation
end
return PieMountValidation
