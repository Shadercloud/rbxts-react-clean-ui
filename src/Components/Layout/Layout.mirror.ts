import React from "@rbxts/react";
import type { DirectionValue } from "../../Contexts/direction.context";
import { PositionElementProps } from "../../Interfaces";
import type { HorizontalSide } from "../../Interfaces/semantics";

const ORDERABLE_HOST_TYPES = new Set<string>([
    "frame",
    "textlabel",
    "textbutton",
    "textbox",
    "imagelabel",
    "imagebutton",
    "scrollingframe",
    "viewportframe",
    "videoframe",
    "canvasgroup",
]);

function isOrderable(element: React.ReactElement): boolean {
    if (element.type === React.Fragment) {
        return false;
    }

    if (typeIs(element.type, "string")) {
        return ORDERABLE_HOST_TYPES.has(element.type.lower());
    }

    return true;
}

type ChildEntry = [key: string | number, value: React.ReactNode];

function sortEntries(entries: Array<ChildEntry>) {
    entries.sort(([a], [b]) => {
        if (typeIs(a, "number") && typeIs(b, "number")) {
            return a < b;
        }

        if (typeIs(a, "number")) {
            return true;
        }

        if (typeIs(b, "number")) {
            return false;
        }

        return tostring(a) < tostring(b);
    });
}

function mapOrderable(
    children: React.ReactNode,
    transform: (element: React.ReactElement, index: number) => React.ReactNode,
): React.ReactNode {
    let index = 0;

    const visit = (node: React.ReactNode): React.ReactNode => {
        if (React.isValidElement(node)) {
            if (!isOrderable(node)) {
                return node;
            }

            return transform(node, index++);
        }

        if (!typeIs(node, "table")) {
            return node;
        }

        const source = node as unknown as Map<string | number, React.ReactNode>;
        const entries = new Array<ChildEntry>();

        for (const [key, value] of pairs(source)) {
            entries.push([key, value]);
        }

        sortEntries(entries);

        const result = table.clone(source);
        const list = result as unknown as Array<React.ReactNode>;

        for (const [key, value] of entries) {
            const mapped = visit(value);

            if (typeIs(key, "number") && list[key - 1] === value) {
                list[key - 1] = mapped;
            } else {
                result.set(key, mapped);
            }
        }

        return result as unknown as React.ReactNode;
    };

    return visit(children);
}

function countOrderable(children: React.ReactNode): number {
    let count = 0;

    mapOrderable(children, (element) => {
        count++;
        return element;
    });

    return count;
}

const SINGLE_LINE: ReadonlyArray<number> = [0];

function lineEnd(index: number, count: number, lineStarts: ReadonlyArray<number>): [number, number] {
    let start = 0;
    let finish = count - 1;

    for (const lineStart of lineStarts) {
        if (lineStart <= index) {
            start = lineStart;
        } else {
            finish = lineStart - 1;
            break;
        }
    }

    return [start, finish];
}

function lineOrder(index: number, count: number, lineStarts: ReadonlyArray<number>): number {
    const [start, finish] = lineEnd(index, count, lineStarts);
    const [, firstFinish] = lineEnd(0, count, lineStarts);

    return start + finish - index - firstFinish;
}

function shouldReorder(children: React.ReactNode, count: number, lineStarts: ReadonlyArray<number>): boolean {
    const explicit = new Array<number>();
    const injected = new Set<number>();

    mapOrderable(children, (element, index) => {
        const order = (element.props as { LayoutOrder?: unknown }).LayoutOrder;

        if (order === undefined) {
            injected.add(lineOrder(index, count, lineStarts));
        } else if (typeIs(order, "number")) {
            explicit.push(order);
        }

        return element;
    });

    if (injected.size() === 0) {
        return false;
    }

    for (const order of explicit) {
        if (injected.has(order)) {
            return false;
        }
    }

    return true;
}

function ownsHost(layout: UIListLayout, count: number): boolean {
    const host = layout.Parent;

    if (host === undefined) {
        return false;
    }

    let items = 0;

    for (const child of host.GetChildren()) {
        if (child !== layout && child.IsA("UIGridStyleLayout")) {
            return false;
        }

        if (child.IsA("GuiObject")) {
            items++;
        }
    }

    return items <= count;
}

