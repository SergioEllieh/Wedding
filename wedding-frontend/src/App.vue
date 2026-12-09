<script setup>
import { watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Toast from 'primevue/toast'

const { locale, t } = useI18n({
  useScope: 'global',
})

watch(
  locale,
  (language) => {
    document.documentElement.lang = language

    if (language === 'ar') {
      document.documentElement.dir = 'rtl'
    } else {
      document.documentElement.dir = 'ltr'
    }

    document.title = t('general.title')
  },
  { immediate: true },
)
</script>

<template>
  <Toast />

  <RouterView />
</template>
