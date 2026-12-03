-- Compiled with roblox-ts v3.0.0
local TS = _G[script]
local React = TS.import(script, TS.getModule(script, "@rbxts", "react"))
local CustomInputService = TS.import(script, script.Parent.Parent.Parent, "Helpers", "input.helper").CustomInputService
local SliderInputContext = React.createContext(CustomInputService)
return {
	SliderInputContext = SliderInputContext,
}
