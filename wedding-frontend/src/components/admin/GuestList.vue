<script setup>
import { ref, computed, watch } from 'vue'
import { useToast } from 'primevue/usetoast'

import { useI18n } from 'vue-i18n'

import Button from 'primevue/button'
import InputText from 'primevue/inputtext'
import IconField from 'primevue/iconfield'
import InputIcon from 'primevue/inputicon'
import Select from 'primevue/select'
import DataTable from 'primevue/datatable'
import Column from 'primevue/column'
import Tag from 'primevue/tag'
import Paginator from 'primevue/paginator'
import Dialog from 'primevue/dialog'

import AddGuestDialog from '@/components/admin/dialogs/AddGuestDialog.vue'
import AddGroupDialog from '@/components/admin/dialogs/AddGroupDialog.vue'

const { t } = useI18n()

const toast = useToast()

const emit = defineEmits(['add-guest', 'add-group', 'edit-guest', 'delete-guest'])

const search = ref('')
const selectedStatus = ref(null)
const dataTable = ref(null)
const showDeleteDialog = ref(false)
const selectedDeleteGuest = ref(null)
// Pagination
const first = ref(0)
const rows = ref(10)

// Dialog states
const showAddGuestDialog = ref(false)
const showAddGroupDialog = ref(false)

// Selected invitation
const selectedGuest = ref(null)
const selectedGroup = ref(null)

const guests = defineModel('guests', {
  type: Array,
  required: true,
})

// Generate temporary unique IDs
let nextId = Math.max(0, ...guests.value.map((guest) => guest.id)) + 1

const generateId = () => {
  return nextId++
}

// Success notification
const showSuccess = (message) => {
  toast.add({
    severity: 'success',
    summary: 'Success',
    detail: message,
    life: 3000,
  })
}

// Error notification
const showError = (message) => {
  toast.add({
    severity: 'error',
    summary: 'Error',
    detail: message,
    life: 3000,
  })
}

// Check if an invitation slug already exists
const slugExists = (slug) => {
  return guests.value.some((guest) => guest.slug === slug)
}

// Open Add guest dialog
const openAddGuestDialog = () => {
  selectedGuest.value = null
  showAddGuestDialog.value = true
}

// Open Add group dialog
const openAddGroupDialog = () => {
  selectedGroup.value = null
  showAddGroupDialog.value = true
}

// Add individual guest
const addGuest = (guest) => {
  if (slugExists(guest.slug)) {
    showError('This invitation link already exists.')
    return
  }

  const newGuest = {
    ...guest,
    id: generateId(),
    group: null,
    maximum: 1,
    status: 'pending',
  }

  guests.value.push(newGuest)

  showAddGuestDialog.value = false

  emit('add-guest', newGuest)

  showSuccess('Guest added successfully.')
}

// Add group
const addGroup = (group) => {
  if (slugExists(group.slug)) {
    showError('This invitation link already exists.')
    return
  }

  const newMembers = group.members.map((member) => ({
    id: generateId(),
    name: member.name,
    group: group.name,
    invitedBy: group.invitedBy,
    phone: group.phone,
    status: 'pending',
    maximum: group.members.length,
    slug: group.slug,
  }))

  guests.value.push(...newMembers)

  showAddGroupDialog.value = false

  emit('add-group', newMembers)

  showSuccess('Group added successfully.')
}

// Open the correct edit dialog
const editGuest = (guest) => {
  if (guest.group) {
    // Find all members sharing the same invitation
    const members = guests.value.filter((member) => member.slug === guest.slug)

    selectedGroup.value = {
      name: guest.group,
      invitedBy: guest.invitedBy,
      phone: guest.phone || '',
      slug: guest.slug,
      maximum: members.length,
      members: members.map((member) => ({
        ...member,
      })),
    }

    showAddGroupDialog.value = true
  } else {
    selectedGuest.value = {
      ...guest,
    }

    showAddGuestDialog.value = true
  }
}

// Update individual guest
const updateGuest = (updatedGuest) => {
  const index = guests.value.findIndex((guest) => guest.id === updatedGuest.id)

  if (index === -1) {
    showError('Guest not found.')
    return
  }

  const originalGuest = guests.value[index]

  // Check if the new slug belongs to another invitation
  const duplicateSlug = guests.value.some(
    (guest) => guest.slug === updatedGuest.slug && guest.id !== updatedGuest.id,
  )

  if (duplicateSlug) {
    showError('This invitation link already exists.')
    return
  }

  guests.value[index] = {
    ...originalGuest,
    ...updatedGuest,
    id: originalGuest.id,
    slug: updatedGuest.slug,
    status: originalGuest.status,
    maximum: 1,
    group: null,
  }

  showAddGuestDialog.value = false

  emit('edit-guest', guests.value[index])

  showSuccess('Guest updated successfully.')
}

