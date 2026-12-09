import { supabase } from './supabaseClient'

async function rpc(name, params) {
  const { data, error } = await supabase.rpc(name, params)
  if (error) throw error
  return data
}

export const guestService = {
  async getWeddingId() {
    const { data, error } = await supabase.from('weddings').select('id').limit(2)
    if (error) throw error
    if (data.length !== 1) throw new Error('The guest dashboard requires exactly one wedding.')
    return data[0].id
  },

  async list(weddingId) {
    const [result, invitations] = await Promise.all([
      rpc('list_wedding_guests', { p_wedding_id: weddingId }),
      rpc('list_invitation_tokens', { p_wedding_id: weddingId }),
    ])
    const tokens = new Map(invitations.map((item) => [item.invitation_id, item.public_token]))
    return result.map((guest) => ({
      id: guest.id,
      invitationId: guest.invitation_id,
      publicToken: tokens.get(guest.invitation_id),
      name: guest.name,
      group: guest.group_name,
      slug: guest.slug,
      invitedBy: guest.invited_by,
      phone: guest.phone,
      status: guest.status,
      maximum: guest.maximum,
    }))
  },

  save(weddingId, invitation, isGroup) {
    const members = isGroup ? invitation.members : [invitation]
    return rpc('save_wedding_invitation', {
      p_wedding_id: weddingId,
      p_invitation_id: invitation.invitationId ?? null,
      p_name: invitation.name,
      p_slug: invitation.slug,
      p_invited_by: invitation.invitedBy ?? '',
      p_phone: invitation.phone ?? '',
      p_is_group: isGroup,
      p_members: members.map(({ id, name }) => ({ id: id || null, name })),
    })
  },

  remove(guest) {
    return rpc('remove_wedding_guest', {
      p_invitation_id: guest.invitationId,
      p_guest_id: guest.id,
    })
  },
}
