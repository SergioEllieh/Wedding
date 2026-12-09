<script setup>
import Button from 'primevue/button'
import { useScratchCard } from '@/composables/useScratchCard'

defineProps({
  value: {
    type: String,
    required: true,
  },
  label: {
    type: String,
    required: true,
  },
})

const emit = defineEmits(['reveal'])

const { canvas, isRevealed, startScratch, scratch, stopScratch, reveal } = useScratchCard(() => {
  emit('reveal')
})
</script>

<template>
  <div
    class="relative aspect-square w-full max-w-30 overflow-hidden rounded-full border border-wedding-light-gold bg-linear-to-br from-[#F4EDE2] to-[#EFE5D2] shadow-[0_12px_25px_rgba(139,125,107,0.15)]"
  >
    <!-- Hidden date value -->
    <div
      class="absolute inset-0 flex items-center justify-center overflow-hidden rounded-full border border-brass/35 bg-linear-to-br from-paper via-paper to-paper-dim shadow-[0_10px_24px_rgba(70,46,12,0.12)]"
      :aria-hidden="!isRevealed"
    >
      <span
        class="font-display text-[clamp(1.35rem,3.9vw,2rem)] uppercase tracking-[0.08em] text-brass-dark transition-all duration-500"
        :class="isRevealed ? 'scale-100 opacity-100' : 'scale-95 opacity-0'"
      >
        {{ value }}
      </span>
    </div>

    <!-- Golden scratch layer -->
    <canvas
      ref="canvas"
      width="240"
      height="240"
      aria-hidden="true"
      class="absolute inset-0 h-full w-full cursor-pointer touch-none select-none transition-opacity duration-700 motion-reduce:duration-0"
      :class="isRevealed ? 'pointer-events-none opacity-0' : 'opacity-100'"
      @pointerdown="startScratch"
      @pointermove="scratch"
      @pointerup="stopScratch"
      @pointercancel="stopScratch"
      @lostpointercapture="stopScratch"
    ></canvas>

    <!-- Accessible keyboard alternative -->
    <Button
      v-if="!isRevealed"
      unstyled
      type="button"
      :aria-label="$t('scratchDate.revealLabel') + ': ' + label"
      class="pointer-events-none absolute inset-0 rounded-full focus-visible:outline-2 focus-visible:outline-offset-[-4px] focus-visible:outline-wedding-dark-gold"
      @click="reveal"
    />
  </div>
</template>
