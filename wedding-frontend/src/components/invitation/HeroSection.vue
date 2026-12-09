<script setup>
import Button from 'primevue/button'

defineProps({
  image: {
    type: String,
    required: true,
  },
})

const emit = defineEmits(['scroll'])
</script>

<template>
  <section class="relative h-dvh w-full overflow-hidden">
    <!-- Couple photograph -->
    <img
      :src="image"
      :alt="$t('hero.imageAlt')"
      class="absolute inset-0 h-full w-full object-cover object-center"
    />

    <!-- Bottom gradient -->
    <div class="absolute inset-0 bg-linear-to-t from-black/40 via-transparent to-transparent"></div>

    <!-- Scroll down button -->
    <div class="absolute inset-x-0 bottom-6 z-10 flex justify-center sm:bottom-8">
      <Button
        type="button"
        icon="pi pi-angle-down"
        :aria-label="$t('hero.scrollLabel')"
        unstyled
        class="flex h-12 w-12 items-center justify-center rounded-full text-wedding-ivory motion-safe:animate-bounce sm:h-14 sm:w-14"
        @click="emit('scroll')"
      />
    </div>
  </section>
</template>
