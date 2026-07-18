import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { login as apiLogin, refreshToken as apiRefresh } from '../api/auth'

export const useAuthStore = defineStore('auth', () => {
  // ── State ──
  const token = ref(localStorage.getItem('token') || '')
  const refreshTokenValue = ref(localStorage.getItem('refreshToken') || '')
  const user = ref(JSON.parse(localStorage.getItem('user') || 'null'))

  // ── Getters ──
  const isLoggedIn = computed(() => !!token.value)
  const isAdmin = computed(() => user.value?.role === 'admin')
  const username = computed(() => user.value?.username || '')
  const nickname = computed(() => user.value?.nickname || user.value?.username || '')

  // ── Actions ──
  async function doLogin(username, password) {
    const res = await apiLogin(username, password)
    const data = res.data
    token.value = data.token
    refreshTokenValue.value = data.refreshToken
    user.value = data.user

    localStorage.setItem('token', data.token)
    localStorage.setItem('refreshToken', data.refreshToken)
    localStorage.setItem('user', JSON.stringify(data.user))

    return data
  }

  async function doRefresh() {
    if (!refreshTokenValue.value) {
      throw new Error('No refresh token')
    }
    const res = await apiRefresh(refreshTokenValue.value)
    const data = res.data
    token.value = data.token
    refreshTokenValue.value = data.refreshToken

    localStorage.setItem('token', data.token)
    localStorage.setItem('refreshToken', data.refreshToken)

    return data
  }

  function logout() {
    token.value = ''
    refreshTokenValue.value = ''
    user.value = null
    localStorage.removeItem('token')
    localStorage.removeItem('refreshToken')
    localStorage.removeItem('user')
  }

  return {
    token,
    refreshTokenValue,
    user,
    isLoggedIn,
    isAdmin,
    username,
    nickname,
    doLogin,
    doRefresh,
    logout
  }
})
