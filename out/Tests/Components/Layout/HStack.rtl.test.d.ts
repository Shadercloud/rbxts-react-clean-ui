declare class HStackRightToLeft {
    ltrUnchanged(): void;
    ordersFromRight(): void;
    componentsFromRight(): void;
    explicitOrderKept(): void;
    explicitAlignmentFlips(): void;
    explicitRightAndCenter(): void;
    explicitMirrorOff(): void;
    mirrorOffReverts(): void;
    nestedLtrRestores(): void;
    wrapsFromRight(): void;
    componentLinesKeepOrder(): void;
    sharedParentKeepsOrder(): void;
    sharedParentMatchesLtr(): void;
    sharedParentNoWrapMatchesLtr(): void;
    rtlKeepsInstances(): void;
    directionSwitchKeepsInstances(): void;
}
export = HStackRightToLeft;