export function mirrorChildOrder(
    children: React.ReactNode,
    dir: DirectionValue,
    lineStarts: ReadonlyArray<number> = SINGLE_LINE,
): React.ReactNode {
    if (!dir.mirrored) {
        return children;
    }

    const count = countOrderable(children);

    return mapOrderable(children, (element, index) => {
        const props = element.props as { LayoutOrder?: unknown };

        if (props.LayoutOrder !== undefined) {
            return element;
        }

        return React.cloneElement(element as React.ReactElement<{ LayoutOrder?: number }>, {
            LayoutOrder: lineOrder(index, count, lineStarts),
        });
    });
}

interface MeasuredItem {
    item: GuiObject;
    index: number;
}

interface MeasuredRow {
    top: number;
    bottom: number;
    first: number;
}

function measureRows(items: Array<MeasuredItem>): Array<MeasuredRow> {
    const entries = items.map((entry) => ({
        index: entry.index,
        top: entry.item.AbsolutePosition.Y,
        bottom: entry.item.AbsolutePosition.Y + entry.item.AbsoluteSize.Y,
    }));

    entries.sort((a, b) => a.top < b.top);

    const rows = new Array<MeasuredRow>();

    for (const entry of entries) {
        const row = rows[rows.size() - 1];

        if (row !== undefined && (entry.top <= row.top + 0.5 || entry.top < row.bottom - 0.5)) {
            row.bottom = math.max(row.bottom, entry.bottom);
            row.first = math.min(row.first, entry.index);
        } else {
            rows.push({ top: entry.top, bottom: entry.bottom, first: entry.index });
        }
    }

    return rows;
}

function probeLineStarts(
    layout: UIListLayout,
    count: number,
    lineStarts: ReadonlyArray<number>,
): ReadonlyArray<number> | undefined {
    const host = layout.Parent;

    if (host === undefined) {
        return undefined;
    }

    const indexByOrder = new Map<number, number>();

    for (let index = 0; index < count; index++) {
        indexByOrder.set(lineOrder(index, count, lineStarts), index);
    }

    const items = new Array<MeasuredItem>();
    const seen = new Set<number>();

    for (const child of host.GetChildren()) {
        if (!child.IsA("GuiObject") || !child.Visible) {
            continue;
        }

        const index = indexByOrder.get(child.LayoutOrder);

        if (index === undefined) {
            continue;
        }

        if (seen.has(index)) {
            return undefined;
        }

        seen.add(index);
        items.push({ item: child, index });
    }

    if (items.size() < 2) {
        return SINGLE_LINE;
    }

    if (lineStarts.size() === 1 && measureRows(items).size() === 1) {
        return SINGLE_LINE;
    }

    const orders = items.map((entry) => entry.item.LayoutOrder);

    for (const entry of items) {
        entry.item.LayoutOrder = entry.index - count;
    }

    let rows: Array<MeasuredRow>;

    try {
        rows = measureRows(items);
    } finally {
        items.forEach((entry, position) => {
            entry.item.LayoutOrder = orders[position];
        });
    }

    const starts = rows.map((row) => row.first);

    starts.sort((a, b) => a < b);
    starts[0] = 0;

    return starts;
}

function sameLines(a: ReadonlyArray<number>, b: ReadonlyArray<number>): boolean {
    if (a.size() !== b.size()) {
        return false;
    }

    for (let index = 0; index < a.size(); index++) {
        if (a[index] !== b[index]) {
            return false;
        }
    }

    return true;
}

function hostSize(host: Instance): Vector2 {
    return host.IsA("GuiObject") ? host.AbsoluteSize : Vector2.zero;
}

const PROBE_PASSES = 2;

function sameSize(a: Vector2 | undefined, b: Vector2 | undefined): boolean {
    return a === b || (a !== undefined && b !== undefined && a.X === b.X && a.Y === b.Y);
}

