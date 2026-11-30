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
local HStack = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "HStack").HStack
local Container = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Container").Container
local VStack = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "VStack").VStack
local FlexItem = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "FlexItem").FlexItem
local Button = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Button").Button
local Text = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Typography", "Text").Text
local Tabs = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Tabs").Tabs
local Row = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Row").Row
local Column = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Column").Column
local Checkbox = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Checkbox").Checkbox
local Slider = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Input", "Slider").Slider
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local assertAlignedLeft = _layout.assertAlignedLeft
local assertAlignedRight = _layout.assertAlignedRight
local findDescendant = _layout.findDescendant
local settleFrames = _layout.settleFrames
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local assertNear = _direction.assertNear
local assertOrderedLeftToRight = _direction.assertOrderedLeftToRight
local assertOrderedRightToLeft = _direction.assertOrderedRightToLeft
local guiNamed = _direction.guiNamed
local inProviders = _direction.inProviders
local withDirection = _direction.withDirection
local WIDTH = 400
local HEIGHT = 200
local function child(name, order)
	return React.createElement("frame", {
		key = name,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(60, 30),
		LayoutOrder = order,
	})
end
local function stack(mirror, props)
	if props == nil then
		props = {}
	end
	return React.createElement("frame", {
		key = "Stack",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(WIDTH, 100),
	}, React.createElement(HStack, {
		mirror = mirror,
		HorizontalAlignment = props.HorizontalAlignment,
	}, React.createElement("uipadding", {
		key = "StackPadding",
	}), child("First", if props.orders then 1 else nil), child("Second", if props.orders then 2 else nil), React.createElement("textlabel", {
		key = "Third",
		Text = "Third",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(60, 30),
		LayoutOrder = if props.orders then 3 else nil,
	})))
end
local function componentStack()
	return React.createElement("frame", {
		key = "Stack",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(WIDTH, 100),
	}, React.createElement(HStack, nil, React.createElement(Container, {
		name = "First",
		Size = UDim2.fromOffset(60, 30),
	}), React.createElement(Container, {
		name = "Second",
		Size = UDim2.fromOffset(60, 30),
	}), React.createElement(Container, {
		name = "Third",
		Size = UDim2.fromOffset(60, 30),
	})))
end
local function wrapping()
	local _exp = { "A", "B", "C", "D", "E", "F", "G", "H" }
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#_exp)
	local _callback = function(name)
		return React.createElement(Container, {
			name = name,
			Size = UDim2.fromOffset(60, 30),
		})
	end
	for _k, _v in _exp do
		_newValue[_k] = _callback(_v, _k - 1, _exp)
	end
	-- ▲ ReadonlyArray.map ▲
	return React.createElement("frame", {
		key = "Stack",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(WIDTH, 200),
	}, React.createElement(HStack, {
		Wraps = true,
		Padding = UDim.new(0, 0),
	}, _newValue))
end
local function oneComponentPerLine()
	return React.createElement("frame", {
		key = "Area",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(WIDTH, 400),
	}, React.createElement("frame", {
		key = "Narrow",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(120, 200),
	}, React.createElement(HStack, {
		valign = "Center",
	}, React.createElement(FlexItem, {
		name = "TitleItem",
	}, React.createElement(Text, {
		name = "Title",
		text = "A settings window title",
	})), React.createElement(Button, {
		name = "Close",
		icon = "times",
	}))), React.createElement("frame", {
		key = "Buttons",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(200, 0),
		Size = UDim2.fromOffset(120, 200),
	}, React.createElement(HStack, nil, React.createElement(Button, {
		name = "Save",
		text = "Save changes",
		icon = "check",
	}), React.createElement(Button, {
		name = "Cancel",
		text = "Cancel changes",
		icon = "times",
	}), React.createElement(Button, {
		name = "Next",
		text = "Next page please",
		icon = "arrow-right",
	}))))
end
local function sharedParent()
	return React.createElement("frame", {
		key = "Column",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(300, 400),
	}, React.createElement(VStack, nil, React.createElement(HStack, nil, React.createElement(Button, {
		name = "Save",
		text = "Save",
		icon = "check",
	}), React.createElement(Button, {
		name = "Cancel",
		text = "Cancel",
		icon = "times",
	}), React.createElement(Button, {
		name = "Next",
		text = "Next",
		icon = "arrow-right",
	})), React.createElement(Container, {
		name = "Sibling",
		Size = UDim2.fromOffset(60, 20),
	})))
