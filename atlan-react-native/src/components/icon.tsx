import Svg, { Path } from 'react-native-svg';

import { colors } from '@/theme';
import { ICON_PATHS } from './icon-paths';

/** An icon and one of the weights it was generated in. */
export type IconSource = {
  [Name in keyof typeof ICON_PATHS]: {
    name: Name;
    weight?: keyof (typeof ICON_PATHS)[Name];
  };
}[keyof typeof ICON_PATHS];

type IconProps = IconSource & { size?: number; color?: string };

/** Decoration only: the words next to an icon carry its meaning. */
export function Icon({ name, weight, size = 24, color = colors.text }: IconProps) {
  const weights: Partial<Record<string, string>> = ICON_PATHS[name];
  return (
    <Svg width={size} height={size} viewBox="0 0 256 256" aria-hidden>
      <Path d={weights[weight ?? 'regular'] ?? Object.values(weights)[0]} fill={color} />
    </Svg>
  );
}
