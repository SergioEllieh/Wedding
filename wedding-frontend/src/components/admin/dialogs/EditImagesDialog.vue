<script setup>
import { ref, computed, watch } from 'vue'
import { useI18n } from 'vue-i18n'

import Dialog from 'primevue/dialog'
import Button from 'primevue/button'
import FileUpload from 'primevue/fileupload'
import Carousel from 'primevue/carousel'

import ImageCropper from '../editors/ImageCropper.vue'

import wedding from '@/data/wedding.json'
import { getImage } from '@/utils/mediaHelper'
import { weddingService } from '@/services/weddingService'

const { t } = useI18n()

const visible = defineModel('visible', {
  type: Boolean,
  default: false,
})

const props = defineProps({ weddingId: { type: String, required: true } })
const busy = ref(false)
const ready = ref(false)
const error = ref('')

// INITIAL WEBSITE IMAGES
const createImages = () => [
  ...['opening', 'hero'].map((id) => ({
    id,
    label: `admin.images.sections.${id}`,
    src: getImage(wedding.images?.[id]) || null,
  })),

  ...Object.entries(wedding.images?.separators || {}).map(([id, item]) => ({
    id: `separator.${id}`,
    label: `admin.images.sections.${id}`,
    src: getImage(item.image) || null,
  })),

  ...(wedding.story || []).map((item) => ({
    id: `story.${item.id}`,
    label: `story.${item.id}`,
    src: getImage(`story/${item.image}`) || null,
  })),
]

const savedImages = ref(createImages())
const images = ref([])
const activeId = ref(null)
const editing = ref(false)

const activeImage = computed(() => images.value.find((item) => item.id === activeId.value))

const selectImage = (item) => {
  activeId.value = item.id
  editing.value = false
}

// UPLOAD OR REPLACE
const uploadImage = (event) => {
  const file = event.files[0]
  const id = activeId.value

  if (!file) return

  const reader = new FileReader()

  reader.onload = () => {
    const item = images.value.find((item) => item.id === id)

    if (!visible.value || !item) return

    item.src = reader.result

    if (activeId.value === id) {
      editing.value = true
    }
  }

  reader.readAsDataURL(file)
}

const applyImage = (src) => {
  if (!activeImage.value) return

  activeImage.value.src = src
  editing.value = false
}

const removeImage = () => {
  if (!activeImage.value) return

  activeImage.value.src = null
  editing.value = false
}

const resetImage = () => {
  const original = createImages().find((item) => item.id === activeId.value)

  if (activeImage.value && original) {
    activeImage.value.src = original.src
    editing.value = false
  }
}

const saveImages = async () => {
  if (busy.value || !ready.value) return
  busy.value = true
  error.value = ''
  try {
    const defaults = createImages()
    const changed = images.value.filter((item, index) => item.src !== savedImages.value[index]?.src)
    const patch = {}
    for (const item of changed) {
      if (item.src === defaults.find((original) => original.id === item.id)?.src) {
        patch[item.id] = 'bundled'
      } else if (!item.src) {
        patch[item.id] = null
      } else {
        const blob = await (await fetch(item.src)).blob()
        patch[item.id] = await weddingService.upload(props.weddingId, blob)
      }
    }
    if (changed.length) await weddingService.saveMedia(props.weddingId, patch)
    visible.value = false
  } catch {
    error.value = 'Unable to save images. Check the file type and size, then retry.'
  } finally {
    busy.value = false
  }
}

watch(visible, async (value, _, onCleanup) => {
  editing.value = false
  if (!value) return
  let current = true
  onCleanup(() => { current = false })
  ready.value = false
  busy.value = true
  error.value = ''
  images.value = []
  try {
    const { media } = await weddingService.load()
    if (!current) return
    savedImages.value = createImages().map((item) => ({
      ...item,
      src: !Object.hasOwn(media, item.id) || media[item.id] === 'bundled'
        ? item.src
        : media[item.id] ? weddingService.mediaUrl(media[item.id]) : null,
    }))
    images.value = savedImages.value.map((item) => ({ ...item }))
    activeId.value = images.value[0]?.id
    ready.value = true
  } catch {
    if (current) error.value = 'Unable to load images. Reopen the editor to retry.'
  } finally {
    if (current) busy.value = false
  }
})

