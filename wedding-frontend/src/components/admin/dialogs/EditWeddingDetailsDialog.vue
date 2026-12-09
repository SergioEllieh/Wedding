<script setup>
import { ref, watch, computed } from 'vue'
import { useI18n } from 'vue-i18n'
import Dialog from 'primevue/dialog'
import Button from 'primevue/button'
import SelectButton from 'primevue/selectbutton'

import wedding from '@/data/wedding.json'
import en from '@/i18n/locales/en.json'
import ar from '@/i18n/locales/ar.json'
import { weddingService } from '@/services/weddingService'

import EditVerse from '../editors/EditVerse.vue'
import EditInvitation from '../editors/EditInvitationSection.vue'
import EditDate from '../editors/EditDate.vue'
import EditCountdown from '../editors/EditCountdown.vue'
import EditStory from '../editors/EditOurStory.vue'
import EditLocation from '../editors/EditLocation.vue'
import EditGifts from '../editors/EditWeddingGifts.vue'
import EditRSVP from '../editors/EditRSVP.vue'
import EditFooter from '../editors/EditFooter.vue'

const visible = defineModel('visible', { type: Boolean, default: false })
const props = defineProps({ weddingId: { type: String, required: true } })
const busy = ref(false)
const error = ref('')
const { t } = useI18n()
const editors = {
  verse: EditVerse,
  invitation: EditInvitation,
  date: EditDate,
  countdown: EditCountdown,
  story: EditStory,
  location: EditLocation,
  gifts: EditGifts,
  rsvp: EditRSVP,
  footer: EditFooter,
}
const clone = (value) => JSON.parse(JSON.stringify(value))
function defaults() {
  const settings = clone(wedding)
  settings.visibility = {
    ...Object.fromEntries(Object.keys(editors).map((key) => [key, true])),
    ...settings.visibility,
  }
  settings.visibility.gifts = settings.gift.enabled
  settings.visibility.rsvp = settings.rsvp.enabled
  settings.invitation = { layout: 'personalized', ...settings.invitation }
  settings.locations = settings.locations.map((item) => ({
    enabled: true,
    date: settings.weddingDate.date,
    ...item,
  }))
  settings.story = settings.story.map((item) => ({ enabled: true, ...item }))
  const texts = { en: clone(en), ar: clone(ar) }
  for (const text of Object.values(texts)) {
    text.invitation.inviteLine ??= text.invitation.announcement
    text.invitation.celebrationLine ??= ''
  }
  return { settings, texts }
}
const saved = ref(defaults())
const draft = ref(clone(saved.value))
const section = ref('')
const language = ref('en')
const model = computed({
  get: () => ({ settings: draft.value.settings, text: draft.value.texts[language.value] }),
  set: (value) => {
    draft.value.settings = value.settings
    draft.value.texts[language.value] = value.text
  },
})
function open(key) {
  draft.value = clone(saved.value)
  section.value = key
}
function back() {
  draft.value = clone(saved.value)
  section.value = ''
}
function reset() {
  const original = defaults()
  const key = section.value
  const paths = {
    verse: ['invitation.bibleVerse'],
    invitation: [
      'couple',
      'invitation.familyAnnouncement',
      'invitation.inviteLine',
      'invitation.celebrationLine',
    ],
    date: ['invitation.dateLabel'],
    countdown: ['countdown'],
    story: ['story'],
    location: ['locations'],
    gifts: ['gift'],
    rsvp: ['rsvp'],
    footer: ['footer'],
  }
  for (const lang of ['en', 'ar'])
    for (const path of paths[key]) {
      const keys = path.split('.')
      const last = keys.pop()
      const target = keys.reduce((obj, k) => obj[k], draft.value.texts[lang])
      const source = keys.reduce((obj, k) => obj[k], original.texts[lang])
      target[last] = clone(source[last])
    }
  const setting = {
    invitation: 'invitation',
    date: 'weddingDate',
    story: 'story',
    location: 'locations',
    gifts: 'gift',
    rsvp: 'rsvp',
  }[key]
  if (setting) draft.value.settings[setting] = clone(original.settings[setting])
  draft.value.settings.visibility[key] = original.settings.visibility[key]
}
async function save() {
  if (busy.value) return
  busy.value = true
  error.value = ''
  draft.value.settings.gift.enabled = draft.value.settings.visibility.gifts
  draft.value.settings.rsvp.enabled = draft.value.settings.visibility.rsvp
  try {
    const payload = clone(draft.value)
    await weddingService.saveDetails(props.weddingId, payload)
    saved.value = payload
    section.value = ''
  } catch {
    error.value = 'Unable to save wedding details. Check the date and try again.'
  } finally {
    busy.value = false
  }
}
watch(visible, async (value, _, onCleanup) => {
  if (!value) return
  let current = true
  onCleanup(() => { current = false })
  busy.value = true
  error.value = ''
  try {
    const site = await weddingService.load()
    if (!current) return
    const initial = defaults()
    Object.assign(initial.settings, site.settings)
    if (site.date) initial.settings.weddingDate.date = site.date
    if (site.rsvpEnabled !== undefined) {
      initial.settings.rsvp.enabled = site.rsvpEnabled
      initial.settings.visibility.rsvp = site.rsvpEnabled
      initial.settings.rsvp.deadline = site.rsvpDeadline
        ? new Intl.DateTimeFormat('sv-SE', { timeZone: site.timezone }).format(new Date(site.rsvpDeadline))
        : ''
    }
    for (const lang of ['en', 'ar']) Object.assign(initial.texts[lang], site.texts[lang])
    saved.value = initial
    back()
  } catch {
    if (current) error.value = 'Unable to load wedding details. Reopen the editor to retry.'
  } finally {
    if (current) busy.value = false
  }
})
</script>
<template>
  <Dialog
    v-model:visible="visible"
    modal
    :draggable="false"
    class="w-[95vw] max-w-2xl"
    :header="t('admin.weddingEditor.' + (section || 'title'))"
  >
    <p v-if="error" role="alert" class="mb-4 text-red-700">{{ error }}</p>
    <div v-if="!section" class="grid gap-3 sm:grid-cols-2">
      <Button
        v-for="key in Object.keys(editors)"
        :key="key"
        outlined
        :label="t('admin.weddingEditor.' + key)"
        :disabled="busy || Boolean(error)"
        class="rounded-lg! border-wedding-gold! font-body text-sm! text-wedding-dark-gold! hover:bg-paper!"
        @click="open(key)"
      />
    </div>
    <div v-else class="flex flex-col gap-4">
      <SelectButton v-model="language" :options="['en', 'ar']" :allow-empty="false" />
      <component :is="editors[section]" v-model="model" />
    </div>
    <template #footer>
      <div v-if="section" class="flex w-full flex-wrap justify-between gap-2">
        <Button severity="danger" outlined class="rounded-lg! font-body text-sm!" :label="t('admin.weddingEditor.reset')" @click="reset" />
        <div class="flex gap-2">
          <Button
            outlined
            class="rounded-lg! border-wedding-gold! font-body text-sm! text-wedding-dark-gold! hover:bg-paper!"
            :label="t('admin.weddingEditor.back')"
            @click="back"
          />
          <Button
            icon="pi pi-save"
            class="rounded-lg! border-wedding-gold! bg-wedding-gold! font-body text-sm! text-stone-900! hover:bg-wedding-ivory!"
            :loading="busy"
            :label="t('admin.weddingEditor.save')"
            @click="save"
          />
        </div>
      </div>
    </template>
  </Dialog>
</template>
