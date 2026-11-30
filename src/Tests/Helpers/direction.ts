import React from "@rbxts/react";
import { Assert } from "@rbxts/lunit";

import { CleanUiProvider } from "../../Providers/app.provider";
import { DirectionProvider } from "../../Providers/direction.provider";
import { ModalProvider } from "../../Providers/modal.provider";
import { OverlayProvider } from "../../Providers/overlay.provider";
import { RegistryProvider } from "../../Providers/registry.provider";
import { ToastProvider } from "../../Providers/toast.provider";
import { DefaultTheme } from "../../Theme";
import type { Direction } from "../../Interfaces/semantics";
import { MountedElement, describeGui, formatRect, mountInScreenGui, rect, settleFrames, waitForLayout } from "./layout";

export const SNAPSHOT_PROPERTIES = [
	"Visible",
	"Position",
	"AnchorPoint",
	"Size",
	"AutomaticSize",
	"LayoutOrder",
	"ZIndex",
	"Rotation",
	"FillDirection",
	"HorizontalAlignment",
	"VerticalAlignment",
	"HorizontalFlex",
	"SortOrder",
	"Wraps",
	"Padding",
	"StartCorner",
	"FillDirectionMaxCells",
	"CellSize",
	"CellPadding",
	"PaddingLeft",
	"PaddingRight",
	"PaddingTop",
	"PaddingBottom",
	"TopLeftRadius",
	"TopRightRadius",
	"BottomLeftRadius",
	"BottomRightRadius",
	"CornerRadius",
	"Offset",
	"Text",
	"TextXAlignment",
	"TextYAlignment",
	"TextDirection",
	"Image",
	"VerticalScrollBarPosition",
	"VerticalScrollBarInset",
	"ScrollBarThickness",
	"CanvasSize",
	"FlexMode",
	"MinSize",
	"MaxSize",
];

export type DirectionVariant = "none" | "cleanUi" | "ltrProvider" | "rtlNoMirror" | "rtl";

export const ALL_VARIANTS: DirectionVariant[] = ["none", "cleanUi", "ltrProvider", "rtlNoMirror"];

export const PROVIDER_VARIANTS: DirectionVariant[] = ["none", "cleanUi", "ltrProvider"];

export interface SnapshotOptions {
	ignore?: string[];
	geometry?: boolean;
	skip?: (instance: Instance) => boolean;
}

export interface LtrUnchangedSpec {
	width: number;
	height: number;
	build: (mirror?: boolean) => React.ReactElement;
	ready?: (mounted: MountedElement) => void;
	verify?: (host: Frame) => void;
	variants?: DirectionVariant[];
	options?: SnapshotOptions;
	settle?: number;
	rtlDiffers?: boolean;
}

function formatValue(value: unknown): string {
	if (typeIs(value, "number")) {
		return string.format("%.3f", value);
	}

	if (typeIs(value, "Instance")) {
		return `Instance(${value.Name})`;
	}

	return tostring(value);
}

function readProperty(instance: Instance, property: string): [boolean, unknown] {
	const [ok, value] = pcall(() => (instance as unknown as { [key: string]: unknown })[property]);

	if (!ok || typeIs(value, "RBXScriptSignal") || typeIs(value, "function")) {
		return [false, undefined];
	}

	return [true, value];
}

export function snapshotTree(root: Instance, options: SnapshotOptions = {}): Map<string, string> {
	const ignore = new Set(options.ignore ?? []);
	const geometry = options.geometry !== false;
	const origin = root.IsA("GuiObject") ? root.AbsolutePosition : Vector2.zero;
	const lines = new Map<string, string>();

	const visit = (instance: Instance, path: string) => {
		lines.set(`${path} class`, instance.ClassName);

		for (const property of SNAPSHOT_PROPERTIES) {
			if (ignore.has(property)) continue;

			const [ok, value] = readProperty(instance, property);
			if (ok) lines.set(`${path} ${property}`, formatValue(value));
		}

		if (geometry && instance.IsA("GuiObject") && instance.Visible) {
			const position = instance.AbsolutePosition.sub(origin);
			const size = instance.AbsoluteSize;

			lines.set(
				`${path} @rect`,
				string.format("%.1f,%.1f %.1fx%.1f", position.X, position.Y, size.X, size.Y),
			);
		}

		const seen = new Map<string, number>();

		for (const child of instance.GetChildren()) {
			if (options.skip !== undefined && options.skip(child)) continue;

			const label = `${child.Name}:${child.ClassName}`;
			const index = seen.get(label) ?? 0;
			seen.set(label, index + 1);

			visit(child, `${path}/${label}#${index}`);
		}
	};

	visit(root, root.Name);

	return lines;
}

