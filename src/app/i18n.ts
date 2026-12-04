import { DOCUMENT } from '@angular/common';
import { inject } from '@angular/core';
import { TranslocoService } from '@jsverse/transloco';
import { PrimeNG } from 'primeng/config';

export const AVAILABLE_LANGS = ['it', 'en', 'es', 'fr', 'de', 'pt'] as const;
export type AppLang = (typeof AVAILABLE_LANGS)[number];
export const DEFAULT_LANG: AppLang = 'it';

/** Picks the first browser language we support, e.g. "pt-BR" -> "pt". */
export function detectLang(
  preferred: readonly string[] = navigator.languages ?? [navigator.language],
): AppLang {
  for (const tag of preferred) {
    const base = tag.toLowerCase().split('-')[0];
    if ((AVAILABLE_LANGS as readonly string[]).includes(base)) {
      return base as AppLang;
    }
  }
  return DEFAULT_LANG;
}

/** Month and day names for the PrimeNG datepicker, taken from Intl. */
function datepickerTranslation(lang: string) {
  const month = (style: 'long' | 'short') =>
    Array.from({ length: 12 }, (_, m) =>
      new Intl.DateTimeFormat(lang, { month: style }).format(new Date(2024, m, 1)),
    );
  // 2024-01-07 is a Sunday: PrimeNG expects arrays that start on Sunday.
  const day = (style: 'long' | 'short' | 'narrow') =>
    Array.from({ length: 7 }, (_, d) =>
      new Intl.DateTimeFormat(lang, { weekday: style }).format(new Date(2024, 0, 7 + d)),
    );
  const firstDayOfWeek = lang === 'en' || lang === 'pt' ? 0 : 1;

  return {
    monthNames: month('long'),
    monthNamesShort: month('short'),
    dayNames: day('long'),
    dayNamesShort: day('short'),
    dayNamesMin: day('narrow'),
    firstDayOfWeek,
    // Same order as the dd/MM/yyyy used elsewhere in the app.
    dateFormat: 'dd/mm/yy',
  };
}

/** Runs at startup: sets the active language, <html lang> and datepicker locale. */
export function initLanguage() {
  const transloco = inject(TranslocoService);
  const primeng = inject(PrimeNG);
  const document = inject(DOCUMENT);

  const lang = detectLang();
  transloco.setActiveLang(lang);
  document.documentElement.lang = lang;
  primeng.setTranslation(datepickerTranslation(lang));
}
