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
local Scroller = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Scroller").Scroller
local UiScaleRoot = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "UiScaleRoot").UiScaleRoot
local SpacingHelper = TS.import(script, script.Parent.Parent.Parent.Parent, "Helpers", "spacing.helper").SpacingHelper
local ThemeProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "theme.provider").ThemeProvider
local _Theme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme")
local DefaultTheme = _Theme.DefaultTheme
local extendTheme = _Theme.extendTheme
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local describeGui = _layout.describeGui
local findDescendant = _layout.findDescendant
local formatRect = _layout.formatRect
local rect = _layout.rect
local settleFrames = _layout.settleFrames
local waitForDescendant = _layout.waitForDescendant
local waitForLayout = _layout.waitForLayout
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local assertNear = _direction.assertNear
local withDirection = _direction.withDirection
local PARENT_WIDTH = 720
local PARENT_PADDING = 11
local INNER_WIDTH = PARENT_WIDTH - PARENT_PADDING * 2
local PARENT_HEIGHT = 300
local TALL = 2000
local SHORT = 50
local THICKNESS = 12
local GUTTER = THICKNESS + SpacingHelper:GetPadding(DefaultTheme, nil)
local DECORATED_THEME = extendTheme(DefaultTheme, {
	components = {
		scroller = {
			trackColor = Color3.fromRGB(200, 200, 200),
			thumbBorderThickness = 2,
			thumbBorderColor = Color3.fromRGB(40, 40, 40),
		},
	},
})
local function scroller(fixture)
	local body = (React.createElement("frame", {
		key = "Parent",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(PARENT_WIDTH, PARENT_HEIGHT),
	}, React.createElement("uipadding", {
		key = "ParentPadding",
		PaddingLeft = UDim.new(0, PARENT_PADDING),
		PaddingRight = UDim.new(0, PARENT_PADDING),
	}), React.createElement(Scroller, {
		stableGutter = fixture.stableGutter,
		mirror = fixture.mirror,
		width = if fixture.shape == "percent" then "100%" else nil,
		height = if fixture.shape == "percent" then 200 else nil,
	}, React.createElement("frame", {
		key = "Content",
		Size = UDim2.new(1, 0, 0, fixture.childHeight),
		BackgroundTransparency = 1,
	}))))
	return if fixture.scale == nil then body else React.createElement(UiScaleRoot, {
		scale = fixture.scale,
	}, body)
end
local function decorated(mirror)
	return React.createElement(ThemeProvider, {
		theme = DECORATED_THEME,
	}, React.createElement("frame", {
		key = "Parent",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(400, 200),
	}, React.createElement(Scroller, {
		mirror = mirror,
	}, React.createElement("frame", {
		key = "Content",
		Size = UDim2.new(1, 0, 0, 800),
		BackgroundTransparency = 1,
	}))))
end
local function frameOf(host)
	local root = waitForDescendant(host, "Scroller", function(gui)
		return gui.AbsoluteSize.X > 0
	end)
	if root:IsA("ScrollingFrame") then
		return root
	end
	return findDescendant(root, "ScrollingFrame")
end
local function settledContent(frame, reserved, scale)
	local content = findDescendant(frame, "ScrollerContent")
	local expected = frame.AbsoluteSize.X - (if reserved then GUTTER * scale else 0)
	waitForLayout(function()
		return if math.abs(content.AbsoluteSize.X - expected) <= 1 then true else nil
	end, `Timed out waiting for ScrollerContent to be {expected}px wide (is {content.AbsoluteSize.X}, frame {frame.AbsoluteSize.X})`)
	settleFrames(3)
	return content
