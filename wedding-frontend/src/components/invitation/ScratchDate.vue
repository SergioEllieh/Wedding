<script setup>
import { computed, ref } from 'vue'
import { useI18n } from 'vue-i18n'

import ScratchCircle from '@/components/common/ScratchCircle.vue'
import { useCelebration } from '@/composables/useCelebration'

const props = defineProps({
  date: {
    type: String,
    required: true,
  },
})

const emit = defineEmits(['completed'])

const { locale, t } = useI18n()
const { celebrate } = useCelebration()

const scratchSection = ref(null)
const revealedCircles = ref([])

const weddingDate = computed(() => {
  return new Date(`${props.date}T00:00:00Z`)
})

const dateLocale = computed(() => {
  if (locale.value === 'ar') {
    return 'ar-LB'
  }

  return 'en-GB'
})

// Separate the date into three scratch circles
const dateParts = computed(() => {
  const options = {
    timeZone: 'UTC',
  }

  return [
    {
      id: 'day',
      label: t('scratchDate.day'),
      value: new Intl.DateTimeFormat(dateLocale.value, {
        ...options,
        day: '2-digit',
      }).format(weddingDate.value),
    },
    {
      id: 'month',
      label: t('scratchDate.month'),
      value: new Intl.DateTimeFormat(dateLocale.value, {
        ...options,
        month: '2-digit',
      }).format(weddingDate.value),
    },
    {
      id: 'year',
      label: t('scratchDate.year'),
      value: new Intl.DateTimeFormat(dateLocale.value, {
        ...options,
        year: 'numeric',
      }).format(weddingDate.value),
    },
  ]
})

// Example: Saturday
const weekday = computed(() => {
  return new Intl.DateTimeFormat(dateLocale.value, {
    weekday: 'long',
    timeZone: 'UTC',
  }).format(weddingDate.value)
})

// Example: 17 July 2027
const formattedDate = computed(() => {
  return new Intl.DateTimeFormat(dateLocale.value, {
    day: 'numeric',
    month: 'long',
    year: 'numeric',
    timeZone: 'UTC',
  }).format(weddingDate.value)
})

// Check whether all three circles are revealed
const isCompleted = computed(() => {
  return revealedCircles.value.length === 3
})

// Handle each revealed circle
const handleReveal = (id) => {
  if (revealedCircles.value.includes(id)) {
    return
  }

  revealedCircles.value.push(id)

  if (isCompleted.value) {
    if (scratchSection.value) {
      celebrate(scratchSection.value)
    }

    emit('completed')
  }
}
</script>

<template>
  <section
    ref="scratchSection"
    class="relative w-full bg-wedding-ivory px-6 pb-16 text-center sm:px-10"
  >
    <Transition
      mode="out-in"
      enter-active-class="transition-all duration-[620ms] ease-out motion-reduce:duration-0"
      enter-from-class="translate-y-2.5 scale-[0.97] opacity-0"
      enter-to-class="translate-y-0 scale-100 opacity-100"
      leave-active-class="transition-all duration-300 ease-in motion-reduce:duration-0"
      leave-from-class="scale-100 opacity-100"
      leave-to-class="scale-95 opacity-0"
    >
      <!-- Scratch mode -->
      <div v-if="!isCompleted" key="scratch-mode">
        <!-- Title -->
        <p class="font-body text-[11px] uppercase tracking-[0.3em] text-brass-dark">
          {{ $t('scratchDate.title') }}
        </p>

        <!-- Scratch circles -->
        <div class="mt-7 flex w-full items-center justify-center gap-3 sm:gap-6">
          <ScratchCircle
            v-for="part in dateParts"
            :key="part.id"
            :value="part.value"
            :label="part.label"
            @reveal="handleReveal(part.id)"
          />
        </div>

        <!-- Scratching instructions -->
        <div class="mt-6 flex flex-col items-center gap-2 text-brass-dark/85">
          <i
            class="pi pi-hand-pointer text-[34px]! motion-safe:animate-scratch-hand"
            aria-hidden="true"
          ></i>

          <p class="font-body text-[11px] uppercase tracking-[0.22em] text-ink-700/75">
            {{ $t('scratchDate.instruction') }}
          </p>
        </div>
      </div>

      <!-- Revealed date mode -->
      <div v-else key="revealed-mode" class="w-full pt-4 pb-20" aria-live="polite">
        <!-- Weekday -->
        <div class="flex w-full items-center justify-center gap-4">
          <div class="h-px flex-1 bg-linear-to-r from-transparent to-brass-dark/60"></div>

          <span
            class="font-script text-[clamp(2rem,7vw,3rem)] font-normal italic tracking-[0.12em] text-brass-dark"
          >
            {{ weekday }}
          </span>

          <div class="h-px flex-1 bg-linear-to-l from-transparent to-brass-dark/60"></div>
        </div>

        <!-- Complete wedding date -->
        <p
          class="mt-6 font-display text-[clamp(1.5rem,7.4vw,3.35rem)] font-normal leading-tight uppercase tracking-[0.12em] text-brass-dark"
        >
          {{ formattedDate }}
        </p>
      </div>
    </Transition>
  </section>
</template>
