<script setup>
import { ref, computed, watch } from 'vue'
import { useRoute } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { useToast } from 'primevue/usetoast'

import Button from 'primevue/button'

import AcceptRSVP from '@/components/invitation/rsvp/AcceptRSVP.vue'
import RejectRSVP from '@/components/invitation/rsvp/RejectRSVP.vue'

import wedding from '@/data/wedding.json'
import guests from '@/data/guests.json'

const route = useRoute()
const toast = useToast()
const { t, locale } = useI18n()

const rsvp = wedding.rsvp

// Form data
const response = ref(null)
const selectedGuests = ref([])
const message = ref('')

// Find the invitation
const invitation = computed(() => {
  return guests.find((guest) => guest.slug === route.params.slug)
})

// Get invited guests
const invitedGuests = computed(() => {
  return invitation.value?.members || []
})

// Calculate attending guests
const guestCount = computed(() => {
  return selectedGuests.value.length
})

// Format RSVP deadline
const deadline = computed(() => {
  const language = locale.value.startsWith('ar') ? 'ar-LB' : 'en-GB'

  return new Intl.DateTimeFormat(language, {
    day: 'numeric',
    month: 'long',
    year: 'numeric',
    timeZone: 'UTC',
  }).format(new Date(rsvp.deadline))
})

// Validate the form
const canSubmit = computed(() => {
  if (!invitation.value) {
    return false
  } else if (response.value === 'accepted') {
    return guestCount.value > 0
  } else if (response.value === 'declined') {
    return true
  } else {
    return false
  }
})

// Select RSVP response
const selectResponse = (value) => {
  response.value = value

  if (value === 'declined') {
    selectedGuests.value = []
  }
}

// Reset the form
const resetForm = () => {
  response.value = null
  selectedGuests.value = []
  message.value = ''
}

// Reset when changing invitation
watch(() => route.params.slug, resetForm)

// Submit RSVP
const submitRSVP = () => {
  if (!canSubmit.value) {
    return
  }

  const rsvpData = {
    invitationSlug: route.params.slug,
    response: response.value,
    attendingGuests: [...selectedGuests.value],
    guestCount: guestCount.value,
    message: message.value.trim(),
  }

  // Temporary testing
  console.log('RSVP:', rsvpData)

  toast.add({
    severity: 'success',
    summary: t('rsvp.demoSuccess'),
    life: 3000,
  })
}
</script>

<template>
  <section v-if="rsvp.enabled" class="bg-wedding-ivory px-5 py-24 sm:px-8 sm:py-32">
    <!-- Section heading -->
    <div class="text-center">
      <p class="font-body text-xs uppercase tracking-[0.35em] text-brass-dark">
        {{ $t('rsvp.label') }}
      </p>

      <h2 class="mt-3 font-display text-3xl font-normal text-ink-700 sm:text-4xl">
        {{ $t('rsvp.title') }}
      </h2>

      <p class="mt-4 font-script text-lg italic text-brass-dark">
        {{ $t('rsvp.deadline', { date: deadline }) }}
      </p>

      <div class="mx-auto my-8 h-px w-24 bg-brass/60"></div>
    </div>

    <!-- Invalid invitation -->
    <p v-if="!invitation" class="text-center font-body text-wedding-text">
      {{ $t('rsvp.unavailable') }}
    </p>

    <!-- RSVP form -->
    <form v-else class="mx-auto flex w-full max-w-lg flex-col gap-6" @submit.prevent="submitRSVP">
      <!-- Accept and decline buttons -->
      <div class="flex flex-wrap justify-center gap-3 sm:gap-4">
        <Button
          type="button"
          unstyled
          :aria-pressed="response === 'accepted'"
          class="min-h-11 rounded-full border border-brass/60 px-5 py-3 font-body text-sm transition-colors duration-300 focus-visible:outline-2 focus-visible:outline-brass sm:px-6"
          :class="
            response === 'accepted'
              ? 'bg-brass text-[#493c20]'
              : 'bg-transparent text-brass-dark hover:bg-brass/10'
          "
          @click="selectResponse('accepted')"
        >
          {{ $t('rsvp.accept') }}
        </Button>

        <Button
          type="button"
          unstyled
          :aria-pressed="response === 'declined'"
          class="min-h-11 rounded-full border border-brass/60 px-5 py-3 font-body text-sm transition-colors duration-300 focus-visible:outline-2 focus-visible:outline-brass sm:px-6"
          :class="
            response === 'declined'
              ? 'bg-brass text-[#493c20]'
              : 'bg-transparent text-brass-dark hover:bg-brass/10'
          "
          @click="selectResponse('declined')"
        >
          {{ $t('rsvp.decline') }}
        </Button>
      </div>

      <!-- RSVP components -->
      <Transition
        mode="out-in"
        enter-active-class="transition duration-300 motion-reduce:transition-none"
        enter-from-class="translate-y-2 opacity-0"
        enter-to-class="translate-y-0 opacity-100"
        leave-active-class="transition duration-150 motion-reduce:transition-none"
        leave-from-class="opacity-100"
        leave-to-class="opacity-0"
      >
        <!-- Accepted invitation -->
        <AcceptRSVP
          v-if="response === 'accepted'"
          key="accepted"
          v-model:selected-guests="selectedGuests"
          v-model:message="message"
          :guests="invitedGuests"
        />

        <!-- Declined or no response yet -->
        <RejectRSVP v-else key="message-only" v-model:message="message" />
      </Transition>

      <!-- Submit button -->
      <Button
        type="submit"
        unstyled
        :disabled="!canSubmit"
        class="min-h-14 w-full rounded-full bg-brass px-6 py-4 font-body text-sm uppercase tracking-[0.35em] text-[#493c20] transition-colors duration-300 hover:bg-brass-dark focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brass disabled:cursor-not-allowed disabled:opacity-40"
      >
        {{ $t('rsvp.submit') }}
      </Button>
    </form>
  </section>
</template>
