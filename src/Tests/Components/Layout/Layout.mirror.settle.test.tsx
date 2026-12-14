import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { STUDIO_SKIP_MESSAGE, settleFrames, withMounted } from "../../Helpers/layout";
import { assertOrderedRightToLeft, guiNamed } from "../../Helpers/direction";
import {
	CELLS,
	HOST_HEIGHT,
	MOUNT_WIDTH,
	UNIFORM_CELLS,
	WALK_FRAMES,
	assertSettled,
	cells,
	describeTops,
	layoutOrders,
	lineTops,
	ltrLineTops,
	mirroredOrders,
	stackApp,
	walkWidths,
} from "../../Helpers/mirror";

@Tag("Studio")
class LayoutMirrorSettle {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("After mount and each resize uneven rtl children carry the orders mirrored from the ltr line starts and stay put")
	@Each([["fixed"], ["auto"]])
	@Test
	public ordersFollowLtrLines(shape: string) {
		const ltrTops = ltrLineTops(shape, CELLS);
		let step = 0;

		withMounted(MOUNT_WIDTH, HOST_HEIGHT, stackApp("rtl", shape), (mounted) => {
			guiNamed(mounted.host, "F");
			settleFrames(WALK_FRAMES);

			walkWidths(mounted, WALK_FRAMES, (width) => {
				const orders = layoutOrders(mounted.host);
				const expected = mirroredOrders(ltrTops[step]);

				Assert.true(
					orders === expected,
					`the ${shape} rtl stack at ${width}px has orders ${orders}, expected ${expected} from the ltr tops ${describeTops(ltrTops[step])}`,
				);

				assertSettled(mounted, width, orders, describeTops(lineTops(mounted.host)));

				step += 1;
			});
		});
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("With equal widths the rtl stack breaks lines exactly where ltr does and fills each line from the right")
	@Each([["fixed"], ["auto"]])
	@Test
	public uniformMatchesLtr(shape: string) {
		const ltrTops = ltrLineTops(shape, UNIFORM_CELLS);
		let step = 0;

		withMounted(MOUNT_WIDTH, HOST_HEIGHT, stackApp("rtl", shape, true, UNIFORM_CELLS), (mounted) => {
			guiNamed(mounted.host, "F");
			settleFrames(WALK_FRAMES);

			walkWidths(mounted, WALK_FRAMES, (width) => {
				const tops = describeTops(lineTops(mounted.host));
				const orders = layoutOrders(mounted.host);
				const expectedTops = describeTops(ltrTops[step]);
				const expectedOrders = mirroredOrders(ltrTops[step]);
				const lines = new Map<number, GuiObject[]>();

				Assert.true(
					tops === expectedTops,
					`the ${shape} rtl stack at ${width}px has line tops ${tops}, expected the ltr tops ${expectedTops} (orders ${orders})`,
				);
				Assert.true(
					orders === expectedOrders,
					`the ${shape} rtl stack at ${width}px has orders ${orders}, expected ${expectedOrders}`,
				);

				for (const cell of cells(mounted.host)) {
					const top = math.round(cell.AbsolutePosition.Y);
					const line = lines.get(top) ?? [];
					line.push(cell);
					lines.set(top, line);
				}

				for (const [top, line] of lines) {
					assertOrderedRightToLeft(line, `line at ${top}px in the ${shape} stack at ${width}px`);
				}

				assertSettled(mounted, width, orders, tops);

				step += 1;
			});
		});
	}
}

export = LayoutMirrorSettle;
