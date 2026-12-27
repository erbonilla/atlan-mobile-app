import { addDays } from '@/core/days';
import { kilometers, meters } from '@/core/measures';
import { createSession, newId, type TrainingWeek } from '@/core/training';

const MINUTE = 60;

/**
 * An example week, shown until the athlete chooses their classes. Three days are
 * already past and one of them was skipped, because a week that went exactly to
 * plan is not the week this app is for.
 */
export function sampleWeek(now: number): TrainingWeek {
  return {
    id: newId(),
    startDate: addDays(now, -3),
    blockIndex: 18,
    blockTotal: 24,
    sessions: [
      createSession({
        date: addDays(now, -3),
        discipline: 'run',
        title: 'Aerobic · ~45 min',
        distance: kilometers(8),
        estimatedDuration: 45 * MINUTE,
        intensity: 'aerobic',
        blocks: [
          { kind: 'warmUp', detail: '10 min easy', duration: 10 * MINUTE },
          { kind: 'mainSet', detail: '25 min steady', duration: 25 * MINUTE },
          { kind: 'coolDown', detail: '10 min easy', duration: 10 * MINUTE },
        ],
        state: 'completed',
      }),
      createSession({
        date: addDays(now, -2),
        discipline: 'strength',
        title: 'Dryland · ~35 min',
        estimatedDuration: 35 * MINUTE,
        intensity: 'technique',
        blocks: [
          {
            kind: 'mainSet',
            detail: '3 × 12 pull-downs, rows, core',
            duration: 30 * MINUTE,
            repeats: 3,
            restBetweenReps: 90,
          },
        ],
        state: 'completed',
      }),
      createSession({
        date: addDays(now, -1),
        discipline: 'pool',
        title: 'Endurance · ~40 min',
        distance: meters(1400),
        estimatedDuration: 40 * MINUTE,
        intensity: 'aerobic',
        blocks: [
          { kind: 'warmUp', detail: '300m easy', distance: meters(300) },
          { kind: 'mainSet', detail: '8 × 100m steady', distance: meters(800), repeats: 8 },
          { kind: 'coolDown', detail: '300m easy', distance: meters(300) },
        ],
        targetPace: { seconds: 105, per: meters(100) },
        sendOff: 130,
        state: 'skipped',
      }),
      createSession({
        date: now,
        discipline: 'pool',
        title: 'Threshold · ~30 min',
        distance: meters(1000),
        estimatedDuration: 30 * MINUTE,
        intensity: 'threshold',
        blocks: [
          { kind: 'warmUp', detail: '400m easy', distance: meters(400) },
          { kind: 'mainSet', detail: '4 × 100m at threshold', distance: meters(400), repeats: 4 },
          { kind: 'coolDown', detail: '200m easy', distance: meters(200) },
        ],
        targetPace: { seconds: 95, per: meters(100) },
        sendOff: 120,
        rationaleKey: 'why.threshold',
      }),
      createSession({
        date: addDays(now, 1),
        discipline: 'bike',
        title: 'Tempo · ~75 min',
        distance: kilometers(40),
        estimatedDuration: 75 * MINUTE,
        intensity: 'tempo',
        blocks: [
          { kind: 'warmUp', detail: '15 min spin', duration: 15 * MINUTE },
          {
            kind: 'mainSet',
            detail: '3 × 12 min at tempo',
            duration: 36 * MINUTE,
            repeats: 3,
            restBetweenReps: 5 * MINUTE,
          },
          { kind: 'coolDown', detail: '10 min spin', duration: 10 * MINUTE },
        ],
      }),
      createSession({
        date: addDays(now, 2),
        discipline: 'rest',
        title: 'Rest',
        estimatedDuration: 0,
        intensity: 'recovery',
      }),
      createSession({
        date: addDays(now, 3),
        discipline: 'openWater',
        title: 'Open water · ~50 min',
        distance: meters(2000),
        estimatedDuration: 50 * MINUTE,
        intensity: 'aerobic',
        blocks: [
          { kind: 'warmUp', detail: '200m easy, sighting', distance: meters(200) },
          {
            kind: 'mainSet',
            detail: '3 × 600m continuous',
            distance: meters(1800),
            repeats: 3,
            restBetweenReps: 2 * MINUTE,
          },
        ],
      }),
    ],
  };
}
