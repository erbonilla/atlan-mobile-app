import type { SwapProposal } from '@/core/session-swap';
import { createStore, useStore } from './create-store';

/** The proposal waiting for the athlete's answer, in a sheet or a notification. */
const store = createStore<SwapProposal | undefined>(undefined);

export const getPendingSwap = store.get;
export const setPendingSwap = store.set;
export const usePendingSwap = (): SwapProposal | undefined => useStore(store);
