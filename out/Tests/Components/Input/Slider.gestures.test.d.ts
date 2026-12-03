declare class SliderGestures {
    ownsFinger(): void;
    mouseDrag(): void;
    seekNearest(rtl: boolean): void;
    trackOff(): void;
    cancelsDrag(reason: string): void;
}
export = SliderGestures;
