import { useState } from 'react';
import { View } from 'react-native';
import Svg, { Circle, Line, Polyline } from 'react-native-svg';

import { bilingual } from '@/core/localization';
import type { TrainingWeek } from '@/core/training';
import { useLanguage } from '@/state/preferences';
import { colors } from '@/theme';

const LABEL = bilingual('Weekly load arc', 'Arco de carga semanal');

/** Example figures from 0 to 1, until load is worked out from real training. */
const LOAD = [0.45, 0.6, 0.52, 0.7, 0.58, 0.66, 0.5];
const THRESHOLD = 0.65;

const MARKER_RADIUS = 3;

/** The threshold is dashed as well as Coral, so the chart never relies on colour. */
export function WeeklyArc({ week, height }: { week: TrainingWeek; height: number }) {
  const language = useLanguage();
  const [width, setWidth] = useState(0);
  const inset = MARKER_RADIUS + 1;
  const points = LOAD.map((load, index) => ({
    x: inset + ((width - 2 * inset) * index) / (LOAD.length - 1),
    y: height * (1 - load),
  }));
  const value = bilingual(
    `Load on track, week ${week.blockIndex} of ${week.blockTotal}`,
    `Carga en curso, semana ${week.blockIndex} de ${week.blockTotal}`
  );

  return (
    <View
      accessible
      role="img"
      accessibilityLabel={`${LABEL(language)}. ${value(language)}`}
      style={{ height }}
      onLayout={(event) => setWidth(event.nativeEvent.layout.width)}>
      {width > 0 && (
        <Svg width={width} height={height}>
          <Line
            x1={0}
            x2={width}
            y1={height * (1 - THRESHOLD)}
            y2={height * (1 - THRESHOLD)}
            stroke={colors.accent}
            strokeWidth={2}
            strokeDasharray="8 4"
          />
          <Polyline
            points={points.map(({ x, y }) => `${x},${y}`).join(' ')}
            fill="none"
            stroke={colors.accentSecondary}
            strokeWidth={2.5}
            strokeLinecap="round"
            strokeLinejoin="round"
          />
          {points.map(({ x, y }) => (
            <Circle
              key={x}
              cx={x}
              cy={y}
              r={MARKER_RADIUS}
              fill={colors.background}
              stroke={colors.accentSecondary}
              strokeWidth={2}
            />
          ))}
        </Svg>
      )}
    </View>
  );
}
