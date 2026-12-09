<script setup>
import EditorFields from './EditFields.vue'
import ToggleSwitch from 'primevue/toggleswitch'
import DatePicker from 'primevue/datepicker'
const model = defineModel({ type: Object, required: true })
const fields = [
  {
    path: 'rsvp.label',
    label: 'rsvp0',
    multiline: false,
  },
  {
    path: 'rsvp.title',
    label: 'rsvp1',
    multiline: false,
  },
  {
    path: 'rsvp.deadline',
    label: 'rsvp2',
    multiline: false,
  },
  {
    path: 'rsvp.accept',
    label: 'rsvp3',
    multiline: false,
  },
  {
    path: 'rsvp.decline',
    label: 'rsvp4',
    multiline: false,
  },
  {
    path: 'rsvp.guestCount',
    label: 'rsvp5',
    multiline: false,
  },
  {
    path: 'rsvp.whoAttending',
    label: 'rsvp6',
    multiline: false,
  },
  {
    path: 'rsvp.message',
    label: 'rsvp7',
    multiline: false,
  },
  {
    path: 'rsvp.submit',
    label: 'rsvp8',
    multiline: false,
  },
  {
    path: 'rsvp.update',
    label: 'rsvp9',
    multiline: false,
  },
  {
    path: 'rsvp.confirmationTitle',
    label: 'rsvp10',
    multiline: false,
  },
  {
    path: 'rsvp.confirmationYes',
    label: 'rsvp11',
    multiline: true,
  },
  {
    path: 'rsvp.confirmationNo',
    label: 'rsvp12',
    multiline: true,
  },
  {
    path: 'rsvp.editCta',
    label: 'rsvp13',
    multiline: false,
  },
]
</script>
<template>
  <div class="flex flex-col gap-4">
    <label class="flex items-center justify-between gap-3"
      >{{ $t('admin.weddingEditor.show') }}<ToggleSwitch v-model="model.settings.visibility.rsvp"
    /></label>
    <label class="flex flex-col gap-2"
      >{{ $t('admin.weddingEditor.deadline')
      }}<DatePicker
        v-model="model.settings.rsvp.deadline"
        update-model-type="string"
        date-format="yy-mm-dd"
        class="w-full"
    /></label>
    <EditorFields v-model="model.text" :fields="fields" />
  </div>
</template>
