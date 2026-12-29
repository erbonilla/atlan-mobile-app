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
    "Atlan shows your training week and today's session, and keeps a record of what you finish. Before we start, a few short questions about how you train.",
    'Atlan te muestra tu semana de entrenamiento y la sesión de hoy, y guarda un registro de lo que terminas. Antes de empezar, unas preguntas cortas sobre tu manera de entrenar.'
  ),
  begin: bilingual('Begin', 'Comenzar'),

  calibrationTitle: bilingual('A few short questions', 'Unas preguntas cortas'),
  calibrationDetail: bilingual(
    'There are no right answers. The questions are for you to think about: the app does not save your answers or change with them.',
    'No hay respuestas correctas. Las preguntas son para que pienses en cómo entrenas: la app no guarda tus respuestas ni cambia con ellas.'
  ),
  continue: bilingual('Continue', 'Continuar'),

  readyTitle: bilingual('Ready to start', 'Todo listo para empezar'),
  readyDetail: bilingual('This is how the app works.', 'Así funciona la app.'),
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

export type AppFact = { label: Bilingual; state: Bilingual; detail: Bilingual };

/** What the app does for everyone. The answers change nothing, so none is shown as a setting. */
export const APP_FACTS: AppFact[] = [
  {
    label: bilingual('Your classes', 'Tus clases'),
    state: bilingual('In Plan', 'En Plan'),
    detail: bilingual(
      'Choose your plan and class times. Until you do, the week you see is an example.',
      'Elige tu plan y tus horarios. Mientras no los elijas, la semana que ves es un ejemplo.'
    ),
  },
  {
    label: bilingual('Depth on demand', 'Detalle cuando lo pidas'),
    state: bilingual('One tap', 'A un toque'),
    detail: bilingual(
      'The “why” opens from its button, with its source or a note that it has none yet.',
      'El “porqué” se abre desde su botón, con su fuente o con el aviso de que aún no la tiene.'
    ),
  },
  {
    label: bilingual('Class reminders', 'Recordatorios de clase'),
    state: bilingual('Optional', 'Opcionales'),
    detail: bilingual(
      'Turn them on in Settings. They arrive at 7:00 a.m. on the days of your classes.',
      'Actívalos en Ajustes. Llegan a las 7:00 a.m. los días de tus clases.'
    ),
  },
];
