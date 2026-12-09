<script setup>
import { computed, inject } from 'vue'
import { useI18n } from 'vue-i18n'

import LocationCard from '@/components/common/LocationCard.vue'
const wedding = inject('invitationSettings')

const { t, locale } = useI18n()

const dateLocale = computed(() => {
  if (locale.value === 'ar') {
    return 'ar-LB'
  }

  return 'en-US'
})

// Format the wedding date
const formatDate = (localDate) => {
  const date = new Date(
    `${localDate}T00:00:00Z`,
  )

  return new Intl.DateTimeFormat(dateLocale.value, {
    weekday: 'long',
    month: 'long',
    day: 'numeric',
    year: 'numeric',
    timeZone: 'UTC',
  }).format(date)
}

// Format time from 18:00 to 6:00 PM
const formatTime = (time) => {
  const date = new Date(`2000-01-01T${time}:00Z`)

  return new Intl.DateTimeFormat(dateLocale.value, {
    hour: 'numeric',
    minute: '2-digit',
    hour12: true,
    timeZone: 'UTC',
  }).format(date)
}

// Generate the Google Maps link
const getMapUrl = (location) => {
  const query = encodeURIComponent(location)

  return `https://www.google.com/maps/search/?api=1&query=${query}`
}

// Prepare location data
const locations = computed(() => {
  return wedding.locations.filter((location) => location.enabled !== false).map((location) => ({
    id: location.id,
    title: t(`locations.${location.id}.title`),
    name: t(`locations.${location.id}.name`),
    address: t(`locations.${location.id}.address`),
    date: formatDate(location.date || wedding.weddingDate.date),
    time: formatTime(location.time),
    icon: location.icon,
    mapUrl: getMapUrl(location.mapQuery),
  }))
})
</script>

<template>
  <section
    class="bg-wedding-ivory px-5 py-24 text-center sm:px-6"
  >
    <!-- Section heading -->
    <h2
      class="font-display text-3xl font-normal text-ink-700 md:text-5xl"
    >
      {{ $t('locations.title') }}
    </h2>

    <!-- Golden divider -->
    <div class="mx-auto my-6 h-px w-24 bg-brass/60"></div>

    <!-- Location cards -->
    <div
      class="mt-12 flex flex-col items-stretch gap-12 min-[480px]:flex-row min-[480px]:gap-8"
    >
      <LocationCard
        v-for="location in locations"
        :key="location.id"
        :title="location.title"
        :name="location.name"
        :date="location.date"
        :time="location.time"
        :address="location.address"
        :icon="location.icon"
        :map-url="location.mapUrl"
      />
    </div>
  </section>
</template>
