import React from "@rbxts/react";
import { Choose } from "@rbxts/ui-labs";
import { Container, Box, createStory, Direction, DirectionProvider, Pagination as PaginationComponent, Text, VStack } from "@rbxts/react-clean-ui";
import Pagination from "./Pagination";

const TOTAL_PAGES = 12;

function PaginationExamples() {
	const [customPage, setCustomPage] = React.useState(6);

	return (
		<Container center width="75%">
			<Box>
				<VStack>
					<VStack>
						<Text text="Simple" variant="heading" />
						<Pagination />
					</VStack>

					<VStack>
						<Text text="Customized" variant="heading" />
						<PaginationComponent page={customPage} totalPages={TOTAL_PAGES} onPageChange={setCustomPage}>
							<VStack spacing="sm" HorizontalAlignment={Enum.HorizontalAlignment.Center}>
								<PaginationComponent.Prev />
								<Text text={`Page ${customPage} of ${TOTAL_PAGES}`} />
								<PaginationComponent.Next />
							</VStack>
						</PaginationComponent>
					</VStack>
				</VStack>
			</Box>
		</Container>
	);
}

export = createStory(
	(props) => (
		<DirectionProvider direction={props.controls.Direction}>
			<PaginationExamples />
		</DirectionProvider>
	),
	{
		Direction: Choose<Direction>(["ltr", "rtl"]),
	},
);
