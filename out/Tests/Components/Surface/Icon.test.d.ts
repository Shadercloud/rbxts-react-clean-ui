declare class IconMountValidation {
    defaultScaleSize(): void;
    scaleSize(scale: "sm" | "lg" | "xl", expected: number): void;
    explicitSize(): void;
    spinningWrapped(): void;
    spinSurvivesRerender(): void;
}
export = IconMountValidation;
