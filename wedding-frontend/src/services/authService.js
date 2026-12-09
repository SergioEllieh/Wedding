import { supabase } from './supabaseClient'

async function hasAdminAccess(userId) {
  const { data, error } = await supabase
    .from('admin_users')
    .select('user_id')
    .eq('user_id', userId)
    .maybeSingle()

  if (error) throw error
  return Boolean(data)
}

export const authService = {
  async login(credentials) {
    if (!supabase) throw new Error('Supabase connection is not configured.')

    const { data, error } = await supabase.auth.signInWithPassword(credentials)
    if (error) throw error

    try {
      if (!(await hasAdminAccess(data.user.id))) throw new Error('Admin access required.')
    } catch (accessError) {
      await supabase.auth.signOut({ scope: 'local' })
      throw accessError
    }
  },

  async logout() {
    const { error } = await supabase.auth.signOut({ scope: 'local' })
    if (error) throw error
  },

  async isAuthenticated() {
    try {
      if (!supabase) return false
      const { data, error } = await supabase.auth.getUser()
      return !error && Boolean(data.user) && (await hasAdminAccess(data.user.id))
    } catch {
      return false
    }
  },
}
