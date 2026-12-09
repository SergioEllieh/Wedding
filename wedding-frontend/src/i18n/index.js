import { createI18n } from 'vue-i18n'

import en from './locales/en.json'
import ar from './locales/ar.json'

const savedLanguage = localStorage.getItem('language')

const defaultLanguage = savedLanguage === 'ar' ? 'ar' : 'en'

export const i18n = createI18n({
  legacy: false,
  locale: defaultLanguage,
  fallbackLocale: 'en',
  globalInjection: true,

  messages: {
    en,
    ar,
  },
})
