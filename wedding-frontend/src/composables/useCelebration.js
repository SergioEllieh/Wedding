import confetti from 'canvas-confetti'

export const useCelebration = () => {
  const celebrate = (element) => {
    const rect = element.getBoundingClientRect()

    confetti({
      particleCount: 40,
      spread: 120,
      startVelocity: 25,
      gravity: 0.6,
      ticks: 132,
      scalar: 0.9,

      origin: {
        x: (rect.left + rect.width / 2) / window.innerWidth,
        y: (rect.top + rect.height / 2) / window.innerHeight,
      },

      colors: ['#D4AF37', '#C9A84C', '#E8D5B7', '#FFF2C2', '#F4EDE2'],

      shapes: ['circle', 'square'],
      disableForReducedMotion: true,
      zIndex: 100,
    })
  }

  return {
    celebrate,
  }
}
