import React from "@rbxts/react";
import { Test, Assert, Decorators, Runtime, Tag, DisplayName } from "@rbxts/lunit";

const { Skip, Each } = Decorators;
import { Grid } from "../../../Components/Layout/Grid";
import { Container } from "../../../Components/Layout/Container";
import { VStack } from "../../../Components/Layout/VStack";
import { Box } from "../../../Components/Surface/Box";
import { Card } from "../../../Components/Surface/Card";
import { Text } from "../../../Components/Typography/Text";
import { ThemeProvider } from "../../../Providers/theme.provider";
import { Direction } from "../../../Interfaces/semantics";
import { DarkTheme, DefaultTheme, SandstoneTheme, ThemeTemplate, WoodenTheme } from "../../../Theme";
import {
	STUDIO_SKIP_MESSAGE,
	assertAlignedLeft,
	assertAlignedRight,
	mountInScreenGui,
	settleFrames,
} from "../../Helpers/layout";
import { assertLeftOf, guiNamed, inProviders } from "../../Helpers/direction";

const WIDTH = 568;
const HEIGHT = 700;
const SETTLE_BUDGET_FRAMES = 300;
const QUIET_FRAMES = 60;
const MAX_MEASURE_PASSES = 4;
const LOCKED_WIDTH = 300;
const MEASURE_WIDTH = 420;
const NAMES = ["CellOne", "CellTwo", "CellThree", "CellFour"];

const THEMES: Record<string, ThemeTemplate> = {
	default: DefaultTheme,
	dark: DarkTheme,
	sandstone: SandstoneTheme,
	wooden: WoodenTheme,
};

function settingsCard(theme: ThemeTemplate, direction: Direction) {
	return (
		<ThemeProvider theme={theme}>
			{inProviders(
				<Card width="100%">
					<Card.Header>
						<Text variant="heading" text="Settings" />
					</Card.Header>
					<Card.Body>
						<VStack spacing="sm">
							<Container name="TitleRow" width="100%" LayoutOrder={1}>
								<Text text="Player name" />
							</Container>
							<Container name="GridRow" width="100%" LayoutOrder={2}>
								<Grid cols={3} gap="sm">
									{NAMES.map((name, index) => (
										<Box key={name} name={name}>
											<Text text={tostring(index + 1)} />
										</Box>
									))}
								</Grid>
							</Container>
						</VStack>
					</Card.Body>
				</Card>,
				direction,
			)}
		</ThemeProvider>
	);
}

interface SettleCounts {
	measures: number;
	locks: number;
}

function feedbackGrid(direction: Direction) {
	return inProviders(
		<Grid cols={3} gap="sm">
			{NAMES.map((name) => (
				<textlabel
					key={name}
					Size={UDim2.fromScale(1, 0)}
					AutomaticSize={Enum.AutomaticSize.Y}
					TextWrapped={true}
					TextSize={14}
					Text="A cell label long enough to wrap at a narrow width"
				/>
			))}
		</Grid>,
		direction,
	);
}

function assertSettled(
	element: React.ReactElement,
	direction: Direction,
	label: string,
	onLayoutAdded?: (host: Frame, locked: boolean) => void,
) {
	const mounted = mountInScreenGui(WIDTH, HEIGHT, <frame key="Empty" BackgroundTransparency={1} />);
	const counts: SettleCounts = { measures: 0, locks: 0 };
	let lastEventFrame = 0;
	let frame = 0;

	const descendantConnection = mounted.host.DescendantAdded.Connect((descendant) => {
		if (descendant.Name === "GridMeasureLayout") {
			counts.measures += 1;
			lastEventFrame = frame;
			onLayoutAdded?.(mounted.host, false);
		} else if (descendant.Name === "GridLayout") {
			counts.locks += 1;
			lastEventFrame = frame;
			onLayoutAdded?.(mounted.host, true);
		}
	});

	try {
		mounted.update(element);

		while (frame < SETTLE_BUDGET_FRAMES && (frame - lastEventFrame < QUIET_FRAMES || counts.locks === 0)) {
			task.wait();
			frame += 1;
		}

		const summary = `${label}/${direction}: ${counts.measures} measure passes, ${counts.locks} locks in ${frame} frames`;

		Assert.true(frame < SETTLE_BUDGET_FRAMES, `the grid never went quiet (${summary})`);
		Assert.true(counts.measures <= MAX_MEASURE_PASSES, `too many measure passes (${summary})`);

		const gridFrame = guiNamed(mounted.host, "Grid");
		const layout = gridFrame.FindFirstChild("GridLayout") as UIGridLayout | undefined;
		Assert.notUndefined(layout, `the grid ended unlocked (${summary})`);
		Assert.equal(gridFrame.FindFirstChild("GridMeasureLayout"), undefined, "no measure layout left behind");

		const [one, two, three, four] = NAMES.map((name) => guiNamed(mounted.host, name).Parent as GuiObject);
		Assert.true(four.AbsolutePosition.Y > one.AbsolutePosition.Y, "the fourth cell starts a second row");
		Assert.true(layout!.CellSize.Y.Offset > 0, "the locked row height is positive");

		if (direction === "rtl") {
			Assert.equal(layout!.StartCorner, Enum.StartCorner.TopRight);
			assertAlignedRight(one, gridFrame, 1, "CellOne in the top-right cell");
			assertLeftOf(two, one, "CellTwo left of CellOne");
			assertLeftOf(three, two, "CellThree left of CellTwo");
			assertAlignedRight(four, gridFrame, 1, "the short last row hugs the right edge");
		} else {
			Assert.equal(layout!.StartCorner, Enum.StartCorner.TopLeft);
			assertAlignedLeft(one, gridFrame, 1, "CellOne in the top-left cell");
			assertLeftOf(one, two, "CellOne left of CellTwo");
			assertLeftOf(two, three, "CellTwo left of CellThree");
			assertAlignedLeft(four, gridFrame, 1, "the short last row starts at the left edge");
		}

		const lockedLayout = layout;
		settleFrames(10);
		Assert.equal(gridFrame.FindFirstChild("GridLayout"), lockedLayout, "the lock is still the same instance");

		return gridFrame.AbsoluteSize.X;
	} finally {
		descendantConnection.Disconnect();
		mounted.unmount();
	}
}

@Tag("Studio")
class GridSettles {
	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Inside a content-sized Card body the grid measures a bounded number of times and stays locked")
	@Each([
		["default", "ltr"],
		["default", "rtl"],
		["dark", "rtl"],
		["sandstone", "rtl"],
		["wooden", "ltr"],
		["wooden", "rtl"],
	])
	@Test
	public settlesInCard(themeName: string, direction: Direction) {
		assertSettled(settingsCard(THEMES[themeName], direction), direction, themeName);
	}

	@Skip(!Runtime.isRoblox(), STUDIO_SKIP_MESSAGE)
	@DisplayName("Settles at the locked width when locking narrows the grid and measuring widens it")
	@Each([["ltr"], ["rtl"]])
	@Test
	public settlesWhenLockMovesWidth(direction: Direction) {
		const finalWidth = assertSettled(feedbackGrid(direction), direction, "feedback", (host, locked) => {
			host.Size = UDim2.fromOffset(locked ? LOCKED_WIDTH : MEASURE_WIDTH, HEIGHT);
		});

		Assert.equal(finalWidth, LOCKED_WIDTH, "the grid ends at the width its locked layout produces");
	}
}

export = GridSettles;
