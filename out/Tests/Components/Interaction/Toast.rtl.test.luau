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
local _Toast = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Interaction", "Toast")
local Toast = _Toast.Toast
local ToastContainer = _Toast.ToastContainer
local useToast = TS.import(script, script.Parent.Parent.Parent.Parent, "Contexts", "toast.context").useToast
local ToastProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "toast.provider").ToastProvider
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local waitForDescendant = _layout.waitForDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLeftOf = _direction.assertLeftOf
local assertLtrUnchanged = _direction.assertLtrUnchanged
local assertOrderedRightToLeft = _direction.assertOrderedRightToLeft
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local function toast(mirror)
	return React.createElement(Toast, {
		title = "Saved",
		description = "Your changes were written.",
		icon = "check",
		duration = math.huge,
		dismissible = true,
		onDismiss = function() end,
		mirror = mirror,
	})
end
local function ShowOnMount()
	local controller = useToast()
	React.useEffect(function()
		controller.show({
			title = "Queued",
			duration = math.huge,
			dismissible = false,
		})
	end, {})
	return nil
end
local function container(mirror)
	return React.createElement(ToastProvider, nil, React.createElement(ShowOnMount), React.createElement(ToastContainer, {
		mirror = mirror,
	}))
end
local function headerLayout(host)
	return findDescendant(guiNamed(host, "ToastHeader"), "HStack")
end
local function dismissSlot(host)
	return guiNamed(host, "ToastDismissButton").Parent
end
local function containerFrame(host)
	return waitForDescendant(host, "ToastContainer", function()
		return true
	end)
