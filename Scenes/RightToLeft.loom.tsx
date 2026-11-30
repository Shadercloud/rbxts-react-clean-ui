import React from "@rbxts/react";
import { Button } from "../src/Components/Input/Button";
import { Checkbox } from "../src/Components/Input/Checkbox";
import { Input } from "../src/Components/Input/Input";
import { Slider } from "../src/Components/Input/Slider";
import { Switch } from "../src/Components/Input/Switch";
import { Container } from "../src/Components/Layout/Container";
import { Grid } from "../src/Components/Layout/Grid";
import { HStack } from "../src/Components/Layout/HStack";
import { Pagination } from "../src/Components/Layout/Pagination";
import { Tabs } from "../src/Components/Layout/Tabs";
import { VStack } from "../src/Components/Layout/VStack";
import { Box } from "../src/Components/Surface/Box";
import { Card } from "../src/Components/Surface/Card";
import { ProgressBar } from "../src/Components/Surface/ProgressBar";
import { Text } from "../src/Components/Typography/Text";
import { DirectionProvider } from "../src/Providers/direction.provider";
import { Direction } from "../src/Interfaces/semantics";
import { LoomScene } from "./LoomScene";

interface SettingsLabels {
    title: string;
    general: string;
    audio: string;
    profile: string;
    sound: string;
    music: string;
    name: string;
    download: string;
    save: string;
    cancel: string;
}

const ENGLISH: SettingsLabels = {
    title: "Settings",
    general: "General",
    audio: "Audio",
    profile: "Profile",
    sound: "Sound",
    music: "Music",
    name: "Player name",
    download: "Download",
    save: "Save",
    cancel: "Cancel",
};

const ARABIC: SettingsLabels = {
    title: "الإعدادات",
    general: "عام",
    audio: "الصوتيات",
    profile: "الملف",
    sound: "الصوت",
    music: "الموسيقى",
    name: "اسم اللاعب",
    download: "التنزيل",
    save: "حفظ",
    cancel: "إلغاء",
};

function SettingsWindow(props: { labels: SettingsLabels }) {
    const labels = props.labels;
    const [page, setPage] = React.useState(2);

    return (
        <Card width="100%">
            <Card.Header>
                <HStack valign="Center" HorizontalFlex={Enum.UIFlexAlignment.SpaceBetween}>
                    <Text variant="heading" text={labels.title} />
                    <Button name="CloseButton" icon="close" scale="xs" />
                </HStack>
            </Card.Header>
            <Card.Body width="100%">
                <VStack spacing="sm">
                    <Container name="SettingsTabs" width="100%" LayoutOrder={1}>
                        <Tabs defaultValue="general">
                            <Tabs.List>
                                <Tabs.Title value="general" icon="cog" text={labels.general} />
                                <Tabs.Title value="audio" icon="volume-up" text={labels.audio} />
                                <Tabs.Title value="profile" icon="user" text={labels.profile} />
                            </Tabs.List>
                        </Tabs>
                    </Container>
                    <Container name="ToggleRow" width="100%" LayoutOrder={2}>
                        <HStack valign="Center" HorizontalFlex={Enum.UIFlexAlignment.SpaceBetween}>
                            <Checkbox label={labels.sound} defaultChecked={true} />
                            <Container name="MusicSwitch">
                                <HStack valign="Center">
                                    <Text text={labels.music} />
                                    <Switch defaultChecked={true} />
                                </HStack>
                            </Container>
                        </HStack>
                    </Container>
                    <Container name="NameRow" width="100%" LayoutOrder={3}>
                        <Input icon="user" placeholder={labels.name} value="" />
                    </Container>
                    <Container name="DownloadRow" width="100%" LayoutOrder={4}>
                        <ProgressBar value={60} label={labels.download} showValue width="100%" />
                    </Container>
                    <Container name="VolumeRow" width="100%" LayoutOrder={5}>
                        <Slider max-value={100} value={30} width="100%" />
                    </Container>
                    <Container name="GridRow" width="100%" LayoutOrder={6}>
                        <Grid cols={3} gap="sm" width="100%">
                            <Box name="CellOne">
                                <Text text="1" />
                            </Box>
                            <Box name="CellTwo">
                                <Text text="2" />
                            </Box>
                            <Box name="CellThree">
                                <Text text="3" />
                            </Box>
                            <Box name="CellFour">
                                <Text text="4" />
                            </Box>
                        </Grid>
                    </Container>
                    <Container name="PaginationRow" width="100%" LayoutOrder={7}>
                        <Pagination page={page} totalPages={5} siblingCount={1} onPageChange={setPage} />
                    </Container>
                </VStack>
            </Card.Body>
            <Card.Footer>
                <HStack>
                    <Button icon="check" text={labels.save} intent="primary" />
                    <Button icon="times" text={labels.cancel} />
                </HStack>
            </Card.Footer>
        </Card>
    );
}

function DirectionHalf(props: { direction: Direction; labels: SettingsLabels; LayoutOrder: number }) {
    return (
        <Container name={props.direction === "rtl" ? "RtlHalf" : "LtrHalf"} width="48%" LayoutOrder={props.LayoutOrder}>
            <DirectionProvider direction={props.direction}>
                <SettingsWindow labels={props.labels} />
            </DirectionProvider>
        </Container>
    );
}

export const preview = {
    render: () => (
        <LoomScene>
            <Container width="100%" height="620" center>
                <HStack HorizontalFlex={Enum.UIFlexAlignment.SpaceEvenly}>
                    <DirectionHalf direction="ltr" labels={ENGLISH} LayoutOrder={1} />
                    <DirectionHalf direction="rtl" labels={ARABIC} LayoutOrder={2} />
                </HStack>
            </Container>
        </LoomScene>
    ),
    title: "Right to Left",
} as const;
