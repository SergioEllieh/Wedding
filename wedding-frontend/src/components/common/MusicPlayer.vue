<script setup>
import Button from 'primevue/button'
import { useI18n } from 'vue-i18n'

const { t } = useI18n()

defineProps({
  isPlaying: {
    type: Boolean,
    default: false,
  },
})

const emit = defineEmits(['toggle'])
</script>

<template>
  <Button
    unstyled
    type="button"
    :aria-label="isPlaying ? t('music.pause') : t('music.play')"
    :title="isPlaying ? t('music.pause') : t('music.play')"
    class="flex h-11 w-11 shrink-0 items-center justify-center rounded-full border border-wedding-gold/60 bg-paper/90 text-wedding-gold backdrop-blur-sm transition-all duration-300 hover:bg-wedding-gold/10 active:scale-95 focus-visible:outline-2 focus-visible:outline-wedding-gold sm:h-12 sm:w-12"
    @click="emit('toggle')"
  >
    <svg
      xmlns="http://www.w3.org/2000/svg"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      stroke-width="1.5"
      stroke-linecap="round"
      stroke-linejoin="round"
      class="h-5 w-5"
      aria-hidden="true"
    >
      <path d="M9 18V5l12 3" />

      <ellipse cx="6" cy="18" rx="3" ry="3" />

      <line v-if="!isPlaying" x1="3" y1="22" x2="21" y2="2" />
    </svg>
  </Button>
</template>
