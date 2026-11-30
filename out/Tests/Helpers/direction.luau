-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local Assert = TS.import(script, TS.getModule(script, "@rbxts", "lunit").out).Assert
local CleanUiProvider = TS.import(script, script.Parent.Parent.Parent, "Providers", "app.provider").CleanUiProvider
local DirectionProvider = TS.import(script, script.Parent.Parent.Parent, "Providers", "direction.provider").DirectionProvider
local ModalProvider = TS.import(script, script.Parent.Parent.Parent, "Providers", "modal.provider").ModalProvider
local OverlayProvider = TS.import(script, script.Parent.Parent.Parent, "Providers", "overlay.provider").OverlayProvider
local RegistryProvider = TS.import(script, script.Parent.Parent.Parent, "Providers", "registry.provider").RegistryProvider
local ToastProvider = TS.import(script, script.Parent.Parent.Parent, "Providers", "toast.provider").ToastProvider
local DefaultTheme = TS.import(script, script.Parent.Parent.Parent, "Theme").DefaultTheme
local _layout = TS.import(script, script.Parent, "layout")
local describeGui = _layout.describeGui
local formatRect = _layout.formatRect
local mountInScreenGui = _layout.mountInScreenGui
local rect = _layout.rect
local settleFrames = _layout.settleFrames
local waitForLayout = _layout.waitForLayout
local SNAPSHOT_PROPERTIES = { "Visible", "Position", "AnchorPoint", "Size", "AutomaticSize", "LayoutOrder", "ZIndex", "Rotation", "FillDirection", "HorizontalAlignment", "VerticalAlignment", "HorizontalFlex", "SortOrder", "Wraps", "Padding", "StartCorner", "FillDirectionMaxCells", "CellSize", "CellPadding", "PaddingLeft", "PaddingRight", "PaddingTop", "PaddingBottom", "TopLeftRadius", "TopRightRadius", "BottomLeftRadius", "BottomRightRadius", "CornerRadius", "Offset", "Text", "TextXAlignment", "TextYAlignment", "TextDirection", "Image", "VerticalScrollBarPosition", "VerticalScrollBarInset", "ScrollBarThickness", "CanvasSize", "FlexMode", "MinSize", "MaxSize" }
local ALL_VARIANTS = { "none", "cleanUi", "ltrProvider", "rtlNoMirror" }
local PROVIDER_VARIANTS = { "none", "cleanUi", "ltrProvider" }
local function formatValue(value)
	local _value = value
	if type(_value) == "number" then
		return string.format("%.3f", value)
	end
	local _value_1 = value
	if typeof(_value_1) == "Instance" then
		return `Instance({value.Name})`
	end
	return tostring(value)
end
local function readProperty(instance, property)
	local ok, value = pcall(function()
		return instance[property]
	end)
	if not ok or typeof(value) == "RBXScriptSignal" or type(value) == "function" then
		return { false, nil }
	end
	return { true, value }
end
local function snapshotTree(root, options)
	if options == nil then
		options = {}
	end
	local _set = {}
	for _, _v in options.ignore or {} do
		_set[_v] = true
	end
	local ignore = _set
	local geometry = options.geometry ~= false
	local origin = if root:IsA("GuiObject") then root.AbsolutePosition else Vector2.zero
	local lines = {}
	local visit
	visit = function(instance, path)
		local _arg0 = `{path} class`
		local _className = instance.ClassName
		lines[_arg0] = _className
		for _, property in SNAPSHOT_PROPERTIES do
			if ignore[property] ~= nil then
				continue
			end
			local _binding = readProperty(instance, property)
			local ok = _binding[1]
			local value = _binding[2]
			if ok then
				local _arg0_1 = `{path} {property}`
				local _arg1 = formatValue(value)
				lines[_arg0_1] = _arg1
			end
		end
		if geometry and instance:IsA("GuiObject") and instance.Visible then
			local position = instance.AbsolutePosition - origin
			local size = instance.AbsoluteSize
			local _arg0_1 = `{path} @rect`
			local _arg1 = string.format("%.1f,%.1f %.1fx%.1f", position.X, position.Y, size.X, size.Y)
			lines[_arg0_1] = _arg1
		end
		local seen = {}
		for _, child in instance:GetChildren() do
			if options.skip ~= nil and options.skip(child) then
				continue
			end
			local label = `{child.Name}:{child.ClassName}`
			local _condition = seen[label]
			if _condition == nil then
				_condition = 0
			end
			local index = _condition
			local _arg1 = index + 1
			seen[label] = _arg1
			visit(child, `{path}/{label}#{index}`)
		end
	end
	visit(root, root.Name)
	return lines
