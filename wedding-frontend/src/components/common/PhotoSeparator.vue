<script setup>
defineProps({
  image: {
    type: String,
    required: true,
  },

  alt: {
    type: String,
    default: '',
  },

  position: {
    type: String,
    default: 'center',
  },
})
</script>

<template>
  <div class="relative aspect-[4/3] w-full overflow-hidden bg-wedding-ivory">
    <!-- Image -->
    <img
      :src="image"
      :alt="alt"
      :style="{ objectPosition: position }"
      class="absolute inset-0 h-full w-full object-cover"
      loading="lazy"
      decoding="async"
    />

    <!-- Top wave -->
    <svg
      viewBox="0 0 1440 60"
      preserveAspectRatio="none"
      class="pointer-events-none absolute -top-px left-0 z-10 h-4 w-full fill-wedding-ivory sm:h-5"
      aria-hidden="true"
    >
      <path d="M0,45 C240,-10 400,70 720,25 C1040,-20 1200,60 1440,10 L1440,0 L0,0 Z" />
    </svg>

    <!-- Bottom wave -->
    <svg
      viewBox="0 0 1440 60"
      preserveAspectRatio="none"
      class="pointer-events-none absolute -bottom-px left-0 z-10 h-4 w-full fill-wedding-ivory sm:h-5"
      aria-hidden="true"
    >
      <path d="M0,30 C240,-10 400,70 720,25 C1040,-20 1200,60 1440,10 L1440,60 L0,60 Z" />
    </svg>
  </div>
</template>