end
local function assertWidthAndEdges(fixture, reserved)
	local _condition = fixture.scale
	if _condition == nil then
		_condition = 1
	end
	local scale = _condition
	withMounted(1200, 800, withDirection("rtl", scroller(fixture)), function(mounted)
		local parent = findDescendant(mounted.host, "Parent")
		local frame = frameOf(mounted.host)
		local content = settledContent(frame, reserved, scale)
		local frameRect = rect(frame)
		local contentRect = rect(content)
		local label = `scale {scale}, child {fixture.childHeight}px, stableGutter {fixture.stableGutter == true}, {fixture.shape or "fill"}`
		assertNear(parent.AbsoluteSize.X, PARENT_WIDTH * scale, 1, `{label}: parent width`)
		assertNear(frameRect.width, INNER_WIDTH * scale, 1, `{label}: ScrollingFrame width must be the parent less padding`)
		assertNear(frameRect.left, parent.AbsolutePosition.X + PARENT_PADDING * scale, 1, `{label}: frame left edge`)
		assertNear(contentRect.right, frameRect.right, 1, `{label}: ScrollerContent right edge vs frame right edge`)
		assertNear(contentRect.left, frameRect.left + (if reserved then GUTTER * scale else 0), 1, `{label}: gutter reserved on the left`)
		Assert:equal(frame.VerticalScrollBarPosition, Enum.VerticalScrollBarPosition.Left, `{label}: bar on the left`)
		Assert["true"](Assert, frameRect.width <= INNER_WIDTH * scale + 1, `{label}: {describeGui(frame)} {formatRect(frameRect)} grew past its parent's content box`)
	end)
