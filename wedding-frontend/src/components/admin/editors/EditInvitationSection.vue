<script setup>
import EditorFields from './EditFields.vue'
import RadioButton from 'primevue/radiobutton'
const model = defineModel({ type: Object, required: true })
const fields = [
  {
    path: 'invitation.familyAnnouncement',
    label: 'invitation0',
    multiline: false,
  },
  {
    path: 'couple.groom.parents',
    label: 'invitation1',
    multiline: false,
  },
  {
    path: 'couple.groom.familyName',
    label: 'invitation2',
    multiline: false,
  },
  {
    path: 'couple.bride.parents',
    label: 'invitation3',
    multiline: false,
  },
  {
    path: 'couple.bride.familyName',
    label: 'invitation4',
    multiline: false,
  },
  {
    path: 'couple.groom.name',
    label: 'invitation5',
    multiline: false,
  },
  {
    path: 'couple.bride.name',
    label: 'invitation6',
    multiline: false,
  },
  {
    path: 'invitation.inviteLine',
    label: 'invitation7',
    multiline: false,
  },
  {
    path: 'invitation.celebrationLine',
    label: 'invitation8',
    multiline: false,
  },
]
</script>
<template>
  <div class="flex flex-col gap-4">
    <fieldset class="flex flex-wrap gap-4 rounded-lg border p-3">
      <legend>{{ $t('admin.weddingEditor.layout') }}</legend>
      <label
        v-for="option in ['personalized', 'combined']"
        :key="option"
        class="flex items-center gap-2"
        ><RadioButton
          v-model="model.settings.invitation.layout"
          :value="option"
          name="invitation-layout"
        />{{ $t('admin.weddingEditor.' + option) }}</label
      >
    </fieldset>
    <EditorFields v-model="model.text" :fields="fields" />
  </div>
</template>
