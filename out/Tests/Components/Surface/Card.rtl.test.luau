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
local Card = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Surface", "Card").Card
local Text = TS.import(script, script.Parent.Parent.Parent.Parent, "Components", "Typography", "Text").Text
local ThemeProvider = TS.import(script, script.Parent.Parent.Parent.Parent, "Providers", "theme.provider").ThemeProvider
local _Theme = TS.import(script, script.Parent.Parent.Parent.Parent, "Theme")
local DefaultTheme = _Theme.DefaultTheme
local extendTheme = _Theme.extendTheme
local _layout = TS.import(script, script.Parent.Parent.Parent, "Helpers", "layout")
local STUDIO_SKIP_MESSAGE = _layout.STUDIO_SKIP_MESSAGE
local findDescendant = _layout.findDescendant
local withMounted = _layout.withMounted
local _direction = TS.import(script, script.Parent.Parent.Parent, "Helpers", "direction")
local assertLtrUnchanged = _direction.assertLtrUnchanged
local guiNamed = _direction.guiNamed
local withDirection = _direction.withDirection
local CORNER_THEME = extendTheme(DefaultTheme, {
	components = {
		card = {
			header = {
				cornerRadius = {
					topLeft = "4px",
					topRight = "12px",
					bottomLeft = "0px",
					bottomRight = "6px",
				},
			},
		},
	},
})
local function card(mirror)
	return React.createElement(ThemeProvider, {
		theme = CORNER_THEME,
	}, React.createElement("frame", {
		key = "Area",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(400, 300),
	}, React.createElement(Card, {
		mirror = mirror,
		width = "100%",
	}, React.createElement(Card.Header, nil, React.createElement(Text, {
		name = "HeaderText",
		text = "Header",
		mirror = mirror,
	})), React.createElement(Card.Body, nil, React.createElement(Text, {
		name = "BodyText",
		text = "Body",
		mirror = mirror,
	})))))
end
local function headerCorners(host)
	return findDescendant(guiNamed(host, "CardHeader"), "Corners")
end
local CardRightToLeft
do
	CardRightToLeft = setmetatable({}, {
		__tostring = function()
			return "CardRightToLeft"
		end,
	})
	CardRightToLeft.__index = CardRightToLeft
	function CardRightToLeft.new(...)
		local self = setmetatable({}, CardRightToLeft)
		return self:constructor(...) or self
	end
	function CardRightToLeft:constructor()
	end
	function CardRightToLeft:ltrUnchanged()
		assertLtrUnchanged({
			width = 500,
			height = 400,
			build = function(mirror)
				return card(mirror)
			end,
			ready = function(mounted)
				return guiNamed(mounted.host, "BodyText")
			end,
			verify = function(host)
				local corners = headerCorners(host)
				Assert:equal(corners.TopLeftRadius, UDim.new(0, 4))
				Assert:equal(corners.TopRightRadius, UDim.new(0, 12))
				Assert:equal(corners.BottomRightRadius, UDim.new(0, 6))
			end,
		})
	end
	function CardRightToLeft:cornersSwap()
		withMounted(500, 400, withDirection("rtl", card()), function(mounted)
			local corners = headerCorners(mounted.host)
			Assert:equal(corners.TopLeftRadius, UDim.new(0, 12))
			Assert:equal(corners.TopRightRadius, UDim.new(0, 4))
			Assert:equal(corners.BottomLeftRadius, UDim.new(0, 6))
			Assert:equal(corners.BottomRightRadius, UDim.new(0, 0))
		end)
	end
	function CardRightToLeft:mirrorOffReverts()
		withMounted(500, 400, withDirection("rtl", card(false)), function(mounted)
			Assert:equal(headerCorners(mounted.host).TopLeftRadius, UDim.new(0, 4))
		end)
		withMounted(500, 400, withDirection("rtl", withDirection("ltr", card())), function(mounted)
			Assert:equal(headerCorners(mounted.host).TopLeftRadius, UDim.new(0, 4))
		end)
	end
	local _decorator = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_1 = DisplayName("With no provider, CleanUiProvider, an ltr provider or rtl with mirror off the card is identical")
	local _descriptor = Test(CardRightToLeft, "ltrUnchanged", {
		value = CardRightToLeft.ltrUnchanged,
	})
	if _descriptor then
		CardRightToLeft.ltrUnchanged = _descriptor.value
	end
	local _descriptor_1 = _decorator_1(CardRightToLeft, "ltrUnchanged", {
		value = CardRightToLeft.ltrUnchanged,
	})
	if _descriptor_1 then
		CardRightToLeft.ltrUnchanged = _descriptor_1.value
	end
	local _descriptor_2 = _decorator(CardRightToLeft, "ltrUnchanged", {
		value = CardRightToLeft.ltrUnchanged,
	})
	if _descriptor_2 then
		CardRightToLeft.ltrUnchanged = _descriptor_2.value
	end
	local _decorator_2 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_3 = DisplayName("Under rtl an asymmetric header swaps its left and right corner radii")
	local _descriptor_3 = Test(CardRightToLeft, "cornersSwap", {
		value = CardRightToLeft.cornersSwap,
	})
	if _descriptor_3 then
		CardRightToLeft.cornersSwap = _descriptor_3.value
	end
	local _descriptor_4 = _decorator_3(CardRightToLeft, "cornersSwap", {
		value = CardRightToLeft.cornersSwap,
	})
	if _descriptor_4 then
		CardRightToLeft.cornersSwap = _descriptor_4.value
	end
	local _descriptor_5 = _decorator_2(CardRightToLeft, "cornersSwap", {
		value = CardRightToLeft.cornersSwap,
	})
	if _descriptor_5 then
		CardRightToLeft.cornersSwap = _descriptor_5.value
	end
	local _decorator_4 = Skip(not Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	local _decorator_5 = DisplayName("With mirror off, or under a nested ltr provider, header corners stay as themed")
	local _descriptor_6 = Test(CardRightToLeft, "mirrorOffReverts", {
		value = CardRightToLeft.mirrorOffReverts,
	})
	if _descriptor_6 then
		CardRightToLeft.mirrorOffReverts = _descriptor_6.value
	end
	local _descriptor_7 = _decorator_5(CardRightToLeft, "mirrorOffReverts", {
		value = CardRightToLeft.mirrorOffReverts,
	})
	if _descriptor_7 then
		CardRightToLeft.mirrorOffReverts = _descriptor_7.value
	end
	local _descriptor_8 = _decorator_4(CardRightToLeft, "mirrorOffReverts", {
		value = CardRightToLeft.mirrorOffReverts,
	})
	if _descriptor_8 then
		CardRightToLeft.mirrorOffReverts = _descriptor_8.value
	end
	CardRightToLeft = Tag("Studio")(CardRightToLeft) or CardRightToLeft
end
return CardRightToLeft
