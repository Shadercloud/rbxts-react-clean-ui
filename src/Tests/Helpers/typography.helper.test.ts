import { Test, Assert, Tag, DisplayName, Decorators } from "@rbxts/lunit";
import { TypographyHelper } from "../../Helpers/typography.helper";
import { DefaultTheme, extendTheme } from "../../Theme";

const { Each } = Decorators;

const FACE_FAMILY = "rbxasset://fonts/families/Merriweather.json";
const OTHER_FAMILY = "rbxasset://fonts/families/Balthazar.json";

function face(): Font {
	return new Font(FACE_FAMILY, Enum.FontWeight.Bold, Enum.FontStyle.Italic);
}

function assertFamilyEndsWith(face: Font, suffix: string, label: string) {
	Assert.equal(
		face.Family.sub(-suffix.size()),
		suffix,
		`${label}: expected Family to end with ${suffix}, got ${face.Family}`,
	);
}

@Tag("Studio")
class TypographyFontFace {
	@Each([
		[Enum.Font.Fantasy, "Balthazar.json"],
		[Enum.Font.Garamond, "Guru.json"],
		[Enum.Font.Bodoni, "AccanthisADFStd.json"],
		[Enum.Font.Antique, "RomanAntique.json"],
	])
	@DisplayName("Legacy enums whose name differs from their family resolve to the real family file")
	@Test
	public legacyFamily(font: Enum.Font, suffix: string) {
		assertFamilyEndsWith(TypographyHelper.toFontFace(font), suffix, font.Name);
	}

	@Each([
		[Enum.Font.Merriweather, Enum.FontWeight.Regular],
		[Enum.Font.Fondamento, Enum.FontWeight.Bold],
		[Enum.Font.BuilderSans, Enum.FontWeight.Medium],
	])
	@DisplayName("Enums whose name already matches their family produce the same Family and Weight as Font.fromName")
	@Test
	public matchesFromName(font: Enum.Font, weight: Enum.FontWeight) {
		const face = TypographyHelper.toFontFace(font, weight);
		const expected = Font.fromName(font.Name, weight);

		Assert.equal(face.Family, expected.Family, `${font.Name}: Family mismatch`);
		Assert.equal(face.Weight, expected.Weight, `${font.Name}: Weight mismatch`);
	}

	@DisplayName("A requested Bold weight is kept on the resolved face")
	@Test
	public keepsBold() {
		const face = TypographyHelper.toFontFace(Enum.Font.Fantasy, Enum.FontWeight.Bold);

		Assert.equal(face.Weight, Enum.FontWeight.Bold);
	}

	@DisplayName("A requested Regular weight overrides the Bold baked into SourceSansBold")
	@Test
	public overridesBakedWeight() {
		const face = TypographyHelper.toFontFace(Enum.Font.SourceSansBold, Enum.FontWeight.Regular);

		Assert.equal(face.Weight, Enum.FontWeight.Regular);
	}

	@DisplayName("Omitting weight and style gives a Regular, Normal face")
	@Test
	public defaultWeightAndStyle() {
		const face = TypographyHelper.toFontFace(Enum.Font.Fantasy);

		Assert.equal(face.Weight, Enum.FontWeight.Regular);
		Assert.equal(face.Style, Enum.FontStyle.Normal);
	}

	@DisplayName("Enum.Font.Unknown falls back without throwing and still returns a Font")
	@Test
	public unknownFallsBack() {
		const [ok, result] = pcall(() => TypographyHelper.toFontFace(Enum.Font.Unknown));

		Assert.true(ok, `Expected toFontFace(Unknown) not to throw, got ${result}`);
		Assert.equal(typeOf(result), "Font", `Expected a Font, got ${typeOf(result)}`);
	}

	@DisplayName("A Font keeps its Family and takes the caller's weight and style when both are passed")
	@Test
	public fontCallerWeight() {
		const result = TypographyHelper.toFontFace(face(), Enum.FontWeight.Light, Enum.FontStyle.Normal);

		Assert.equal(result.Family, FACE_FAMILY);
		Assert.equal(result.Weight, Enum.FontWeight.Light);
		Assert.equal(result.Style, Enum.FontStyle.Normal);
	}

	@DisplayName("A Font with no weight or style passed keeps its own Bold weight and Italic style")
	@Test
	public fontOwnWeight() {
		const result = TypographyHelper.toFontFace(face());

		Assert.equal(result.Family, FACE_FAMILY);
		Assert.equal(result.Weight, Enum.FontWeight.Bold);
		Assert.equal(result.Style, Enum.FontStyle.Italic);
	}

	@DisplayName("An Enum.Font still resolves to the Font.fromEnum family with the requested weight")
	@Test
	public enumUnchanged() {
		const result = TypographyHelper.toFontFace(Enum.Font.Merriweather, Enum.FontWeight.Bold);

		Assert.equal(result.Family, Font.fromEnum(Enum.Font.Merriweather).Family);
		Assert.equal(result.Weight, Enum.FontWeight.Bold);
		Assert.equal(result.Style, Enum.FontStyle.Normal);
	}

	@DisplayName("A component typography that sets font without fontFace clears the theme-wide fontFace")
	@Test
	public componentFontClears() {
		const theme = extendTheme(DefaultTheme, { typography: { font: face() } });
		const result = TypographyHelper.getTypography(theme, undefined, { font: Enum.Font.Arcade });

		Assert.equal(result.font, Enum.Font.Arcade);
		Assert.undefined(result.fontFace, "Expected the inherited fontFace to be cleared");
	}

	@DisplayName("A component typography that sets both font and fontFace keeps its own fontFace")
	@Test
	public componentFaceKept() {
		const theme = extendTheme(DefaultTheme, { typography: { font: face() } });
		const other = new Font(OTHER_FAMILY);
		const result = TypographyHelper.getTypography(theme, undefined, { font: Enum.Font.Arcade, fontFace: other });

		Assert.equal(result.fontFace?.Family, OTHER_FAMILY);
	}

	@DisplayName("A component typography without a font keeps the theme-wide fontFace")
	@Test
	public componentWeightKeepsFace() {
		const theme = extendTheme(DefaultTheme, { typography: { font: face() } });
		const result = TypographyHelper.getTypography(theme, undefined, { weight: Enum.FontWeight.Bold });

		Assert.equal(result.fontFace?.Family, FACE_FAMILY);
	}
}

export = TypographyFontFace;
