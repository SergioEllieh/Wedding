<script setup>
import EditorFields from './EditFields.vue'
import ToggleSwitch from 'primevue/toggleswitch'
import InputText from 'primevue/inputtext'
const model = defineModel({ type: Object, required: true })
const fields = [
  {
    path: 'gift.title',
    label: 'gifts0',
    multiline: false,
  },
  {
    path: 'gift.description',
    label: 'gifts1',
    multiline: true,
  },
  {
    path: 'gift.provider',
    label: 'gifts2',
    multiline: false,
  },
  {
    path: 'gift.numberLabel',
    label: 'gifts3',
    multiline: false,
  },
]
</script>
<template>
  <div class="flex flex-col gap-4">
    <label class="flex items-center justify-between gap-3"
      >{{ $t('admin.weddingEditor.show') }}<ToggleSwitch v-model="model.settings.visibility.gifts"
    /></label>
    <label v-for="key in ['brideNumber', 'groomNumber']" :key="key" class="flex flex-col gap-2"
      >{{ $t('admin.weddingEditor.' + key)
      }}<InputText v-model="model.settings.gift[key]" dir="ltr"
    /></label>
    <EditorFields v-model="model.text" :fields="fields" />
  </div>
</template>
