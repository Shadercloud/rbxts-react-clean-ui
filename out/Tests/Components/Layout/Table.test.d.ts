type WrapFlag = "unset" | "true" | "false";
declare class TableMountValidation {
    headerThenRowsInOrder(): void;
    columnCountMatchesData(): void;
    cellsContained(): void;
    explicitWidth(): void;
    cellTextUnwrapped(): void;
    headTextUnwrapped(): void;
    nestedCellUnwrapped(): void;
    cellOverrides(textWrap: WrapFlag, textWrapped: WrapFlag, expected: boolean): void;
    stringCellUnwrapped(): void;
    outsideCellWraps(): void;
    siblingTextWraps(): void;
}
export = TableMountValidation;
