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
import { guestService } from '@/services/guestService'

const { t } = useI18n()

const toast = useToast()

const props = defineProps({ weddingId: { type: String, required: true } })
const saving = ref(false)

const search = ref('')
const selectedStatus = ref('all')
const selectedInviter = ref('all')
const inviterOptions = computed(() => [
  { label: t('admin.guests.allInviters'), value: 'all' },
  { label: t('admin.invitedBy.groom'), value: 'groom' },
  { label: t('admin.invitedBy.bride'), value: 'bride' },
])
const filterSelectParts = {
  label: 'flex-1 truncate',
  dropdown: 'flex items-center justify-center',
  overlay: 'z-50 mt-1 rounded-lg border border-brass-light bg-white shadow-lg',
  list: 'flex flex-col gap-1 p-2',
  option: 'cursor-pointer rounded-md px-3 py-2 text-sm hover:bg-paper',
}
const dataTable = ref(null)
const showDeleteDialog = ref(false)
const selectedDeleteGuest = ref(null)
// Pagination
const first = ref(0)
const rows = ref(20)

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

const persistGuestChange = async (action, onSaved, successMessage) => {
  if (saving.value) return
  saving.value = true

  try {
    await action()
    onSaved()
    try {
      guests.value = await guestService.list(props.weddingId)
      showSuccess(successMessage)
    } catch {
      showError('Changes were saved. Refresh to reload the guest list.')
    }
  } catch (error) {
    showError(
      error.code === '23505'
        ? 'This invitation link already exists.'
        : 'Unable to save the guest change. Please try again.',
    )
  } finally {
    saving.value = false
  }
}

const saveGuest = (guest) =>
  persistGuestChange(
    () => guestService.save(props.weddingId, guest, false),
    () => {
      showAddGuestDialog.value = false
    },
    guest.invitationId ? 'Guest updated successfully.' : 'Guest added successfully.',
  )

const saveGroup = (group) =>
  persistGuestChange(
    () => guestService.save(props.weddingId, group, true),
    () => {
      showAddGroupDialog.value = false
    },
    group.invitationId ? 'Group updated successfully.' : 'Group added successfully.',
  )
// Open the correct edit dialog
const editGuest = (guest) => {
  if (guest.group) {
    // Find all members sharing the same invitation
    const members = guests.value.filter((member) => member.slug === guest.slug)

    selectedGroup.value = {
      invitationId: guest.invitationId,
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

    const matchesStatus = selectedStatus.value === 'all' || guest.status === selectedStatus.value
    const matchesInviter = selectedInviter.value === 'all'
      || guest.invitedBy?.trim().toLowerCase() === selectedInviter.value

    return matchesSearch && matchesStatus && matchesInviter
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
  const url = new URL(
    `${import.meta.env.BASE_URL}invite/${encodeURIComponent(guest.slug)}`,
    import.meta.env.VITE_PUBLIC_SITE_URL?.trim() || window.location.origin,
  )
  url.hash = guest.publicToken
  return url.href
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

const deleteGuest = () => {
  const guest = selectedDeleteGuest.value
  if (!guest) return

  return persistGuestChange(
    () => guestService.remove(guest),
    closeDeleteDialog,
    'Guest deleted successfully.',
  )
}
// Return to the first page when searching or filtering
watch([search, selectedStatus, selectedInviter], () => {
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
        :pt="filterSelectParts"
      />
      <Select
        v-model="selectedInviter"
        :options="inviterOptions"
        option-label="label"
        option-value="value"
        :placeholder="$t('admin.guests.allInviters')"
        :aria-label="$t('admin.guests.invitedBy')"
        unstyled
        class="flex w-full cursor-pointer items-center justify-between gap-3 rounded-lg border border-brass-light bg-white px-4 py-3 font-body text-sm sm:w-44"
        :pt="filterSelectParts"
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
                  :disabled="!data.publicToken"
                />

                <!-- WhatsApp -->
                <Button
                  icon="pi pi-whatsapp"
                  label="WhatsApp"
                  aria-label="Share through WhatsApp"
                  unstyled
                  class="inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg border border-green-300 px-3 py-2 text-xs text-green-700 hover:bg-green-50"
                  @click="shareWhatsApp(data)"
                  :disabled="!data.publicToken"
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
    @save="saveGuest"
    @update="saveGuest"
  />

  <!-- Add / Edit group dialog -->
  <AddGroupDialog
    v-model:visible="showAddGroupDialog"
    :initial-data="selectedGroup"
    @save="saveGroup"
    @update="saveGroup"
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

        <Button
          label="Delete"
          icon="pi pi-trash"
          severity="danger"
          :loading="saving"
          @click="deleteGuest"
        />
      </div>
    </template>
  </Dialog>
</template>
