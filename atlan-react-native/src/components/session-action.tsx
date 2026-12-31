import { useRouter } from 'expo-router';

import { STATE_LABELS } from '@/core/copy';
import { isSameDay } from '@/core/days';
import { bilingual } from '@/core/localization';
import { isStartable, type Session } from '@/core/training';
import { useLanguage } from '@/state/preferences';
import { recordState } from '@/state/training';
import { useNow } from '@/state/use-now';
import { Button } from './button';
import { vibrate } from './haptics';
import { Reveal } from './reveal';
import { Text } from './text';

const COPY = {
  start: bilingual('Start session', 'Empezar sesión'),
  markAsDone: bilingual('Mark as done', 'Marcar como hecha'),
};

/** The one thing to do with a session now, or how it ended. */
export function SessionAction({ session }: { session: Session }) {
  const language = useLanguage();
  const ending = isStartable(session) ? undefined : STATE_LABELS[session.state];
  return (
    <>
      <Reveal when={ending !== undefined}>
        {ending && <Text variant="small">{ending(language)}</Text>}
      </Reveal>
      {isStartable(session) && <Action session={session} />}
    </>
  );
}

function Action({ session }: { session: Session }) {
  const router = useRouter();
  const language = useLanguage();
  const now = useNow();

  if (session.clubClass) {
    // Offered from the day of the class. The app cannot know the athlete went,
    // so it asks, and says nothing if they never answer.
    const hasCome = session.date < now || isSameDay(session.date, now);
    if (!hasCome) return null;
    return (
      <Button
        title={COPY.markAsDone(language)}
        icon={{ name: 'success', weight: 'bold' }}
        onPress={() => {
          vibrate('light');
          recordState(session.id, 'completed');
        }}
      />
    );
  }

  return (
    <Button
      title={COPY.start(language)}
      icon={{ name: 'caretRight', weight: 'bold' }}
      onPress={() => router.navigate({ pathname: '/wet-mode/[id]', params: { id: session.id } })}
    />
  );
}
