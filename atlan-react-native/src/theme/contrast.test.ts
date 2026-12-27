import { fills, palette } from './colors';
import { CONTRAST_AA, CONTRAST_AA_LARGE, CONTRAST_AAA, contrastRatio } from './contrast';
import { TOUCH_TARGET } from './layout';

const DARK_SURFACES = [palette.abyssNavy, palette.abyssLight, palette.abyssDeep];

test('the formula matches WCAG', () => {
  expect(contrastRatio('#000000', '#FFFFFF')).toBeCloseTo(21, 2);
  expect(contrastRatio(palette.coralSpark, palette.coralSpark)).toBeCloseTo(1, 4);
  expect(contrastRatio(palette.foam, palette.abyssNavy)).toBe(
    contrastRatio(palette.abyssNavy, palette.foam)
  );
});

test.each(DARK_SURFACES)('text can be read on %s', (surface) => {
  expect(contrastRatio(palette.foam, surface)).toBeGreaterThanOrEqual(CONTRAST_AAA);
  expect(contrastRatio(palette.tealBright, surface)).toBeGreaterThanOrEqual(CONTRAST_AA);
  expect(contrastRatio(palette.foamMuted, surface)).toBeGreaterThanOrEqual(CONTRAST_AA);
});

test('Wet Mode is at least 16:1, and the everyday background is not', () => {
  expect(contrastRatio(palette.foam, palette.abyssDeep)).toBeGreaterThanOrEqual(16);
  expect(contrastRatio(palette.foam, palette.abyssNavy)).toBeLessThan(16);
});

test('every solid button can be read, at rest and pressed', () => {
  for (const { background, foreground, pressed } of [
    fills.primary,
    fills.secondary,
    fills.disabled,
  ]) {
    expect(contrastRatio(foreground, background)).toBeGreaterThanOrEqual(CONTRAST_AA);
    expect(contrastRatio(foreground, pressed)).toBeGreaterThanOrEqual(CONTRAST_AA);
  }
});

// These explain rules that would otherwise look arbitrary.
test('the pairings the brand rules forbid do fail', () => {
  expect(contrastRatio('#FFFFFF', palette.coralSpark)).toBeLessThan(CONTRAST_AA_LARGE);
  expect(contrastRatio(palette.abyssNavy, palette.coralDark)).toBeLessThan(CONTRAST_AA);
  expect(contrastRatio(palette.tideTeal, palette.abyssNavy)).toBeLessThan(CONTRAST_AA);
});

test('Tide Teal is still visible as an icon or a line', () => {
  expect(contrastRatio(palette.tideTeal, palette.abyssNavy)).toBeGreaterThanOrEqual(
    CONTRAST_AA_LARGE
  );
});

test('touch targets meet both platforms', () => {
  expect(TOUCH_TARGET).toBeGreaterThanOrEqual(48);
});
