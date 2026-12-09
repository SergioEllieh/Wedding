<script setup>
import { ref, onMounted, onBeforeUnmount } from 'vue'

import Button from 'primevue/button'
import Cropper from 'cropperjs'
import 'cropperjs/dist/cropper.css'

defineProps({
  src: {
    type: String,
    required: true,
  },
})

const emit = defineEmits(['apply'])

const image = ref(null)

let cropper = null
let flipped = false

onMounted(() => {
  cropper = new Cropper(image.value, {
    viewMode: 1,
    dragMode: 'move',
    autoCropArea: 1,
    responsive: true,
    background: false,
    zoomOnTouch: true,
    zoomOnWheel: true,
  })
})

const flip = () => {
  flipped = !flipped
  cropper?.scaleX(flipped ? -1 : 1)
}

const reset = () => {
  flipped = false
  cropper?.reset()
}

const apply = () => {
  const canvas = cropper?.getCroppedCanvas({
    maxWidth: 2400,
    maxHeight: 2400,
    imageSmoothingQuality: 'high',
  })

  if (canvas) {
    emit('apply', canvas.toDataURL('image/png'))
  }
}

onBeforeUnmount(() => cropper?.destroy())
</script>

<template>
  <div class="flex flex-col gap-4">
    <!-- IMAGE -->
    <div class="h-64 overflow-hidden rounded-lg bg-stone-100 sm:h-96">
      <img ref="image" :src="src" alt="" class="block max-w-full" />
    </div>

    <!-- EDITING TOOLS -->
    <div class="flex flex-wrap justify-center gap-2">
      <Button
        icon="pi pi-search-plus"
        :aria-label="$t('admin.images.zoomIn')"
        outlined
        @click="cropper?.zoom(0.1)"
      />

      <Button
        icon="pi pi-search-minus"
        :aria-label="$t('admin.images.zoomOut')"
        outlined
        @click="cropper?.zoom(-0.1)"
      />

      <Button
        icon="pi pi-undo"
        :aria-label="$t('admin.images.rotateLeft')"
        outlined
        @click="cropper?.rotate(-90)"
      />

      <Button
        icon="pi pi-refresh"
        :aria-label="$t('admin.images.rotateRight')"
        outlined
        @click="cropper?.rotate(90)"
      />

      <Button icon="pi pi-arrows-h" :aria-label="$t('admin.images.flip')" outlined @click="flip" />

      <Button icon="pi pi-replay" :aria-label="$t('admin.images.reset')" outlined @click="reset" />
    </div>

    <Button icon="pi pi-check" :label="$t('admin.images.apply')" @click="apply" />
  </div>
</template>
