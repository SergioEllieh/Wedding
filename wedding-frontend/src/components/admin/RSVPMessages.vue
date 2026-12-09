<script setup>
import { ref, computed } from 'vue'
import { useI18n } from 'vue-i18n'

import DataTable from 'primevue/datatable'
import Column from 'primevue/column'
import Tag from 'primevue/tag'
import Paginator from 'primevue/paginator'

import guestInvitations from '@/data/guests.json'
import rsvpMessages from '@/data/rsvpMessages.json'

const { t } = useI18n()

// Pagination
const first = ref(0)
const rows = ref(10)

// Translated pagination report
const pageReportTemplate = computed(() => {
  return t('admin.pagination.report', {
    first: '{first}',
    last: '{last}',
    totalRecords: '{totalRecords}',
  })
})

// Combine RSVP messages with guest invitations
const messages = computed(() => {
  return rsvpMessages.map((rsvp) => {
    const invitation = guestInvitations.find((guest) => guest.id === rsvp.invitationId)

    return {
      id: rsvp.id,
      name: invitation?.name || t('admin.messages.unknownGuest'),
      attending: invitation?.members.some((member) => member.status === 'confirmed') || false,
      message: rsvp.message,
    }
  })
})

// Paginated messages
const paginatedMessages = computed(() => {
  return messages.value.slice(first.value, first.value + rows.value)
})
</script>

<template>
  <div class="flex min-w-0 flex-col gap-6">
    <!-- Section header -->
    <header class="flex flex-col gap-2">
      <h2 class="font-display text-2xl text-stone-800">
        {{ $t('admin.messages.title') }}
      </h2>

      <p class="font-body text-sm text-wedding-text">
        {{ $t('admin.messages.description') }}
      </p>
    </header>

    <!-- RSVP messages table -->
    <div class="overflow-hidden rounded-xl border border-brass-light">
      <DataTable
        :value="paginatedMessages"
        data-key="id"
        scrollable
        class="w-full font-body text-sm"
        table-style="min-width: 32rem"
      >
        <!-- Guest or group name -->
        <Column field="name" :header="$t('admin.messages.guest')" class="w-[35%]">
          <template #body="{ data }">
            <span class="font-medium">
              {{ data.name }}
            </span>
          </template>
        </Column>

        <!-- Attending status -->
        <Column field="attending" :header="$t('admin.messages.attending')" class="w-[20%]">
          <template #body="{ data }">
            <Tag
              :value="data.attending ? $t('admin.common.yes') : $t('admin.common.no')"
              :severity="data.attending ? 'success' : 'danger'"
              rounded
            />
          </template>
        </Column>

        <!-- RSVP message -->
        <Column field="message" :header="$t('admin.messages.message')" class="w-[45%]">
          <template #body="{ data }">
            <p class="whitespace-pre-wrap break-words" dir="auto">
              {{ data.message || '—' }}
            </p>
          </template>
        </Column>

        <!-- Empty state -->
        <template #empty>
          <div class="flex flex-col items-center justify-center gap-3 py-10 text-wedding-text">
            <i class="pi pi-comments text-3xl!" aria-hidden="true"></i>

            <p>
              {{ $t('admin.messages.empty') }}
            </p>
          </div>
        </template>
      </DataTable>

      <!-- Pagination -->
      <div v-if="messages.length > 0" class="border-t border-brass-light p-3">
        <Paginator
          v-model:first="first"
          :rows="rows"
          :total-records="messages.length"
          template="FirstPageLink PrevPageLink CurrentPageReport NextPageLink LastPageLink"
          :current-page-report-template="pageReportTemplate"
          :pt="{
            root: 'flex! flex-row! flex-wrap items-center justify-center gap-1 bg-transparent!',
            content: 'flex! flex-row! flex-wrap items-center justify-center gap-1',
            current: 'font-body text-xs sm:text-sm',
          }"
        />
      </div>
    </div>
  </div>
</template>
