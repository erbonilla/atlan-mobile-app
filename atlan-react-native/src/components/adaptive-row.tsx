import { View, type ViewProps } from 'react-native';

import { space } from '@/theme';
import { useLargeText } from './use-large-text';

type AdaptiveRowProps = ViewProps & {
  gap?: number;
  align?: 'center' | 'baseline' | 'stretch';
};

/** A row that becomes a column when text is too large to share the width. */
export function AdaptiveRow({
  gap = space.xs,
  align = 'center',
  style,
  ...props
}: AdaptiveRowProps) {
  const layout = useLargeText()
    ? ({ flexDirection: 'column', alignItems: 'stretch' } as const)
    : ({ flexDirection: 'row', alignItems: align } as const);
  return <View {...props} style={[layout, { gap }, style]} />;
}