// Update group
const updateGroup = (updatedGroup) => {
  const originalSlug = selectedGroup.value?.slug

  // Find existing group members
  const originalMembers = guests.value.filter((guest) => guest.slug === originalSlug)

  if (originalMembers.length === 0) {
    showError('Group not found.')
    return
  }

  // Check if the new slug belongs to another invitation
  const duplicateSlug = guests.value.some(
    (guest) => guest.slug === updatedGroup.slug && guest.slug !== originalSlug,
  )

  if (duplicateSlug) {
    showError('This invitation link already exists.')
    return
  }

  // Find the original group position
  const firstGroupIndex = guests.value.findIndex((guest) => guest.slug === originalSlug)

  // Update group members
  const updatedMembers = updatedGroup.members.map((member) => {
    const originalMember = originalMembers.find((guest) => guest.id === member.id)

    return {
      ...originalMember,
      id: originalMember ? originalMember.id : generateId(),
      name: member.name,
      group: updatedGroup.name,
      invitedBy: updatedGroup.invitedBy,
      phone: updatedGroup.phone,
      status: originalMember ? originalMember.status : 'pending',
      maximum: updatedGroup.members.length,
      slug: updatedGroup.slug,
    }
  })

  // Remove previous group rows
  const remainingGuests = guests.value.filter((guest) => guest.slug !== originalSlug)

  // Insert updated members
  remainingGuests.splice(firstGroupIndex, 0, ...updatedMembers)

  guests.value = remainingGuests

  showAddGroupDialog.value = false

  emit('edit-guest', {
    ...updatedGroup,
    members: updatedMembers,
  })

  showSuccess('Group updated successfully.')
}

// RSVP filter options
const statusOptions = computed(() => [
  { label: t('admin.statuses.all'), value: 'all' },
  { label: t('admin.statuses.confirmed'), value: 'confirmed' },
  { label: t('admin.statuses.declined'), value: 'declined' },
  { label: t('admin.statuses.pending'), value: 'pending' },
])

// Search and filter guests
const filteredGuests = computed(() => {
  return guests.value.filter((guest) => {
    const searchValue = search.value.trim().toLowerCase()

    const matchesSearch =
      guest.name.toLowerCase().includes(searchValue) ||
      (guest.group || '').toLowerCase().includes(searchValue)

    const matchesStatus = selectedStatus.value === null || guest.status === selectedStatus.value

    return matchesSearch && matchesStatus
  })
})

// Get RSVP label
const getStatusLabel = (status) => {
  if (status === 'confirmed') {
    return t('admin.statuses.confirmed')
  } else if (status === 'declined') {
    return t('admin.statuses.declined')
  } else {
    return t('admin.statuses.pending')
  }
}

// Get RSVP colors
const getStatusClass = (status) => {
  if (status === 'confirmed') {
    return 'bg-green-100 text-green-800'
  } else if (status === 'declined') {
    return 'bg-red-100 text-red-800'
  } else {
    return 'bg-amber-100 text-amber-800'
  }
}

// Generate invitation URL
const getInvitationLink = (guest) => {
  return `${window.location.origin}/invite/${guest.slug}`
}

// Copy invitation link
const copyInvitation = async (guest) => {
  try {
    await navigator.clipboard.writeText(getInvitationLink(guest))

    showSuccess('Invitation link copied.')
  } catch {
    showError('Unable to copy invitation link.')
  }
}

// Share invitation through WhatsApp
const shareWhatsApp = (guest) => {
  const message = `Dear ${guest.group || guest.name},

We joyfully invite you to celebrate our wedding!

${getInvitationLink(guest)}

Nemer & Thouraya`

  window.open(`https://wa.me/?text=${encodeURIComponent(message)}`, '_blank', 'noopener,noreferrer')
}

// Export all filtered guests
const exportRSVP = () => {
  dataTable.value?.exportCSV()
}
// Open delete confirmation dialog
const openDeleteDialog = (guest) => {
  selectedDeleteGuest.value = guest
  showDeleteDialog.value = true
}

// Cancel deletion
const closeDeleteDialog = () => {
  showDeleteDialog.value = false
  selectedDeleteGuest.value = null
}

