import { IconName } from "../../../Interfaces/";
declare class IconRightToLeft {
    ltrUnchanged(): void;
    pairSwaps(icon: IconName, partner: string): void;
    rotationNegated(): void;
    unpairedKept(): void;
    mirrorOffReverts(): void;
    spinningSwapsOnce(): void;
}
export = IconRightToLeft;
