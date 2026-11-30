import React from "@rbxts/react";
import { Choose } from "@rbxts/ui-labs";
import { Box, Button, Container, createStory, Direction, DirectionProvider, Tooltip } from "@rbxts/react-clean-ui";
import ToolTip from "./ToolTip";

export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <Container center>
            <Box>
                <ToolTip />
            </Box>
        </Container>
        <Tooltip content="No room above, so this opens below and shifts away from the edge" placement="Top">
            <Button text="Top-left corner (Top flips)" />
        </Tooltip>
    </DirectionProvider>
), {
    Direction: Choose<Direction>(["ltr", "rtl"]),
});
