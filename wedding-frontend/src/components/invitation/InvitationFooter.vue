<script setup>
import { useI18n } from 'vue-i18n'

const { t } = useI18n()
</script>

<template>
  <footer
    class="flex w-full flex-col items-center justify-center bg-wedding-ivory px-6 py-28 text-center sm:px-10 sm:py-36"
  >
    <!-- Title -->
    <h2
      class="font-display text-[clamp(1.6rem,4.5vw,2rem)] font-normal leading-tight text-wedding-text"
    >
      {{ t('footer.title') }}
    </h2>

    <!-- Description -->
    <p class="mt-6 font-body text-base leading-relaxed text-ink-700">
      {{ t('footer.description') }}
    </p>

    <!-- Couple signature -->
    <p class="mt-12 font-script text-3xl italic text-brass-light sm:text-[2rem]">
      {{ t('footer.signature') }}
    </p>
  </footer>
</template>