end
local ToastRightToLeft
do
	ToastRightToLeft = setmetatable({}, {
		__tostring = function()
			return "ToastRightToLeft"
		end,
	})
	ToastRightToLeft.__index = ToastRightToLeft
	function ToastRightToLeft.new(...)
		local self = setmetatable({}, ToastRightToLeft)
		return self:constructor(...) or self
	end
	function ToastRightToLeft:constructor()
	end
	function ToastRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 500,
			height = 300,
			build = function(mirror)
				return toast(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "ToastDismissButton")
			end,
			verify = function(host)
				local bar = findDescendant(host, "StatusBar")
				Assert:equal(headerLayout(host).HorizontalAlignment, Enum.HorizontalAlignment.Left)
				Assert:equal(guiNamed(host, "ToastIcon").LayoutOrder, 0)
				Assert:equal(guiNamed(host, "ToastTitle").LayoutOrder, 0)
				Assert:equal(dismissSlot(host).LayoutOrder, 0)
				Assert:equal(bar.AnchorPoint.X, 0)
				Assert:equal(bar.Position.X.Scale, 0)
			end,
		})
	end
	function ToastRightToLeft:containerLtrUnchanged()
		assertLtrUnchanged({
			width = 500,
			height = 300,
			build = function(mirror)
				return container(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "ToastTitle")
			end,
			options = {
				skip = function(instance)
					return instance.Name == "Toast"
				end,
			},
			verify = function(host)
				local frame = containerFrame(host)
				Assert:equal(frame.Position, UDim2.new(1, -5, 0, 5))
				Assert:equal(frame.AnchorPoint, Vector2.new(1, 0))
			end,
		})
	end
	function ToastRightToLeft:headerReversed()
		withMounted(500, 300, withDirection("rtl", toast()), function(mounted)
			local icon = guiNamed(mounted.host, "ToastIcon")
			local title = guiNamed(mounted.host, "ToastTitle")
			local dismiss = dismissSlot(mounted.host)
			Assert:equal(headerLayout(mounted.host).HorizontalAlignment, Enum.HorizontalAlignment.Right)
			Assert:equal(icon.LayoutOrder, -1)
			Assert:equal(title.LayoutOrder, -2)
			Assert:equal(dismiss.LayoutOrder, -3)
			assertOrderedRightToLeft({ icon, title, guiNamed(mounted.host, "ToastDismissButton") }, "icon, title, dismiss from the right")
		end)
	end
	function ToastRightToLeft:statusBarRight()
		withMounted(500, 300, withDirection("rtl", toast()), function(mounted)
			guiNamed(mounted.host, "ToastTitle")
			local bar = findDescendant(mounted.host, "StatusBar")
			Assert:equal(bar.AnchorPoint.X, 1)
			Assert:equal(bar.Position.X.Scale, 1)
		end)
	end
	function ToastRightToLeft:containerTopRight()
		withMounted(500, 300, withDirection("rtl", container()), function(mounted)
			guiNamed(mounted.host, "ToastTitle")
			local frame = containerFrame(mounted.host)
			Assert:equal(frame.Position, UDim2.fromOffset(5, 5))
			Assert:equal(frame.AnchorPoint, Vector2.new(0, 0))
		end)
	end
	function ToastRightToLeft:mirrorOffReverts()
		withMounted(500, 300, withDirection("rtl", toast(false)), function(mounted)
			assertLeftOf(guiNamed(mounted.host, "ToastIcon"), guiNamed(mounted.host, "ToastTitle"), "mirror off")
		end)
		withMounted(500, 300, withDirection("rtl", withDirection("ltr", container())), function(mounted)
			guiNamed(mounted.host, "ToastTitle")
			Assert:equal(containerFrame(mounted.host).Position, UDim2.new(1, -5, 0, 5))
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off a toast is identical")
	local _descriptor = Test(ToastRightToLeft, "ltrUnchanged", {
		value = ToastRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		ToastRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(ToastRightToLeft, "ltrUnchanged", {
		value = ToastRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		ToastRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(ToastRightToLeft, "ltrUnchanged", {
		value = ToastRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		ToastRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the toast container sits at the same corner")
	local _descriptor_3 = Test(ToastRightToLeft, "containerLtrUnchanged", {
		value = ToastRightToLeft.containerLtrUnchanged,
	})
	if _descriptor_3 then
		ToastRightToLeft.containerLtrUnchanged = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(ToastRightToLeft, "containerLtrUnchanged", {
		value = ToastRightToLeft.containerLtrUnchanged,
	})
	if _descriptor_4 then
		ToastRightToLeft.containerLtrUnchanged = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(ToastRightToLeft, "containerLtrUnchanged", {
		value = ToastRightToLeft.containerLtrUnchanged,
	})
	if _descriptor_5 then
		ToastRightToLeft.containerLtrUnchanged = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("Under rtl the header reads dismiss, title, icon from left to right")
	local _descriptor_6 = Test(ToastRightToLeft, "headerReversed", {
		value = ToastRightToLeft.headerReversed,
	})
	if _descriptor_6 then
		ToastRightToLeft.headerReversed = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(ToastRightToLeft, "headerReversed", {
		value = ToastRightToLeft.headerReversed,
	})
	if _descriptor_7 then
		ToastRightToLeft.headerReversed = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(ToastRightToLeft, "headerReversed", {
		value = ToastRightToLeft.headerReversed,
	})
	if _descriptor_8 then
		ToastRightToLeft.headerReversed = _descriptor_8.value
	end
	local _decorator_6 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_7 = DisplayName("Under rtl the status bar is anchored at the right edge")
	local _descriptor_9 = Test(ToastRightToLeft, "statusBarRight", {
		value = ToastRightToLeft.statusBarRight,
	})
	if _descriptor_9 then
		ToastRightToLeft.statusBarRight = _descriptor_9.value
	end
	local _descriptor_10 = _decorator_7(ToastRightToLeft, "statusBarRight", {
		value = ToastRightToLeft.statusBarRight,
	})
	if _descriptor_10 then
		ToastRightToLeft.statusBarRight = _descriptor_10.value
	end
	local _descriptor_11 = _decorator_6(ToastRightToLeft, "statusBarRight", {
		value = ToastRightToLeft.statusBarRight,
	})
	if _descriptor_11 then
		ToastRightToLeft.statusBarRight = _descriptor_11.value
	end
	local _decorator_8 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_9 = DisplayName("Under rtl the theme top-right toast container moves to the top left corner")
	local _descriptor_12 = Test(ToastRightToLeft, "containerTopRight", {
		value = ToastRightToLeft.containerTopRight,
	})
	if _descriptor_12 then
		ToastRightToLeft.containerTopRight = _descriptor_12.value
	end
	local _descriptor_13 = _decorator_9(ToastRightToLeft, "containerTopRight", {
		value = ToastRightToLeft.containerTopRight,
	})
	if _descriptor_13 then
		ToastRightToLeft.containerTopRight = _descriptor_13.value
	end
	local _descriptor_14 = _decorator_8(ToastRightToLeft, "containerTopRight", {
		value = ToastRightToLeft.containerTopRight,
	})
	if _descriptor_14 then
		ToastRightToLeft.containerTopRight = _descriptor_14.value
	end
	local _decorator_10 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_11 = DisplayName("With mirror off, or under a nested ltr provider, the icon leads the header and the container keeps its themed corner")
	local _descriptor_15 = Test(ToastRightToLeft, "mirrorOffReverts", {
		value = ToastRightToLeft.mirrorOffReverts,
	})
	if _descriptor_15 then
		ToastRightToLeft.mirrorOffReverts = _descriptor_15.value
	end
	local _descriptor_16 = _decorator_11(ToastRightToLeft, "mirrorOffReverts", {
		value = ToastRightToLeft.mirrorOffReverts,
	})
	if _descriptor_16 then
		ToastRightToLeft.mirrorOffReverts = _descriptor_16.value
	end
	local _descriptor_17 = _decorator_10(ToastRightToLeft, "mirrorOffReverts", {
		value = ToastRightToLeft.mirrorOffReverts,
	})
	if _descriptor_17 then
		ToastRightToLeft.mirrorOffReverts = _descriptor_17.value
	end
	ToastRightToLeft = Tag("Studio")(ToastRightToLeft) or ToastRightToLeft
end
return ToastRightToLeft
