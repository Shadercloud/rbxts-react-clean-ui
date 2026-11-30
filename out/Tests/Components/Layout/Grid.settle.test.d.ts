import { Direction } from "../../../Interfaces/semantics";
declare class GridSettles {
    settlesInCard(themeName: string, direction: Direction): void;
    settlesWhenLockMovesWidth(direction: Direction): void;
}
export = GridSettles;
