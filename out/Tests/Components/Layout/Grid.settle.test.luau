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
local Grid = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Grid").Grid
local Container = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Container").Container
local VStack = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "VStack").VStack
local Box = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Surface", "Box").Box
local Card = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Surface", "Card").Card
local Text = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Typography", "Text").Text
local ThemeProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "theme.provider").ThemeProvider
local _Theme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme")
local DarkTheme = _Theme.DarkTheme
local DefaultTheme = _Theme.DefaultTheme
local SandstoneTheme = _Theme.SandstoneTheme
local WoodenTheme = _Theme.WoodenTheme
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local assertAlignedLeft = _layout.assertAlignedLeft
local assertAlignedRight = _layout.assertAlignedRight
local mountInScreenGui = _layout.mountInScreenGui
local settleFrames = _layout.settleFrames
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local guiNamed = _direction.guiNamed
local inProviders = _direction.inProviders
local WIDTH = 568
local HEIGHT = 700
local SETTLE_BUDGET_FRAMES = 300
local QUIET_FRAMES = 60
local MAX_MEASURE_PASSES = 4
local LOCKED_WIDTH = 300
local MEASURE_WIDTH = 420
local NAMES = { "CellOne", "CellTwo", "CellThree", "CellFour" }
local THEMES = {
	default = DefaultTheme,
	dark = DarkTheme,
	sandstone = SandstoneTheme,
	wooden = WoodenTheme,
}
local function settingsCard(theme, direction)
	local _exp = React.createElement(Card.Header, nil, React.createElement(Text, {
		variant = "heading",
		text = "Settings",
	}))
	local _exp_1 = React.createElement(Container, {
		name = "TitleRow",
		width = "100%",
		LayoutOrder = 1,
	}, React.createElement(Text, {
		text = "Player name",
	}))
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#NAMES)
	local _callback = function(name, index)
		return React.createElement(Box, {
			key = name,
			name = name,
		}, React.createElement(Text, {
			text = tostring(index + 1),
		}))
	end
	for _k, _v in NAMES do
		_newValue[_k] = _callback(_v, _k - 1, NAMES)
	end
	-- ▲ ReadonlyArray.map ▲
	return React.createElement(ThemeProvider, {
		theme = theme,
	}, inProviders(React.createElement(Card, {
		width = "100%",
	}, _exp, React.createElement(Card.Body, nil, React.createElement(VStack, {
		spacing = "sm",
	}, _exp_1, React.createElement(Container, {
		name = "GridRow",
		width = "100%",
		LayoutOrder = 2,
	}, React.createElement(Grid, {
		cols = 3,
		gap = "sm",
	}, _newValue))))), direction))
end
local function feedbackGrid(direction)
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#NAMES)
	local _callback = function(name)
		return React.createElement("textlabel", {
			key = name,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			TextSize = 14,
			Text = "A cell label long enough to wrap at a narrow width",
		})
	end
	for _k, _v in NAMES do
		_newValue[_k] = _callback(_v, _k - 1, NAMES)
	end
	-- ▲ ReadonlyArray.map ▲
	return inProviders(React.createElement(Grid, {
		cols = 3,
		gap = "sm",
	}, _newValue), direction)
