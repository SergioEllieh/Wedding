import { ref, onMounted } from 'vue'

export const useScratchCard = (onReveal) => {
  const canvas = ref(null)
  const isRevealed = ref(false)

  let context = null
  let isScratching = false
  let previousPoint = null

  const initializeCanvas = () => {
    if (!canvas.value) {
      return
    }

    context = canvas.value.getContext('2d', {
      willReadFrequently: true,
    })

    if (!context) {
      return
    }

    const width = canvas.value.width
    const height = canvas.value.height

    // Create the golden gradient
    const gradient = context.createRadialGradient(
      width * 0.35,
      height * 0.35,
      width * 0.08,
      width / 2,
      height / 2,
      width * 0.6,
    )

    gradient.addColorStop(0, '#fff2c2')
    gradient.addColorStop(0.35, '#e8d18a')
    gradient.addColorStop(0.7, '#c9a84c')
    gradient.addColorStop(1, '#967322')

    context.fillStyle = gradient
    context.fillRect(0, 0, width, height)
  }

  const getPosition = (event) => {
    const rect = canvas.value.getBoundingClientRect()

    return {
      x: (event.clientX - rect.left) * (canvas.value.width / rect.width),

      y: (event.clientY - rect.top) * (canvas.value.height / rect.height),
    }
  }

  const reveal = () => {
    if (isRevealed.value) {
      return
    }

    isRevealed.value = true
    isScratching = false

    if (onReveal) {
      onReveal()
    }
  }

  const checkProgress = () => {
    const width = canvas.value.width
    const height = canvas.value.height

    const imageData = context.getImageData(0, 0, width, height)

    let scratchedPixels = 0
    let totalPixels = 0

    for (let y = 0; y < height; y += 2) {
      for (let x = 0; x < width; x += 2) {
        const distance = Math.hypot(x - width / 2, y - height / 2)

        // Only count pixels inside the circle
        if (distance <= width / 2) {
          totalPixels++

          const alphaIndex = (y * width + x) * 4 + 3

          if (imageData.data[alphaIndex] === 0) {
            scratchedPixels++
          }
        }
      }
    }

    const progress = scratchedPixels / totalPixels

    // Reveal automatically after scratching 45%
    if (progress >= 0.45) {
      reveal()
    }
  }

  const scratch = (event) => {
    if (!isScratching || isRevealed.value || !context) {
      return
    }

    const position = getPosition(event)

    context.globalCompositeOperation = 'destination-out'

    context.lineWidth = 35
    context.lineCap = 'round'
    context.lineJoin = 'round'

    context.beginPath()

    if (previousPoint) {
      context.moveTo(previousPoint.x, previousPoint.y)
    } else {
      context.moveTo(position.x, position.y)
    }

    context.lineTo(position.x + 0.01, position.y + 0.01)

    context.stroke()

    previousPoint = position

    checkProgress()
  }

  const startScratch = (event) => {
    if (isRevealed.value || !event.isPrimary) {
      return
    }

    isScratching = true
    previousPoint = null

    canvas.value.setPointerCapture(event.pointerId)

    scratch(event)
  }

  const stopScratch = () => {
    isScratching = false
    previousPoint = null
  }

  onMounted(initializeCanvas)

  return {
    canvas,
    isRevealed,
    startScratch,
    scratch,
    stopScratch,
    reveal,
  }
}
