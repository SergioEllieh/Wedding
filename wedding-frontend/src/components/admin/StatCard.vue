<script setup>
import Card from 'primevue/card'

defineProps({
  title: {
    type: String,
    required: true,
  },
  value: {
    type: Number,
    default: 0,
  },
  borderColor: {
    type: String,
    default: 'border-brass-light',
  },
})
</script>

<template>
  <Card
    unstyled
    class="h-full min-w-0 rounded-2xl border bg-wedding-ivory p-4 transition-shadow duration-300 hover:shadow-md sm:p-5"
    :class="borderColor"
  >
    <template #content>
      <div class="flex flex-col gap-2">
        <span class="font-body text-xs font-medium uppercase text-wedding-text">
          {{ title }}
        </span>

        <span class="font-display text-3xl text-stone-800 sm:text-4xl">
          {{ value }}
        </span>
      </div>
    </template>
  </Card>
</template>
