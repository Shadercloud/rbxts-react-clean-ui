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
local Table = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Table").Table
local Text = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Typography", "Text").Text
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local assertAllDescendantsContained = _layout.assertAllDescendantsContained
local assertContained = _layout.assertContained
local assertSizeApprox = _layout.assertSizeApprox
local assertStackedVertically = _layout.assertStackedVertically
local findDescendant = _layout.findDescendant
local waitForGuiObject = _layout.waitForGuiObject
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
local COLUMN_COUNT = 3
local BODY_ROW_COUNT = 2
local LONG_SENTENCE = "This is a long sentence that would happily wrap onto several lines if it were allowed to"
local function wrapValue(flag)
	return if flag == "unset" then nil else flag == "true"
end
local function cellTextTable(cellText, headText)
	return React.createElement(Table, nil, React.createElement(Table.Header, nil, React.createElement(Table.Row, nil, React.createElement(Table.Head, nil, headText or React.createElement(Text, {
		name = "HeadText",
		text = "Head",
	})))), React.createElement(Table.Body, nil, React.createElement(Table.Row, nil, React.createElement(Table.Cell, nil, cellText))))
end
local function waitForLabel(host, name)
	return waitForGuiObject(host, name)
end
local function assertSingleLine(label, context)
	local bounds = waitForLayout(function()
		return if label.TextBounds.Y > 0 and label.TextBounds.Y == label.TextBounds.Y then label.TextBounds else nil
	end, `{context}: timed out waiting for {label:GetFullName()} to measure its text`)
	Assert["true"](Assert, bounds.Y < label.TextSize * 1.5, `{context}: expected a single line, got TextBounds.Y={bounds.Y} at TextSize={label.TextSize}`)
end
local function tableFixture(width)
	return React.createElement(Table, {
		width = width,
	}, React.createElement(Table.Header, nil, React.createElement(Table.Row, nil, React.createElement(Table.Head, {
		text = "Name",
	}), React.createElement(Table.Head, {
		text = "Role",
	}), React.createElement(Table.Head, {
		text = "Score",
	}))), React.createElement(Table.Body, nil, React.createElement(Table.Row, nil, React.createElement(Table.Cell, {
		text = "Alice",
	}), React.createElement(Table.Cell, {
		text = "Engineer",
	}), React.createElement(Table.Cell, {
		text = "92",
	})), React.createElement(Table.Row, nil, React.createElement(Table.Cell, {
		text = "Bob",
	}), React.createElement(Table.Cell, {
		text = "Designer",
	}), React.createElement(Table.Cell, {
		text = "88",
	}))))
end
local function getCells(root)
	local cells = {}
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("GuiObject") and (descendant.Name == "TableHead" or descendant.Name == "TableCell") then
			table.insert(cells, descendant)
		end
	end
	return cells
end
local function waitForColumnsMeasured(host)
	local tableRoot = waitForGuiObject(host, "Table")
	waitForLayout(function()
		local cells = getCells(tableRoot)
		local expected = COLUMN_COUNT * (BODY_ROW_COUNT + 1)
		if #cells ~= expected then
			return nil
		end
		-- ▼ ReadonlyArray.every ▼
		local _result = true
		local _callback = function(cell)
			return cell.AbsoluteSize.X > 0 and cell.AbsoluteSize.Y > 0
		end
		for _k, _v in cells do
			if not _callback(_v, _k - 1, cells) then
				_result = false
				break
			end
		end
		-- ▲ ReadonlyArray.every ▲
		return if _result then true else nil
	end, "Timed out waiting for every tableRoot cell to be measured with a non-zero size")
	task.wait()
	task.wait()
	return tableRoot
end
local function getRows(section)
	local rows = {}
	for _, child in section:GetChildren() do
		if child:IsA("GuiObject") and child.Name == "TableRow" then
			table.insert(rows, child)
		end
	end
	return rows
end
local function firstCellText(row)
	local label = row:FindFirstChildWhichIsA("TextLabel", true)
	Assert:notUndefined(label, `Expected a TextLabel inside {row:GetFullName()}`)
	return label.Text