end
local function diffSnapshots(expected, actual, limit)
	if limit == nil then
		limit = 8
	end
	local differences = {}
	for key, value in expected do
		local other = actual[key]
		if other == nil then
			local _arg0 = `missing {key} (expected {value})`
			table.insert(differences, _arg0)
		elseif other ~= value then
			local _arg0 = `{key}: expected {value}, got {other}`
			table.insert(differences, _arg0)
		end
	end
	for key, value in actual do
		if not (expected[key] ~= nil) then
			local _arg0 = `extra {key} = {value}`
			table.insert(differences, _arg0)
		end
	end
	table.sort(differences)
	local shown = {}
	for _, line in differences do
		if #shown >= limit then
			break
		end
		table.insert(shown, line)
	end
	if #differences > limit then
		local _arg0 = `... and {#differences - limit} more`
		table.insert(shown, _arg0)
	end
	return shown
end
local function assertSnapshotsEqual(expected, actual, label)
	local differences = diffSnapshots(expected, actual)
	Assert["true"](Assert, #differences == 0, `{label}: instance tree differs from the baseline:\n  {table.concat(differences, "\n  ")}`)
end
local function providerStack(children)
	return React.createElement(RegistryProvider, {}, React.createElement(OverlayProvider, {}, React.createElement(ModalProvider, {}, React.createElement(ToastProvider, {}, children))))
end
local function withDirection(direction, element)
	return React.createElement(DirectionProvider, {
		direction = direction,
	}, element)
end
local function inProviders(element, direction)
	local stacked = providerStack(element)
	return if direction == nil then stacked else withDirection(direction, stacked)
end
local function variantElement(variant, build)
	repeat
		if variant == "none" then
			return providerStack(build())
		end
		if variant == "cleanUi" then
			return React.createElement(CleanUiProvider, {
				theme = DefaultTheme,
				toasts = false,
			}, build())
		end
		if variant == "ltrProvider" then
			return withDirection("ltr", providerStack(build()))
		end
		if variant == "rtlNoMirror" then
			return withDirection("rtl", providerStack(build(false)))
		end
		if variant == "rtl" then
			return withDirection("rtl", providerStack(build()))
		end
	until true
end
local function waitForAnyGui(host)
	return waitForLayout(function()
		for _, descendant in host:GetDescendants() do
			if descendant:IsA("GuiObject") and descendant.AbsoluteSize.X > 0 and descendant.AbsoluteSize.Y > 0 then
				return descendant
			end
		end
		return nil
	end, `Timed out waiting for anything to render under {host:GetFullName()}`)
end
local function captureVariant(variant, spec, inspect)
	local mounted = mountInScreenGui(spec.width, spec.height, variantElement(variant, spec.build))
	local _exitType, _returns = TS.try(function()
		waitForAnyGui(mounted.host)
		local _result = spec.ready
		if _result ~= nil then
			_result(mounted)
		end
		local _condition = spec.settle
		if _condition == nil then
			_condition = 6
		end
		settleFrames(_condition)
		local snapshot = snapshotTree(mounted.host, spec.options)
		local _result_1 = inspect
		if _result_1 ~= nil then
			_result_1(mounted)
		end
		return TS.TRY_RETURN, { snapshot }
	end, nil, function()
		mounted.unmount()
	end)
	if _exitType then
		return unpack(_returns)
	end
end
local assertLtrDefaults
local function assertLtrUnchanged(spec)
	local variants = spec.variants or ALL_VARIANTS
	local baseline = captureVariant("none", spec, function(mounted)
		assertLtrDefaults(mounted.host)
		local _result = spec.verify
		if _result ~= nil then
			_result(mounted.host)
		end
	end)
	for _, variant in variants do
		if variant == "none" then
			continue
		end
		local snapshot = captureVariant(variant, spec)
		assertSnapshotsEqual(baseline, snapshot, `variant {variant}`)
	end
	if spec.rtlDiffers ~= false then
		local mirrored = captureVariant("rtl", spec)
		Assert["true"](Assert, #diffSnapshots(baseline, mirrored) > 0, "Expected the mirrored rtl tree to differ from the ltr baseline, so the snapshot covers the properties rtl changes")
	end
end
function assertLtrDefaults(root)
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("TextLabel") or descendant:IsA("TextBox") or descendant:IsA("TextButton") then
			Assert:equal(descendant.TextDirection, Enum.TextDirection.Auto, `Expected {descendant:GetFullName()} to keep the engine default TextDirection Auto under ltr`)
		end
		if descendant:IsA("ScrollingFrame") then
			Assert:equal(descendant.VerticalScrollBarPosition, Enum.VerticalScrollBarPosition.Right, `Expected {descendant:GetFullName()} to keep its scroll bar on the right under ltr`)
		end
		if descendant:IsA("UIGridLayout") then
			Assert:equal(descendant.StartCorner, Enum.StartCorner.TopLeft, `Expected {descendant:GetFullName()} to keep StartCorner TopLeft under ltr`)
		end
		if descendant:IsA("GuiObject") then
			Assert["true"](Assert, descendant.LayoutOrder >= 0, `Expected {descendant:GetFullName()} to have no negative LayoutOrder under ltr, got {descendant.LayoutOrder}`)
		end
	end
end
local function guiNamed(root, name)
	return waitForLayout(function()
		local found = root:FindFirstChild(name, true)
		return if found ~= nil and found:IsA("GuiObject") and found.AbsoluteSize.X > 0 then found else nil
	end, `Timed out waiting for a laid-out GuiObject named "{name}" under {root:GetFullName()}`)
end
local function assertLeftOf(left, right, label)
	local leftRect = rect(left)
	local rightRect = rect(right)
	Assert["true"](Assert, leftRect.centerX < rightRect.centerX - 0.5, `{label}: expected {describeGui(left)} {formatRect(leftRect)} to sit left of {describeGui(right)} {formatRect(rightRect)}`)
end
local function assertOrderedRightToLeft(items, label)
	for index = 1, #items - 1 do
		assertLeftOf(items[index + 1], items[index], `{label} (item {index + 1} vs {index})`)
	end
end
local function assertOrderedLeftToRight(items, label)
	for index = 1, #items - 1 do
		assertLeftOf(items[index], items[index + 1], `{label} (item {index} vs {index + 1})`)
	end
end
local function assertNear(actual, expected, tolerance, label)
	Assert["true"](Assert, math.abs(actual - expected) <= tolerance, `{label}: expected {expected} (within {tolerance}), got {actual}`)
end
local function directChildNamed(parent, name)
	local found = parent:FindFirstChild(name)
	Assert:notUndefined(found, `Expected {parent:GetFullName()} to have a direct child named "{name}"`)
	return found
end
local function textObjects(root)
	local found = {}
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("TextLabel") or descendant:IsA("TextBox") or descendant:IsA("TextButton") then
			table.insert(found, descendant)
		end
	end
	return found
end
return {
	snapshotTree = snapshotTree,
	diffSnapshots = diffSnapshots,
	assertSnapshotsEqual = assertSnapshotsEqual,
	withDirection = withDirection,
	inProviders = inProviders,
	variantElement = variantElement,
	waitForAnyGui = waitForAnyGui,
	captureVariant = captureVariant,
	assertLtrUnchanged = assertLtrUnchanged,
	assertLtrDefaults = assertLtrDefaults,
	guiNamed = guiNamed,
	assertLeftOf = assertLeftOf,
	assertOrderedRightToLeft = assertOrderedRightToLeft,
	assertOrderedLeftToRight = assertOrderedLeftToRight,
	assertNear = assertNear,
	directChildNamed = directChildNamed,
	textObjects = textObjects,
	SNAPSHOT_PROPERTIES = SNAPSHOT_PROPERTIES,
	ALL_VARIANTS = ALL_VARIANTS,
	PROVIDER_VARIANTS = PROVIDER_VARIANTS,
}
