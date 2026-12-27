import { Linking } from 'react-native';

import { Button, type ButtonProps } from './button';

type LinkButtonProps = Pick<ButtonProps, 'title' | 'variant'> & { url: string };

/** A button that leaves the app, and is announced as a link. */
export function LinkButton({ url, ...props }: LinkButtonProps) {
  return (
    <Button
      {...props}
      role="link"
      icon={{ name: 'externalLink', weight: 'bold' }}
      onPress={() => {
        Linking.openURL(url).catch((error) => console.error(`Could not open ${url}`, error));
      }}
    />
  );
}
