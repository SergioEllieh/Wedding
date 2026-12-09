<script setup>
import InputText from 'primevue/inputtext'
import Textarea from 'primevue/textarea'
const model = defineModel({ type: Object, required: true })
defineProps({ fields: { type: Array, required: true } })
function read(path) {
  return path.split('.').reduce((obj, key) => obj?.[key], model.value) ?? ''
}
function write(path, value) {
  const keys = path.split('.')
  const last = keys.pop()
  let target = model.value
  for (const key of keys) target = target[key] ??= {}
  target[last] = value
}
</script>
<template>
  <div class="grid gap-4 sm:grid-cols-2">
    <div
      v-for="field in fields"
      :key="field.path"
      class="flex min-w-0 flex-col gap-2"
      :class="field.multiline && 'sm:col-span-2'"
    >
      <label :for="field.path" class="text-sm font-medium">{{
        $t('admin.weddingEditor.' + field.label)
      }}</label>
      <component
        :is="field.multiline ? Textarea : InputText"
        :id="field.path"
        :model-value="read(field.path)"
        @update:model-value="write(field.path, $event)"
        class="w-full"
        dir="auto"
      />
    </div>
  </div>
</template>