export function diffSnapshots(expected: Map<string, string>, actual: Map<string, string>, limit = 8): string[] {
	const differences: string[] = [];

	for (const [key, value] of expected) {
		const other = actual.get(key);

		if (other === undefined) {
			differences.push(`missing ${key} (expected ${value})`);
		} else if (other !== value) {
			differences.push(`${key}: expected ${value}, got ${other}`);
		}
	}

	for (const [key, value] of actual) {
		if (!expected.has(key)) {
			differences.push(`extra ${key} = ${value}`);
		}
	}

	differences.sort();

	const shown: string[] = [];
	for (const line of differences) {
		if (shown.size() >= limit) break;
		shown.push(line);
	}

	if (differences.size() > limit) {
		shown.push(`... and ${differences.size() - limit} more`);
	}

	return shown;
}

export function assertSnapshotsEqual(expected: Map<string, string>, actual: Map<string, string>, label: string) {
	const differences = diffSnapshots(expected, actual);

	Assert.true(
		differences.size() === 0,
		`${label}: instance tree differs from the baseline:\n  ${differences.join("\n  ")}`,
	);
}

function providerStack(children: React.ReactElement): React.ReactElement {
	return React.createElement(
		RegistryProvider,
		{},
		React.createElement(
			OverlayProvider,
			{},
			React.createElement(ModalProvider, {}, React.createElement(ToastProvider, {}, children)),
		),
	);
}

export function withDirection(direction: Direction, element: React.ReactElement): React.ReactElement {
	return React.createElement(DirectionProvider, { direction }, element);
}

export function inProviders(element: React.ReactElement, direction?: Direction): React.ReactElement {
	const stacked = providerStack(element);

	return direction === undefined ? stacked : withDirection(direction, stacked);
}

export function variantElement(
	variant: DirectionVariant,
	build: (mirror?: boolean) => React.ReactElement,
): React.ReactElement {
	switch (variant) {
		case "none":
			return providerStack(build());
		case "cleanUi":
			return React.createElement(CleanUiProvider, { theme: DefaultTheme, toasts: false }, build());
		case "ltrProvider":
			return withDirection("ltr", providerStack(build()));
		case "rtlNoMirror":
			return withDirection("rtl", providerStack(build(false)));
		case "rtl":
			return withDirection("rtl", providerStack(build()));
	}
}

export function waitForAnyGui(host: Instance): GuiObject {
	return waitForLayout(() => {
		for (const descendant of host.GetDescendants()) {
			if (descendant.IsA("GuiObject") && descendant.AbsoluteSize.X > 0 && descendant.AbsoluteSize.Y > 0) {
				return descendant;
			}
		}

		return undefined;
	}, `Timed out waiting for anything to render under ${host.GetFullName()}`);
}

export function captureVariant(
	variant: DirectionVariant,
	spec: LtrUnchangedSpec,
	inspect?: (mounted: MountedElement) => void,
): Map<string, string> {
	const mounted = mountInScreenGui(spec.width, spec.height, variantElement(variant, spec.build));

	try {
		waitForAnyGui(mounted.host);
		spec.ready?.(mounted);
		settleFrames(spec.settle ?? 6);

		const snapshot = snapshotTree(mounted.host, spec.options);
		inspect?.(mounted);

		return snapshot;
	} finally {
		mounted.unmount();
	}
}

