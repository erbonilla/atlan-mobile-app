/**
 * English and Spanish are written as a pair, to carry the same posture and not
 * the same words. "Hecho para atletas con vidas" would be correct, and wrong.
 */
import { bilingual, type Bilingual } from '@/core/localization';

/** Both are shown at once, because the athlete has not chosen a language yet. */
export const LANGUAGE_PROMPTS = ['Choose your language', 'Elige tu idioma'];

export const COPY = {
  back: bilingual('Back', 'Atrás'),

  welcomeEyebrow: bilingual('Welcome', 'Bienvenida'),
  welcomeTitle: bilingual(
    'Built for athletes with lives.',
    'Hecho para quienes entrenan entre todo lo demás.'
  ),
  welcomeBody: bilingual(
    'Atlan adapts the plan around your week — not the other way around. Before we start, a few short questions to tune the app to how you actually train.',
    'Atlan adapta el plan a tu semana — no al revés. Antes de empezar, unas preguntas cortas para afinarla a tu manera de entrenar.'
  ),
  begin: bilingual('Begin', 'Comenzar'),

  calibrationTitle: bilingual('A few short questions', 'Unas preguntas cortas'),
  calibrationDetail: bilingual(
    'No right answers. Just calibration.',
    'No hay respuestas correctas. Es solo calibración.'
  ),
  continue: bilingual('Continue', 'Continuar'),

  tunedTitle: bilingual('Tuned to your week', 'Ajustada a tu semana'),
  tunedDetail: bilingual("Here's how I'll work with you.", 'Así voy a trabajar contigo.'),
  seeFirstSession: bilingual('See your first session', 'Ver tu primera sesión'),
};

export type Question = { id: string; prompt: Bilingual; options: Bilingual[] };

export const QUESTIONS: Question[] = [
  {
    id: 'motivation',
    prompt: bilingual(
      'What pulls you to training most weeks?',
      '¿Qué te lleva a entrenar la mayoría de las semanas?'
    ),
    options: [
      bilingual('The space it gives me from work', 'El espacio que me da del trabajo'),
      bilingual('The pursuit of getting better', 'La búsqueda de mejorar'),
      bilingual('The structure for my week', 'La estructura que le da a mi semana'),
    ],
  },
  {
    id: 'disruption',
    prompt: bilingual(
      'When the plan meets life, what works?',
      'Cuando el plan se cruza con la vida, ¿qué funciona?'
    ),
    options: [
      bilingual('Flex the plan around the constraint', 'Ajustar el plan a la restricción'),
      bilingual('Hold the plan and catch up later', 'Mantener el plan y recuperar después'),
      bilingual('Drop the session and move on', 'Soltar la sesión y seguir'),
    ],
  },
  {
    id: 'depth',
    prompt: bilingual(
      'How much of the science do you want to see?',
      '¿Cuánta ciencia quieres ver?'
    ),
    options: [
      bilingual('Only when I ask for it', 'Solo cuando la pida'),
      bilingual('A short reason with each session', 'Una razón breve en cada sesión'),
      bilingual('The full mechanism, every time', 'El mecanismo completo, siempre'),
    ],
  },
  {
    id: 'notifications',
    prompt: bilingual('When should the app speak to you?', '¿Cuándo debería hablarte la app?'),
    options: [
      bilingual('Mornings and Sunday evenings', 'Mañanas y domingos por la tarde'),
      bilingual('Only when something changes', 'Solo cuando algo cambie'),
      bilingual('Before every session', 'Antes de cada sesión'),
    ],
  },
];

/** The option picked for each question, by question id. */
export type Answers = Record<string, number>;

export type TunedSetting = { label: Bilingual; state: Bilingual; detail: Bilingual };

const EVERY_SESSION = 2;

/** What the calibration did, shown back so that nothing is hidden. */
export function tunedSettings(answers: Answers): TunedSetting[] {
  const { id, options } = QUESTIONS[3];
  const picked = answers[id] ?? 0;
  return [
    {
      label: bilingual('Adaptive scheduling', 'Programación adaptativa'),
      state: bilingual('On', 'Activada'),
      detail: bilingual(
        "I'll absorb disruption before it becomes a missed session.",
        'Voy a absorber los imprevistos antes de que se conviertan en una sesión perdida.'
      ),
    },
    {
      label: bilingual('Depth on demand', 'Detalle cuando lo pidas'),
      state: bilingual('On', 'Activado'),
      detail: bilingual(
        'The “why” lives one tap from the term, with sources.',
        'El “porqué” está a un toque del término, con fuentes.'
      ),
    },
    {
      label: bilingual('Notifications', 'Avisos'),
      state:
        picked === EVERY_SESSION
          ? bilingual('Every session', 'Cada sesión')
          : bilingual('Minimal', 'Mínimos'),
      detail: options[picked],
    },
  ];
}
