import { supabase } from './supabaseClient'
import wedding from '@/data/wedding.json'

const mediaBucket = 'wedding-site-media'
const editableText = ['couple', 'invitation', 'countdown', 'story', 'locations', 'gift', 'rsvp', 'footer']

async function call(name, params) {
  if (!supabase) throw new Error('Supabase is not configured.')
  const { data, error } = await supabase.rpc(name, params)
  if (error) throw error
  return data
}

function publishedText(text) {
  return Object.fromEntries(editableText.filter((key) => key in text).map((key) => [key, text[key]]))
}

export const weddingService = {
  async load() {
    const data = await call('get_wedding_website')
    const content = data?.content ?? {}
    const settings = content['site_settings:en'] ?? {}
    const ceremony = settings.locations?.find((location) => location.id === 'ceremony')
    if (ceremony?.mapQuery === 'Saint Maroun Church Aaklein Debbieh Lebanon') {
      ceremony.mapQuery = wedding.locations.find((location) => location.id === 'ceremony').mapQuery
    }
    if (settings.gift) {
      const { brideNumber, groomNumber, ...gift } = settings.gift
      if (brideNumber || groomNumber) gift.whishNumber = brideNumber || groomNumber
      settings.gift = gift
    }
    return {
      date: data?.date,
      eventAt: data?.eventAt,
      timezone: data?.timezone,
      rsvpEnabled: data?.rsvpEnabled,
      rsvpDeadline: data?.rsvpDeadline,
      settings,
      texts: { en: content['site_text:en'] ?? {}, ar: content['site_text:ar'] ?? {} },
      media: content['site_media:en'] ?? {},
    }
  },

  saveDetails(weddingId, { settings, texts }) {
    return call('save_wedding_website', {
      p_wedding_id: weddingId,
      p_settings: settings,
      p_english: publishedText(texts.en),
      p_arabic: publishedText(texts.ar),
    })
  },

  mediaUrl(path) {
    return supabase?.storage.from(mediaBucket).getPublicUrl(path).data.publicUrl
  },

  async upload(weddingId, file) {
    const path = `${weddingId}/${crypto.randomUUID()}`
    const { error } = await supabase.storage.from(mediaBucket).upload(path, file)
    if (error) throw error
    return path
  },

  saveMedia(weddingId, patch) {
    return call('save_wedding_media', { p_wedding_id: weddingId, p_patch: patch })
  },
}
