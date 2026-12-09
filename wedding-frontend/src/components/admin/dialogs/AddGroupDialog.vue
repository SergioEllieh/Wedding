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

// Empty group
const emptyGroup = () => ({
  name: '',
  invitedBy: 'Groom',
  phone: '',
  slug: '',
  members: [
    { name: '', status: 'pending' },
    { name: '', status: 'pending' },
  ],
})

const group = ref(emptyGroup())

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

// Generate slug only when adding a group
watch(
  () => group.value.name,
  (name) => {
    if (!isEditing.value) {
      group.value.slug = generateSlug(name)
    }
  },
)

// Load existing group or reset the form
watch(visible, (isVisible) => {
  if (isVisible) {
    if (isEditing.value) {
      group.value = {
        ...emptyGroup(),
        ...props.initialData,
        members: props.initialData.members.map((member) => ({
          ...member,
        })),
      }
    } else {
      group.value = emptyGroup()
    }
  }
})

// Number of members
const maximum = computed(() => {
  return group.value.members.length
})

// Add member
const addMember = () => {
  group.value.members.push({
    name: '',
    status: 'pending',
  })
}

// Remove member
const removeMember = (index) => {
  if (group.value.members.length > 2) {
    group.value.members.splice(index, 1)
  }
}

// Validate form
const isValid = computed(() => {
  if (!group.value.name.trim()) {
    return false
  }

  if (!/^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(group.value.slug)) {
    return false
  }

  if (group.value.members.length < (isEditing.value ? 1 : 2)) {
    return false
  }

  return group.value.members.every((member) => member.name.trim() !== '')
})

// Close dialog
const closeDialog = () => {
  visible.value = false
}

// Save or update group
const saveGroup = () => {
  if (!isValid.value) {
    return
  }

  const data = {
    ...group.value,
    name: group.value.name.trim(),
    slug: group.value.slug.trim(),
    maximum: maximum.value,
    members: group.value.members.map((member) => ({
      ...member,
      name: member.name.trim(),
    })),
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
    :header="isEditing ? $t('admin.guests.editGroup') : $t('admin.guests.addGroup')"
    modal
    :draggable="false"
    class="w-[calc(100%-2rem)] max-w-xl rounded-2xl!"
    :pt="{
      root: 'border border-brass-light bg-wedding-ivory!',
      header: 'border-b border-brass-light',
      content: 'pt-5!',
      footer: 'border-t border-brass-light pt-4!',
    }"
  >
    <form id="add-group-form" class="flex flex-col gap-5" @submit.prevent="saveGroup">
      <p class="font-body text-sm text-wedding-text">
        {{
          isEditing
            ? $t('admin.dialogs.group.editDescription')
            : $t('admin.dialogs.group.addDescription')
        }}
      </p>

      <!-- Group name -->
      <div class="flex flex-col gap-2">
        <label for="group-name" class="text-sm font-medium">
          {{ $t('admin.dialogs.groupName') }} *
        </label>

        <InputText
          id="group-name"
          v-model="group.name"
          :placeholder="$t('admin.dialogs.group.namePlaceholder')"
          class="w-full"
          required
        />
      </div>

      <!-- Invited by and phone number -->
      <div class="flex flex-col gap-4 sm:flex-row">
        <div class="flex min-w-0 flex-1 flex-col gap-2">
          <label for="group-invited-by" class="text-sm font-medium">
            {{ $t('admin.guests.invitedBy') }} *
          </label>

          <Select
            input-id="group-invited-by"
            v-model="group.invitedBy"
            :options="invitedByOptions"
            option-label="label"
            option-value="value"
            :placeholder="$t('admin.dialogs.selectInvitedBy')"
            class="w-full"
          />
        </div>

        <div class="flex min-w-0 flex-1 flex-col gap-2">
          <label for="group-phone" class="text-sm font-medium">
            {{ $t('admin.dialogs.phoneNumber') }}
          </label>

          <InputText
            id="group-phone"
            v-model="group.phone"
            type="tel"
            placeholder="+961"
            class="w-full"
            dir="ltr"
          />
        </div>
      </div>

      <!-- Invitation slug -->
      <div class="flex flex-col gap-2">
        <label for="group-slug" class="text-sm font-medium">
          {{ $t('admin.guests.slug') }} *
        </label>

        <InputText
          id="group-slug"
          v-model="group.slug"
          :placeholder="$t('admin.dialogs.group.slugPlaceholder')"
          class="w-full"
          dir="ltr"
          required
        />

        <span class="break-all text-xs text-wedding-text" dir="ltr">
          {{ $t('admin.guests.shareAfterSave') }}
        </span>
      </div>

      <!-- Group members -->
      <div class="flex flex-col gap-4 border-t border-brass-light pt-5">
        <div class="flex items-center justify-between gap-2">
          <h3 class="font-display text-xl text-stone-800">
            {{ $t('admin.dialogs.groupMembers') }}
          </h3>

          <span class="text-xs text-wedding-text">
            {{
              $t('admin.dialogs.group.guestCount', {
                count: maximum,
              })
            }}
          </span>
        </div>

        <!-- Member inputs -->
        <div v-for="(member, index) in group.members" :key="index" class="flex items-center gap-3">
          <span class="w-5 shrink-0 text-sm text-wedding-text"> {{ index + 1 }}. </span>

          <InputText
            v-model="member.name"
            :placeholder="
              $t('admin.dialogs.group.memberPlaceholder', {
                number: index + 1,
              })
            "
            :aria-label="
              $t('admin.dialogs.group.memberPlaceholder', {
                number: index + 1,
              })
            "
            class="min-w-0 flex-1"
            required
          />

          <Button
            type="button"
            icon="pi pi-trash"
            severity="danger"
            :aria-label="$t('admin.guests.removeMember')"
            outlined
            class="shrink-0"
            :disabled="group.members.length <= 2"
            @click="removeMember(index)"
          />
        </div>

        <!-- Add member button -->
        <Button
          type="button"
          :label="$t('admin.guests.addMember')"
          icon="pi pi-plus"
          outlined
          class="w-full border-wedding-gold! text-wedding-dark-gold!"
          @click="addMember"
        />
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
          form="add-group-form"
          :label="isEditing ? $t('admin.dialogs.saveChanges') : $t('admin.guests.addGroup')"
          :icon="isEditing ? 'pi pi-check' : 'pi pi-users'"
          class="border-wedding-gold! bg-wedding-gold! text-stone-800!"
          :disabled="!isValid"
        />
      </div>
    </template>
  </Dialog>
</template>
