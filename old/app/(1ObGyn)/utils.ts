// utils.ts

import { EtDatetime } from 'abushakir';

export const calculateGA = (lnmp: EtDatetime, dod: EtDatetime | null) => {
  if (!lnmp) return null;

  const currentDate = dod || new EtDatetime(); // Use current date if DOD is null
  const diffInDays = currentDate.fixed - lnmp.fixed;

  const months = Math.floor(diffInDays / 30);
  const daysInMonth = Math.floor(diffInDays % 30);
  const weeks = Math.floor(diffInDays / 7);
  const daysInWeek = Math.floor(diffInDays % 7);

  return { diffInDays, months, weeks, daysInMonth, daysInWeek };
};
