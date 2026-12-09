import { ref, onMounted, onUnmounted } from 'vue'

export const useScrollReveal = () => {
  const revealedIndex = ref(-1)

  const elements = new Map()

  let observer = null

  const registerElement = (element, index) => {
    if (!element) {
      const previous = elements.get(index)

      if (previous && observer) {
        observer.unobserve(previous)
      }

      elements.delete(index)
      return
    }

    elements.set(index, element)

    if (observer) {
      observer.observe(element)
    }
  }

  onMounted(() => {
    if (
      !('IntersectionObserver' in window) ||
      window.matchMedia('(prefers-reduced-motion: reduce)').matches
    ) {
      revealedIndex.value = Infinity
      return
    }

    observer = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            const index = Number(entry.target.dataset.index)

            revealedIndex.value = Math.max(revealedIndex.value, index)

            observer.unobserve(entry.target)
          }
        })
      },
      {
        threshold: 0.25,
        rootMargin: '0px 0px -8% 0px',
      },
    )

    elements.forEach((element) => {
      observer.observe(element)
    })
  })

  onUnmounted(() => {
    if (observer) {
      observer.disconnect()
    }
  })

  return {
    revealedIndex,
    registerElement,
  }
}
