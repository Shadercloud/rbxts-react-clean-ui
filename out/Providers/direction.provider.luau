-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local DirectionContext = TS.import(script, script.Parent.Parent, "Contexts", "direction.context").DirectionContext
local function DirectionProvider(props)
	return React.createElement(DirectionContext.Provider, {
		value = props.direction,
	}, props.children)
end
return {
	DirectionProvider = DirectionProvider,
}
