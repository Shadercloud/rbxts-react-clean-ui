import React from "@rbxts/react";
import { Boolean, Number } from "@rbxts/ui-labs";
import { Box, Container, createStory } from "@rbxts/react-clean-ui";
import Fieldset from "./Fieldset";

export = createStory((props) => (
    <Container center>
        <Box>
            <Fieldset width={props.controls.Width} disabled={props.controls.Disabled} />
        </Box>
    </Container>
), {
    Width: Number(500, 280, 700),
    Disabled: Boolean(false),
});
