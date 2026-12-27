/**
 * Depth on demand. The citation is required: every "why" carries a source, or it
 * does not ship.
 */
export type Citation =
  | {
      kind: 'book';
      authors: string;
      year: number;
      title: string;
      edition: string;
      city: string;
      publisher: string;
      pages: string;
    }
  | {
      kind: 'article';
      authors: string;
      year: number;
      title: string;
      journal: string;
      volume: string;
      pages: string;
    };

export type WhyEntry = {
  eyebrow: string;
  title: string;
  mechanism: string;
  bullets: string[];
  prescription: string;
  citation: Citation;
};

/**
 * `why.metric.load` and `why.metric.recovery` are left out on purpose: they have
 * no verified source yet, and the sheet says so.
 */
const ENTRIES: Partial<Record<string, WhyEntry>> = {
  'why.threshold': {
    eyebrow: 'Depth · Threshold',
    title: 'Why threshold',
    mechanism:
      'Threshold intervals develop lactate clearance — the rate at which your body processes accumulating lactate during sustained efforts. Repeating this stimulus at the boundary between sustainable and unsustainable pace raises the work rate you can hold for an extended duration.',
    bullets: [
      'Increased mitochondrial density in slow-twitch fibers',
      'Elevated capillarization around working muscle',
      'Improved enzymatic activity for aerobic energy production',
    ],
    prescription:
      'These adaptations distinguish trained endurance athletes from untrained populations. The standard prescription is 4–6 repetitions of 5–15 minutes at threshold pace, with short recoveries — the partial recovery is the point.',
    citation: {
      kind: 'book',
      authors: 'Maglischo, E. W.',
      year: 2003,
      title: 'Swimming Fastest',
      edition: '2nd ed.',
      city: 'Champaign, IL',
      publisher: 'Human Kinetics',
      pages: '348–356',
    },
  },
  'why.metric.consistency': {
    eyebrow: 'Depth · Consistency',
    title: 'Why consistency, not streaks',
    mechanism:
      'Consistency here counts weeks in which you completed most of what was planned — it does not count unbroken days. A streak makes a single missed session catastrophic, which is precisely the framing that ends adherence rather than sustaining it.',
    bullets: [
      'A swapped session counts as adherence, not attrition',
      'A skipped day reduces the rate; it does not reset anything',
      'No comparison against other athletes enters the calculation',
    ],
    prescription:
      'Self-determination theory distinguishes autonomy-supportive from controlling motivational structures. Across physical-activity contexts, autonomy-supportive conditions are associated with better sustained participation than controlling ones — which is why this metric reports a pattern rather than a scoreboard.',
    citation: {
      kind: 'article',
      authors:
        'Teixeira, P. J., Carraça, E. V., Markland, D., Silva, M. N., & Ryan, R. M.',
      year: 2012,
      title:
        'Exercise, physical activity, and self-determination theory: A systematic review',
      journal: 'International Journal of Behavioral Nutrition and Physical Activity',
      volume: 'Vol. 9',
      pages: 'Article 78',
    },
  },
};

export const findWhyEntry = (key: string): WhyEntry | undefined => ENTRIES[key];

export function formatCitation(citation: Citation): string {
  const start = `${citation.authors} (${citation.year}). ${citation.title}`;
  return citation.kind === 'book'
    ? `${start} (${citation.edition}). ${citation.city}: ${citation.publisher}, pp. ${citation.pages}.`
    : `${start}. ${citation.journal}, ${citation.volume}, ${citation.pages}.`;
}
