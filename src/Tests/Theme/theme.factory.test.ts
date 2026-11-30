import { Test, Assert, Tag, DisplayName } from "@rbxts/lunit";
import { DefaultTheme, ThemeTemplate, createTheme, extendTheme } from "../../Theme";
import { TextVariant } from "../../Interfaces";

const VARIANTS: TextVariant[] = ["display", "title", "heading", "body", "label", "caption"];
const FACE_FAMILY = "rbxasset://fonts/families/Merriweather.json";
const OTHER_FAMILY = "rbxasset://fonts/families/Balthazar.json";

function face(): Font {
	return new Font(FACE_FAMILY);
}

function assertAllFace(theme: ThemeTemplate, family: string, label: string) {
	for (const variant of VARIANTS) {
		Assert.equal(theme.typography[variant].fontFace?.Family, family, `${label}: ${variant}.fontFace`);
	}
}

function assertAllEnum(theme: ThemeTemplate, font: Enum.Font, label: string) {
	for (const variant of VARIANTS) {
		Assert.equal(theme.typography[variant].font, font, `${label}: ${variant}.font`);
		Assert.undefined(theme.typography[variant].fontFace, `${label}: expected ${variant}.fontFace to be cleared`);
	}
}

@Tag("Studio")
class ThemeFontResolution {
	@DisplayName("createTheme with an Enum.Font sets every style's font and leaves no fontFace")
	@Test
	public createEnum() {
		assertAllEnum(createTheme({ typography: { font: Enum.Font.Arcade } }), Enum.Font.Arcade, "createTheme");
	}

	@DisplayName("extendTheme with an Enum.Font clears a fontFace inherited from the base theme")
	@Test
	public enumClearsFace() {
		const base = extendTheme(DefaultTheme, { typography: { font: face() } });
		assertAllEnum(extendTheme(base, { typography: { font: Enum.Font.Arcade } }), Enum.Font.Arcade, "extendTheme");
	}

	@DisplayName("A Font sets every style's fontFace and keeps the base theme's enum font for measurement")
	@Test
	public faceKeepsEnum() {
		const theme = extendTheme(DefaultTheme, { typography: { font: face() } });

		assertAllFace(theme, FACE_FAMILY, "Font override");
		for (const variant of VARIANTS) {
			Assert.equal(theme.typography[variant].font, DefaultTheme.typography[variant].font, `${variant}.font`);
		}
	}

	@DisplayName("A style's own font or fontFace in the same overrides wins over the theme-wide font")
	@Test
	public styleOwnWins() {
		const theme = extendTheme(DefaultTheme, {
			typography: {
				font: face(),
				heading: { font: Enum.Font.Arcade },
				caption: { fontFace: new Font(OTHER_FAMILY) },
			},
		});

		Assert.equal(theme.typography.heading.font, Enum.Font.Arcade);
		Assert.undefined(theme.typography.heading.fontFace, "Expected heading's own enum font to leave no fontFace");
		Assert.equal(theme.typography.caption.fontFace?.Family, OTHER_FAMILY);
		Assert.equal(theme.typography.body.fontFace?.Family, FACE_FAMILY);
	}

	@DisplayName("A later extendTheme that sets no theme-wide font keeps the resolved fontFace on every style")
	@Test
	public laterExtendKeeps() {
		const base = extendTheme(DefaultTheme, { typography: { font: face() } });

		assertAllFace(extendTheme(base, { spacing: { md: 14 } }), FACE_FAMILY, "no typography");
		assertAllFace(
			extendTheme(base, { typography: { body: { size: Enum.FontSize.Size24 } } }),
			FACE_FAMILY,
			"typography without font",
		);
	}

	@DisplayName("Overriding body.font alone clears body's inherited fontFace and leaves the other styles alone")
	@Test
	public bodyFontClears() {
		const base = extendTheme(DefaultTheme, { typography: { font: face() } });
		const theme = extendTheme(base, { typography: { body: { font: Enum.Font.Arcade } } });

		Assert.equal(theme.typography.body.font, Enum.Font.Arcade);
		Assert.undefined(theme.typography.body.fontFace, "Expected body.fontFace to be cleared");
		Assert.equal(theme.typography.title.fontFace?.Family, FACE_FAMILY);
	}
}

export = ThemeFontResolution;
