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
local Pagination = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Layout", "Pagination").Pagination
local DefaultIconSet = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme").DefaultIconSet
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local assertOrderedLeftToRight = _direction.assertOrderedLeftToRight
local assertOrderedRightToLeft = _direction.assertOrderedRightToLeft
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local WIDTH = 600
local HEIGHT = 200
local function pagination(mirror)
	return React.createElement("frame", {
		key = "Area",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}, React.createElement(Pagination, {
		page = 3,
		totalPages = 5,
		mirror = mirror,
		onPageChange = function() end,
	}))
end
local function iconImage(name)
	return `rbxassetid://{DefaultIconSet[name]}`
end
local function arrowOf(host, button)
	return findDescendant(guiNamed(host, button), "PaginationIcon")
end
local function pages(host)
	local _exp = { 1, 2, 3, 4, 5 }
	-- ▼ ReadonlyArray.map ▼
	local _newValue = table.create(#_exp)
	local _callback = function(page)
		return guiNamed(host, `PaginationItem-{page}`)
	end
	for _k, _v in _exp do
		_newValue[_k] = _callback(_v, _k - 1, _exp)
	end
	-- ▲ ReadonlyArray.map ▲
	return _newValue
end
local PaginationRightToLeft
do
	PaginationRightToLeft = setmetatable({}, {
		__tostring = function()
			return "PaginationRightToLeft"
		end,
	})
	PaginationRightToLeft.__index = PaginationRightToLeft
	function PaginationRightToLeft.new(...)
		local self = setmetatable({}, PaginationRightToLeft)
		return self:constructor(...) or self
	end
	function PaginationRightToLeft:constructor()
	end
	function PaginationRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = WIDTH,
			height = HEIGHT,
			build = function(mirror)
				return pagination(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "PaginationItem-5")
			end,
			verify = function(host)
				Assert:equal(arrowOf(host, "PaginationPrev").Image, iconImage("chevron-left"))
				Assert:equal(arrowOf(host, "PaginationNext").Image, iconImage("chevron-right"))
				local _array = { guiNamed(host, "PaginationPrev") }
				local _length = #_array
				local _array_1 = pages(host)
				local _Length = #_array_1
				table.move(_array_1, 1, _Length, _length + 1, _array)
				_length += _Length
				_array[_length + 1] = guiNamed(host, "PaginationNext")
				assertOrderedLeftToRight(_array, "ltr pagination")
			end,
		})
	end
	function PaginationRightToLeft:mirroredOrder()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", pagination()), function(mounted)
			local prev = guiNamed(mounted.host, "PaginationPrev")
			local nextButton = guiNamed(mounted.host, "PaginationNext")
			local list = guiNamed(mounted.host, "PaginationList")
			local _array = { prev }
			local _length = #_array
			local _array_1 = pages(mounted.host)
			local _Length = #_array_1
			table.move(_array_1, 1, _Length, _length + 1, _array)
			_length += _Length
			_array[_length + 1] = nextButton
			assertOrderedRightToLeft(_array, "rtl pagination")
			Assert:equal(prev.LayoutOrder, 0)
			Assert:equal(list.LayoutOrder, -1)
			Assert:equal(nextButton.LayoutOrder, -2)
		end)
	end
	function PaginationRightToLeft:arrowsSwap()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", pagination()), function(mounted)
			Assert:equal(arrowOf(mounted.host, "PaginationPrev").Image, iconImage("chevron-right"))
			Assert:equal(arrowOf(mounted.host, "PaginationNext").Image, iconImage("chevron-left"))
		end)
	end
	function PaginationRightToLeft:mirrorOffReverts()
		withMounted(WIDTH, HEIGHT, withDirection("rtl", pagination(false)), function(mounted)
			local _array = { guiNamed(mounted.host, "PaginationPrev") }
			local _length = #_array
			local _array_1 = pages(mounted.host)
			local _Length = #_array_1
			table.move(_array_1, 1, _Length, _length + 1, _array)
			_length += _Length
			_array[_length + 1] = guiNamed(mounted.host, "PaginationNext")
			assertOrderedLeftToRight(_array, "mirror off")
			Assert:equal(arrowOf(mounted.host, "PaginationPrev").Image, iconImage("chevron-left"))
		end)
		withMounted(WIDTH, HEIGHT, withDirection("rtl", withDirection("ltr", pagination())), function(mounted)
			assertOrderedLeftToRight(pages(mounted.host), "nested ltr")
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the pagination is identical")
	local _descriptor = Test(PaginationRightToLeft, "ltrUnchanged", {
		value = PaginationRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		PaginationRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(PaginationRightToLeft, "ltrUnchanged", {
		value = PaginationRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		PaginationRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(PaginationRightToLeft, "ltrUnchanged", {
		value = PaginationRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		PaginationRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl Prev is on the right, Next on the left and page 1 is the rightmost page")
	local _descriptor_3 = Test(PaginationRightToLeft, "mirroredOrder", {
		value = PaginationRightToLeft.mirroredOrder,
	})
	if _descriptor_3 then
		PaginationRightToLeft.mirroredOrder = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(PaginationRightToLeft, "mirroredOrder", {
		value = PaginationRightToLeft.mirroredOrder,
	})
	if _descriptor_4 then
		PaginationRightToLeft.mirroredOrder = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(PaginationRightToLeft, "mirroredOrder", {
		value = PaginationRightToLeft.mirroredOrder,
	})
	if _descriptor_5 then
		PaginationRightToLeft.mirroredOrder = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl Prev shows chevron-right and Next chevron-left so each arrow points outward")
	local _descriptor_6 = Test(PaginationRightToLeft, "arrowsSwap", {
		value = PaginationRightToLeft.arrowsSwap,
	})
	if _descriptor_6 then
		PaginationRightToLeft.arrowsSwap = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(PaginationRightToLeft, "arrowsSwap", {
		value = PaginationRightToLeft.arrowsSwap,
	})
	if _descriptor_7 then
		PaginationRightToLeft.arrowsSwap = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(PaginationRightToLeft, "arrowsSwap", {
		value = PaginationRightToLeft.arrowsSwap,
	})
	if _descriptor_8 then
		PaginationRightToLeft.arrowsSwap = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("With mirror off, or under a nested ltr provider, pages run left to right with chevron-left on Prev")
	local _descriptor_9 = Test(PaginationRightToLeft, "mirrorOffReverts", {
		value = PaginationRightToLeft.mirrorOffReverts,
	})
	if _descriptor_9 then
		PaginationRightToLeft.mirrorOffReverts = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(PaginationRightToLeft, "mirrorOffReverts", {
		value = PaginationRightToLeft.mirrorOffReverts,
	})
	if _descriptor_10 then
		PaginationRightToLeft.mirrorOffReverts = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(PaginationRightToLeft, "mirrorOffReverts", {
		value = PaginationRightToLeft.mirrorOffReverts,
	})
	if _descriptor_11 then
		PaginationRightToLeft.mirrorOffReverts = _descriptor_11.value
	end
	PaginationRightToLeft = Tag("Studio")(PaginationRightToLeft) or PaginationRightToLeft
end
return PaginationRightToLeft
