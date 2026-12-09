import { useI18n } from 'vue-i18n'

export const useLanguage = () => {
  const { locale } = useI18n({
    useScope: 'global',
  })

  const changeLanguage = (language) => {
    if (language !== 'en' && language !== 'ar') {
      return
    }

    locale.value = language

    localStorage.setItem('language', language)
  }

  return {
    locale,
    changeLanguage,
  }
}
