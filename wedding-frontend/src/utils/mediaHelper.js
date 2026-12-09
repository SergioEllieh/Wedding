// Load wedding images
const images = import.meta.glob('/src/assets/images/**/*.{jpg,jpeg,png,webp,svg}', {
  eager: true,
  import: 'default',
})

// Load wedding audio
const audio = import.meta.glob('/src/assets/audio/*.{mp3,wav,ogg,m4a}', {
  eager: true,
  import: 'default',
})

// Get image by filename
export const getImage = (filename) => {
  return images[`/src/assets/images/${filename}`]
}

// Get audio by filename
export const getAudio = (filename) => {
  return audio[`/src/assets/audio/${filename}`]
}
