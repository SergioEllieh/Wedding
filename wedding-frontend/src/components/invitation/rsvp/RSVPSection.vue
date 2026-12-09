<script setup>
import { ref, computed, watch, nextTick } from 'vue'
import { useRoute } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { useToast } from 'primevue/usetoast'
import Button from 'primevue/button'

import AcceptRSVP from '@/components/invitation/rsvp/AcceptRSVP.vue'
import RejectRSVP from '@/components/invitation/rsvp/RejectRSVP.vue'
import { rsvpService } from '@/services/rsvpService'

const route = useRoute()
const toast = useToast()
const { t, locale } = useI18n()

const invitation = ref(null)
const editing = ref(false)
const heading = ref(null)
const showConfirmation = computed(() => Boolean(invitation.value?.response) && !editing.value)
const loading = ref(false)
const loadFailed = ref(false)
const submitting = ref(false)
const response = ref(null)
const selectedGuests = ref([])
const message = ref('')
const reload = ref(0)
const accessToken = computed(() => route.hash.slice(1) || route.params.slug)

watch([accessToken, reload], async ([token], _, onCleanup) => {
  let current = true
  onCleanup(() => { current = false })
  invitation.value = null
  editing.value = false
  loading.value = true
  loadFailed.value = false
  response.value = null
  selectedGuests.value = []
  message.value = ''

  try {
    const result = await rsvpService.getInvitation(token)
    if (!current) return
    invitation.value = result
    response.value = result?.response ?? null
    selectedGuests.value = result?.attendees ?? []
    message.value = result?.message ?? ''
  } catch {
    if (current) loadFailed.value = true
  } finally {
    if (current) loading.value = false
  }
}, { immediate: true })

const invitedGuests = computed(() => invitation.value?.members ?? [])
const isSoloInvitation = computed(() => invitedGuests.value.length === 1)
const attendeesForResponse = computed(() => {
  if (response.value !== 'accepted') return []
  return isSoloInvitation.value ? [invitedGuests.value[0].id] : selectedGuests.value
})
const deadline = computed(() => {
  if (!invitation.value?.deadline) return null
  return new Intl.DateTimeFormat(locale.value.startsWith('ar') ? 'ar-LB' : 'en-GB', {
    day: 'numeric',
    month: 'long',
    year: 'numeric',
    timeZone: invitation.value.timezone,
  }).format(new Date(invitation.value.deadline))
})

const canSubmit = computed(() => invitation.value?.canRespond
  && !submitting.value
  && (response.value === 'declined' || attendeesForResponse.value.length > 0))

const selectResponse = (value) => {
  response.value = value
  if (value === 'declined') selectedGuests.value = []
}

const editResponse = async () => {
  response.value = invitation.value.response
  selectedGuests.value = [...(invitation.value.attendees ?? [])]
  message.value = invitation.value.message ?? ''
  editing.value = true
  await nextTick()
  heading.value?.focus()
}

const submitRSVP = async () => {
  if (!canSubmit.value) return
  const currentInvitation = invitation.value
  const savedResponse = response.value
  const attendees = [...attendeesForResponse.value]
  const savedMessage = message.value.trim()
  submitting.value = true
  try {
    await rsvpService.submit(accessToken.value, savedResponse, attendees, savedMessage)
    if (invitation.value === currentInvitation) {
      invitation.value = { ...currentInvitation, response: savedResponse, attendees, message: savedMessage }
      editing.value = false
      await nextTick()
      heading.value?.focus()
    }
  } catch {
    if (invitation.value === currentInvitation) {
      toast.add({ severity: 'error', summary: t('rsvp.saveFailed'), life: 4000 })
    }
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <section class="bg-wedding-ivory px-5 py-24 sm:px-8 sm:py-32">
    <!-- Section heading -->
    <div class="text-center">
      <p class="font-body text-xs uppercase tracking-[0.35em] text-brass-dark">
        {{ $t('rsvp.label') }}
      </p>

      <h2
        ref="heading"
        tabindex="-1"
        class="mt-3 font-display font-normal text-ink-700 focus:outline-none"
        :class="showConfirmation ? 'text-4xl sm:text-5xl' : 'text-3xl sm:text-4xl'"
      >
        {{ $t(showConfirmation ? 'rsvp.confirmationTitle' : 'rsvp.title') }}
      </h2>
      <p v-if="invitation && !showConfirmation" class="mt-3 font-body">{{ invitation.name }}</p>

      <p v-if="deadline && !showConfirmation" class="mt-4 font-script text-lg italic text-brass-dark">
        {{ $t('rsvp.deadline', { date: deadline }) }}
      </p>

      <div class="mx-auto h-px w-24 bg-brass/60" :class="showConfirmation ? 'my-6' : 'my-8'"></div>
    </div>

    <!-- Invalid invitation -->
    <div v-if="showConfirmation" class="text-center font-body text-brass-dark">
      <p>{{ $t(invitation.response === 'accepted' ? 'rsvp.confirmationYes' : 'rsvp.confirmationNo') }}</p>
      <button
        v-if="invitation.canRespond"
        type="button"
        class="mt-6 min-h-11 cursor-pointer text-sm underline underline-offset-4"
        @click="editResponse"
      >
        {{ $t('rsvp.editCta') }}
      </button>
    </div>
    <p v-else-if="loading" role="status" class="text-center">{{ $t('rsvp.loading') }}</p>
    <div v-else-if="loadFailed" class="text-center">
      <p role="alert">{{ $t('rsvp.loadFailed') }}</p>
      <Button :label="$t('rsvp.retry')" text @click="reload++" />
    </div>
    <p v-else-if="!invitation" class="text-center font-body text-wedding-text">
      {{ $t('rsvp.unavailable') }}
    </p>

    <p v-else-if="!invitation.canRespond" class="text-center">{{ $t('rsvp.closed') }}</p>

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
          v-if="response === 'accepted' && !isSoloInvitation"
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
        :disabled="!canSubmit" :loading="submitting"
        class="min-h-14 w-full rounded-full bg-brass px-6 py-4 font-body text-sm uppercase tracking-[0.35em] text-[#493c20] transition-colors duration-300 hover:bg-brass-dark focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brass disabled:cursor-not-allowed disabled:opacity-40"
      >
        {{ $t(editing ? 'rsvp.update' : 'rsvp.submit') }}
      </Button>
    </form>
  </section>
</template>
