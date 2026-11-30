import React from "@rbxts/react";
import { Card, createStory, Text as TextComponent } from "@rbxts/react-clean-ui";
import TextFontFace from "./TextFontFace";

export = createStory((props) => (
    <Card width="Auto" center>
        <Card.Header>
            <TextComponent text="Theme fonts" variant="heading" />
        </Card.Header>
        <Card.Body>
            <TextFontFace />
        </Card.Body>
    </Card>
));
