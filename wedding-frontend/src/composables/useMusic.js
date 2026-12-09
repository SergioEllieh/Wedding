import { ref, onUnmounted } from 'vue'

export function useMusic(source, settings = {}) {
  const isPlaying = ref(false)

  const enabled = settings.enabled ?? true

  const audio = enabled && source ? new Audio(source) : null

  if (audio) {
    audio.loop = settings.loop ?? true
    audio.volume = settings.volume ?? 0.5
    audio.preload = 'none'
  }

  // Update playing status
  const updatePlaying = () => {
    isPlaying.value = audio ? !audio.paused : false
  }

  audio?.addEventListener('play', updatePlaying)
  audio?.addEventListener('pause', updatePlaying)
  audio?.addEventListener('ended', updatePlaying)

  // Play music
  const play = async () => {
    if (!audio) {
      return
    }

    try {
      await audio.play()
    } catch (error) {
      console.warn('Unable to play wedding music:', error)
    }
  }

  // Pause music
  const pause = () => {
    audio?.pause()
  }

  // Toggle music
  const toggleMusic = async () => {
    if (!audio) {
      return
    }

    if (audio.paused) {
      await play()
    } else {
      pause()
    }
  }

  // Clean up audio when leaving the page
  onUnmounted(() => {
    if (!audio) {
      return
    }

    audio.pause()

    audio.removeEventListener('play', updatePlaying)
    audio.removeEventListener('pause', updatePlaying)
    audio.removeEventListener('ended', updatePlaying)

    audio.removeAttribute('src')
    audio.load()
  })

  return {
    isPlaying,
    play,
    pause,
    toggleMusic,
  }
}
