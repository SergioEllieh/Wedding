<script setup>
import Button from 'primevue/button'

defineProps({
  image: {
    type: String,
    required: true,
  },
})

const emit = defineEmits(['open'])
</script>

<template>
  <section
    class="relative flex h-dvh w-full items-center justify-center overflow-hidden bg-wedding-background"
  >
    <!-- Blurred background photograph -->
    <img
      :src="image"
      alt=""
      class="absolute inset-0 h-full w-full scale-110 object-cover object-center blur-[12px]"
    />

    <!-- Dark overlay -->
    <div class="absolute inset-0 bg-black/40"></div>

    <!-- Opening button -->
    <Button
      type="button"
      :aria-label="$t('opening.ariaLabel')"
      unstyled
      class="group relative z-10 flex translate-y-4 flex-col items-center gap-3 sm:translate-y-6 sm:gap-4"
      @click="emit('open')"
    >
      <!-- Golden circle -->
      <span
        class="flex h-24 w-24 items-center justify-center rounded-full border border-wedding-gold transition-transform duration-500 group-hover:scale-110 group-active:scale-95 sm:h-28 sm:w-28 lg:h-32 lg:w-32"
      >
        <!-- Golden heart -->
        <i
          class="pi pi-heart-fill text-wedding-gold text-3xl! sm:text-4xl! lg:text-5xl! motion-safe:animate-pulse"
          aria-hidden="true"
        ></i>
      </span>

      <!-- Tap to open text -->
      <span
        class="font-body text-xs font-medium uppercase tracking-[0.3em] text-wedding-ivory sm:text-sm"
      >
        {{ $t('opening.buttonLabel') }}
      </span>
    </Button>
  </section>
</template>
