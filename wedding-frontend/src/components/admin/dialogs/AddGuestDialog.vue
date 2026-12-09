<script setup>
import { ref, computed, watch } from 'vue'
import { useI18n } from 'vue-i18n'

import Dialog from 'primevue/dialog'
import Button from 'primevue/button'
import InputText from 'primevue/inputtext'
import Select from 'primevue/select'

const { t } = useI18n()

const props = defineProps({
  initialData: {
    type: Object,
    default: null,
  },
})

const visible = defineModel('visible', {
  type: Boolean,
  default: false,
})

const emit = defineEmits(['save', 'update'])

const isEditing = computed(() => {
  return props.initialData !== null
})

// Empty guest
const emptyGuest = () => ({
  name: '',
  invitedBy: 'Groom',
  phone: '',
  slug: '',
  maximum: 1,
  status: 'pending',
})

const guest = ref(emptyGuest())

// Invited by options
const invitedByOptions = computed(() => [
  {
    label: t('admin.invitedBy.groom'),
    value: 'Groom',
  },
  {
    label: t('admin.invitedBy.bride'),
    value: 'Bride',
  },
  {
    label: t('admin.invitedBy.both'),
    value: 'Both',
  },
])

// Generate invitation slug
const generateSlug = (name) => {
  return name
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9\s-]/g, '')
    .replace(/\s+/g, '-')
}

// Generate slug only when adding a guest
watch(
  () => guest.value.name,
  (name) => {
    if (!isEditing.value) {
      guest.value.slug = generateSlug(name)
    }
  },
)

// Load data when opening the dialog
watch(visible, (isVisible) => {
  if (isVisible) {
    if (isEditing.value) {
      guest.value = {
        ...emptyGuest(),
        ...props.initialData,
      }
    } else {
      guest.value = emptyGuest()
    }
  }
})

// Validate form
const isValid = computed(() => {
  return guest.value.name.trim() !== '' && /^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(guest.value.slug)
})

// Close dialog
const closeDialog = () => {
  visible.value = false
}

// Save or update guest
const saveGuest = () => {
  if (!isValid.value) {
    return
  }

  const data = {
    ...guest.value,
    name: guest.value.name.trim(),
    slug: guest.value.slug.trim(),
  }

  if (isEditing.value) {
    emit('update', data)
  } else {
    emit('save', data)
  }
}
</script>

<template>
  <Dialog
    v-model:visible="visible"
    :header="isEditing ? $t('admin.guests.editGuest') : $t('admin.guests.addGuest')"
    modal
    :draggable="false"
    class="w-[calc(100%-2rem)] max-w-lg rounded-2xl!"
    :pt="{
      root: 'border border-brass-light bg-wedding-ivory!',
      header: 'border-b border-brass-light',
      content: 'pt-5!',
      footer: 'border-t border-brass-light pt-4!',
    }"
  >
    <form id="add-guest-form" class="flex flex-col gap-5" @submit.prevent="saveGuest">
      <p class="font-body text-sm text-wedding-text">
        {{
          isEditing
            ? $t('admin.dialogs.guest.editDescription')
            : $t('admin.dialogs.guest.addDescription')
        }}
      </p>

      <!-- Guest name -->
      <div class="flex flex-col gap-2">
        <label for="guest-name" class="text-sm font-medium">
          {{ $t('admin.dialogs.fullName') }} *
        </label>

        <InputText
          id="guest-name"
          v-model="guest.name"
          :placeholder="$t('admin.dialogs.guest.namePlaceholder')"
          class="w-full"
          required
        />
      </div>

      <!-- Invited by -->
      <div class="flex flex-col gap-2">
        <label for="invited-by" class="text-sm font-medium">
          {{ $t('admin.guests.invitedBy') }} *
        </label>

        <Select
          input-id="invited-by"
          v-model="guest.invitedBy"
          :options="invitedByOptions"
          option-label="label"
          option-value="value"
          :placeholder="$t('admin.dialogs.selectInvitedBy')"
          class="w-full"
        />
      </div>

      <!-- Phone number -->
      <div class="flex flex-col gap-2">
        <label for="guest-phone" class="text-sm font-medium">
          {{ $t('admin.dialogs.phoneNumber') }}
        </label>

        <InputText
          id="guest-phone"
          v-model="guest.phone"
          type="tel"
          placeholder="+961"
          class="w-full"
          dir="ltr"
        />
      </div>

      <!-- Invitation slug -->
      <div class="flex flex-col gap-2">
        <label for="guest-slug" class="text-sm font-medium">
          {{ $t('admin.guests.slug') }} *
        </label>

        <InputText
          id="guest-slug"
          v-model="guest.slug"
          :placeholder="$t('admin.dialogs.guest.slugPlaceholder')"
          class="w-full"
          dir="ltr"
          required
        />

        <span class="break-all text-xs text-wedding-text" dir="ltr">
          {{ $t('admin.guests.shareAfterSave') }}
        </span>
      </div>
    </form>

    <!-- Dialog footer -->
    <template #footer>
      <div class="flex w-full flex-wrap justify-end gap-3">
        <Button
          :label="$t('admin.common.cancel')"
          severity="secondary"
          outlined
          @click="closeDialog"
        />

        <Button
          type="submit"
          form="add-guest-form"
          :label="isEditing ? $t('admin.dialogs.saveChanges') : $t('admin.guests.addGuest')"
          :icon="isEditing ? 'pi pi-check' : 'pi pi-plus'"
          class="border-wedding-gold! bg-wedding-gold! text-stone-800!"
          :disabled="!isValid"
        />
      </div>
    </template>
  </Dialog>
</template>
