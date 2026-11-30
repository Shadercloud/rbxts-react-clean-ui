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
local Select = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Select").Select
local Modal = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Interaction", "Modal").Modal
local Tooltip = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Interaction", "Tooltip").Tooltip
local Table = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Table").Table
local Text = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Typography", "Text").Text
local ModalProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "modal.provider").ModalProvider
local OverlayProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "overlay.provider").OverlayProvider
local RegistryProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "registry.provider").RegistryProvider
local activateButton = TS.import(script, script.Parent.Parent.Parent, "Helpers", "fiber").activateButton
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local waitForGuiObject = _layout.waitForGuiObject
local withMounted = _layout.withMounted
local HOST_WIDTH = 800
local HOST_HEIGHT = 600
local LONG_SENTENCE = "This is a long sentence that would happily wrap onto several lines if it were allowed to"
local function overlayApp(cellContent)
	return React.createElement(RegistryProvider, nil, React.createElement(OverlayProvider, nil, React.createElement(ModalProvider, nil, React.createElement(Table, nil, React.createElement(Table.Body, nil, React.createElement(Table.Row, nil, React.createElement(Table.Cell, nil, React.createElement(Text, {
		name = "CellText",
		text = "Cell",
	}), cellContent)))))))
end
local TableOverlayTextWrap
do
	TableOverlayTextWrap = setmetatable({}, {
		__tostring = function()
			return "TableOverlayTextWrap"
		end,
	})
	TableOverlayTextWrap.__index = TableOverlayTextWrap
	function TableOverlayTextWrap.new(...)
		local self = setmetatable({}, TableOverlayTextWrap)
		return self:constructor(...) or self
	end
	function TableOverlayTextWrap:constructor()
	end
	function TableOverlayTextWrap:modalResetsWrap()
		withMounted(HOST_WIDTH, HOST_HEIGHT, overlayApp(React.createElement(Modal, {
			open = true,
		}, React.createElement(Text, {
			name = "ModalText",
			text = LONG_SENTENCE,
		}))), function(mounted)
			Assert["false"](Assert, waitForGuiObject(mounted.host, "CellText").TextWrapped, "Expected the control Text in the cell to be unwrapped")
			Assert["true"](Assert, waitForGuiObject(mounted.host, "ModalText").TextWrapped, "Expected Text in a Modal portalled from a cell to wrap by default")
		end)
	end
	function TableOverlayTextWrap:tooltipResetsWrap()
		withMounted(HOST_WIDTH, HOST_HEIGHT, overlayApp(React.createElement(Tooltip, {
			open = true,
			content = LONG_SENTENCE,
		}, React.createElement("frame", {
			key = "Trigger",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(100, 40),
		}))), function(mounted)
			Assert["true"](Assert, waitForGuiObject(mounted.host, "TooltipText").TextWrapped, "Expected the Tooltip text portalled from a cell to wrap by default")
		end)
	end
	function TableOverlayTextWrap:tooltipCustomWraps()
		withMounted(HOST_WIDTH, HOST_HEIGHT, overlayApp(React.createElement(Tooltip, {
			open = true,
			content = React.createElement(Text, {
				name = "TipText",
				text = LONG_SENTENCE,
			}),
		}, React.createElement("frame", {
			key = "Trigger",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(100, 40),
		}))), function(mounted)
			Assert["true"](Assert, waitForGuiObject(mounted.host, "TipText").TextWrapped, "Expected custom Text inside a Tooltip portalled from a cell to wrap by default")
		end)
	end
	function TableOverlayTextWrap:selectResetsWrap()
		withMounted(HOST_WIDTH, HOST_HEIGHT, overlayApp(React.createElement(Select, nil, React.createElement(Select.Option, {
			key = "Long",
			value = "long",
		}, React.createElement(Text, {
			name = "OptionChildText",
			text = LONG_SENTENCE,
		})))), function(mounted)
			local selectRoot = waitForGuiObject(mounted.host, "Select")
			waitForGuiObject(mounted.host, "OverlayProvider")
			activateButton(mounted, waitForGuiObject(selectRoot, "SelectButton"))
			local dropdown = waitForGuiObject(mounted.host, "SelectDropdown")
			Assert["true"](Assert, waitForGuiObject(dropdown, "OptionChildText").TextWrapped, "Expected option Text in a Select dropdown portalled from a cell to wrap by default")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("A Modal opened from inside a cell renders its Text with wrapping back on")
	local _descriptor = Test(TableOverlayTextWrap, "modalResetsWrap", {
		value = TableOverlayTextWrap.modalResetsWrap,
	})
	if _descriptor then
		TableOverlayTextWrap.modalResetsWrap = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(TableOverlayTextWrap, "modalResetsWrap", {
		value = TableOverlayTextWrap.modalResetsWrap,
	})
	if _descriptor_1 then
		TableOverlayTextWrap.modalResetsWrap = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(TableOverlayTextWrap, "modalResetsWrap", {
		value = TableOverlayTextWrap.modalResetsWrap,
	})
	if _descriptor_2 then
		TableOverlayTextWrap.modalResetsWrap = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("An open Tooltip on a cell's child shows its string content wrapped")
	local _descriptor_3 = Test(TableOverlayTextWrap, "tooltipResetsWrap", {
		value = TableOverlayTextWrap.tooltipResetsWrap,
	})
	if _descriptor_3 then
		TableOverlayTextWrap.tooltipResetsWrap = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(TableOverlayTextWrap, "tooltipResetsWrap", {
		value = TableOverlayTextWrap.tooltipResetsWrap,
	})
	if _descriptor_4 then
		TableOverlayTextWrap.tooltipResetsWrap = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(TableOverlayTextWrap, "tooltipResetsWrap", {
		value = TableOverlayTextWrap.tooltipResetsWrap,
	})
	if _descriptor_5 then
		TableOverlayTextWrap.tooltipResetsWrap = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Custom Tooltip content rendered from a cell gets the wrapping default back")
	local _descriptor_6 = Test(TableOverlayTextWrap, "tooltipCustomWraps", {
		value = TableOverlayTextWrap.tooltipCustomWraps,
	})
	if _descriptor_6 then
		TableOverlayTextWrap.tooltipCustomWraps = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(TableOverlayTextWrap, "tooltipCustomWraps", {
		value = TableOverlayTextWrap.tooltipCustomWraps,
	})
	if _descriptor_7 then
		TableOverlayTextWrap.tooltipCustomWraps = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(TableOverlayTextWrap, "tooltipCustomWraps", {
		value = TableOverlayTextWrap.tooltipCustomWraps,
	})
	if _descriptor_8 then
		TableOverlayTextWrap.tooltipCustomWraps = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("A Select dropdown opened from a cell renders custom option Text wrapped")
	local _descriptor_9 = Test(TableOverlayTextWrap, "selectResetsWrap", {
		value = TableOverlayTextWrap.selectResetsWrap,
	})
	if _descriptor_9 then
		TableOverlayTextWrap.selectResetsWrap = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(TableOverlayTextWrap, "selectResetsWrap", {
		value = TableOverlayTextWrap.selectResetsWrap,
	})
	if _descriptor_10 then
		TableOverlayTextWrap.selectResetsWrap = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(TableOverlayTextWrap, "selectResetsWrap", {
		value = TableOverlayTextWrap.selectResetsWrap,
	})
	if _descriptor_11 then
		TableOverlayTextWrap.selectResetsWrap = _descriptor_11.value
	end
	TableOverlayTextWrap = Tag("Studio")(TableOverlayTextWrap) or TableOverlayTextWrap
end
return TableOverlayTextWrap
