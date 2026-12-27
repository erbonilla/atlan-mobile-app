import { useWindowDimensions } from 'react-native';

/** Where the iOS accessibility sizes begin, and where Android's largest steps are. */
const LARGE_TEXT_SCALE = 1.5;

/** Whether text is so large that things side by side should stack instead. */
export const useLargeText = (): boolean => useWindowDimensions().fontScale >= LARGE_TEXT_SCALE;
