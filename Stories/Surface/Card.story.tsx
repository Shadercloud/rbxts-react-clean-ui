import React from "@rbxts/react";
import { Choose } from "@rbxts/ui-labs";
import { Button, Card, Container, createStory, Direction, DirectionProvider, HStack, Text } from "@rbxts/react-clean-ui";

export = createStory((props) => (
    <DirectionProvider direction={props.controls.Direction}>
        <Container width="90%" center>
                    <Card intent="primary">
                        <Card.Header>
                            <Text variant="heading" text="Player Profile" />
                        </Card.Header>
                        <Card.Body>
                                <Text text="Far far away, behind the word mountains, far from the countries Vokalia and Consonantia, there live the blind texts. Separated they live in Bookmarksgrove right at the coast of the Semantics, a large language ocean. A small river named Duden flows by their place and supplies it with the necessary regelialia. It is a paradisematic country, in which roasted parts of sentences fly into your mouth. Even the all-powerful Pointing has no control about the blind texts it is an almost unorthographic life One day however a small line of blind text by the name of Lorem Ipsum decided to leave for the far World of Grammar." />
                        </Card.Body>
                        <Card.Footer>
                            <HStack>
                                <Button text="Cancel" />
                                <Button text="Save" intent="success" />
                            </HStack>
                        </Card.Footer>
                    </Card>
                </Container>
    </DirectionProvider>
), {
    Direction: Choose<Direction>(["ltr", "rtl"]),
});
