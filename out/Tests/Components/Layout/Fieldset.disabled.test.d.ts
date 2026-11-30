declare class FieldsetDisabledValidation {
    checkboxInert(): void;
    switchInert(): void;
    inputInert(): void;
    textareaInert(): void;
    selectInert(): void;
    labelGated(variant: string, disabled: boolean, expected: number): void;
    eitherDisables(variant: string, own: boolean, fieldset: boolean, enabled: boolean): void;
}
export = FieldsetDisabledValidation;
