<script setup>
import { computed } from 'vue'

import Checkbox from 'primevue/checkbox'
import Textarea from 'primevue/textarea'

defineProps({
  guests: {
    type: Array,
    required: true,
  },
})

const selectedGuests = defineModel('selectedGuests', {
  type: Array,
  required: true,
})

const message = defineModel('message', {
  type: String,
  required: true,
})

const guestCount = computed(() => {
  return selectedGuests.value.length
})
</script>

<template>
  <div class="flex w-full flex-col gap-6">
    <!-- Number of attending guests -->
    <div class="flex flex-col gap-2">
      <p class="font-body text-xs uppercase tracking-[0.3em] text-brass-dark">
        {{ $t('rsvp.guestCount') }}
      </p>

      <div
        aria-live="polite"
        class="rounded-lg border border-brass/50 bg-white/70 px-4 py-3 font-body text-base text-brass-dark"
      >
        {{ $t('rsvp.attending', { count: guestCount }) }}
      </div>
    </div>

    <!-- Guest selection -->
    <fieldset class="flex min-w-0 flex-col gap-2">
      <legend class="mb-2 font-body text-xs uppercase tracking-[0.3em] text-brass-dark">
        {{ $t('rsvp.whoAttending') }}
      </legend>

      <div class="flex flex-col gap-3 rounded-lg border border-brass/50 bg-white/70 p-4">
        <div v-for="guest in guests" :key="guest.id" class="flex min-h-6 items-center gap-3">
          <Checkbox
            v-model="selectedGuests"
            :input-id="`guest-${guest.id}`"
            :value="guest.id"
            unstyled
            :pt="{
              root: 'relative inline-flex h-4 w-4 shrink-0',
              input: 'absolute inset-0 z-10 m-0 h-full w-full cursor-pointer opacity-0',
              box: {
                class: [
                  'flex h-4 w-4 items-center justify-center rounded-xs border',
                  selectedGuests.includes(guest.id)
                    ? 'border-brass bg-brass text-[#493c20]'
                    : 'border-wedding-muted bg-white',
                ],
              },
              icon: 'h-3 w-3',
            }"
            class="focus-within:outline-2 focus-within:outline-offset-2 focus-within:outline-brass"
          />

          <label
            :for="`guest-${guest.id}`"
            class="cursor-pointer font-body text-base text-brass-dark"
          >
            {{ guest.name }}
          </label>
        </div>
      </div>
    </fieldset>

    <!-- Optional message -->
    <div class="flex flex-col gap-2">
      <label
        for="accept-message"
        class="font-body text-xs uppercase tracking-[0.3em] text-brass-dark"
      >
        {{ $t('rsvp.message') }}
      </label>

      <Textarea
        id="accept-message"
        v-model="message"
        rows="5"
        maxlength="1000"
        unstyled
        class="min-h-32 w-full resize-y rounded-lg border border-brass/50 bg-white/70 p-4 font-body text-base text-wedding-text outline-none transition-colors focus:border-brass"
      />
    </div>
  </div>
</template>