export function useMirroredChildOrder(
    children: React.ReactNode,
    dir: DirectionValue,
    wraps: boolean,
): [React.ReactNode, React.MutableRefObject<UIListLayout | undefined>] {
    const layoutRef = React.useRef<UIListLayout>();
    const [owned, setOwned] = React.useState(false);
    const [lineStarts, setLineStarts] = React.useState<ReadonlyArray<number>>(SINGLE_LINE);
    const count = dir.mirrored ? countOrderable(children) : 0;
    const starts = wraps ? lineStarts : SINGLE_LINE;
    const reorders = dir.mirrored && shouldReorder(children, count, starts);
    const active = reorders && owned;
    const measuring = active && wraps;
    const measured = React.useRef<[Vector2, Vector2]>();
    const measure = React.useRef<() => void>();
    const check = React.useRef<() => void>();
    const probing = React.useRef(false);

    check.current = () => {
        const layout = layoutRef.current;
        const nextOwned = reorders && layout !== undefined && ownsHost(layout, count);

        if (nextOwned !== owned) {
            setOwned(nextOwned);
        }
    };

    measure.current = () => {
        const layout = layoutRef.current;
        const host = layout?.Parent;

        if (probing.current || !measuring || layout === undefined || host === undefined) {
            return;
        }

        let nextStarts: ReadonlyArray<number> | undefined;

        probing.current = true;

        try {
            for (let pass = 0; pass < PROBE_PASSES; pass++) {
                const contentBefore = layout.AbsoluteContentSize;
                const hostBefore = hostSize(host);

                nextStarts = probeLineStarts(layout, count, starts);

                const recorded: [Vector2, Vector2] = [layout.AbsoluteContentSize, hostSize(host)];

                measured.current = recorded;

                if (sameSize(contentBefore, recorded[0]) && sameSize(hostBefore, recorded[1])) {
                    break;
                }
            }
        } finally {
            probing.current = false;
        }

        if (nextStarts !== undefined && !sameLines(nextStarts, lineStarts)) {
            setLineStarts(nextStarts);
        }
    };

    React.useLayoutEffect(() => {
        check.current?.();
        measure.current?.();
    });

    React.useEffect(() => {
        const host = layoutRef.current?.Parent;

        if (!reorders || host === undefined) {
            return;
        }

        const recheck = () => check.current?.();
        const connections = [host.ChildAdded.Connect(recheck), host.ChildRemoved.Connect(recheck)];

        return () => {
            for (const connection of connections) {
                connection.Disconnect();
            }
        };
    }, [reorders]);

    React.useEffect(() => {
        const layout = layoutRef.current;
        const host = layout?.Parent;

        if (!measuring || layout === undefined || host === undefined) {
            return;
        }

        const remeasure = () => {
            if (probing.current) {
                return;
            }

            const last = measured.current;

            if (last !== undefined && sameSize(last[0], layout.AbsoluteContentSize) && sameSize(last[1], hostSize(host))) {
                return;
            }

            measure.current?.();
        };

        const connections = [layout.GetPropertyChangedSignal("AbsoluteContentSize").Connect(remeasure)];

        if (host.IsA("GuiObject")) {
            connections.push(host.GetPropertyChangedSignal("AbsoluteSize").Connect(remeasure));
        }

        remeasure();

        return () => {
            for (const connection of connections) {
                connection.Disconnect();
            }
        };
    }, [measuring]);

    return [active ? mirrorChildOrder(children, dir, starts) : children, layoutRef];
}

export type MirrorableHorizontalAlignment =
    | Enum.HorizontalAlignment
    | HorizontalSide
    | React.Binding<Enum.HorizontalAlignment>;

export function mirrorHorizontalAlignment(
    alignment: MirrorableHorizontalAlignment | undefined,
    dir: DirectionValue,
): MirrorableHorizontalAlignment | undefined {
    if (!dir.mirrored) {
        return alignment;
    }

    if (alignment === undefined) {
        return dir.flipHorizontalAlignment(Enum.HorizontalAlignment.Left);
    }

    if (typeIs(alignment, "string")) {
        return dir.flipSide(alignment as HorizontalSide);
    }

    if (typeIs(alignment, "EnumItem")) {
        return dir.flipHorizontalAlignment(alignment as Enum.HorizontalAlignment);
    }

    return (alignment as React.Binding<Enum.HorizontalAlignment>).map((value) => dir.flipHorizontalAlignment(value));
}

export function mirrorPositionProps<P extends PositionElementProps>(props: P, dir: DirectionValue): P {
    if (
        !dir.mirrored ||
        props.Position !== undefined ||
        props.AnchorPoint !== undefined ||
        props.center !== undefined ||
        (props.left === undefined && props.right === undefined)
    ) {
        return props;
    }

    return {
        ...props,
        left: props.right,
        right: props.left,
    };
}
