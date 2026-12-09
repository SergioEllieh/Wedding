<script setup>
import { computed, inject } from 'vue'
import { useI18n } from 'vue-i18n'

import Timeline from 'primevue/timeline'
import Image from 'primevue/image'


import { useScrollReveal } from '@/composables/useScrollReveal'
const wedding = inject('invitationSettings')
const imageFor = inject('invitationImage')

const { t, locale } = useI18n()
const { revealedIndex, registerElement } = useScrollReveal()

// Format milestone date
const formatDate = (date) => {
  return new Intl.DateTimeFormat(locale.value === 'ar' ? 'ar-LB' : 'en-GB', {
    day: 'numeric',
    month: 'long',
    year: 'numeric',
    timeZone: 'UTC',
  }).format(new Date(`${date}T00:00:00Z`))
}

// Prepare story milestones
const story = computed(() => {
  return wedding.story.filter((item) => item.enabled !== false)
    .sort((a, b) => a.date.localeCompare(b.date))
    .map((item, index) => ({
      ...item,
      index,
      title: t(`story.${item.id}`),
      formattedDate: formatDate(item.date),
      imageSrc: imageFor(`story.${item.id}`, `story/${item.image}`),
    }))
})

// Check if milestone is visible
const isVisible = (index) => {
  return index <= revealedIndex.value
}
</script>

<template>
  <section class="overflow-hidden bg-wedding-ivory px-4 py-24 text-center sm:px-6">
    <!-- Section title -->
    <h2 class="font-display text-3xl text-ink-700 md:text-5xl">
      {{ $t('story.title') }}
    </h2>

    <div class="mx-auto my-6 h-px w-24 bg-brass/60"></div>

    <!-- Flower and its connected stem -->
    <div class="mt-12 flex justify-center">
      <svg
        viewBox="0 0 100 140"
        fill="none"
        class="block h-35 w-25 text-brass"
        stroke="currentColor"
        stroke-width="1.2"
        aria-hidden="true"
      >
        <!-- Flower petals -->
        <path
          d="M50 45 Q25 20 50 5 Q75 20 50 45
             M50 45 Q80 5 95 25 Q95 50 50 45
             M50 45 Q90 65 70 85 Q45 75 50 45
             M50 45 Q20 85 5 60 Q10 35 50 45
             M50 45 Q5 40 15 15 Q45 10 50 45"
        />

        <!-- Flower stem -->
        <path d="M50 45 C65 90 5 95 50 140" stroke-linecap="round" />
      </svg>
    </div>

    <!-- PrimeVue Timeline -->
    <Timeline
      :value="story"
      align="alternate"
      unstyled
      dir="ltr"
      :pt="{
        root: 'mx-auto flex w-full max-w-md flex-col',
        event: 'flex h-48 odd:flex-row-reverse',
        eventOpposite: 'min-w-0 flex-1',
        eventSeparator: 'relative flex w-4 shrink-0 flex-col items-center',
        eventContent: 'relative min-w-0 flex-1',
        eventConnector: 'hidden',
      }"
    >
      <!-- Golden marker and connected curved line -->
      <template #marker="{ item }">
        <div class="relative flex w-4 justify-center">
          <!-- Golden dot -->
          <span
            class="absolute top-0 left-1/2 z-10 h-3.5 w-3.5 -translate-x-1/2 -translate-y-1/2 rounded-full border border-brass-dark bg-brass transition-opacity duration-500"
            :class="isVisible(item.index) ? 'opacity-100' : 'opacity-0'"
          ></span>

          <!-- Connected curved line -->
          <svg
            v-if="item.index < story.length - 1"
            viewBox="0 0 120 192"
            preserveAspectRatio="none"
            class="pointer-events-none absolute top-0 left-1/2 h-48 w-30 -translate-x-1/2 overflow-visible text-brass"
            fill="none"
            aria-hidden="true"
          >
            <path
              :d="
                item.index % 2 === 0
                  ? 'M60 0 C140 55 140 135 60 192'
                  : 'M60 0 C-20 55 -20 135 60 192'
              "
              pathLength="1"
              stroke="currentColor"
              stroke-width="1.2"
              stroke-linecap="round"
              stroke-dasharray="1"
              :stroke-dashoffset="isVisible(item.index + 1) ? 0 : 1"
              class="transition-[stroke-dashoffset] duration-1000 ease-out motion-reduce:transition-none"
            />
          </svg>
        </div>
      </template>

      <!-- Milestone content -->
      <template #content="{ item }">
        <div
          :ref="(element) => registerElement(element, item.index)"
          :data-index="item.index"
          class="relative flex flex-col items-center px-2 transition-all duration-700 ease-out motion-reduce:transition-none"
          :class="isVisible(item.index) ? 'translate-y-0 opacity-100' : 'translate-y-6 opacity-0'"
        >
          <!-- Illustration -->
          <div class="absolute bottom-full left-1/2 w-full max-w-28 -translate-x-1/2">
            <Image
              :src="item.imageSrc"
              :alt="item.title"
              class="block"
              imageClass="mx-auto max-h-28 w-full object-contain"
            />
          </div>

          <!-- Milestone title -->
          <h3
            v-if="item.showTitle"
            class="font-display text-xl leading-tight text-ink-700 sm:text-2xl"
          >
            {{ item.title }}
          </h3>

          <!-- Milestone date -->
          <p class="mt-1 font-script text-lg italic text-brass-dark sm:text-xl">
            {{ item.formattedDate }}
          </p>
        </div>
      </template>
    </Timeline>
  </section>
</template>
