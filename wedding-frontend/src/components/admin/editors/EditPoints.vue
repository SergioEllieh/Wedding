<script setup>
import Button from 'primevue/button'
import InputText from 'primevue/inputtext'
import DatePicker from 'primevue/datepicker'
import ToggleSwitch from 'primevue/toggleswitch'
import FileUpload from 'primevue/fileupload'
const model = defineModel({ type: Object, required: true })
function add() {
  const id = crypto.randomUUID()
  model.value.settings.story.push({ id, date: '', image: '', enabled: true, showTitle: true })
  model.value.text.story[id] = ''
}
function move(index, delta) {
  const items = model.value.settings.story
  const next = index + delta
  if (next < 0 || next >= items.length) return
  ;[items[index], items[next]] = [items[next], items[index]]
}
function image(item, event) {
  const file = event.files?.[0]
  if (!file) return
  const reader = new FileReader()
  reader.onload = () => {
    item.image = reader.result
  }
  reader.readAsDataURL(file)
}
</script>
<template>
  <div
    v-for="(item, index) in model.settings.story"
    :key="item.id"
    class="flex flex-col gap-3 rounded-lg border p-3"
  >
    <div class="flex flex-wrap items-center gap-2">
      <ToggleSwitch v-model="item.enabled" :aria-label="$t('admin.weddingEditor.show')" />
      <span class="flex-1">{{ index + 1 }}</span>
      <Button
        icon="pi pi-arrow-up"
        text
        :disabled="index === 0"
        :aria-label="$t('admin.weddingEditor.up')"
        @click="move(index, -1)"
      />
      <Button
        icon="pi pi-arrow-down"
        text
        :disabled="index === model.settings.story.length - 1"
        :aria-label="$t('admin.weddingEditor.down')"
        @click="move(index, 1)"
      />
      <Button
        icon="pi pi-trash"
        text
        severity="danger"
        :aria-label="$t('admin.weddingEditor.remove')"
        @click="model.settings.story.splice(index, 1)"
      />
    </div>
    <label class="flex flex-col gap-2"
      >{{ $t('admin.weddingEditor.storyTitle') }}<InputText v-model="model.text.story[item.id]"
    /></label>
    <label class="flex flex-col gap-2"
      >{{ $t('admin.weddingEditor.date')
      }}<DatePicker v-model="item.date" update-model-type="string" date-format="yy-mm-dd"
    /></label>
    <label class="flex items-center gap-2"
      ><ToggleSwitch v-model="item.showTitle" />{{ $t('admin.weddingEditor.showTitle') }}</label
    >
    <img
      v-if="item.image?.startsWith('data:')"
      :src="item.image"
      alt=""
      class="max-h-40 self-center rounded object-contain"
    />
    <FileUpload
      mode="basic"
      accept="image/jpeg,image/png,image/webp"
      :max-file-size="5000000"
      :choose-label="$t('admin.weddingEditor.image')"
      custom-upload
      auto
      @select="image(item, $event)"
    />
  </div>
  <Button icon="pi pi-plus" outlined :label="$t('admin.weddingEditor.add')" @click="add" />
</template>
