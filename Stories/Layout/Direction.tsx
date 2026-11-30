import React from "@rbxts/react";
import {
    Box,
    Button,
    Checkbox,
    Container,
    Direction as DirectionValue,
    DirectionProvider,
    Fieldset,
    FlexItem,
    Grid,
    HStack,
    Input,
    Pagination,
    ProgressBar,
    Scroller,
    Select,
    Slider,
    Switch,
    Table,
    Tabs,
    Text,
    VStack,
} from "@rbxts/react-clean-ui";
import { ScreenshotFrame } from "../ScreenshotFrame";

type Language = "arabic" | "latin";

interface WindowStrings {
    title: string;
    general: string;
    data: string;
    list: string;
    save: string;
    cancel: string;
    next: string;
    notifications: string;
    darkMode: string;
    search: string;
    quality: string[];
    download: string;
    volume: string;
    item: string;
    name: string;
    score: string;
    players: string[];
    line: string;
    unclipped: string;
}

const STRINGS: { [language in Language]: WindowStrings } = {
    arabic: {
        title: "إعدادات",
        general: "عام",
        data: "البيانات",
        list: "القائمة",
        save: "حفظ",
        cancel: "إلغاء",
        next: "التالي",
        notifications: "تفعيل الإشعارات",
        darkMode: "الوضع الليلي",
        search: "ابحث هنا...",
        quality: ["منخفض", "متوسط", "عالٍ"],
        download: "التحميل",
        volume: "مستوى الصوت",
        item: "عنصر",
        name: "الاسم",
        score: "النقاط",
        players: ["أحمد", "ليلى", "سامي"],
        line: "سطر",
        unclipped: "ClipsDescendants={false}: المظهر القديم بدون قص",
    },
    latin: {
        title: "Settings",
        general: "General",
        data: "Data",
        list: "List",
        save: "Save",
        cancel: "Cancel",
        next: "Next",
        notifications: "Enable notifications",
        darkMode: "Dark mode",
        search: "Search here...",
        quality: ["Low", "Medium", "High"],
        download: "Downloading",
        volume: "Volume",
        item: "Item",
        name: "Name",
        score: "Score",
        players: ["Ahmed", "Layla", "Sami"],
        line: "Line",
        unclipped: "ClipsDescendants={false}: old, unclipped look",
    },
};

const SCORES = [120, 95, 80];

const LONG_LATIN = "https://www.roblox.com/games/123456789/a-very-long-experience-name";
const LONG_ARABIC = "هذا نص عربي طويل جدا يتجاوز عرض الحقل لاختبار القص وتتبع المؤشر";

interface WindowProps {
    strings: WindowStrings;
    tab: string;
    onTabChange: (value: string) => void;
    mirrorProgress: boolean;
}

