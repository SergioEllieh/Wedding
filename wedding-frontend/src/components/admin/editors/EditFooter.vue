<script setup>
import EditorFields from './EditFields.vue'
import ToggleSwitch from 'primevue/toggleswitch'
const model = defineModel({ type: Object, required: true })
const fields = [
  {
    path: 'footer.title',
    label: 'footer0',
    multiline: false,
  },
  {
    path: 'footer.description',
    label: 'footer1',
    multiline: true,
  },
  {
    path: 'footer.signature',
    label: 'footer2',
    multiline: false,
  },
]
</script>
<template>
  <div class="flex flex-col gap-4">
    <label class="flex items-center justify-between gap-3"
      >{{ $t('admin.weddingEditor.show') }}<ToggleSwitch v-model="model.settings.visibility.footer"
    /></label>
    <EditorFields v-model="model.text" :fields="fields" />
  </div>
</template>
