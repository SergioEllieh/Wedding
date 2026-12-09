import { ref, onMounted, onUnmounted } from 'vue'

export const useCountdown = (targetDate) => {
  const days = ref(0)
  const hours = ref(0)
  const minutes = ref(0)
  const seconds = ref(0)
  const isPast = ref(false)

  let interval = null

  const updateCountdown = () => {
    const target = new Date(targetDate).getTime()
    const now = Date.now()

    const difference = target - now

    if (difference <= 0) {
      days.value = 0
      hours.value = 0
      minutes.value = 0
      seconds.value = 0
      isPast.value = true

      return
    }

    days.value = Math.floor(difference / (1000 * 60 * 60 * 24))

    hours.value = Math.floor((difference / (1000 * 60 * 60)) % 24)

    minutes.value = Math.floor((difference / (1000 * 60)) % 60)

    seconds.value = Math.floor((difference / 1000) % 60)

    isPast.value = false
  }

  onMounted(() => {
    updateCountdown()

    interval = setInterval(updateCountdown, 1000)
  })

  onUnmounted(() => {
    clearInterval(interval)
  })

  return {
    days,
    hours,
    minutes,
    seconds,
    isPast,
  }
}
