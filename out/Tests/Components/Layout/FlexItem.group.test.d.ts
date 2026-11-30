type FlexAlign = "Left" | "Center" | "Right";
declare class FlexItemGroupValidation {
    growsInGroup(): void;
    alignInGroup(align: FlexAlign): void;
}
export = FlexItemGroupValidation;
