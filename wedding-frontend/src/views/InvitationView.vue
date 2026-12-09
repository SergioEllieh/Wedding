<script setup>
import { ref, onMounted, onBeforeUnmount } from 'vue'
import { useI18n } from 'vue-i18n'
import InvitationContent from './InvitationContent.vue'
import wedding from '@/data/wedding.json'
import { weddingService } from '@/services/weddingService'

const { getLocaleMessage, mergeLocaleMessage, setLocaleMessage } = useI18n({ useScope: 'global' })
const settings = ref(null)
const media = ref({})
const originals = new Map()
let active = true

onMounted(async () => {
  try {
    const site = await weddingService.load()
    if (!active) return

    media.value = site.media
    for (const language of ['en', 'ar']) {
      originals.set(language, JSON.parse(JSON.stringify(getLocaleMessage(language))))
      mergeLocaleMessage(language, site.texts[language])
    }

    settings.value = {
      ...wedding,
      ...site.settings,
      weddingDate: {
        ...wedding.weddingDate,
        date: site.date ?? wedding.weddingDate.date,
        dateTime: site.eventAt ?? wedding.weddingDate.dateTime,
        timezone: site.timezone ?? wedding.weddingDate.timezone,
      },
      rsvp: {
        ...wedding.rsvp,
        enabled: site.rsvpEnabled ?? wedding.rsvp.enabled,
      },
    }
  } catch {
    if (active) settings.value = wedding
  }
})

onBeforeUnmount(() => {
  active = false
  for (const [language, messages] of originals) setLocaleMessage(language, messages)
})
</script>

<template>
  <InvitationContent v-if="settings" :wedding="settings" :media="media" />
  <p v-else role="status" class="p-8 text-center">{{ $t('rsvp.loading') }}</p>
</template>
