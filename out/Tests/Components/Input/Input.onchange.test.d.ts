declare class InputOnChangeValidation {
    noChangeOnMount(): void;
    noChangeOnUpdate(): void;
    typedEditsReport(): void;
    rejectedNoReport(): void;
    clampReportsOnce(): void;
    invalidValueReverts(): void;
}
export = InputOnChangeValidation;
