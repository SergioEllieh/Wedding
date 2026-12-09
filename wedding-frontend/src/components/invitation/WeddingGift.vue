<script setup>
import Card from 'primevue/card'
import { inject } from 'vue'

const { gift } = inject('invitationSettings')
</script>

<template>
  <section v-if="gift.enabled" class="bg-wedding-ivory px-5 py-24 text-center sm:px-8 sm:py-32">
    <!-- Section title -->
    <h2 class="font-display text-4xl font-normal text-[#5f584f] sm:text-5xl">
      {{ $t('gift.title') }}
    </h2>

    <!-- Golden divider -->
    <div class="mx-auto my-6 h-px w-24 bg-brass/60"></div>

    <!-- Gift description -->
    <p class="mx-auto max-w-lg font-body text-sm leading-relaxed text-ink-700 sm:text-base">
      {{ $t('gift.description') }}
    </p>

    <!-- Whish Money card -->
    <Card
      v-if="gift.whishNumber?.trim()"
      unstyled
      class="relative mx-auto mt-16 w-full max-w-md rounded-2xl border-[1.5px] border-brass-dark bg-wedding-ivory"
      :pt="{
        body: 'px-5 pt-12 pb-9 sm:px-8',
        content: 'flex flex-col items-center text-center',
      }"
    >
      <template #content>
        <!-- Floating mobile icon -->
        <div
          class="absolute top-0 left-1/2 flex h-12 w-12 -translate-x-1/2 -translate-y-1/2 items-center justify-center rounded-full border-[1.5px] border-brass-dark bg-paper"
        >
          <i class="pi pi-mobile text-xl! text-brass-dark" aria-hidden="true"></i>
        </div>

        <!-- Whish Money -->
        <h3 class="font-display text-2xl font-medium text-brass-light sm:text-[26px]">
          {{ $t('gift.provider') }}
        </h3>

        <!-- Number label -->
        <p class="mt-4 font-body text-base text-ink-700 sm:text-lg">
          {{ $t('gift.numberLabel') }}
        </p>

        <!-- Whish number -->
        <p
          dir="ltr"
          class="mt-3 font-display text-xl font-medium tracking-wider text-brass-light select-all sm:text-[26px]"
        >
          {{ gift.whishNumber }}
        </p>
      </template>
    </Card>
  </section>
</template>
