<script setup>
import Button from 'primevue/button'
import { useLanguage } from '@/composables/useLanguage'

const { locale, changeLanguage } = useLanguage()
</script>

<template>
  <div
    dir="ltr"
    class="inline-flex items-center gap-1 rounded-full border border-wedding-gold/40 bg-wedding-ivory/90 p-1 shadow-sm backdrop-blur-md"
  >
    <!-- English -->
    <Button
      unstyled
      type="button"
      :label="$t('languageSwitcher.english')"
      :aria-label="$t('languageSwitcher.switchToEnglish')"
      :aria-pressed="locale === 'en'"
      class="flex min-h-10 min-w-10 items-center justify-center rounded-full px-3 font-body text-xs font-medium transition-colors duration-300 sm:text-sm"
      :class="
        locale === 'en'
          ? 'bg-wedding-gold text-white'
          : 'text-wedding-dark-gold hover:bg-wedding-gold/10'
      "
      @click="changeLanguage('en')"
    />

    <!-- Arabic -->
    <Button
      unstyled
      type="button"
      :label="$t('languageSwitcher.arabic')"
      :aria-label="$t('languageSwitcher.switchToArabic')"
      :aria-pressed="locale === 'ar'"
      class="flex min-h-10 min-w-10 items-center justify-center rounded-full px-3 font-body text-xs font-medium transition-colors duration-300 sm:text-sm"
      :class="
        locale === 'ar'
          ? 'bg-wedding-gold text-white'
          : 'text-wedding-dark-gold hover:bg-wedding-gold/10'
      "
      @click="changeLanguage('ar')"
    />
  </div>
</template>
