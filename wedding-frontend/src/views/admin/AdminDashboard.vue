<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import { useRouter } from 'vue-router'

import { authService } from '@/services/authService'
import { guestService } from '@/services/guestService'
import { rsvpService } from '@/services/rsvpService'

import Tabs from 'primevue/tabs'
import TabList from 'primevue/tablist'
import Tab from 'primevue/tab'
import TabPanels from 'primevue/tabpanels'
import TabPanel from 'primevue/tabpanel'
import Button from 'primevue/button'
import Message from 'primevue/message'

import AdminLayout from '@/layouts/AdminLayout.vue'
import DashboardStats from '@/components/admin/DashboardStats.vue'
import GuestList from '@/components/admin/GuestList.vue'
import RSVPMessages from '@/components/admin/RSVPMessages.vue'

import EditWeddingDetailsDialog from '@/components/admin/dialogs/EditWeddingDetailsDialog.vue'
import EditMusicDialog from '@/components/admin/dialogs/EditMusicDialog.vue'
import EditImagesDialog from '@/components/admin/dialogs/EditImagesDialog.vue'


const { t } = useI18n()

const activeTab = ref('guests')
const showWeddingDetailsDialog = ref(false)
const showImagesDialog = ref(false)
const showMusicDialog = ref(false)

const router = useRouter()
const signingOut = ref(false)
const logoutError = ref('')

const logout = async () => {
  signingOut.value = true
  logoutError.value = ''

  try {
    await authService.logout()
    await router.replace('/admin/login')
  } catch {
    logoutError.value = 'Unable to sign out. Please try again.'
  } finally {
    signingOut.value = false
  }
}

const tabs = computed(() => [
  {
    value: 'guests',
    label: t('admin.tabs.guests'),
    icon: 'pi pi-users',
  },
  {
    value: 'messages',
    label: t('admin.tabs.messages'),
    icon: 'pi pi-comments',
  },
])
const openWeddingDetails = () => {
  showWeddingDetailsDialog.value = true
}
const adminButtons = [
  {
    id: 'weddingDetails',
    label: 'admin.weddingDetails.title',
    icon: 'pi pi-sliders-h',
    action: openWeddingDetails,
  },
  {
    id: 'music',
    label: 'admin.music.title',
    icon: 'pi pi-headphones',
    action: () => (showMusicDialog.value = true),
  },
  {
    id: 'images',
    label: 'admin.images.title',
    icon: 'pi pi-image',
    action: () => (showImagesDialog.value = true),
  },
  {
    id: 'logout',
    label: 'admin.login.logout',
    icon: 'pi pi-sign-out',
    severity: 'secondary',
    loading: signingOut,
    action: logout,
  },
]
const guests = ref([])
const messages = ref([])
const messagesError = ref('')
const weddingId = ref(null)
const guestsLoading = ref(true)
const guestsError = ref('')

const loadGuests = async () => {
  guestsLoading.value = true
  guestsError.value = ''
  try {
    weddingId.value = await guestService.getWeddingId()
    guests.value = await guestService.list(weddingId.value)
  } catch (error) {
    guestsError.value = error.code === 'PGRST202'
      ? 'Apply the guest management migration in Supabase, then retry.'
      : 'Unable to load guests. Check that Supabase has exactly one wedding and retry.'
  } finally {
    guestsLoading.value = false
  }
}

onMounted(loadGuests)

const loadMessages = async () => {
  if (!weddingId.value) return
  messagesError.value = ''
  try {
    messages.value = await rsvpService.listMessages(weddingId.value)
  } catch {
    messagesError.value = 'Unable to load RSVP messages. Please try again.'
  }
}

watch([activeTab, weddingId], ([tab]) => {
  if (tab === 'messages') loadMessages()
})

