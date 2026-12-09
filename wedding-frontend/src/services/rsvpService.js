import { supabase } from './supabaseClient'

export const rsvpService = {
  async getInvitation(token) {
    if (!/^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i.test(token)) return null
    const { data, error } = await supabase.rpc('get_public_invitation', { p_token: token })
    if (error) throw error
    return data
  },

  async submit(token, response, attendees, message) {
    const { error } = await supabase.rpc('submit_public_rsvp', {
      p_token: token,
      p_response: response,
      p_attendees: attendees,
      p_message: message,
    })
    if (error) throw error
  },

  async listMessages(weddingId) {
    const { data, error } = await supabase.from('rsvps')
      .select('invitation_group_id, response, message, invitation_groups!inner(display_name, wedding_id)')
      .eq('invitation_groups.wedding_id', weddingId)
      .not('message', 'is', null)
      .order('updated_at', { ascending: false })
    if (error) throw error
    return data.map((item) => ({
      id: item.invitation_group_id,
      name: item.invitation_groups.display_name,
      attending: item.response === 'accepted',
      message: item.message,
    }))
  },
}
