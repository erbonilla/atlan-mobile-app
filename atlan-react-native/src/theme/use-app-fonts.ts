import { Lato_400Regular } from '@expo-google-fonts/lato/400Regular';
import { Lato_400Regular_Italic } from '@expo-google-fonts/lato/400Regular_Italic';
import { Lato_700Bold } from '@expo-google-fonts/lato/700Bold';
import { Montserrat_700Bold } from '@expo-google-fonts/montserrat/700Bold';
import { Montserrat_800ExtraBold } from '@expo-google-fonts/montserrat/800ExtraBold';
import { Outfit_700Bold } from '@expo-google-fonts/outfit/700Bold';
import { RobotoMono_400Regular } from '@expo-google-fonts/roboto-mono/400Regular';
import { useFonts } from 'expo-font';

/** Each weight is its own file, because React Native cannot pick one from a variable font. */
const FONT_FILES = {
  Lato_400Regular,
  Lato_400Regular_Italic,
  Lato_700Bold,
  Montserrat_700Bold,
  Montserrat_800ExtraBold,
  Outfit_700Bold,
  RobotoMono_400Regular,
};

/** True once text can be drawn. A font that fails to load falls back to the system's. */
export function useAppFonts(): boolean {
  const [loaded, error] = useFonts(FONT_FILES);
  return loaded || error !== null;
}