end
local function assertSettled(element, direction, label, onLayoutAdded)
	local mounted = mountInScreenGui(WIDTH, HEIGHT, React.createElement("frame", {
		key = "Empty",
		BackgroundTransparency = 1,
	}))
	local counts = {
		measures = 0,
		locks = 0,
	}
	local lastEventFrame = 0
	local frame = 0
	local descendantConnection = mounted.host.DescendantAdded:Connect(function(descendant)
		if descendant.Name == "GridMeasureLayout" then
			counts.measures += 1
			lastEventFrame = frame
			local _result = onLayoutAdded
			if _result ~= nil then
				_result(mounted.host, false)
			end
		elseif descendant.Name == "GridLayout" then
			counts.locks += 1
			lastEventFrame = frame
			local _result = onLayoutAdded
			if _result ~= nil then
				_result(mounted.host, true)
			end
		end
	end)
	local _exitType, _returns = TS.try(function()
		mounted.update(element)
		while frame < SETTLE_BUDGET_FRAMES and (frame - lastEventFrame < QUIET_FRAMES or counts.locks == 0) do
			task.wait()
			frame += 1
		end
		local summary = `{label}/{direction}: {counts.measures} measure passes, {counts.locks} locks in {frame} frames`
		Assert["true"](Assert, frame < SETTLE_BUDGET_FRAMES, `the grid never went quiet ({summary})`)
		Assert["true"](Assert, counts.measures <= MAX_MEASURE_PASSES, `too many measure passes ({summary})`)
		local gridFrame = guiNamed(mounted.host, "Grid")
		local layout = gridFrame:FindFirstChild("GridLayout")
		Assert:notUndefined(layout, `the grid ended unlocked ({summary})`)
		Assert:equal(gridFrame:FindFirstChild("GridMeasureLayout"), nil, "no measure layout left behind")
		-- ▼ ReadonlyArray.map ▼
		local _newValue = table.create(#NAMES)
		local _callback = function(name)
			return guiNamed(mounted.host, name).Parent
		end
		for _k, _v in NAMES do
			_newValue[_k] = _callback(_v, _k - 1, NAMES)
		end
		-- ▲ ReadonlyArray.map ▲
		local _binding_1 = _newValue
		local one = _binding_1[1]
		local two = _binding_1[2]
		local three = _binding_1[3]
		local four = _binding_1[4]
		Assert["true"](Assert, four.AbsolutePosition.Y > one.AbsolutePosition.Y, "the fourth cell starts a second row")
		Assert["true"](Assert, layout.CellSize.Y.Offset > 0, "the locked row height is positive")
		if direction == "rtl" then
			Assert:equal(layout.StartCorner, Enum.StartCorner.TopRight)
			assertAlignedRight(one, gridFrame, 1, "CellOne in the top-right cell")
			assertLeftOf(two, one, "CellTwo left of CellOne")
			assertLeftOf(three, two, "CellThree left of CellTwo")
			assertAlignedRight(four, gridFrame, 1, "the short last row hugs the right edge")
		else
			Assert:equal(layout.StartCorner, Enum.StartCorner.TopLeft)
			assertAlignedLeft(one, gridFrame, 1, "CellOne in the top-left cell")
			assertLeftOf(one, two, "CellOne left of CellTwo")
			assertLeftOf(two, three, "CellTwo left of CellThree")
			assertAlignedLeft(four, gridFrame, 1, "the short last row starts at the left edge")
		end
		local lockedLayout = layout
		settleFrames(10)
		Assert:equal(gridFrame:FindFirstChild("GridLayout"), lockedLayout, "the lock is still the same instance")
		return TS.TRY_RETURN, { gridFrame.AbsoluteSize.X }
	end, nil, function()
		descendantConnection:Disconnect()
		mounted.unmount()
	end)
	if _exitType then
		return unpack(_returns)
	end
end
local GridSettles
do
	GridSettles = setmetatable({}, {
		__tostring = function()
			return "GridSettles"
		end,
	})
	GridSettles.__index = GridSettles
	function GridSettles.new(...)
		local self = setmetatable({}, GridSettles)
		return self:constructor(...) or self
	end
	function GridSettles:constructor()
	end
	function GridSettles:settlesInCard(themeName, direction)
		assertSettled(settingsCard(THEMES[themeName], direction), direction, themeName)
	end
	function GridSettles:settlesWhenLockMovesWidth(direction)
		local finalWidth = assertSettled(feedbackGrid(direction), direction, "feedback", function(host, locked)
			host.Size = UDim2.fromOffset(if locked then LOCKED_WIDTH else MEASURE_WIDTH, HEIGHT)
		end)
		Assert:equal(finalWidth, LOCKED_WIDTH, "the grid ends at the width its locked layout produces")
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("Inside a content-sized Card body the grid measures a bounded number of times and stays locked")
	local _decorator_2 = Each({ { "default", "ltr" }, { "default", "rtl" }, { "dark", "rtl" }, { "sandstone", "rtl" }, { "wooden", "ltr" }, { "wooden", "rtl" } })
	local _descriptor = Test(GridSettles, "settlesInCard", {
		value = GridSettles.settlesInCard,
	})
	if _descriptor then
		GridSettles.settlesInCard = _descriptor.value
	end
	local _descriptor_1 = _decorator_2(GridSettles, "settlesInCard", {
		value = GridSettles.settlesInCard,
	})
	if _descriptor_1 then
		GridSettles.settlesInCard = _descriptor_1.value
	end
	local _descriptor_2 = _decorator_1(GridSettles, "settlesInCard", {
		value = GridSettles.settlesInCard,
	})
	if _descriptor_2 then
		GridSettles.settlesInCard = _descriptor_2.value
	end
	local _descriptor_3 = _decorator(GridSettles, "settlesInCard", {
		value = GridSettles.settlesInCard,
	})
	if _descriptor_3 then
		GridSettles.settlesInCard = _descriptor_3.value
	end
	local _decorator_3 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_4 = DisplayName("Settles at the locked width when locking narrows the grid and measuring widens it")
	local _decorator_5 = Each({ { "ltr" }, { "rtl" } })
	local _descriptor_4 = Test(GridSettles, "settlesWhenLockMovesWidth", {
		value = GridSettles.settlesWhenLockMovesWidth,
	})
	if _descriptor_4 then
		GridSettles.settlesWhenLockMovesWidth = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_5(GridSettles, "settlesWhenLockMovesWidth", {
		value = GridSettles.settlesWhenLockMovesWidth,
	})
	if _descriptor_5 then
		GridSettles.settlesWhenLockMovesWidth = _descriptor_5.value
	end
	local _descriptor_6 = _decorator_4(GridSettles, "settlesWhenLockMovesWidth", {
		value = GridSettles.settlesWhenLockMovesWidth,
	})
	if _descriptor_6 then
		GridSettles.settlesWhenLockMovesWidth = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_3(GridSettles, "settlesWhenLockMovesWidth", {
		value = GridSettles.settlesWhenLockMovesWidth,
	})
	if _descriptor_7 then
		GridSettles.settlesWhenLockMovesWidth = _descriptor_7.value
	end
	GridSettles = Tag("Studio")(GridSettles) or GridSettles
end
return GridSettles