end
local TableMountValidation
do
	TableMountValidation = setmetatable({}, {
		__tostring = function()
			return "TableMountValidation"
		end,
	})
	TableMountValidation.__index = TableMountValidation
	function TableMountValidation.new(...)
		local self = setmetatable({}, TableMountValidation)
		return self:constructor(...) or self
	end
	function TableMountValidation:constructor()
	end
	function TableMountValidation:headerThenRowsInOrder()
		withMounted(500, 300, tableFixture(), function(mounted)
			local tableRoot = waitForColumnsMeasured(mounted.host)
			local header = findDescendant(tableRoot, "TableHeader")
			local body = findDescendant(tableRoot, "TableBody")
			local bodyRows = getRows(body)
			Assert:equal(#bodyRows, BODY_ROW_COUNT, "Expected two body rows")
			Assert:equal(firstCellText(bodyRows[1]), "Alice")
			Assert:equal(firstCellText(bodyRows[2]), "Bob")
			local _array = { header }
			local _length = #_array
			table.move(bodyRows, 1, #bodyRows, _length + 1, _array)
			assertStackedVertically(_array, "header then body rows")
		end)
	end
	function TableMountValidation:columnCountMatchesData()
		withMounted(500, 300, tableFixture(), function(mounted)
			local tableRoot = waitForColumnsMeasured(mounted.host)
			local header = findDescendant(tableRoot, "TableHeader")
			local body = findDescendant(tableRoot, "TableBody")
			local headerRows = getRows(header)
			Assert:equal(#headerRows, 1, "Expected a single header row")
			Assert:equal(#getCells(headerRows[1]), COLUMN_COUNT, "Expected one TableHead per column")
			for _, row in getRows(body) do
				Assert:equal(#getCells(row), COLUMN_COUNT, `Expected {COLUMN_COUNT} cells in {row:GetFullName()}`)
			end
		end)
	end
	function TableMountValidation:cellsContained()
		withMounted(500, 300, tableFixture(), function(mounted)
			local tableRoot = waitForColumnsMeasured(mounted.host)
			assertContained(tableRoot, mounted.host, "tableRoot vs host")
			assertAllDescendantsContained(tableRoot, "auto-width tableRoot")
		end)
	end
	function TableMountValidation:explicitWidth()
		withMounted(500, 300, tableFixture(300), function(mounted)
			local tableRoot = waitForColumnsMeasured(mounted.host)
			assertSizeApprox(tableRoot, 300, nil, 1, "explicit width tableRoot")
			assertAllDescendantsContained(tableRoot, "explicit width tableRoot")
		end)
	end
	function TableMountValidation:cellTextUnwrapped()
		withMounted(300, 300, cellTextTable(React.createElement(Text, {
			name = "CellText",
			text = LONG_SENTENCE,
		})), function(mounted)
			local label = waitForLabel(mounted.host, "CellText")
			Assert["false"](Assert, label.TextWrapped, "Expected Text inside Table.Cell to default to TextWrapped=false")
			assertSingleLine(label, "cell text")
		end)
	end
	function TableMountValidation:headTextUnwrapped()
		withMounted(300, 300, cellTextTable(React.createElement(Text, {
			name = "CellText",
			text = "Cell",
		}), React.createElement(Text, {
			name = "HeadText",
			text = LONG_SENTENCE,
		})), function(mounted)
			local label = waitForLabel(mounted.host, "HeadText")
			Assert["false"](Assert, label.TextWrapped, "Expected Text inside Table.Head to default to TextWrapped=false")
			assertSingleLine(label, "head text")
		end)
	end
	function TableMountValidation:nestedCellUnwrapped()
		withMounted(300, 300, cellTextTable(React.createElement("frame", {
			key = "Wrapper",
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.XY,
		}, React.createElement(Text, {
			name = "CellText",
			text = LONG_SENTENCE,
		}))), function(mounted)
			local label = waitForLabel(mounted.host, "CellText")
			Assert["false"](Assert, label.TextWrapped, "Expected Text nested inside a cell's frame to default to TextWrapped=false")
		end)
	end
	function TableMountValidation:cellOverrides(textWrap, textWrapped, expected)
		withMounted(300, 300, cellTextTable(React.createElement(Text, {
			name = "CellText",
			text = LONG_SENTENCE,
			TextWrap = wrapValue(textWrap),
			TextWrapped = wrapValue(textWrapped),
		})), function(mounted)
			local label = waitForLabel(mounted.host, "CellText")
			Assert:equal(label.TextWrapped, expected, `TextWrap={textWrap} TextWrapped={textWrapped}: unexpected TextWrapped on the cell's label`)
		end)
	end
	function TableMountValidation:stringCellUnwrapped()
		withMounted(300, 300, React.createElement(Table, nil, React.createElement(Table.Header, nil, React.createElement(Table.Row, nil, React.createElement(Table.Head, {
			text = LONG_SENTENCE,
		}))), React.createElement(Table.Body, nil, React.createElement(Table.Row, nil, React.createElement(Table.Cell, {
			text = LONG_SENTENCE,
		})))), function(mounted)
			local tableRoot = waitForGuiObject(mounted.host, "Table")
			local head = waitForGuiObject(tableRoot, "TableHead")
			local cell = waitForGuiObject(tableRoot, "TableCell")
			for _, _binding_1 in { { "head", head }, { "cell", cell } } do
				local label = _binding_1[1]
				local owner = _binding_1[2]
				local text = waitForLabel(owner, "Text")
				Assert["false"](Assert, text.TextWrapped, `Expected the {label}'s string content to stay unwrapped`)
				assertSingleLine(text, `{label} string content`)
			end
		end)
	end
	function TableMountValidation:outsideCellWraps()
		withMounted(300, 300, React.createElement(Table, nil, React.createElement(Table.Body, nil, React.createElement(Text, {
			name = "BodyText",
			text = LONG_SENTENCE,
		}), React.createElement(Table.Row, nil, React.createElement(Text, {
			name = "RowText",
			text = "Row",
		}), React.createElement(Table.Cell, nil, React.createElement(Text, {
			name = "CellText",
			text = "Cell",
		}))))), function(mounted)
			Assert["true"](Assert, waitForLabel(mounted.host, "BodyText").TextWrapped, "Expected a body-level Text to keep wrapping")
			Assert["true"](Assert, waitForLabel(mounted.host, "RowText").TextWrapped, "Expected a row-level Text outside a cell to keep wrapping")
			Assert["false"](Assert, waitForLabel(mounted.host, "CellText").TextWrapped, "Expected the control Text inside the cell to be unwrapped")
		end)
	end
	function TableMountValidation:siblingTextWraps()
		withMounted(300, 300, React.createElement("frame", {
			key = "Stack",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		}, React.createElement("uilistlayout", {
			key = "Layout",
		}), cellTextTable(React.createElement(Text, {
			name = "CellText",
			text = "Cell",
		})), React.createElement(Text, {
			name = "OutsideText",
			text = LONG_SENTENCE,
		})), function(mounted)
			Assert["false"](Assert, waitForLabel(mounted.host, "CellText").TextWrapped, "Expected the control Text inside the cell to be unwrapped")
			Assert["true"](Assert, waitForLabel(mounted.host, "OutsideText").TextWrapped, "Expected Text outside the Table to keep wrapping")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("The header row sits above the body rows, which follow in declaration order")
	local _descriptor = Test(TableMountValidation, "headerThenRowsInOrder", {
		value = TableMountValidation.headerThenRowsInOrder,
	})
	if _descriptor then
		TableMountValidation.headerThenRowsInOrder = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(TableMountValidation, "headerThenRowsInOrder", {
		value = TableMountValidation.headerThenRowsInOrder,
	})
	if _descriptor_1 then
		TableMountValidation.headerThenRowsInOrder = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(TableMountValidation, "headerThenRowsInOrder", {
		value = TableMountValidation.headerThenRowsInOrder,
	})
	if _descriptor_2 then
		TableMountValidation.headerThenRowsInOrder = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Every row renders exactly one cell per column of the data")
	local _descriptor_3 = Test(TableMountValidation, "columnCountMatchesData", {
		value = TableMountValidation.columnCountMatchesData,
	})
	if _descriptor_3 then
		TableMountValidation.columnCountMatchesData = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(TableMountValidation, "columnCountMatchesData", {
		value = TableMountValidation.columnCountMatchesData,
	})
	if _descriptor_4 then
		TableMountValidation.columnCountMatchesData = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(TableMountValidation, "columnCountMatchesData", {
		value = TableMountValidation.columnCountMatchesData,
	})
	if _descriptor_5 then
		TableMountValidation.columnCountMatchesData = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("With no width the tableRoot hugs its columns and every visible descendant stays inside it")
	local _descriptor_6 = Test(TableMountValidation, "cellsContained", {
		value = TableMountValidation.cellsContained,
	})
	if _descriptor_6 then
		TableMountValidation.cellsContained = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(TableMountValidation, "cellsContained", {
		value = TableMountValidation.cellsContained,
	})
	if _descriptor_7 then
		TableMountValidation.cellsContained = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(TableMountValidation, "cellsContained", {
		value = TableMountValidation.cellsContained,
	})
	if _descriptor_8 then
		TableMountValidation.cellsContained = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("An explicit width pins the tableRoot to that pixel width while cells stay inside it")
	local _descriptor_9 = Test(TableMountValidation, "explicitWidth", {
		value = TableMountValidation.explicitWidth,
	})
	if _descriptor_9 then
		TableMountValidation.explicitWidth = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(TableMountValidation, "explicitWidth", {
		value = TableMountValidation.explicitWidth,
	})
	if _descriptor_10 then
		TableMountValidation.explicitWidth = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(TableMountValidation, "explicitWidth", {
		value = TableMountValidation.explicitWidth,
	})
	if _descriptor_11 then
		TableMountValidation.explicitWidth = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("A custom Text child of a body cell renders with TextWrapped off and stays on one line")
	local _descriptor_12 = Test(TableMountValidation, "cellTextUnwrapped", {
		value = TableMountValidation.cellTextUnwrapped,
	})
	if _descriptor_12 then
		TableMountValidation.cellTextUnwrapped = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(TableMountValidation, "cellTextUnwrapped", {
		value = TableMountValidation.cellTextUnwrapped,
	})
	if _descriptor_13 then
		TableMountValidation.cellTextUnwrapped = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(TableMountValidation, "cellTextUnwrapped", {
		value = TableMountValidation.cellTextUnwrapped,
	})
	if _descriptor_14 then
		TableMountValidation.cellTextUnwrapped = _descriptor_14.value
	end
	local _decorator_10 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_11 = DisplayName("A custom Text child of a header cell also defaults to TextWrapped off")
	local _descriptor_15 = Test(TableMountValidation, "headTextUnwrapped", {
		value = TableMountValidation.headTextUnwrapped,
	})
	if _descriptor_15 then
		TableMountValidation.headTextUnwrapped = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_11(TableMountValidation, "headTextUnwrapped", {
		value = TableMountValidation.headTextUnwrapped,
	})
	if _descriptor_16 then
		TableMountValidation.headTextUnwrapped = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_10(TableMountValidation, "headTextUnwrapped", {
		value = TableMountValidation.headTextUnwrapped,
	})
	if _descriptor_17 then
		TableMountValidation.headTextUnwrapped = _descriptor_17.value
	end
	local _decorator_12 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_13 = DisplayName("Text nested in a frame inside a cell is still cell content and stays unwrapped")
	local _descriptor_18 = Test(TableMountValidation, "nestedCellUnwrapped", {
		value = TableMountValidation.nestedCellUnwrapped,
	})
	if _descriptor_18 then
		TableMountValidation.nestedCellUnwrapped = _descriptor_18.value
	end
	local _descriptor_19 = _decorator_13(TableMountValidation, "nestedCellUnwrapped", {
		value = TableMountValidation.nestedCellUnwrapped,
	})
	if _descriptor_19 then
		TableMountValidation.nestedCellUnwrapped = _descriptor_19.value
	end
	local _descriptor_20 = _decorator_12(TableMountValidation, "nestedCellUnwrapped", {
		value = TableMountValidation.nestedCellUnwrapped,
	})
	if _descriptor_20 then
		TableMountValidation.nestedCellUnwrapped = _descriptor_20.value
	end
	local _decorator_14 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_15 = Each({ { "true", "unset", true }, { "unset", "true", true }, { "true", "true", true }, { "false", "unset", false }, { "unset", "false", false }, { "false", "true", false }, { "true", "false", false }, { "false", "false", false } })
	local _decorator_16 = DisplayName("Inside a cell, an explicit false on either wrap prop wins, otherwise an explicit true wraps")
	local _descriptor_21 = Test(TableMountValidation, "cellOverrides", {
		value = TableMountValidation.cellOverrides,
	})
	if _descriptor_21 then
		TableMountValidation.cellOverrides = _descriptor_21.value
	end
	local _descriptor_22 = _decorator_16(TableMountValidation, "cellOverrides", {
		value = TableMountValidation.cellOverrides,
	})
	if _descriptor_22 then
		TableMountValidation.cellOverrides = _descriptor_22.value
	end
	local _descriptor_23 = _decorator_15(TableMountValidation, "cellOverrides", {
		value = TableMountValidation.cellOverrides,
	})
	if _descriptor_23 then
		TableMountValidation.cellOverrides = _descriptor_23.value
	end
	local _descriptor_24 = _decorator_14(TableMountValidation, "cellOverrides", {
		value = TableMountValidation.cellOverrides,
	})
	if _descriptor_24 then
		TableMountValidation.cellOverrides = _descriptor_24.value
	end
	local _decorator_17 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_18 = DisplayName("Plain string cell and head content still renders as an unwrapped single line")
	local _descriptor_25 = Test(TableMountValidation, "stringCellUnwrapped", {
		value = TableMountValidation.stringCellUnwrapped,
	})
	if _descriptor_25 then
		TableMountValidation.stringCellUnwrapped = _descriptor_25.value
	end
	local _descriptor_26 = _decorator_18(TableMountValidation, "stringCellUnwrapped", {
		value = TableMountValidation.stringCellUnwrapped,
	})
	if _descriptor_26 then
		TableMountValidation.stringCellUnwrapped = _descriptor_26.value
	end
	local _descriptor_27 = _decorator_17(TableMountValidation, "stringCellUnwrapped", {
		value = TableMountValidation.stringCellUnwrapped,
	})
	if _descriptor_27 then
		TableMountValidation.stringCellUnwrapped = _descriptor_27.value
	end
	local _decorator_19 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_20 = DisplayName("Text placed in the body or a row but outside any cell keeps wrapping by default")
	local _descriptor_28 = Test(TableMountValidation, "outsideCellWraps", {
		value = TableMountValidation.outsideCellWraps,
	})
	if _descriptor_28 then
		TableMountValidation.outsideCellWraps = _descriptor_28.value
	end
	local _descriptor_29 = _decorator_20(TableMountValidation, "outsideCellWraps", {
		value = TableMountValidation.outsideCellWraps,
	})
	if _descriptor_29 then
		TableMountValidation.outsideCellWraps = _descriptor_29.value
	end
	local _descriptor_30 = _decorator_19(TableMountValidation, "outsideCellWraps", {
		value = TableMountValidation.outsideCellWraps,
	})
	if _descriptor_30 then
		TableMountValidation.outsideCellWraps = _descriptor_30.value
	end
	local _decorator_21 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_22 = DisplayName("A Text rendered beside a Table, outside it, still wraps by default")
	local _descriptor_31 = Test(TableMountValidation, "siblingTextWraps", {
		value = TableMountValidation.siblingTextWraps,
	})
	if _descriptor_31 then
		TableMountValidation.siblingTextWraps = _descriptor_31.value
	end
	local _descriptor_32 = _decorator_22(TableMountValidation, "siblingTextWraps", {
		value = TableMountValidation.siblingTextWraps,
	})
	if _descriptor_32 then
		TableMountValidation.siblingTextWraps = _descriptor_32.value
	end
	local _descriptor_33 = _decorator_21(TableMountValidation, "siblingTextWraps", {
		value = TableMountValidation.siblingTextWraps,
	})
	if _descriptor_33 then
		TableMountValidation.siblingTextWraps = _descriptor_33.value
	end
	TableMountValidation = Tag("Studio")(TableMountValidation) or TableMountValidation
end
return TableMountValidation
