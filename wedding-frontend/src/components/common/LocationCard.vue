<script setup>
import Card from 'primevue/card'
import Button from 'primevue/button'

defineProps({
  title: {
    type: String,
    required: true,
  },
  name: {
    type: String,
    required: true,
  },
  date: {
    type: String,
    required: true,
  },
  time: {
    type: String,
    required: true,
  },
  address: {
    type: String,
    required: true,
  },
  icon: {
    type: String,
    required: true,
  },
  mapUrl: {
    type: String,
    required: true,
  },
})
</script>

<template>
  <Card
    unstyled
    class="relative flex w-full min-w-0 flex-1 flex-col rounded-2xl border-[1.5px] border-brass-dark bg-wedding-ivory"
    :pt="{
      body: 'flex flex-1 flex-col px-4 pt-12 pb-8 sm:px-6',
      content: 'flex flex-1 flex-col items-center text-center',
    }"
  >
    <template #content>
      <!-- Floating golden icon -->
      <div
        class="absolute top-0 left-1/2 flex h-12 w-12 -translate-x-1/2 -translate-y-1/2 items-center justify-center rounded-full border-[1.5px] border-brass-dark bg-paper"
      >
        <i :class="icon" class="text-xl! text-brass-dark" aria-hidden="true"></i>
      </div>

      <!-- Ceremony or Reception -->
      <p class="font-body text-[11px] uppercase tracking-[0.3em] text-brass-dark">
        {{ title }}
      </p>

      <!-- Location name -->
      <h3
        class="mt-3 flex min-h-24 w-full items-center justify-center font-display text-2xl leading-tight font-normal text-ink-700 sm:min-h-28 sm:text-3xl"
      >
        {{ name }}
      </h3>

      <!-- Golden divider -->
      <div class="my-6 h-px w-24 shrink-0 bg-brass/60"></div>

      <!-- Wedding date -->
      <p
        class="flex min-h-12 items-center justify-center font-body text-sm text-wedding-text sm:text-base"
      >
        {{ date }}
      </p>

      <!-- Wedding time -->
      <div class="mt-2 flex items-center justify-center gap-2 text-brass-dark">
        <i class="pi pi-clock text-sm!" aria-hidden="true"></i>

        <span class="font-body text-sm sm:text-base">
          {{ time }}
        </span>
      </div>

      <!-- Location address -->
      <div class="mt-5 flex min-h-16 items-center justify-center gap-2 text-wedding-muted">
        <i class="pi pi-map-marker shrink-0 text-sm!" aria-hidden="true"></i>

        <p class="font-body text-sm leading-relaxed">
          {{ $t('locations.address') }}: {{ address }}
        </p>
      </div>

      <!-- Google Maps button -->
      <div class="mt-auto w-full pt-8">
        <Button
          as="a"
          :href="mapUrl"
          target="_blank"
          rel="noopener noreferrer"
          unstyled
          class="flex min-h-16 w-full items-center justify-center gap-3 rounded-full border border-brass-dark px-4 py-3 font-body text-sm text-brass-dark transition-colors duration-300 hover:bg-brass/10 focus-visible:outline-2 focus-visible:outline-brass active:bg-brass/20"
        >
          <i class="pi pi-map-marker shrink-0 text-xs!" aria-hidden="true"></i>

          <span>
            {{ $t('locations.openMap') }}
          </span>
        </Button>
      </div>
    </template>
  </Card>
</template>
