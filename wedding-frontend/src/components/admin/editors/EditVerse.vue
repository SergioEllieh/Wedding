<script setup>
import EditorFields from './EditFields.vue'
import ToggleSwitch from 'primevue/toggleswitch'
const model = defineModel({ type: Object, required: true })
const fields = [
  {
    path: 'invitation.bibleVerse.firstLine',
    label: 'verse0',
    multiline: true,
  },
  {
    path: 'invitation.bibleVerse.secondLine',
    label: 'verse1',
    multiline: true,
  },
  {
    path: 'invitation.bibleVerse.reference',
    label: 'verse2',
    multiline: false,
  },
]
</script>
<template>
  <div class="flex flex-col gap-4">
    <label class="flex items-center justify-between gap-3"
      >{{ $t('admin.weddingEditor.show') }}<ToggleSwitch v-model="model.settings.visibility.verse"
    /></label>
    <EditorFields v-model="model.text" :fields="fields" />
  </div>
</template>