end
local function storyColumn(title, headerWraps)
	if title == nil then
		title = "Settings"
	end
	if headerWraps == nil then
		headerWraps = true
	end
	return React.createElement("frame", {
		key = "Column",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(380, 700),
	}, React.createElement(VStack, nil, React.createElement(HStack, {
		valign = "Center",
		Wraps = headerWraps,
	}, React.createElement(FlexItem, {
		name = "TitleItem",
	}, React.createElement(Text, {
		name = "Title",
		text = title,
	})), React.createElement(Button, {
		name = "Close",
		icon = "times",
	})), React.createElement(Tabs, {
		defaultValue = "general",
	}, React.createElement(Tabs.List, nil, React.createElement(Tabs.Title, {
		value = "general",
		text = "General",
		icon = "cog",
	}), React.createElement(Tabs.Title, {
		value = "data",
		text = "Data",
		icon = "table",
	})), React.createElement(Tabs.Body, nil, React.createElement(Tabs.Content, {
		value = "general",
	}, React.createElement(Text, {
		name = "TabText",
		text = "General settings",
	})))), React.createElement(HStack, {
		valign = "Center",
	}, React.createElement(Button, {
		name = "Save",
		text = "Save",
		icon = "check",
		intent = "success",
	}), React.createElement(Button, {
		name = "Cancel",
		text = "Cancel",
		icon = "times",
	}), React.createElement(Button, {
		name = "Next",
		text = "Next",
		icon = "arrow-right",
		intent = "info",
	})), React.createElement(Row, nil, React.createElement(Column, {
		name = "LeftColumn",
		span = 6,
	}, React.createElement("frame", {
		key = "LeftContent",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 20),
	})), React.createElement(Column, {
		name = "RightColumn",
		span = 6,
	}, React.createElement("frame", {
		key = "RightContent",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 20),
	}))), React.createElement(Checkbox, {
		name = "Notify",
		defaultChecked = true,
	}), React.createElement(Slider, {
		name = "Volume",
		["min-value"] = 0,
		["max-value"] = 100,
		value = 30,
	})))
end
local function columnRects(direction, headerWraps)
	local rects = {}
	withMounted(380, 700, inProviders(storyColumn(nil, headerWraps), direction), function(mounted)
		guiNamed(mounted.host, "Volume")
		settleFrames(12)
		local column = guiNamed(mounted.host, "Column")
		local origin = column.AbsolutePosition
		local seen = {}
		for _, child in column:GetChildren() do
			if not child:IsA("GuiObject") then
				continue
			end
			local _name = child.Name
			local _condition = seen[_name]
			if _condition == nil then
				_condition = 0
			end
			local index = _condition
			local _name_1 = child.Name
			local _arg1 = index + 1
			seen[_name_1] = _arg1
			local position = child.AbsolutePosition - origin
			local _arg0 = `{child.Name}#{index}`
			local _arg1_1 = string.format("%.1f,%.1f %.1fx%.1f", position.X, position.Y, child.AbsoluteSize.X, child.AbsoluteSize.Y)
			rects[_arg0] = _arg1_1
		end
	end)
	return rects
