import { TooltipPlacement } from "../../../Components/Interaction/Tooltip.placement";
declare class TooltipPlacementRightToLeft {
    mirrorsPlacement(placement: TooltipPlacement, expected: TooltipPlacement): void;
    keepsPlacementLtr(placement: TooltipPlacement): void;
    sideSwapsPhysical(placement: TooltipPlacement, physical: TooltipPlacement): void;
    leftOpensRight(): void;
    verticalUnchanged(placement: TooltipPlacement): void;
    leftFallsBack(): void;
    rightFallsBack(): void;
    autoTieBreak(): void;
    oversizeAlignsEnd(): void;
    clampUnchanged(left: number): void;
    omittedIsLtr(): void;
}
export = TooltipPlacementRightToLeft;
