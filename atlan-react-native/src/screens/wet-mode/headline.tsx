import { useState } from 'react';
import { StyleSheet, Text, View } from 'react-native';

import { colors, fonts, WET_MODE } from '@/theme';

/** Advance widths of Montserrat ExtraBold with tabular figures, in ems. */
const DIGIT = 0.7;
const COLON = 0.283;
const UNIT_LETTER = 0.95;
const LINE_HEIGHT = 1.1;

/** The largest size at which the text fits the box, within the floor and ceiling. */
export function headlineSize(
  value: string,
  unit: string | undefined,
  box: { width: number; height: number }
): number {
  const colons = value.split(':').length - 1;
  const ems =
    (value.length - colons) * DIGIT +
    colons * COLON +
    (unit ? unit.length * UNIT_LETTER * WET_MODE.unitRatio + 0.05 : 0);
  const fitting = Math.floor(Math.min(box.width / ems, box.height / LINE_HEIGHT));
  return Math.min(Math.max(fitting, WET_MODE.headlineMin), WET_MODE.headlineMax);
}

/** The largest thing in the app. It shrinks to fit and is never cut off. */
export function Headline({ value, unit }: { value: string; unit?: string }) {
  const [box, setBox] = useState({ width: 0, height: 0 });
  const size = headlineSize(value, unit, box);
  const lineHeight = size * LINE_HEIGHT;

  return (
    <View style={styles.box} onLayout={(event) => setBox(event.nativeEvent.layout)}>
      {box.width > 0 && (
        <Text
          allowFontScaling={false}
          numberOfLines={1}
          testID="headline"
          style={[styles.text, { fontSize: size, lineHeight }]}>
          {value}
          {unit && <Text style={{ fontSize: size * WET_MODE.unitRatio }}>{` ${unit}`}</Text>}
        </Text>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  box: { flex: 1, alignSelf: 'stretch', alignItems: 'center', justifyContent: 'center' },
  text: {
    fontFamily: fonts.headingHeavy,
    fontVariant: ['tabular-nums'],
    color: colors.text,
  },
});