end
local function assertSharedParentMatchesLtr(headerWraps)
	local ltr = columnRects("ltr", headerWraps)
	local rtl = columnRects("rtl", headerWraps)
	local differences = {}
	for name, expected in ltr do
		local actual = rtl[name]
		if actual ~= expected then
			local _condition = actual
			if _condition == nil then
				_condition = "missing"
			end
			local _arg0 = `{name}: ltr {expected}, rtl {_condition}`
			table.insert(differences, _arg0)
		end
	end
	for name, actual in rtl do
		if not (ltr[name] ~= nil) then
			local _arg0 = `{name}: only under rtl at {actual}`
			table.insert(differences, _arg0)
		end
	end
	-- ▼ ReadonlyMap.size ▼
	local _size = 0
	for _ in ltr do
		_size += 1
	end
	-- ▲ ReadonlyMap.size ▲
	local _exp = _size >= 8
	-- ▼ ReadonlyMap.size ▼
	local _size_1 = 0
	for _ in ltr do
		_size_1 += 1
	end
	-- ▲ ReadonlyMap.size ▲
	Assert["true"](Assert, _exp, `expected every child of the shared parent to be measured, got {_size_1}`)
	Assert["true"](Assert, #differences == 0, `shared parent differs under rtl:\n  {table.concat(differences, "\n  ")}`)
end
local function instancesUnder(root)
	local found = {}
	for _, descendant in root:GetDescendants() do
		found[descendant] = true
	end
	return found
end
local function assertSameInstances(before, root, label)
	local after = instancesUnder(root)
	local lost = {}
	for instance in before do
		if not (after[instance] ~= nil) then
			local _name = instance.Name
			table.insert(lost, _name)
		end
	end
	Assert["true"](Assert, #lost == 0, `{label}: instances were recreated ({table.concat(lost, ", ")})`)
	-- ▼ ReadonlySet.size ▼
	local _size = 0
	for _ in after do
		_size += 1
	end
	-- ▲ ReadonlySet.size ▲
	-- ▼ ReadonlySet.size ▼
	local _size_1 = 0
	for _ in before do
		_size_1 += 1
	end
	-- ▲ ReadonlySet.size ▲
	Assert:equal(_size, _size_1, `{label}: descendant count`)
end
local items
local function lineTops(direction, names, build)
	if build == nil then
		build = oneComponentPerLine
	end
	local tops = {}
	withMounted(WIDTH, 400, withDirection(direction, build()), function(mounted)
		local found = items(mounted.host, names)
		settleFrames(10)
		-- ▼ ReadonlyArray.map ▼
		local _newValue = table.create(#found)
		local _callback = function(gui)
			return gui.AbsolutePosition.Y
		end
		for _k, _v in found do
			_newValue[_k] = _callback(_v, _k - 1, found)
		end
		-- ▲ ReadonlyArray.map ▲
		tops = _newValue
	end)
	return tops
end
function items(root, names)
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#names)
	local _callback = function(name)
		return guiNamed(root, name)
	end
	for _k, _v in names do
		_newValue[_k] = _callback(_v, _k - 1, names)
	end
	-- ▲ ReadonlyArray.map ▲
	return _newValue
end
local HStackRightToLeft
do
	HStackRightToLeft = setmetatable({}, {
		__tostring = function()
			return "HStackRightToLeft"
		end,
	})
	HStackRightToLeft.__index = HStackRightToLeft
	function HStackRightToLeft.new(...)
		local self = setmetatable({}, HStackRightToLeft)
		return self:constructor(...) or self
	end
	function HStackRightToLeft:constructor()
	end
	function HStackRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = WIDTH,
			height = HEIGHT,
			build = function(mirror)
				return stack(mirror)
			end,
			verify = function(host)
				local layout = findDescendant(host, "HStack")
				Assert:equal(layout.HorizontalAlignment, Enum.HorizontalAlignment.Left, "HorizontalAlignment stays the engine default")
				Assert:equal(findDescendant(host, "First").LayoutOrder, 0)
				Assert:equal(findDescendant(host, "Second").LayoutOrder, 0)
				Assert:equal(findDescendant(host, "Third").LayoutOrder, 0)
			end,
		})
	end
	function HStackRightToLeft:ordersFromRight()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack()), function(mounted)
			local stackFrame = guiNamed(mounted.host, "Stack")
			local _binding_1 = items(mounted.host, { "First", "Second", "Third" })
			local first = _binding_1[1]
			local second = _binding_1[2]
			local third = _binding_1[3]
			assertOrderedRightToLeft({ first, second, third }, "rtl order")
			assertAlignedRight(first, stackFrame, 1, "first child hugs the right edge")
			Assert:equal(findDescendant(mounted.host, "HStack").HorizontalAlignment, Enum.HorizontalAlignment.Right)
			Assert:equal(first.LayoutOrder, 0)
			Assert:equal(second.LayoutOrder, -1)
			Assert:equal(third.LayoutOrder, -2)
		end)
	end
	function HStackRightToLeft:componentsFromRight()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", componentStack()), function(mounted)
			local stackFrame = guiNamed(mounted.host, "Stack")
			local _binding_1 = items(mounted.host, { "First", "Second", "Third" })
			local first = _binding_1[1]
			local second = _binding_1[2]
			local third = _binding_1[3]
			assertOrderedRightToLeft({ first, second, third }, "rtl component order")
			assertAlignedRight(first, stackFrame, 1, "first component hugs the right edge")
			Assert:equal(first.LayoutOrder, 0)
			Assert:equal(second.LayoutOrder, -1)
			Assert:equal(third.LayoutOrder, -2)
		end)
	end
	function HStackRightToLeft:explicitOrderKept()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(nil, {
			orders = true,
		})), function(mounted)
			local stackFrame = guiNamed(mounted.host, "Stack")
			local _binding_1 = items(mounted.host, { "First", "Second", "Third" })
			local first = _binding_1[1]
			local second = _binding_1[2]
			local third = _binding_1[3]
			Assert:equal(first.LayoutOrder, 1)
			Assert:equal(second.LayoutOrder, 2)
			Assert:equal(third.LayoutOrder, 3)
			assertOrderedLeftToRight({ first, second, third }, "explicit order")
			assertAlignedRight(third, stackFrame, 1, "the row still hugs the right edge")
		end)
	end
	function HStackRightToLeft:explicitAlignmentFlips()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(nil, {
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
		})), function(mounted)
			local stackFrame = guiNamed(mounted.host, "Stack")
			local _binding_1 = items(mounted.host, { "First", "Second", "Third" })
			local first = _binding_1[1]
			local second = _binding_1[2]
			local third = _binding_1[3]
			Assert:equal(findDescendant(mounted.host, "HStack").HorizontalAlignment, Enum.HorizontalAlignment.Right)
			assertOrderedRightToLeft({ first, second, third }, "children reversed")
			assertAlignedRight(first, stackFrame, 1, "row starts at the right edge")
		end)
	end
	function HStackRightToLeft:explicitRightAndCenter()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(nil, {
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
		})), function(mounted)
			Assert:equal(findDescendant(mounted.host, "HStack").HorizontalAlignment, Enum.HorizontalAlignment.Left)
		end)
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(nil, {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		})), function(mounted)
			Assert:equal(findDescendant(mounted.host, "HStack").HorizontalAlignment, Enum.HorizontalAlignment.Center)
		end)
	end
	function HStackRightToLeft:explicitMirrorOff()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(false, {
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
		})), function(mounted)
			Assert:equal(findDescendant(mounted.host, "HStack").HorizontalAlignment, Enum.HorizontalAlignment.Left)
		end)
	end
	function HStackRightToLeft:mirrorOffReverts()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", stack(false)), function(mounted)
			local stackFrame = guiNamed(mounted.host, "Stack")
			local _binding_1 = items(mounted.host, { "First", "Second", "Third" })
			local first = _binding_1[1]
			local second = _binding_1[2]
			local third = _binding_1[3]
			assertOrderedLeftToRight({ first, second, third }, "mirror off")
			assertAlignedLeft(first, stackFrame, 1, "first child at the left edge")
		end)
	end
	function HStackRightToLeft:nestedLtrRestores()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", stack())), function(mounted)
			local stackFrame = guiNamed(mounted.host, "Stack")
			local _binding_1 = items(mounted.host, { "First", "Second", "Third" })
			local first = _binding_1[1]
			local second = _binding_1[2]
			local third = _binding_1[3]
			assertOrderedLeftToRight({ first, second, third }, "nested ltr")
			assertAlignedLeft(first, stackFrame, 1, "first child at the left edge")
			Assert:equal(first.LayoutOrder, 0)
			Assert:equal(third.LayoutOrder, 0)
		end)
	end
	function HStackRightToLeft:wrapsFromRight()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", wrapping()), function(mounted)
			local stackFrame = guiNamed(mounted.host, "Stack")
			local cells = items(mounted.host, { "A", "B", "C", "D", "E", "F", "G", "H" })
			local top = math.huge
			for _, cell in cells do
				top = math.min(top, cell.AbsolutePosition.Y)
			end
			Assert:equal(cells[1].AbsolutePosition.Y, top, "A (the first child) must be on the top line")
			assertAlignedRight(cells[1], stackFrame, 1, "A starts the top line at the right edge")
			-- ▼ ReadonlyArray.filter ▼
			local _newValue = {}
			local _callback = function(cell)
				return cell.AbsolutePosition.Y == top
			end
			local _length = 0
			for _k, _v in cells do
				if _callback(_v, _k - 1, cells) == true then
					_length += 1
					_newValue[_length] = _v
				end
			end
			-- ▲ ReadonlyArray.filter ▲
			assertOrderedRightToLeft(_newValue, "top line")
			Assert["true"](Assert, cells[8].AbsolutePosition.Y > top, "H (the last child) wraps below")
		end)
	end
	function HStackRightToLeft:componentLinesKeepOrder()
		local names = { "TitleItem", "Close", "Save", "Cancel", "Next" }
		local ltr = lineTops("ltr", names)
		local rtl = lineTops("rtl", names)
		Assert["true"](Assert, ltr[1] < ltr[2], "ltr title line above the close button")
		Assert["true"](Assert, ltr[3] < ltr[4] and ltr[4] < ltr[5], "ltr buttons one per line")
		-- ▼ ReadonlyArray.forEach ▼
		local _callback = function(name, index)
			return assertNear(rtl[index + 1], ltr[index + 1], 1, `{name} line under rtl`)
		end
		for _k, _v in names do
			_callback(_v, _k - 1, names)
		end
		-- ▲ ReadonlyArray.forEach ▲
	end
	function HStackRightToLeft:sharedParentKeepsOrder()
		local names = { "Save", "Cancel", "Next" }
		local ltr = lineTops("ltr", names, sharedParent)
		local rtl = lineTops("rtl", names, sharedParent)
		Assert["true"](Assert, ltr[1] < ltr[2] and ltr[2] < ltr[3], "ltr Save, Cancel, Next top to bottom")
		Assert["true"](Assert, rtl[1] < rtl[2] and rtl[2] < rtl[3], `rtl Save, Cancel, Next top to bottom (got {table.concat(rtl, ", ")})`)
	end
	function HStackRightToLeft:sharedParentMatchesLtr()
		assertSharedParentMatchesLtr(true)
	end
	function HStackRightToLeft:sharedParentNoWrapMatchesLtr()
		assertSharedParentMatchesLtr(false)
	end
	function HStackRightToLeft:rtlKeepsInstances()
		local tree = function(title)
			return React.createElement("frame", {
				key = "Trees",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(WIDTH, 900),
			}, React.createElement("uilistlayout", {
				key = "TreesLayout",
				SortOrder = Enum.SortOrder.Name,
			}), React.createElement("frame", {
				key = "A",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(WIDTH, 700),
			}, storyColumn(title)), React.createElement("frame", {
				key = "B",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(WIDTH, 100),
			}, stack()), React.createElement("frame", {
				key = "C",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(WIDTH, 200),
			}, wrapping()))
		end
		withMounted(WIDTH, 900, inProviders(tree("Settings"), "rtl"), function(mounted)
			guiNamed(mounted.host, "Volume")
			settleFrames(6)
			local before = instancesUnder(mounted.host)
			for _, title in { "Settings again", "A much longer settings title", "Settings" } do
				mounted.update(inProviders(tree(title), "rtl"))
				settleFrames(4)
				assertSameInstances(before, mounted.host, `after re-rendering with "{title}"`)
			end
		end)
	end
	function HStackRightToLeft:directionSwitchKeepsInstances()
		local tree = function()
			return React.createElement("frame", {
				key = "Trees",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(WIDTH, 600),
			}, React.createElement("uilistlayout", {
				key = "TreesLayout",
				SortOrder = Enum.SortOrder.Name,
			}), React.createElement("frame", {
				key = "B",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(WIDTH, 100),
			}, stack()), React.createElement("frame", {
				key = "C",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(WIDTH, 200),
			}, wrapping()))
		end
		local names = { "First", "Second", "Third", "A", "B", "C", "D", "E", "F", "G", "H" }
		withMounted(WIDTH, 600, withDirection("ltr", tree()), function(mounted)
			guiNamed(mounted.host, "H")
			settleFrames(4)
			local before = instancesUnder(mounted.host)
			local _exp = items(mounted.host, names)
			-- ▼ ReadonlyArray.map ▼
			local _newValue = table.create(#_exp)
			local _callback = function(gui)
				return gui.AbsolutePosition
			end
			for _k, _v in _exp do
				_newValue[_k] = _callback(_v, _k - 1, _exp)
			end
			-- ▲ ReadonlyArray.map ▲
			local positions = _newValue
			for _, direction in { "rtl", "ltr", "rtl", "ltr" } do
				mounted.update(withDirection(direction, tree()))
				settleFrames(4)
				assertSameInstances(before, mounted.host, `after switching to {direction}`)
			end
			local _exp_1 = items(mounted.host, names)
			-- ▼ ReadonlyArray.forEach ▼
			local _callback_1 = function(gui, index)
				Assert["true"](Assert, gui.AbsolutePosition == positions[index + 1], `{gui.Name} back at its ltr position (was {positions[index + 1]}, got {gui.AbsolutePosition})`)
			end
			for _k, _v in _exp_1 do
				_callback_1(_v, _k - 1, _exp_1)
			end
			-- ▲ ReadonlyArray.forEach ▲
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the stack tree is identical")
	local _descriptor = Test(HStackRightToLeft, "ltrUnchanged", {
		value = HStackRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		HStackRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(HStackRightToLeft, "ltrUnchanged", {
		value = HStackRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		HStackRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(HStackRightToLeft, "ltrUnchanged", {
		value = HStackRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		HStackRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl the first child sits at the right edge and the rest follow leftwards")
	local _descriptor_3 = Test(HStackRightToLeft, "ordersFromRight", {
		value = HStackRightToLeft.ordersFromRight,
	})
	if _descriptor_3 then
		HStackRightToLeft.ordersFromRight = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(HStackRightToLeft, "ordersFromRight", {
		value = HStackRightToLeft.ordersFromRight,
	})
	if _descriptor_4 then
		HStackRightToLeft.ordersFromRight = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(HStackRightToLeft, "ordersFromRight", {
		value = HStackRightToLeft.ordersFromRight,
	})
	if _descriptor_5 then
		HStackRightToLeft.ordersFromRight = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl library component children are reversed so the first one sits at the right edge")
	local _descriptor_6 = Test(HStackRightToLeft, "componentsFromRight", {
		value = HStackRightToLeft.componentsFromRight,
	})
	if _descriptor_6 then
		HStackRightToLeft.componentsFromRight = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(HStackRightToLeft, "componentsFromRight", {
		value = HStackRightToLeft.componentsFromRight,
	})
	if _descriptor_7 then
		HStackRightToLeft.componentsFromRight = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(HStackRightToLeft, "componentsFromRight", {
		value = HStackRightToLeft.componentsFromRight,
	})
	if _descriptor_8 then
		HStackRightToLeft.componentsFromRight = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("Children that set their own LayoutOrder keep it under rtl and are not flipped twice")
	local _descriptor_9 = Test(HStackRightToLeft, "explicitOrderKept", {
		value = HStackRightToLeft.explicitOrderKept,
	})
	if _descriptor_9 then
		HStackRightToLeft.explicitOrderKept = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(HStackRightToLeft, "explicitOrderKept", {
		value = HStackRightToLeft.explicitOrderKept,
	})
	if _descriptor_10 then
		HStackRightToLeft.explicitOrderKept = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(HStackRightToLeft, "explicitOrderKept", {
		value = HStackRightToLeft.explicitOrderKept,
	})
	if _descriptor_11 then
		HStackRightToLeft.explicitOrderKept = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("Under rtl an explicit Left alignment is read as start and flips to Right")
	local _descriptor_12 = Test(HStackRightToLeft, "explicitAlignmentFlips", {
		value = HStackRightToLeft.explicitAlignmentFlips,
	})
	if _descriptor_12 then
		HStackRightToLeft.explicitAlignmentFlips = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(HStackRightToLeft, "explicitAlignmentFlips", {
		value = HStackRightToLeft.explicitAlignmentFlips,
	})
	if _descriptor_13 then
		HStackRightToLeft.explicitAlignmentFlips = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(HStackRightToLeft, "explicitAlignmentFlips", {
		value = HStackRightToLeft.explicitAlignmentFlips,
	})
	if _descriptor_14 then
		HStackRightToLeft.explicitAlignmentFlips = _descriptor_14.value
	end
	local _decorator_10 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_11 = DisplayName("Under rtl an explicit Right alignment flips to Left and Center stays Center")
	local _descriptor_15 = Test(HStackRightToLeft, "explicitRightAndCenter", {
		value = HStackRightToLeft.explicitRightAndCenter,
	})
	if _descriptor_15 then
		HStackRightToLeft.explicitRightAndCenter = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_11(HStackRightToLeft, "explicitRightAndCenter", {
		value = HStackRightToLeft.explicitRightAndCenter,
	})
	if _descriptor_16 then
		HStackRightToLeft.explicitRightAndCenter = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_10(HStackRightToLeft, "explicitRightAndCenter", {
		value = HStackRightToLeft.explicitRightAndCenter,
	})
	if _descriptor_17 then
		HStackRightToLeft.explicitRightAndCenter = _descriptor_17.value
	end
	local _decorator_12 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_13 = DisplayName("With mirror off under rtl an explicit Left alignment is kept as Left")
	local _descriptor_18 = Test(HStackRightToLeft, "explicitMirrorOff", {
		value = HStackRightToLeft.explicitMirrorOff,
	})
	if _descriptor_18 then
		HStackRightToLeft.explicitMirrorOff = _descriptor_18.value
	end
	local _descriptor_19 = _decorator_13(HStackRightToLeft, "explicitMirrorOff", {
		value = HStackRightToLeft.explicitMirrorOff,
	})
	if _descriptor_19 then
		HStackRightToLeft.explicitMirrorOff = _descriptor_19.value
	end
	local _descriptor_20 = _decorator_12(HStackRightToLeft, "explicitMirrorOff", {
		value = HStackRightToLeft.explicitMirrorOff,
	})
	if _descriptor_20 then
		HStackRightToLeft.explicitMirrorOff = _descriptor_20.value
	end
	local _decorator_14 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_15 = DisplayName("With mirror off under rtl children run left to right from the left edge")
	local _descriptor_21 = Test(HStackRightToLeft, "mirrorOffReverts", {
		value = HStackRightToLeft.mirrorOffReverts,
	})
	if _descriptor_21 then
		HStackRightToLeft.mirrorOffReverts = _descriptor_21.value
	end
	local _descriptor_22 = _decorator_15(HStackRightToLeft, "mirrorOffReverts", {
		value = HStackRightToLeft.mirrorOffReverts,
	})
	if _descriptor_22 then
		HStackRightToLeft.mirrorOffReverts = _descriptor_22.value
	end
	local _descriptor_23 = _decorator_14(HStackRightToLeft, "mirrorOffReverts", {
		value = HStackRightToLeft.mirrorOffReverts,
	})
	if _descriptor_23 then
		HStackRightToLeft.mirrorOffReverts = _descriptor_23.value
	end
	local _decorator_16 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_17 = DisplayName("A nested ltr DirectionProvider inside an rtl root lays its stack out left to right again")
	local _descriptor_24 = Test(HStackRightToLeft, "nestedLtrRestores", {
		value = HStackRightToLeft.nestedLtrRestores,
	})
	if _descriptor_24 then
		HStackRightToLeft.nestedLtrRestores = _descriptor_24.value
	end
	local _descriptor_25 = _decorator_17(HStackRightToLeft, "nestedLtrRestores", {
		value = HStackRightToLeft.nestedLtrRestores,
	})
	if _descriptor_25 then
		HStackRightToLeft.nestedLtrRestores = _descriptor_25.value
	end
	local _descriptor_26 = _decorator_16(HStackRightToLeft, "nestedLtrRestores", {
		value = HStackRightToLeft.nestedLtrRestores,
	})
	if _descriptor_26 then
		HStackRightToLeft.nestedLtrRestores = _descriptor_26.value
	end
	local _decorator_18 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_19 = DisplayName("Under rtl a wrapping stack fills each line from the right and still stacks lines top to bottom")
	local _descriptor_27 = Test(HStackRightToLeft, "wrapsFromRight", {
		value = HStackRightToLeft.wrapsFromRight,
	})
	if _descriptor_27 then
		HStackRightToLeft.wrapsFromRight = _descriptor_27.value
	end
	local _descriptor_28 = _decorator_19(HStackRightToLeft, "wrapsFromRight", {
		value = HStackRightToLeft.wrapsFromRight,
	})
	if _descriptor_28 then
		HStackRightToLeft.wrapsFromRight = _descriptor_28.value
	end
	local _descriptor_29 = _decorator_18(HStackRightToLeft, "wrapsFromRight", {
		value = HStackRightToLeft.wrapsFromRight,
	})
	if _descriptor_29 then
		HStackRightToLeft.wrapsFromRight = _descriptor_29.value
	end
	local _decorator_20 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_21 = DisplayName("Under rtl Button and Text children that wrap one per line keep their top to bottom order")
	local _descriptor_30 = Test(HStackRightToLeft, "componentLinesKeepOrder", {
		value = HStackRightToLeft.componentLinesKeepOrder,
	})
	if _descriptor_30 then
		HStackRightToLeft.componentLinesKeepOrder = _descriptor_30.value
	end
	local _descriptor_31 = _decorator_21(HStackRightToLeft, "componentLinesKeepOrder", {
		value = HStackRightToLeft.componentLinesKeepOrder,
	})
	if _descriptor_31 then
		HStackRightToLeft.componentLinesKeepOrder = _descriptor_31.value
	end
	local _descriptor_32 = _decorator_20(HStackRightToLeft, "componentLinesKeepOrder", {
		value = HStackRightToLeft.componentLinesKeepOrder,
	})
	if _descriptor_32 then
		HStackRightToLeft.componentLinesKeepOrder = _descriptor_32.value
	end
	local _decorator_22 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_23 = DisplayName("Under rtl an HStack placed straight in a VStack keeps its children top to bottom instead of reversing them")
	local _descriptor_33 = Test(HStackRightToLeft, "sharedParentKeepsOrder", {
		value = HStackRightToLeft.sharedParentKeepsOrder,
	})
	if _descriptor_33 then
		HStackRightToLeft.sharedParentKeepsOrder = _descriptor_33.value
	end
	local _descriptor_34 = _decorator_23(HStackRightToLeft, "sharedParentKeepsOrder", {
		value = HStackRightToLeft.sharedParentKeepsOrder,
	})
	if _descriptor_34 then
		HStackRightToLeft.sharedParentKeepsOrder = _descriptor_34.value
	end
	local _descriptor_35 = _decorator_22(HStackRightToLeft, "sharedParentKeepsOrder", {
		value = HStackRightToLeft.sharedParentKeepsOrder,
	})
	if _descriptor_35 then
		HStackRightToLeft.sharedParentKeepsOrder = _descriptor_35.value
	end
	local _decorator_24 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_25 = DisplayName("Under rtl every child of a VStack that holds HStacks and a Row lands exactly where it does under ltr")
	local _descriptor_36 = Test(HStackRightToLeft, "sharedParentMatchesLtr", {
		value = HStackRightToLeft.sharedParentMatchesLtr,
	})
	if _descriptor_36 then
		HStackRightToLeft.sharedParentMatchesLtr = _descriptor_36.value
	end
	local _descriptor_37 = _decorator_25(HStackRightToLeft, "sharedParentMatchesLtr", {
		value = HStackRightToLeft.sharedParentMatchesLtr,
	})
	if _descriptor_37 then
		HStackRightToLeft.sharedParentMatchesLtr = _descriptor_37.value
	end
	local _descriptor_38 = _decorator_24(HStackRightToLeft, "sharedParentMatchesLtr", {
		value = HStackRightToLeft.sharedParentMatchesLtr,
	})
	if _descriptor_38 then
		HStackRightToLeft.sharedParentMatchesLtr = _descriptor_38.value
	end
	local _decorator_26 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_27 = DisplayName("A non-wrapping header HStack straight in a VStack also leaves the whole column as it is under ltr")
	local _descriptor_39 = Test(HStackRightToLeft, "sharedParentNoWrapMatchesLtr", {
		value = HStackRightToLeft.sharedParentNoWrapMatchesLtr,
	})
	if _descriptor_39 then
		HStackRightToLeft.sharedParentNoWrapMatchesLtr = _descriptor_39.value
	end
	local _descriptor_40 = _decorator_27(HStackRightToLeft, "sharedParentNoWrapMatchesLtr", {
		value = HStackRightToLeft.sharedParentNoWrapMatchesLtr,
	})
	if _descriptor_40 then
		HStackRightToLeft.sharedParentNoWrapMatchesLtr = _descriptor_40.value
	end
	local _descriptor_41 = _decorator_26(HStackRightToLeft, "sharedParentNoWrapMatchesLtr", {
		value = HStackRightToLeft.sharedParentNoWrapMatchesLtr,
	})
	if _descriptor_41 then
		HStackRightToLeft.sharedParentNoWrapMatchesLtr = _descriptor_41.value
	end
	local _decorator_28 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_29 = DisplayName("Re-rendering under rtl never recreates an instance, whether the stack shares its parent or owns it")
	local _descriptor_42 = Test(HStackRightToLeft, "rtlKeepsInstances", {
		value = HStackRightToLeft.rtlKeepsInstances,
	})
	if _descriptor_42 then
		HStackRightToLeft.rtlKeepsInstances = _descriptor_42.value
	end
	local _descriptor_43 = _decorator_29(HStackRightToLeft, "rtlKeepsInstances", {
		value = HStackRightToLeft.rtlKeepsInstances,
	})
	if _descriptor_43 then
		HStackRightToLeft.rtlKeepsInstances = _descriptor_43.value
	end
	local _descriptor_44 = _decorator_28(HStackRightToLeft, "rtlKeepsInstances", {
		value = HStackRightToLeft.rtlKeepsInstances,
	})
	if _descriptor_44 then
		HStackRightToLeft.rtlKeepsInstances = _descriptor_44.value
	end
	local _decorator_30 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_31 = DisplayName("Switching owned single-line and wrapping stacks rtl and back keeps every child instance and its ltr spot")
	local _descriptor_45 = Test(HStackRightToLeft, "directionSwitchKeepsInstances", {
		value = HStackRightToLeft.directionSwitchKeepsInstances,
	})
	if _descriptor_45 then
		HStackRightToLeft.directionSwitchKeepsInstances = _descriptor_45.value
	end
	local _descriptor_46 = _decorator_31(HStackRightToLeft, "directionSwitchKeepsInstances", {
		value = HStackRightToLeft.directionSwitchKeepsInstances,
	})
	if _descriptor_46 then
		HStackRightToLeft.directionSwitchKeepsInstances = _descriptor_46.value
	end
	local _descriptor_47 = _decorator_30(HStackRightToLeft, "directionSwitchKeepsInstances", {
		value = HStackRightToLeft.directionSwitchKeepsInstances,
	})
	if _descriptor_47 then
		HStackRightToLeft.directionSwitchKeepsInstances = _descriptor_47.value
	end
	HStackRightToLeft = Tag("Studio")(HStackRightToLeft) or HStackRightToLeft
end
return HStackRightToLeft
