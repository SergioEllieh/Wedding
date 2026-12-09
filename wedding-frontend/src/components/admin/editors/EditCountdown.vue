<script setup>
import EditorFields from './EditFields.vue'
import ToggleSwitch from 'primevue/toggleswitch'
const model = defineModel({ type: Object, required: true })
const fields = [
  {
    path: 'countdown.title',
    label: 'countdown0',
    multiline: false,
  },
  {
    path: 'countdown.subtitle',
    label: 'countdown1',
    multiline: false,
  },
  {
    path: 'countdown.days',
    label: 'countdown2',
    multiline: false,
  },
  {
    path: 'countdown.hours',
    label: 'countdown3',
    multiline: false,
  },
  {
    path: 'countdown.minutes',
    label: 'countdown4',
    multiline: false,
  },
  {
    path: 'countdown.seconds',
    label: 'countdown5',
    multiline: false,
  },
]
</script>
<template>
  <div class="flex flex-col gap-4">
    <label class="flex items-center justify-between gap-3"
      >{{ $t('admin.weddingEditor.show')
      }}<ToggleSwitch v-model="model.settings.visibility.countdown"
    /></label>
    <EditorFields v-model="model.text" :fields="fields" />
  </div>
</template>
