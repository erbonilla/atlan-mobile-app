/** Calendar days in the phone's own time zone. All dates are epoch milliseconds. */

export function startOfDay(date: number): number {
  const day = new Date(date);
  day.setHours(0, 0, 0, 0);
  return day.getTime();
}

export function addDays(date: number, days: number): number {
  const day = new Date(date);
  day.setDate(day.getDate() + days);
  return day.getTime();
}

export const isSameDay = (a: number, b: number): boolean => startOfDay(a) === startOfDay(b);
