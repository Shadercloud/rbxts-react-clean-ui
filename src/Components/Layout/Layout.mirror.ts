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

function sortKeys(keys: Array<string | number>) {
    keys.sort((a, b) => {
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
        const result = new Map<string | number, React.ReactNode>();
        const keys = new Array<string | number>();

        for (const [key, value] of source) {
            result.set(key, value);
            keys.push(key);
        }

        sortKeys(keys);

        for (const key of keys) {
            result.set(key, visit(source.get(key)));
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

function lineOrder(index: number, count: number, lineStarts: ReadonlyArray<number>): number {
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

    return start + finish - index - (count - 1);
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

    const rows = measureRows(items);

    items.forEach((entry, position) => {
        entry.item.LayoutOrder = orders[position];
    });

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

export function useMirroredChildOrder(
    children: React.ReactNode,
    dir: DirectionValue,
    wraps: boolean,
): [React.ReactNode, React.MutableRefObject<UIListLayout | undefined>] {
    const layoutRef = React.useRef<UIListLayout>();
    const [lineStarts, setLineStarts] = React.useState<ReadonlyArray<number>>(SINGLE_LINE);
    const active = dir.mirrored && wraps;
    const starts = active ? lineStarts : SINGLE_LINE;
    const count = active ? countOrderable(children) : 0;
    const measured = React.useRef<[Vector2, Vector2]>();
    const measure = React.useRef<() => void>();

    measure.current = () => {
        const layout = layoutRef.current;
        const host = layout?.Parent;

        if (!active || layout === undefined || host === undefined) {
            return;
        }

        const nextStarts = probeLineStarts(layout, count, starts);

        measured.current = [layout.AbsoluteContentSize, hostSize(host)];

        if (nextStarts !== undefined && !sameLines(nextStarts, starts)) {
            setLineStarts(nextStarts);
        }
    };

    React.useLayoutEffect(() => {
        measure.current?.();
    });

    React.useEffect(() => {
        const layout = layoutRef.current;
        const host = layout?.Parent;

        if (!active || layout === undefined || host === undefined) {
            return;
        }

        const remeasure = () => {
            const last = measured.current;

            if (last !== undefined && last[0] === layout.AbsoluteContentSize && last[1] === hostSize(host)) {
                return;
            }

            measure.current?.();
        };

        const connections = [layout.GetPropertyChangedSignal("AbsoluteContentSize").Connect(remeasure)];

        if (host.IsA("GuiObject")) {
            connections.push(host.GetPropertyChangedSignal("AbsoluteSize").Connect(remeasure));
        }

        return () => {
            for (const connection of connections) {
                connection.Disconnect();
            }
        };
    }, [active]);

    return [mirrorChildOrder(children, dir, starts), layoutRef];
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
        props.center !== undefined
    ) {
        return props;
    }

    return {
        ...props,
        left: props.right,
        right: props.left ?? (props.right === undefined ? 0 : undefined),
    };
}