function DirectionWindow(props: WindowProps) {
    const strings = props.strings;
    const [page, setPage] = React.useState(2);

    return (
        <Box width={380}>
            <VStack>
                <Container name="Header" width="100%" AutomaticSize="Y">
                    <HStack valign="Center" Wraps={false}>
                        <FlexItem>
                            <Text text={strings.title} variant="heading" />
                        </FlexItem>
                        <Button icon="times" />
                    </HStack>
                </Container>
                <Tabs value={props.tab} onValueChange={props.onTabChange}>
                    <Tabs.List>
                        <Tabs.Title value="general" text={strings.general} icon="cog" />
                        <Tabs.Title value="data" text={strings.data} icon="table" />
                        <Tabs.Title value="list" text={strings.list} icon="list" />
                    </Tabs.List>
                    <Tabs.Body>
                        <Tabs.Content value="general">
                            <VStack>
                                <Container name="Actions" width="100%" AutomaticSize="Y">
                                    <HStack valign="Center">
                                        <Button text={strings.save} icon="check" intent="success" />
                                        <Button text={strings.cancel} icon="times" />
                                        <Button text={strings.next} icon="arrow-right" intent="info" />
                                    </HStack>
                                </Container>
                                <Fieldset checkbox>
                                    <Fieldset.Control>
                                        <Checkbox defaultChecked />
                                    </Fieldset.Control>
                                    <Fieldset.Label>
                                        <Text text={strings.notifications} />
                                    </Fieldset.Label>
                                </Fieldset>
                                <Fieldset checkbox>
                                    <Fieldset.Control>
                                        <Switch />
                                    </Fieldset.Control>
                                    <Fieldset.Label>
                                        <Text text={strings.darkMode} />
                                    </Fieldset.Label>
                                </Fieldset>
                                <Input value="" placeholder={strings.search} icon="search" />
                                <Input value={LONG_LATIN} />
                                <Input value={LONG_ARABIC} />
                                <Text text={strings.unclipped} variant="caption" />
                                <Input value={LONG_LATIN} ClipsDescendants={false} />
                                <Select>
                                    {strings.quality.map((quality) => (
                                        <Select.Option text={quality} />
                                    ))}
                                </Select>
                                <ProgressBar value={65} label={strings.download} showValue mirror={props.mirrorProgress ? undefined : false} />
                                <Fieldset>
                                    <Fieldset.Label>
                                        <Text text={strings.volume} />
                                    </Fieldset.Label>
                                    <Fieldset.Control>
                                        <Slider min-value={0} max-value={100} value={30} />
                                    </Fieldset.Control>
                                </Fieldset>
                            </VStack>
                        </Tabs.Content>
                        <Tabs.Content value="data">
                            <VStack>
                                <Grid width="100%" cols={3} gap="sm">
                                    {[1, 2, 3, 4, 5].map((index) => (
                                        <Text text={`${strings.item} ${index}`} />
                                    ))}
                                </Grid>
                                <Table width="100%">
                                    <Table.Header>
                                        <Table.Row>
                                            <Table.Head text={strings.name} />
                                            <Table.Head text={strings.score} align="Right" />
                                        </Table.Row>
                                    </Table.Header>
                                    <Table.Body>
                                        {strings.players.map((player, index) => (
                                            <Table.Row>
                                                <Table.Cell text={player} />
                                                <Table.Cell text={`${SCORES[index]}`} align="Right" />
                                            </Table.Row>
                                        ))}
                                    </Table.Body>
                                </Table>
                                <Pagination page={page} totalPages={5} siblingCount={1} onPageChange={setPage} />
                            </VStack>
                        </Tabs.Content>
                        <Tabs.Content value="list">
                            <Scroller width="100%" height="160" spacing="sm">
                                <VStack spacing="sm">
                                    {[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12].map((index) => (
                                        <Text text={`${strings.line} ${index}`} />
                                    ))}
                                </VStack>
                            </Scroller>
                        </Tabs.Content>
                    </Tabs.Body>
                </Tabs>
            </VStack>
        </Box>
    );
}

interface DirectionProps {
    direction?: DirectionValue;
    language?: Language;
    mirrorProgress?: boolean;
    screenshot?: boolean;
}

function Direction(props: DirectionProps = {}) {
    const [tab, setTab] = React.useState("general");
    const strings = STRINGS[props.language ?? "arabic"];
    const mirrorProgress = props.mirrorProgress ?? true;

    const content = (
        <DirectionProvider direction="ltr">
            <Container width={780}>
                <HStack Wraps={false}>
                    <DirectionWindow strings={strings} tab={tab} onTabChange={setTab} mirrorProgress={mirrorProgress} />
                    <DirectionProvider direction={props.direction ?? "rtl"}>
                        <DirectionWindow strings={strings} tab={tab} onTabChange={setTab} mirrorProgress={mirrorProgress} />
                    </DirectionProvider>
                </HStack>
            </Container>
        </DirectionProvider>
    );

    return props.screenshot ? <ScreenshotFrame>{content}</ScreenshotFrame> : content;
}

export = Direction;
