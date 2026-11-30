import { Direction } from "../../../Interfaces/semantics";
declare class GridRightToLeftMeasure {
    passesAgree(direction: Direction, cols: number, count: number): void;
    switchMatchesFresh(from: Direction, to: Direction): void;
}
export = GridRightToLeftMeasure;