export function assertLtrUnchanged(spec: LtrUnchangedSpec) {
	const variants = spec.variants ?? ALL_VARIANTS;
	const baseline = captureVariant("none", spec, (mounted) => {
		assertLtrDefaults(mounted.host);
		spec.verify?.(mounted.host);
	});

	for (const variant of variants) {
		if (variant === "none") continue;

		const snapshot = captureVariant(variant, spec);
		assertSnapshotsEqual(baseline, snapshot, `variant ${variant}`);
	}

	if (spec.rtlDiffers !== false) {
		const mirrored = captureVariant("rtl", spec);

		Assert.true(
			diffSnapshots(baseline, mirrored).size() > 0,
			"Expected the mirrored rtl tree to differ from the ltr baseline, so the snapshot covers the properties rtl changes",
		);
	}
}

export function assertLtrDefaults(root: Instance) {
	for (const descendant of root.GetDescendants()) {
		if (descendant.IsA("TextLabel") || descendant.IsA("TextBox") || descendant.IsA("TextButton")) {
			Assert.equal(
				descendant.TextDirection,
				Enum.TextDirection.Auto,
				`Expected ${descendant.GetFullName()} to keep the engine default TextDirection Auto under ltr`,
			);
		}

		if (descendant.IsA("ScrollingFrame")) {
			Assert.equal(
				descendant.VerticalScrollBarPosition,
				Enum.VerticalScrollBarPosition.Right,
				`Expected ${descendant.GetFullName()} to keep its scroll bar on the right under ltr`,
			);
		}

		if (descendant.IsA("UIGridLayout")) {
			Assert.equal(
				descendant.StartCorner,
				Enum.StartCorner.TopLeft,
				`Expected ${descendant.GetFullName()} to keep StartCorner TopLeft under ltr`,
			);
		}

		if (descendant.IsA("GuiObject")) {
			Assert.true(
				descendant.LayoutOrder >= 0,
				`Expected ${descendant.GetFullName()} to have no negative LayoutOrder under ltr, got ${descendant.LayoutOrder}`,
			);
		}
	}
}

export function guiNamed<T extends GuiObject = GuiObject>(root: Instance, name: string): T {
	return waitForLayout(
		() => {
			const found = root.FindFirstChild(name, true);
			return found !== undefined && found.IsA("GuiObject") && found.AbsoluteSize.X > 0 ? (found as T) : undefined;
		},
		`Timed out waiting for a laid-out GuiObject named "${name}" under ${root.GetFullName()}`,
	);
}

export function assertLeftOf(left: GuiObject, right: GuiObject, label: string) {
	const leftRect = rect(left);
	const rightRect = rect(right);

	Assert.true(
		leftRect.centerX < rightRect.centerX - 0.5,
		`${label}: expected ${describeGui(left)} ${formatRect(leftRect)} to sit left of ${describeGui(right)} ${formatRect(rightRect)}`,
	);
}

export function assertOrderedRightToLeft(items: GuiObject[], label: string) {
	for (let index = 1; index < items.size(); index++) {
		assertLeftOf(items[index], items[index - 1], `${label} (item ${index + 1} vs ${index})`);
	}
}

export function assertOrderedLeftToRight(items: GuiObject[], label: string) {
	for (let index = 1; index < items.size(); index++) {
		assertLeftOf(items[index - 1], items[index], `${label} (item ${index} vs ${index + 1})`);
	}
}

export function assertNear(actual: number, expected: number, tolerance: number, label: string) {
	Assert.true(
		math.abs(actual - expected) <= tolerance,
		`${label}: expected ${expected} (within ${tolerance}), got ${actual}`,
	);
}

export function directChildNamed<T extends Instance = Instance>(parent: Instance, name: string): T {
	const found = parent.FindFirstChild(name);
	Assert.notUndefined(found, `Expected ${parent.GetFullName()} to have a direct child named "${name}"`);
	return found as T;
}

export function textObjects(root: Instance): (TextLabel | TextBox | TextButton)[] {
	const found: (TextLabel | TextBox | TextButton)[] = [];

	for (const descendant of root.GetDescendants()) {
		if (descendant.IsA("TextLabel") || descendant.IsA("TextBox") || descendant.IsA("TextButton")) {
			found.push(descendant);
		}
	}

	return found;
}