const responsiveOptions = [
  { breakpoint: '1024px', numVisible: 4, numScroll: 1 },
  { breakpoint: '768px', numVisible: 3, numScroll: 1 },
  { breakpoint: '480px', numVisible: 2, numScroll: 1 },
]
</script>

<template>
  <Dialog
    v-model:visible="visible"
    :header="t('admin.images.title')"
    modal
    :draggable="false"
    class="w-[calc(100%-2rem)] max-w-4xl rounded-2xl!"
  >
    <div class="flex flex-col gap-5">
      <!-- IMAGE CAROUSEL -->
      <p v-if="error" role="alert" class="text-red-700">{{ error }}</p>
      <Carousel
        :value="images"
        :num-visible="5"
        :num-scroll="2"
        :responsive-options="responsiveOptions"
        :show-indicators="false"
      >
        <template #item="{ data }">
          <button
            type="button"
            class="mx-1 flex flex-col gap-2 rounded-lg border p-2"
            :class="
              activeId === data.id ? 'border-wedding-gold bg-brass-light/20' : 'border-stone-200'
            "
            @click="selectImage(data)"
          >
            <img
              v-if="data.src"
              :src="data.src"
              alt=""
              class="h-24 w-full rounded-md object-cover"
            />

            <div
              v-else
              class="flex h-24 w-full items-center justify-center rounded-md bg-stone-100"
            >
              <i class="pi pi-image text-2xl"></i>
            </div>

            <span class="text-xs">
              {{ t(data.label) }}
            </span>
          </button>
        </template>
      </Carousel>

      <!-- SELECTED IMAGE -->
      <div v-if="activeImage" class="flex flex-col gap-4">
        <h3 class="font-display text-xl">
          {{ t(activeImage.label) }}
        </h3>

        <!-- CROP EDITOR -->
        <ImageCropper
          v-if="editing && activeImage.src"
          :key="activeImage.id + activeImage.src"
          :src="activeImage.src"
          @apply="applyImage"
        />

        <!-- IMAGE PREVIEW -->
        <img
          v-else-if="activeImage.src"
          :src="activeImage.src"
          alt=""
          class="h-64 w-full rounded-xl object-contain sm:h-96"
        />

        <div
          v-else
          class="flex h-48 flex-col items-center justify-center gap-3 rounded-xl border border-dashed"
        >
          <i class="pi pi-image text-4xl text-stone-400"></i>

          <span class="text-sm text-stone-500">
            {{ t('admin.images.empty') }}
          </span>
        </div>

        <!-- IMAGE ACTIONS -->
        <div class="flex flex-wrap items-center justify-center gap-2">
          <FileUpload
            :key="activeImage.id"
            mode="basic"
            accept="image/jpeg,image/png,image/webp"
            :max-file-size="10000000"
            :choose-label="t(activeImage.src ? 'admin.images.replace' : 'admin.images.add')"
            custom-upload
            @select="uploadImage"
          />

          <Button
            icon="pi pi-pencil"
            :label="t('admin.images.edit')"
            :disabled="!activeImage.src || editing"
            outlined
            @click="editing = true"
          />

          <Button
            icon="pi pi-trash"
            :label="t('admin.images.remove')"
            :disabled="!activeImage.src"
            severity="danger"
            outlined
            @click="removeImage"
          />

          <Button
            icon="pi pi-replay"
            :label="t('admin.images.reset')"
            severity="secondary"
            outlined
            @click="resetImage"
          />
        </div>
      </div>
    </div>

    <!-- FOOTER -->
    <template #footer>
      <Button
        :label="t('admin.common.cancel')"
        severity="secondary"
        text
        @click="visible = false"
      />

      <Button
        icon="pi pi-save"
        :label="t('admin.images.save')"
        :disabled="editing || !ready"
        :loading="busy"
        @click="saveImages"
      />
    </template>
  </Dialog>
</template>