// Delete selected guest
const deleteGuest = () => {
  if (!selectedDeleteGuest.value) {
    return
  }

  const deletedGuest = selectedDeleteGuest.value

  // Remove the selected guest
  guests.value = guests.value.filter((guest) => guest.id !== deletedGuest.id)

  // Recalculate the number of group members
  if (deletedGuest.group) {
    const remainingMembers = guests.value.filter((guest) => guest.slug === deletedGuest.slug)

    remainingMembers.forEach((member) => {
      member.maximum = remainingMembers.length
    })
  }

  emit('delete-guest', deletedGuest)

  showSuccess('Guest deleted successfully.')

  closeDeleteDialog()
}
// Return to the first page when searching or filtering
watch([search, selectedStatus], () => {
  first.value = 0
})

// Ensure the current page remains valid after editing
watch(
  () => filteredGuests.value.length,
  (total) => {
    const lastPage = Math.max(0, Math.floor((total - 1) / rows.value) * rows.value)

    if (first.value > lastPage) {
      first.value = lastPage
    }
  },
)
</script>

<template>
  <div class="flex min-w-0 flex-col gap-6">
    <!-- Header and action buttons -->
    <div class="flex flex-wrap items-center justify-between gap-4">
      <div class="flex flex-col gap-1">
        <h2 class="font-display text-2xl text-stone-800">Guest list</h2>

        <p class="font-body text-sm text-wedding-text">Live invitation and RSVP tracking.</p>
      </div>

      <div class="flex flex-wrap items-center gap-2">
        <Button
          label="Add guest"
          icon="pi pi-plus"
          class="border-wedding-gold! bg-wedding-gold! text-stone-800!"
          @click="openAddGuestDialog"
        />

        <Button
          label="Add group"
          icon="pi pi-users"
          outlined
          class="border-brass-light! text-stone-800!"
          @click="openAddGroupDialog"
        />

        <Button
          label="Export RSVP"
          icon="pi pi-download"
          size="small"
          unstyled
          class="inline-flex items-center justify-center gap-2 rounded-lg border border-brass-light px-4 py-3 font-body text-xs text-stone-800 transition-colors hover:bg-paper"
          @click="exportRSVP"
        />
      </div>
    </div>

    <!-- Search and filter -->
    <div class="flex flex-col gap-3 sm:flex-row">
      <IconField class="relative flex min-w-0 flex-1 items-center">
        <InputIcon class="pi pi-search pointer-events-none absolute left-3 text-wedding-text" />

        <InputText
          v-model="search"
          placeholder="Search guests by name"
          aria-label="Search guests by name"
          unstyled
          class="w-full rounded-lg border border-brass-light bg-white py-3 pl-10 pr-4 font-body text-sm outline-none focus:border-wedding-gold"
        />
      </IconField>

      <Select
        v-model="selectedStatus"
        :options="statusOptions"
        option-label="label"
        option-value="value"
        placeholder="All RSVP statuses"
        aria-label="Filter by RSVP status"
        unstyled
        class="flex w-full cursor-pointer items-center justify-between gap-3 rounded-lg border border-brass-light bg-white px-4 py-3 font-body text-sm sm:w-52"
        :pt="{
          label: 'flex-1 truncate',
          dropdown: 'flex items-center justify-center',
          overlay: 'z-50 mt-1 rounded-lg border border-brass-light bg-white shadow-lg',
          list: 'flex flex-col gap-1 p-2',
          option: 'cursor-pointer rounded-md px-3 py-2 text-sm hover:bg-paper',
        }"
      />
    </div>

    <!-- Guest DataTable -->
    <div class="w-full overflow-hidden rounded-xl border border-brass-light">
      <div class="w-full overflow-x-auto">
        <DataTable
          ref="dataTable"
          :value="filteredGuests"
          v-model:first="first"
          :rows="rows"
          paginator
          :paginator-template="''"
          data-key="id"
          export-filename="wedding-rsvp"
          table-style="min-width: 55rem"
          :pt="{
            headerRow: 'bg-paper',
            headerCell:
              'border-b border-brass-light px-4 py-4 text-left font-body text-xs font-medium uppercase text-wedding-text',
            bodyRow: 'transition-colors hover:bg-paper',
            bodyCell: 'border-b border-brass-light/40 px-4 py-4 font-body text-sm text-stone-800',
            pcPaginator: {
              root: 'hidden!',
            },
          }"
        >
          <template #empty>
            <div class="flex flex-col items-center gap-3 py-10 text-wedding-text">
              <i class="pi pi-users text-3xl"></i>
              <span>No guests found.</span>
            </div>
          </template>

          <!-- Guest name -->
          <Column field="name" header="Guest" sortable>
            <template #body="{ data }">
              <div class="flex flex-col gap-1">
                <span class="font-medium">
                  {{ data.name }}
                </span>

                <span v-if="data.group" class="text-xs text-wedding-text">
                  Group: {{ data.group }}
                </span>
              </div>
            </template>
          </Column>

          <!-- Invited by -->
          <Column field="invitedBy" header="Invited by" sortable />

          <!-- RSVP status -->
          <Column field="status" header="RSVP" sortable>
            <template #body="{ data }">
              <Tag
                :value="getStatusLabel(data.status)"
                unstyled
                class="inline-flex items-center whitespace-nowrap rounded-full px-3 py-1 text-xs font-medium"
                :class="getStatusClass(data.status)"
              />
            </template>
          </Column>

          <!-- Maximum guests -->
          <Column field="maximum" header="Maximum" sortable />

          <!-- Invitation -->
          <Column field="slug" header="Invitation">
            <template #body="{ data }">
              <span class="whitespace-nowrap font-mono text-xs"> /invite/{{ data.slug }} </span>
            </template>
          </Column>

          <!-- Actions -->
          <Column header="Actions" :exportable="false">
            <template #body="{ data }">
              <div class="flex items-center gap-2">
                <!-- Copy -->
                <Button
                  icon="pi pi-copy"
                  aria-label="Copy invitation link"
                  title="Copy invitation link"
                  unstyled
                  class="inline-flex size-9 shrink-0 items-center justify-center rounded-lg border border-brass-light hover:bg-paper"
                  @click="copyInvitation(data)"
                />

                <!-- WhatsApp -->
                <Button
                  icon="pi pi-whatsapp"
                  label="WhatsApp"
                  aria-label="Share through WhatsApp"
                  unstyled
                  class="inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg border border-green-300 px-3 py-2 text-xs text-green-700 hover:bg-green-50"
                  @click="shareWhatsApp(data)"
                />

                <!-- Edit -->
                <Button
                  icon="pi pi-pencil"
                  :aria-label="data.group ? 'Edit group' : 'Edit guest'"
                  :title="data.group ? 'Edit group' : 'Edit guest'"
                  unstyled
                  class="inline-flex size-9 shrink-0 items-center justify-center rounded-lg border border-brass-light hover:bg-paper"
                  @click="editGuest(data)"
                />

                <!-- Delete -->
                <Button
                  type="button"
                  icon="pi pi-trash"
                  severity="danger"
                  aria-label="Delete guest"
                  outlined
                  size="small"
                  @click="openDeleteDialog(data)"
                />
              </div>
            </template>
          </Column>
        </DataTable>
      </div>

      <!-- PrimeVue Paginator -->
      <div class="flex w-full items-center justify-center border-t border-brass-light py-4">
        <Paginator
          v-model:first="first"
          :rows="rows"
          :total-records="filteredGuests.length"
          template="FirstPageLink PrevPageLink CurrentPageReport NextPageLink LastPageLink"
          current-page-report-template="Showing {first} to {last} of {totalRecords}"
          class="w-full bg-transparent!"
        />
      </div>
    </div>
  </div>

  <!-- Add / Edit guest dialog -->
  <AddGuestDialog
    v-model:visible="showAddGuestDialog"
    :initial-data="selectedGuest"
    @save="addGuest"
    @update="updateGuest"
  />

  <!-- Add / Edit group dialog -->
  <AddGroupDialog
    v-model:visible="showAddGroupDialog"
    :initial-data="selectedGroup"
    @save="addGroup"
    @update="updateGroup"
  />
  <Dialog
    v-model:visible="showDeleteDialog"
    header="Delete guest"
    modal
    :draggable="false"
    class="w-[calc(100%-2rem)] max-w-md rounded-2xl!"
    :pt="{
      root: 'border border-brass-light bg-wedding-ivory!',
      header: 'border-b border-brass-light',
      content: 'pt-5!',
      footer: 'border-t border-brass-light pt-4!',
    }"
  >
    <div class="flex flex-col items-center gap-4 py-4 text-center">
      <div class="flex h-16 w-16 items-center justify-center rounded-full bg-red-100">
        <i class="pi pi-trash text-2xl! text-red-600"></i>
      </div>

      <h3 class="font-display text-xl text-stone-800">Delete guest?</h3>

      <p class="font-body text-sm text-wedding-text">
        Are you sure you want to delete
        <strong>{{ selectedDeleteGuest?.name }}</strong>
        from the guest list?
      </p>

      <p class="text-xs text-red-500">This action cannot be undone.</p>
    </div>

    <template #footer>
      <div class="flex w-full justify-end gap-3">
        <Button label="Cancel" severity="secondary" outlined @click="closeDeleteDialog" />

        <Button label="Delete" icon="pi pi-trash" severity="danger" @click="deleteGuest" />
      </div>
    </template>
  </Dialog>
</template>
