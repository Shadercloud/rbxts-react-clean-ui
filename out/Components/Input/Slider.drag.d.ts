import React from "@rbxts/react";
import { CustomInputService } from "../../Helpers/input.helper";
type DragInputSignals = Pick<typeof CustomInputService, "InputChanged" | "InputEnded">;
export declare const SliderInputContext: React.Context<DragInputSignals>;
export {};
