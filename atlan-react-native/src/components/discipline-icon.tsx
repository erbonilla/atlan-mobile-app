import type { Discipline } from '@/core/training';
import { Icon, type IconSource } from './icon';

const ICONS: Record<Discipline, IconSource> = {
  pool: { name: 'swim' },
  openWater: { name: 'openWater' },
  run: { name: 'run' },
  bike: { name: 'bike' },
  strength: { name: 'strength' },
  rest: { name: 'rest' },
};

export function DisciplineIcon({ discipline, color }: { discipline: Discipline; color: string }) {
  return <Icon {...ICONS[discipline]} size={20} color={color} />;
}
