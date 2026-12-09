<script setup>
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'

import StatCard from '@/components/admin/StatCard.vue'

const { t } = useI18n()

const props = defineProps({
  stats: {
    type: Object,
    required: true,
  },
})

const cards = computed(() => [
  {
    id: 'totalInvited',
    title: t('admin.stats.totalInvited'),
    value: props.stats.totalInvited,
    borderColor: 'border-brass-light',
  },
  {
    id: 'confirmed',
    title: t('admin.stats.confirmed'),
    value: props.stats.confirmed,
    borderColor: 'border-green-400',
  },
  {
    id: 'declined',
    title: t('admin.stats.declined'),
    value: props.stats.declined,
    borderColor: 'border-red-300',
  },
  {
    id: 'noResponse',
    title: t('admin.stats.noResponse'),
    value: props.stats.noResponse,
    borderColor: 'border-wedding-gold',
  },
])
</script>

<template>
  <div class="flex flex-wrap gap-3 sm:gap-4">
    <div
      v-for="card in cards"
      :key="card.id"
      class="min-w-0 flex-[1_1_calc(50%-0.75rem)] lg:flex-[1_1_calc(25%-1rem)]"
    >
      <StatCard :title="card.title" :value="card.value" :border-color="card.borderColor" />
    </div>
  </div>
</template>
