export type LengthUnit = 'm' | 'km';

/** Kept in the unit it was written in. Endurance sport is metric everywhere. */
export type Distance = { value: number; unit: LengthUnit };

const METERS_PER: Record<LengthUnit, number> = { m: 1, km: 1000 };

export const meters = (value: number): Distance => ({ value, unit: 'm' });
export const kilometers = (value: number): Distance => ({ value, unit: 'km' });

export const inMeters = ({ value, unit }: Distance): number => value * METERS_PER[unit];

/** Adds distances up in the unit of the first one. Undefined when there are none. */
export function sumDistances(distances: Distance[]): Distance | undefined {
  if (distances.length === 0) return undefined;
  const { unit } = distances[0];
  const total = distances.reduce((sum, distance) => sum + inMeters(distance), 0);
  return { value: total / METERS_PER[unit], unit };
}

export const formatNumber = (value: number): string => String(Math.round(value * 100) / 100);

export const formatDistance = ({ value, unit }: Distance): string =>
  `${formatNumber(value)} ${unit}`;

/** `m:ss`, or `h:mm:ss` past the hour. */
export function formatClock(seconds: number): string {
  const total = Math.round(seconds);
  const hours = Math.floor(total / 3600);
  const minutes = Math.floor((total % 3600) / 60);
  const rest = String(total % 60).padStart(2, '0');
  return hours > 0
    ? `${hours}:${String(minutes).padStart(2, '0')}:${rest}`
    : `${minutes}:${rest}`;
}

/** Time per 100 m in the water, or per km on foot. */
export type Pace = { seconds: number; per: Distance };

export const formatPace = ({ seconds }: Pace): string =>
  `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, '0')}`;

/** How long this pace says a distance should take, in seconds. */
export const paceDuration = (pace: Pace, distance: Distance): number =>
  (pace.seconds * inMeters(distance)) / inMeters(pace.per);