const stats = computed(() => ({
  totalInvited: guests.value.length,

  confirmed: guests.value.filter((guest) => guest.status === 'confirmed').length,

  declined: guests.value.filter((guest) => guest.status === 'declined').length,

  noResponse: guests.value.filter((guest) => guest.status === 'pending').length,
}))
</script>

<template>
  <AdminLayout>
    <div class="flex flex-col gap-8">
      <!-- Dashboard header -->
      <header
        class="flex flex-wrap items-center justify-between gap-4 border-b border-brass-light pb-6"
      >
        <!-- Dashboard title -->
        <div class="flex flex-col gap-2">
          <span class="font-body text-xs uppercase tracking-widest text-wedding-dark-gold">
            {{ $t('general.title') }}
          </span>

          <h1 class="font-display text-2xl text-stone-800 sm:text-3xl lg:text-4xl">
            {{ $t('admin.title') }}
          </h1>
        </div>

        <!-- Dashboard actions -->
        <div class="flex w-full flex-wrap items-center gap-3 lg:w-auto">
          <Button
            v-for="button in adminButtons"
            :key="button.id"
            :label="$t(button.label)"
            :icon="button.icon"
            :severity="button.severity"
            :loading="button.loading?.value ?? false"
            outlined
            class="w-full rounded-lg! border-wedding-gold! font-body text-sm! text-wedding-dark-gold! sm:w-auto"
            @click="button.action"
          />
          <Message v-if="logoutError" severity="error">
            {{ logoutError }}
          </Message>
        </div>
      </header>

      <!-- Statistics -->
      <DashboardStats :stats="stats" />

      <!-- Dashboard tabs -->
      <section
        class="min-w-0 overflow-hidden rounded-2xl border border-brass-light bg-wedding-ivory"
      >
        <Tabs v-model:value="activeTab" unstyled>
          <!-- Tabs navigation -->
          <TabList
            class="border-b border-brass-light"
            :pt="{
              activeBar: 'hidden',
            }"
          >
            <div class="flex flex-row flex-nowrap items-center px-2 sm:px-4">
              <Tab
                v-for="tab in tabs"
                :key="tab.value"
                :value="tab.value"
                class="flex shrink-0 cursor-pointer items-center justify-center gap-2 whitespace-nowrap border-b-2 px-3 py-4 font-body text-xs font-medium transition-colors duration-300 sm:px-6 sm:text-sm"
                :class="
                  activeTab === tab.value
                    ? 'border-wedding-gold text-wedding-dark-gold'
                    : 'border-transparent text-wedding-text hover:text-wedding-dark-gold'
                "
              >
                <i :class="tab.icon" aria-hidden="true"></i>

                <span>{{ tab.label }}</span>
              </Tab>
            </div>
          </TabList>

          <!-- Tabs content -->
          <TabPanels class="p-4 sm:p-6">
            <!-- Guest list -->
            <TabPanel value="guests">
              <p v-if="guestsLoading" role="status">Loading guests…</p>
              <div v-else-if="guestsError" class="space-y-3">
                <Message severity="error">{{ guestsError }}</Message>
                <Button label="Retry" @click="loadGuests" />
              </div>
              <GuestList v-else v-model:guests="guests" :wedding-id="weddingId" />
            </TabPanel>

            <!-- RSVP messages -->
            <TabPanel value="messages">
              <Message v-if="messagesError" severity="error">{{ messagesError }}</Message>
              <Button label="Refresh messages" text @click="loadMessages" />
              <RSVPMessages :messages="messages" />
            </TabPanel>
          </TabPanels>
        </Tabs>
      </section>
    </div>
    <template v-if="weddingId">
      <EditWeddingDetailsDialog v-model:visible="showWeddingDetailsDialog" :wedding-id="weddingId" />
      <EditMusicDialog v-model:visible="showMusicDialog" :wedding-id="weddingId" />
      <EditImagesDialog v-model:visible="showImagesDialog" :wedding-id="weddingId" />
    </template>
  </AdminLayout>
</template>
