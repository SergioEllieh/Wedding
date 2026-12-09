<script setup>
import Textarea from 'primevue/textarea'

const message = defineModel('message', {
  type: String,
  required: true,
})
</script>

<template>
  <div class="flex w-full flex-col gap-2">
    <label
      for="reject-message"
      class="font-body text-xs uppercase tracking-[0.3em] text-brass-dark"
    >
      {{ $t('rsvp.message') }}
    </label>

    <Textarea
      id="reject-message"
      v-model="message"
      rows="5"
      maxlength="1000"
      unstyled
      class="min-h-32 w-full resize-y rounded-lg border border-brass/50 bg-white/70 p-4 font-body text-base text-wedding-text outline-none transition-colors focus:border-brass"
    />
  </div>
</template>
