<script setup>
import { ref, watch, onBeforeUnmount } from 'vue'

import Dialog from 'primevue/dialog'
import Button from 'primevue/button'
import FileUpload from 'primevue/fileupload'
import Message from 'primevue/message'

import wedding from '@/data/wedding.json'
import { getAudio } from '@/utils/mediaHelper'
import { weddingService } from '@/services/weddingService'

const visible = defineModel('visible', {
  type: Boolean,
  default: false,
})

const props = defineProps({ weddingId: { type: String, required: true } })
const busy = ref(false)
const ready = ref(false)
const defaultMusic =
  wedding.music?.enabled && wedding.music?.file
    ? {
        name: wedding.music.file,
        url: getAudio(wedding.music.file),
      }
    : null
const music = ref(defaultMusic)

const selectedFile = ref(null)
const isPlaying = ref(false)
const error = ref('')

const audio = new Audio()
let previewUrl = null

const stopMusic = () => {
  audio.pause()
  audio.currentTime = 0
  isPlaying.value = false
}

const previewMusic = async (source) => {
  if (isPlaying.value) {
    stopMusic()
    return
  }

  try {
    error.value = ''
    audio.src = source
    await audio.play()
    isPlaying.value = true
  } catch {
    error.value = 'Unable to play music.'
  }
}

audio.onended = () => {
  isPlaying.value = false
}

const selectMusic = (event) => {
  if (!event.files[0]) return
  stopMusic()

  if (previewUrl) URL.revokeObjectURL(previewUrl)

  selectedFile.value = event.files[0]
  previewUrl = URL.createObjectURL(selectedFile.value)
}

const changeMusic = async (file) => {
  if (busy.value || !ready.value) return
  stopMusic()
  busy.value = true
  error.value = ''
  try {
    const music = file
      ? { path: await weddingService.upload(props.weddingId, file), name: file.name }
      : null
    await weddingService.saveMedia(props.weddingId, { music })
    visible.value = false
  } catch {
    error.value = 'Unable to save music. Check the file type and size, then retry.'
  } finally {
    busy.value = false
  }
}
const saveMusic = () => selectedFile.value && changeMusic(selectedFile.value)
const removeMusic = () => changeMusic(null)

const reset = () => {
  stopMusic()

  if (previewUrl) URL.revokeObjectURL(previewUrl)

  previewUrl = null
  selectedFile.value = null
  error.value = ''
}

onBeforeUnmount(() => {
  reset()
})

watch(visible, async (value, _, onCleanup) => {
  reset()
  if (!value) return
  let current = true
  onCleanup(() => { current = false })
  busy.value = true
  ready.value = false
  try {
    const { media } = await weddingService.load()
    if (!current) return
    music.value = media.music === undefined ? defaultMusic
      : media.music ? { name: media.music.name, url: weddingService.mediaUrl(media.music.path) }
        : null
    ready.value = true
  } catch {
    if (current) error.value = 'Unable to load music. Reopen the editor to retry.'
  } finally {
    if (current) busy.value = false
  }
})
</script>

<template>
  <Dialog
    v-model:visible="visible"
    :header="$t('admin.music.title')"
    modal
    :draggable="false"
    class="w-[calc(100%-2rem)] max-w-xl rounded-2xl!"
  >
    <div class="flex flex-col gap-5">
      <!-- CURRENT MUSIC -->
      <div class="flex flex-col gap-2">
        <label class="text-sm font-medium">
          {{ $t('admin.music.current') }}
        </label>

        <div v-if="music" class="flex flex-wrap items-center gap-3">
          <span class="break-all text-sm">
            {{ music.name }}
          </span>

          <Button
            :icon="isPlaying ? 'pi pi-stop' : 'pi pi-play'"
            :label="$t(isPlaying ? 'admin.music.stop' : 'admin.music.preview')"
            size="small"
            outlined
            @click="previewMusic(music.url)"
          />
        </div>

        <span v-else class="text-sm text-stone-500">
          {{ $t('admin.music.empty') }}
        </span>
      </div>

      <!-- UPLOAD MUSIC -->
      <div class="flex flex-col gap-2">
        <label class="text-sm font-medium">
          {{ $t('admin.music.upload') }}
        </label>

        <FileUpload
          mode="basic"
          accept=".mp3,audio/mpeg"
          :choose-label="$t('admin.music.choose')"
          :max-file-size="20000000"
          custom-upload
          @select="selectMusic"
        />
      </div>

      <!-- SELECTED MUSIC -->
      <div
        v-if="selectedFile"
        class="flex flex-wrap items-center gap-3 rounded-lg bg-brass-light/20 p-3"
      >
        <i class="pi pi-headphones"></i>

        <span class="break-all text-sm">
          {{ selectedFile.name }}
        </span>

        <Button
          :icon="isPlaying ? 'pi pi-stop' : 'pi pi-play'"
          :label="$t(isPlaying ? 'admin.music.stop' : 'admin.music.preview')"
          size="small"
          text
          @click="previewMusic(previewUrl)"
        />
      </div>

      <Message v-if="error" severity="error">
        {{ error }}
      </Message>
    </div>

    <!-- FOOTER -->
    <template #footer>
      <div
        class="flex w-full flex-wrap items-center justify-between gap-3 border-t border-brass-light pt-4"
      >
        <Button
          :label="$t('admin.music.remove')"
          severity="danger"
          outlined
          :disabled="!music || busy || !ready"
          @click="removeMusic"
        />

        <div class="flex flex-wrap gap-2">
          <Button
            :label="$t('admin.common.cancel')"
            text
            severity="secondary"
            @click="visible = false"
          />

          <Button
            :label="$t('admin.music.save')"
            icon="pi pi-save"
            :disabled="!selectedFile || !ready"
            :loading="busy"
            @click="saveMusic"
          />
        </div>
      </div>
    </template>
  </Dialog>
</template>
