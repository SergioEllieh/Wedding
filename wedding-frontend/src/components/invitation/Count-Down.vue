<script setup>
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { useCountdown } from '@/composables/useCountdown'

const props = defineProps({
  weddingDate: {
    type: String,
    required: true,
  },
})

const { t } = useI18n()

const { days, hours, minutes, seconds, isPast } = useCountdown(props.weddingDate)

const units = computed(() => [
  {
    id: 'days',
    value: days.value,
    label: t('countdown.days'),
  },
  {
    id: 'hours',
    value: hours.value,
    label: t('countdown.hours'),
  },
  {
    id: 'minutes',
    value: minutes.value,
    label: t('countdown.minutes'),
  },
  {
    id: 'seconds',
    value: seconds.value,
    label: t('countdown.seconds'),
  },
])
</script>

<template>
  <section class="px-4 py-24 text-center sm:px-6">
    <div class="mx-auto max-w-2xl">
      <!-- Heading -->
      <h2 class="font-display text-3xl text-ink-700 md:text-5xl">
        {{ $t('countdown.title') }}
      </h2>

      <!-- Golden divider -->
      <div class="mx-auto my-6 h-px w-24 bg-brass/60"></div>

      <!-- Wedding date has passed -->
      <p v-if="isPast" class="font-script text-3xl italic text-brass-dark">&mdash;</p>

      <template v-else>
        <!-- Countdown cards -->
        <div class="mt-8 flex w-full items-stretch gap-2 sm:gap-6">
          <div
            v-for="unit in units"
            :key="unit.id"
            class="flex min-w-0 flex-1 flex-col items-center rounded-2xl border border-brass/30 bg-paper-dim/45 px-1 py-5 shadow-[0_8px_20px_rgba(70,46,12,0.08)] sm:px-2 sm:py-6"
          >
            <!-- Number -->
            <span
              class="font-display text-[clamp(1.25rem,5vw,1.875rem)] text-ink-700 tabular-nums sm:text-5xl"
            >
              {{ String(unit.value).padStart(2, '0') }}
            </span>

            <!-- Label -->
            <span
              class="mt-2 font-body text-[8px] uppercase tracking-wider text-brass-dark sm:text-[10px] sm:tracking-widest2"
            >
              {{ unit.label }}
            </span>
          </div>
        </div>

        <!-- Subtitle -->
        <p class="mt-6 font-script text-2xl italic text-brass-dark sm:text-3xl">
          {{ $t('countdown.subtitle') }}
        </p>
      </template>
    </div>
  </section>
</template>
