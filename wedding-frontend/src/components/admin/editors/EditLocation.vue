<script setup>
import EditorFields from './EditFields.vue'
import ToggleSwitch from 'primevue/toggleswitch'
import InputText from 'primevue/inputtext'
import DatePicker from 'primevue/datepicker'
const model = defineModel({ type: Object, required: true })
const fields = [
  {
    path: 'locations.title',
    label: 'location0',
    multiline: false,
  },
  {
    path: 'locations.ceremony.title',
    label: 'location1',
    multiline: false,
  },
  {
    path: 'locations.reception.title',
    label: 'location2',
    multiline: false,
  },
  {
    path: 'locations.address',
    label: 'location3',
    multiline: false,
  },
  {
    path: 'locations.ceremony.mapLabel',
    label: 'location4',
    multiline: false,
  },
  {
    path: 'locations.reception.mapLabel',
    label: 'location5',
    multiline: false,
  },
  {
    path: 'locations.openMap',
    label: 'location6',
    multiline: false,
  },
]
</script>
<template>
  <div class="flex flex-col gap-4">
    <label class="flex items-center justify-between gap-3"
      >{{ $t('admin.weddingEditor.show')
      }}<ToggleSwitch v-model="model.settings.visibility.location"
    /></label>
    <div
      v-for="event in model.settings.locations"
      :key="event.id"
      class="grid gap-3 rounded-lg border p-3 sm:grid-cols-2"
    >
      <label class="flex items-center justify-between sm:col-span-2"
        >{{ model.text.locations[event.id].title }}<ToggleSwitch v-model="event.enabled"
      /></label>
      <label class="flex flex-col gap-2"
        >{{ $t('admin.weddingEditor.venue')
        }}<InputText v-model="model.text.locations[event.id].name"
      /></label>
      <label class="flex flex-col gap-2"
        >{{ $t('admin.weddingEditor.address')
        }}<InputText v-model="model.text.locations[event.id].address"
      /></label>
      <label class="flex flex-col gap-2"
        >{{ $t('admin.weddingEditor.date')
        }}<DatePicker v-model="event.date" update-model-type="string" date-format="yy-mm-dd"
      /></label>
      <label class="flex flex-col gap-2"
        >{{ $t('admin.weddingEditor.time') }}<InputText v-model="event.time" type="time"
      /></label>
      <label class="flex flex-col gap-2 sm:col-span-2"
        >{{ $t('admin.weddingEditor.map') }}<InputText v-model="event.mapQuery" dir="ltr"
      /></label>
    </div>
    <EditorFields v-model="model.text" :fields="fields" />
  </div>
</template>
