<script setup>
import EditorFields from './EditFields.vue'
import ToggleSwitch from 'primevue/toggleswitch'
import StoryPoints from './EditPoints.vue'
const model = defineModel({ type: Object, required: true })
const fields = [
  {
    path: 'story.title',
    label: 'story0',
    multiline: false,
  },
]
</script>
<template>
  <div class="flex flex-col gap-4">
    <label class="flex items-center justify-between gap-3"
      >{{ $t('admin.weddingEditor.show') }}<ToggleSwitch v-model="model.settings.visibility.story"
    /></label>
    <StoryPoints v-model="model" />
    <EditorFields v-model="model.text" :fields="fields" />
  </div>
</template>
