<script setup>
import EditorFields from './EditFields.vue'
import ToggleSwitch from 'primevue/toggleswitch'
import DatePicker from 'primevue/datepicker'
const model = defineModel({ type: Object, required: true })
const fields = [
  {
    path: 'invitation.dateLabel',
    label: 'date0',
    multiline: false,
  },
]
</script>
<template>
  <div class="flex flex-col gap-4">
    <label class="flex items-center justify-between gap-3"
      >{{ $t('admin.weddingEditor.show') }}<ToggleSwitch v-model="model.settings.visibility.date"
    /></label>
    <label class="flex flex-col gap-2"
      >{{ $t('admin.weddingEditor.date')
      }}<DatePicker
        v-model="model.settings.weddingDate.date"
        update-model-type="string"
        date-format="yy-mm-dd"
        class="w-full"
    /></label>
    <EditorFields v-model="model.text" :fields="fields" />
  </div>
</template>