end
local ScrollerRightToLeft
do
	ScrollerRightToLeft = setmetatable({}, {
		__tostring = function()
			return "ScrollerRightToLeft"
		end,
	})
	ScrollerRightToLeft.__index = ScrollerRightToLeft
	function ScrollerRightToLeft.new(...)
		local self = setmetatable({}, ScrollerRightToLeft)
		return self:constructor(...) or self
	end
	function ScrollerRightToLeft:constructor()
	end
	function ScrollerRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 800,
			height = 400,
			build = function(mirror)
				return scroller({
					childHeight = TALL,
					mirror = mirror,
				})
			end,
			ready = function(mounted)
				return settledContent(frameOf(mounted.host), true, 1)
			end,
			verify = function(host)
				local frame = frameOf(host)
				local content = findDescendant(frame, "ScrollerContent")
				Assert:equal(frame.VerticalScrollBarPosition, Enum.VerticalScrollBarPosition.Right)
				Assert:equal(content.Position, UDim2.new(0, 0, 0, 0), "ScrollerContent Position stays at the default")
				Assert:equal(frame.AnchorPoint, Vector2.new(0, 0))
			end,
		})
	end
	function ScrollerRightToLeft:decoratedLtrUnchanged()
		assertLtrUnchanged({
			width = 600,
			height = 400,
			build = function(mirror)
				return decorated(mirror)
			end,
			ready = function(mounted)
				return waitForDescendant(mounted.host, "ScrollerThumb", function(thumb)
					return thumb.Visible
				end)
			end,
			verify = function(host)
				local track = findDescendant(host, "ScrollerTrack")
				local thumb = findDescendant(host, "ScrollerThumb")
				Assert:equal(track.AnchorPoint, Vector2.new(1, 0))
				Assert:equal(track.Position, UDim2.fromScale(1, 0))
				Assert:equal(thumb.AnchorPoint, Vector2.new(0, 0))
				Assert:equal(thumb.Position.X, UDim.new(1, -THICKNESS))
			end,
		})
	end
	function ScrollerRightToLeft:widthOverflowing(scale, shape)
		assertWidthAndEdges({
			childHeight = TALL,
			scale = scale,
			shape = shape,
		}, true)
	end
	function ScrollerRightToLeft:widthShort(scale, shape)
		assertWidthAndEdges({
			childHeight = SHORT,
			scale = scale,
			shape = shape,
		}, false)
	end
	function ScrollerRightToLeft:widthStableGutter(scale, childHeight)
		assertWidthAndEdges({
			childHeight = childHeight,
			scale = scale,
			stableGutter = true,
		}, true)
	end
	function ScrollerRightToLeft:autoWidthMatchesLtr(scale)
		local fixture = (React.createElement(UiScaleRoot, {
			scale = scale,
		}, React.createElement("frame", {
			key = "Parent",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(PARENT_WIDTH, PARENT_HEIGHT),
		}, React.createElement(Scroller, {
			height = 200,
		}, React.createElement("frame", {
			key = "Content",
			Size = UDim2.fromOffset(300, TALL),
			BackgroundTransparency = 1,
		})))))
		local ltrWidth = 0
		withMounted(1200, 800, fixture, function(mounted)
			local frame = frameOf(mounted.host)
			settleFrames(10)
			ltrWidth = frame.AbsoluteSize.X
		end)
		withMounted(1200, 800, withDirection("rtl", fixture), function(mounted)
			local frame = frameOf(mounted.host)
			settleFrames(10)
			local content = findDescendant(frame, "ScrollerContent")
			assertNear(frame.AbsoluteSize.X, ltrWidth, 1, `scale {scale}: rtl auto width vs ltr`)
			assertNear(rect(content).right, rect(frame).right, 1, `scale {scale}: content right edge`)
		end)
	end
	function ScrollerRightToLeft:trackAndThumbLeft()
		withMounted(600, 400, withDirection("rtl", decorated()), function(mounted)
			local wrapper = waitForDescendant(mounted.host, "Scroller", function(gui)
				return gui.AbsoluteSize.X > 0
			end)
			local track = findDescendant(wrapper, "ScrollerTrack")
			local thumb = waitForDescendant(wrapper, "ScrollerThumb", function(gui)
				return gui.Visible
			end)
			Assert:equal(track.AnchorPoint, Vector2.new(0, 0))
			Assert:equal(track.Position, UDim2.new(0, 0, 0, 0))
			Assert:equal(thumb.AnchorPoint, Vector2.new(1, 0))
			Assert:equal(thumb.Position.X, UDim.new(0, THICKNESS))
			assertNear(rect(track).left, rect(wrapper).left, 1, "track on the left edge")
			assertNear(rect(thumb).left, rect(wrapper).left, 1, "thumb on the left edge")
		end)
	end
	function ScrollerRightToLeft:mirrorOffReverts()
		withMounted(1200, 800, withDirection("rtl", scroller({
			childHeight = TALL,
			mirror = false,
		})), function(mounted)
			local frame = frameOf(mounted.host)
			local content = settledContent(frame, true, 1)
			Assert:equal(frame.VerticalScrollBarPosition, Enum.VerticalScrollBarPosition.Right)
			assertNear(rect(content).left, rect(frame).left, 1, "content starts at the frame's left edge")
		end)
	end
	function ScrollerRightToLeft:nestedLtrRestores()
		withMounted(1200, 800, withDirection("rtl", withDirection("ltr", scroller({
			childHeight = TALL,
		}))), function(mounted)
			local frame = frameOf(mounted.host)
			settledContent(frame, true, 1)
			Assert:equal(frame.VerticalScrollBarPosition, Enum.VerticalScrollBarPosition.Right)
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the plain scroller is identical")
	local _descriptor = Test(ScrollerRightToLeft, "ltrUnchanged", {
		value = ScrollerRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		ScrollerRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(ScrollerRightToLeft, "ltrUnchanged", {
		value = ScrollerRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		ScrollerRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(ScrollerRightToLeft, "ltrUnchanged", {
		value = ScrollerRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		ScrollerRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the decorated scroller is identical")
	local _descriptor_3 = Test(ScrollerRightToLeft, "decoratedLtrUnchanged", {
		value = ScrollerRightToLeft.decoratedLtrUnchanged,
	})
	if _descriptor_3 then
		ScrollerRightToLeft.decoratedLtrUnchanged = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(ScrollerRightToLeft, "decoratedLtrUnchanged", {
		value = ScrollerRightToLeft.decoratedLtrUnchanged,
	})
	if _descriptor_4 then
		ScrollerRightToLeft.decoratedLtrUnchanged = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(ScrollerRightToLeft, "decoratedLtrUnchanged", {
		value = ScrollerRightToLeft.decoratedLtrUnchanged,
	})
	if _descriptor_5 then
		ScrollerRightToLeft.decoratedLtrUnchanged = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = Each({ { 1, "fill" }, { 1.5, "fill" }, { 1, "percent" }, { 1.5, "percent" } })
	local _decorator_6 = DisplayName("Under rtl an overflowing scroller stays as wide as its padded parent and its content ends on the frame's right edge")
	local _descriptor_6 = Test(ScrollerRightToLeft, "widthOverflowing", {
		value = ScrollerRightToLeft.widthOverflowing,
	})
	if _descriptor_6 then
		ScrollerRightToLeft.widthOverflowing = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_6(ScrollerRightToLeft, "widthOverflowing", {
		value = ScrollerRightToLeft.widthOverflowing,
	})
	if _descriptor_7 then
		ScrollerRightToLeft.widthOverflowing = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_5(ScrollerRightToLeft, "widthOverflowing", {
		value = ScrollerRightToLeft.widthOverflowing,
	})
	if _descriptor_8 then
		ScrollerRightToLeft.widthOverflowing = _descriptor_8.value
	end
	local _descriptor_9 = _decorator_4(ScrollerRightToLeft, "widthOverflowing", {
		value = ScrollerRightToLeft.widthOverflowing,
	})
	if _descriptor_9 then
		ScrollerRightToLeft.widthOverflowing = _descriptor_9.value
	end
	local _decorator_7 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_8 = Each({ { 1, "fill" }, { 1.5, "fill" }, { 1, "percent" }, { 1.5, "percent" } })
	local _decorator_9 = DisplayName("Under rtl a scroller with nothing to scroll stays as wide as its padded parent with full-width content")
	local _descriptor_10 = Test(ScrollerRightToLeft, "widthShort", {
		value = ScrollerRightToLeft.widthShort,
	})
	if _descriptor_10 then
		ScrollerRightToLeft.widthShort = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_9(ScrollerRightToLeft, "widthShort", {
		value = ScrollerRightToLeft.widthShort,
	})
	if _descriptor_11 then
		ScrollerRightToLeft.widthShort = _descriptor_11.value
	end
	local _descriptor_12 = _decorator_8(ScrollerRightToLeft, "widthShort", {
		value = ScrollerRightToLeft.widthShort,
	})
	if _descriptor_12 then
		ScrollerRightToLeft.widthShort = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_7(ScrollerRightToLeft, "widthShort", {
		value = ScrollerRightToLeft.widthShort,
	})
	if _descriptor_13 then
		ScrollerRightToLeft.widthShort = _descriptor_13.value
	end
	local _decorator_10 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_11 = Each({ { 1, 50 }, { 1.5, 50 }, { 1, 2000 }, { 1.5, 2000 } })
	local _decorator_12 = DisplayName("Under rtl with stableGutter the frame keeps the padded parent width and the gutter stays on the left")
	local _descriptor_14 = Test(ScrollerRightToLeft, "widthStableGutter", {
		value = ScrollerRightToLeft.widthStableGutter,
	})
	if _descriptor_14 then
		ScrollerRightToLeft.widthStableGutter = _descriptor_14.value
	end
	local _descriptor_15 = _decorator_12(ScrollerRightToLeft, "widthStableGutter", {
		value = ScrollerRightToLeft.widthStableGutter,
	})
	if _descriptor_15 then
		ScrollerRightToLeft.widthStableGutter = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_11(ScrollerRightToLeft, "widthStableGutter", {
		value = ScrollerRightToLeft.widthStableGutter,
	})
	if _descriptor_16 then
		ScrollerRightToLeft.widthStableGutter = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_10(ScrollerRightToLeft, "widthStableGutter", {
		value = ScrollerRightToLeft.widthStableGutter,
	})
	if _descriptor_17 then
		ScrollerRightToLeft.widthStableGutter = _descriptor_17.value
	end
	local _decorator_13 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_14 = Each({ { 1 }, { 1.5 } })
	local _decorator_15 = DisplayName("A height-only scroller that sizes its own width is exactly as wide under rtl as under ltr")
	local _descriptor_18 = Test(ScrollerRightToLeft, "autoWidthMatchesLtr", {
		value = ScrollerRightToLeft.autoWidthMatchesLtr,
	})
	if _descriptor_18 then
		ScrollerRightToLeft.autoWidthMatchesLtr = _descriptor_18.value
	end
	local _descriptor_19 = _decorator_15(ScrollerRightToLeft, "autoWidthMatchesLtr", {
		value = ScrollerRightToLeft.autoWidthMatchesLtr,
	})
	if _descriptor_19 then
		ScrollerRightToLeft.autoWidthMatchesLtr = _descriptor_19.value
	end
	local _descriptor_20 = _decorator_14(ScrollerRightToLeft, "autoWidthMatchesLtr", {
		value = ScrollerRightToLeft.autoWidthMatchesLtr,
	})
	if _descriptor_20 then
		ScrollerRightToLeft.autoWidthMatchesLtr = _descriptor_20.value
	end
	local _descriptor_21 = _decorator_13(ScrollerRightToLeft, "autoWidthMatchesLtr", {
		value = ScrollerRightToLeft.autoWidthMatchesLtr,
	})
	if _descriptor_21 then
		ScrollerRightToLeft.autoWidthMatchesLtr = _descriptor_21.value
	end
	local _decorator_16 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_17 = DisplayName("Under rtl the themed track sits on the left edge and the custom thumb is anchored to it")
	local _descriptor_22 = Test(ScrollerRightToLeft, "trackAndThumbLeft", {
		value = ScrollerRightToLeft.trackAndThumbLeft,
	})
	if _descriptor_22 then
		ScrollerRightToLeft.trackAndThumbLeft = _descriptor_22.value
	end
	local _descriptor_23 = _decorator_17(ScrollerRightToLeft, "trackAndThumbLeft", {
		value = ScrollerRightToLeft.trackAndThumbLeft,
	})
	if _descriptor_23 then
		ScrollerRightToLeft.trackAndThumbLeft = _descriptor_23.value
	end
	local _descriptor_24 = _decorator_16(ScrollerRightToLeft, "trackAndThumbLeft", {
		value = ScrollerRightToLeft.trackAndThumbLeft,
	})
	if _descriptor_24 then
		ScrollerRightToLeft.trackAndThumbLeft = _descriptor_24.value
	end
	local _decorator_18 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_19 = DisplayName("With mirror off under rtl the bar and gutter stay on the right")
	local _descriptor_25 = Test(ScrollerRightToLeft, "mirrorOffReverts", {
		value = ScrollerRightToLeft.mirrorOffReverts,
	})
	if _descriptor_25 then
		ScrollerRightToLeft.mirrorOffReverts = _descriptor_25.value
	end
	local _descriptor_26 = _decorator_19(ScrollerRightToLeft, "mirrorOffReverts", {
		value = ScrollerRightToLeft.mirrorOffReverts,
	})
	if _descriptor_26 then
		ScrollerRightToLeft.mirrorOffReverts = _descriptor_26.value
	end
	local _descriptor_27 = _decorator_18(ScrollerRightToLeft, "mirrorOffReverts", {
		value = ScrollerRightToLeft.mirrorOffReverts,
	})
	if _descriptor_27 then
		ScrollerRightToLeft.mirrorOffReverts = _descriptor_27.value
	end
	local _decorator_20 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_21 = DisplayName("A nested ltr provider inside an rtl root keeps the bar on the right")
	local _descriptor_28 = Test(ScrollerRightToLeft, "nestedLtrRestores", {
		value = ScrollerRightToLeft.nestedLtrRestores,
	})
	if _descriptor_28 then
		ScrollerRightToLeft.nestedLtrRestores = _descriptor_28.value
	end
	local _descriptor_29 = _decorator_21(ScrollerRightToLeft, "nestedLtrRestores", {
		value = ScrollerRightToLeft.nestedLtrRestores,
	})
	if _descriptor_29 then
		ScrollerRightToLeft.nestedLtrRestores = _descriptor_29.value
	end
	local _descriptor_30 = _decorator_20(ScrollerRightToLeft, "nestedLtrRestores", {
		value = ScrollerRightToLeft.nestedLtrRestores,
	})
	if _descriptor_30 then
		ScrollerRightToLeft.nestedLtrRestores = _descriptor_30.value
	end
	ScrollerRightToLeft = Tag("Studio")(ScrollerRightToLeft) or ScrollerRightToLeft
end
return ScrollerRightToLeft
