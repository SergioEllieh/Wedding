import apiClient from './apiClient'

export const authService = {
  async login(credentials) {
    await apiClient.post('auth/login/', credentials)
  },

  async logout() {
    await apiClient.post('auth/logout/')
  },

  async isAuthenticated() {
    try {
      const { data } = await apiClient.get('auth/me/')

      return data.is_authenticated === true && data.is_staff === true
    } catch {
      return false
    }
  },
}
