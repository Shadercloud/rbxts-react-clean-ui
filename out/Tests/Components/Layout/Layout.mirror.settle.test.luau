-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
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
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local settleFrames = _layout.settleFrames
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertOrderedRightToLeft = _direction.assertOrderedRightToLeft
local guiNamed = _direction.guiNamed
local _mirror = TS.import(script, script.Parent.Parent.Parent, "Helpers", "mirror")
local CELLS = _mirror.CELLS
local HOST_HEIGHT = _mirror.HOST_HEIGHT
local MOUNT_WIDTH = _mirror.MOUNT_WIDTH
local UNIFORM_CELLS = _mirror.UNIFORM_CELLS
local WALK_FRAMES = _mirror.WALK_FRAMES
local assertSettled = _mirror.assertSettled
local cells = _mirror.cells
local describeTops = _mirror.describeTops
local layoutOrders = _mirror.layoutOrders
local lineTops = _mirror.lineTops
local ltrLineTops = _mirror.ltrLineTops
local mirroredOrders = _mirror.mirroredOrders
local stackApp = _mirror.stackApp
local walkWidths = _mirror.walkWidths
local LayoutMirrorSettle
do
	LayoutMirrorSettle = setmetatable({}, {
		__tostring = function()
			return "LayoutMirrorSettle"
		end,
	})
	LayoutMirrorSettle.__index = LayoutMirrorSettle
	function LayoutMirrorSettle.new(...)
		local self = setmetatable({}, LayoutMirrorSettle)
		return self:constructor(...) or self
	end
	function LayoutMirrorSettle:constructor()
	end
	function LayoutMirrorSettle:ordersFollowLtrLines(shape)
		local ltrTops = ltrLineTops(shape, CELLS)
		local step = 0
		withMounted(MOUNT_WIDTH, HOST_HEIGHT, stackApp("rtl", shape), function(mounted)
			guiNamed(mounted.host, "F")
			settleFrames(WALK_FRAMES)
			walkWidths(mounted, WALK_FRAMES, function(width)
				local orders = layoutOrders(mounted.host)
				local expected = mirroredOrders(ltrTops[step + 1])
				Assert["true"](Assert, orders == expected, `the {shape} rtl stack at {width}px has orders {orders}, expected {expected} from the ltr tops {describeTops(ltrTops[step + 1])}`)
				assertSettled(mounted, width, orders, describeTops(lineTops(mounted.host)))
				step += 1
			end)
		end)
	end
	function LayoutMirrorSettle:uniformMatchesLtr(shape)
		local ltrTops = ltrLineTops(shape, UNIFORM_CELLS)
		local step = 0
		withMounted(MOUNT_WIDTH, HOST_HEIGHT, stackApp("rtl", shape, true, UNIFORM_CELLS), function(mounted)
			guiNamed(mounted.host, "F")
			settleFrames(WALK_FRAMES)
			walkWidths(mounted, WALK_FRAMES, function(width)
				local tops = describeTops(lineTops(mounted.host))
				local orders = layoutOrders(mounted.host)
				local expectedTops = describeTops(ltrTops[step + 1])
				local expectedOrders = mirroredOrders(ltrTops[step + 1])
				local lines = {}
				Assert["true"](Assert, tops == expectedTops, `the {shape} rtl stack at {width}px has line tops {tops}, expected the ltr tops {expectedTops} (orders {orders})`)
				Assert["true"](Assert, orders == expectedOrders, `the {shape} rtl stack at {width}px has orders {orders}, expected {expectedOrders}`)
				for _, cell in cells(mounted.host) do
					local top = math.round(cell.AbsolutePosition.Y)
					local line = lines[top] or {}
					table.insert(line, cell)
					lines[top] = line
				end
				for top, line in lines do
					assertOrderedRightToLeft(line, `line at {top}px in the {shape} stack at {width}px`)
				end
				assertSettled(mounted, width, orders, tops)
				step += 1
			end)
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("After mount and each resize uneven rtl children carry the orders mirrored from the ltr line starts and stay put")
	local _decorator_2 = Each({ { "fixed" }, { "auto" } })
	local _descriptor = Test(LayoutMirrorSettle, "ordersFollowLtrLines", {
		value = LayoutMirrorSettle.ordersFollowLtrLines,
	})
	if _descriptor then
		LayoutMirrorSettle.ordersFollowLtrLines = _descriptor.value
	end
	local _descriptor_1 = _decorator_2(LayoutMirrorSettle, "ordersFollowLtrLines", {
		value = LayoutMirrorSettle.ordersFollowLtrLines,
	})
	if _descriptor_1 then
		LayoutMirrorSettle.ordersFollowLtrLines = _descriptor_1.value
	end
	local _descriptor_2 = _decorator_1(LayoutMirrorSettle, "ordersFollowLtrLines", {
		value = LayoutMirrorSettle.ordersFollowLtrLines,
	})
	if _descriptor_2 then
		LayoutMirrorSettle.ordersFollowLtrLines = _descriptor_2.value
	end
	local _descriptor_3 = _decorator(LayoutMirrorSettle, "ordersFollowLtrLines", {
		value = LayoutMirrorSettle.ordersFollowLtrLines,
	})
	if _descriptor_3 then
		LayoutMirrorSettle.ordersFollowLtrLines = _descriptor_3.value
	end
	local _decorator_3 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_4 = DisplayName("With equal widths the rtl stack breaks lines exactly where ltr does and fills each line from the right")
	local _decorator_5 = Each({ { "fixed" }, { "auto" } })
	local _descriptor_4 = Test(LayoutMirrorSettle, "uniformMatchesLtr", {
		value = LayoutMirrorSettle.uniformMatchesLtr,
	})
	if _descriptor_4 then
		LayoutMirrorSettle.uniformMatchesLtr = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_5(LayoutMirrorSettle, "uniformMatchesLtr", {
		value = LayoutMirrorSettle.uniformMatchesLtr,
	})
	if _descriptor_5 then
		LayoutMirrorSettle.uniformMatchesLtr = _descriptor_5.value
	end
	local _descriptor_6 = _decorator_4(LayoutMirrorSettle, "uniformMatchesLtr", {
		value = LayoutMirrorSettle.uniformMatchesLtr,
	})
	if _descriptor_6 then
		LayoutMirrorSettle.uniformMatchesLtr = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_3(LayoutMirrorSettle, "uniformMatchesLtr", {
		value = LayoutMirrorSettle.uniformMatchesLtr,
	})
	if _descriptor_7 then
		LayoutMirrorSettle.uniformMatchesLtr = _descriptor_7.value
	end
	LayoutMirrorSettle = Tag("Studio")(LayoutMirrorSettle) or LayoutMirrorSettle
end
return LayoutMirrorSettle
