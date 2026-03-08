import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { getMe } from '@/api'

export const useUserStore = defineStore('user', () => {
  const token = ref(localStorage.getItem('token') || '')
  const userInfo = ref<any>(null)

  const isLoggedIn = computed(() => !!token.value)
  const role = computed(() => userInfo.value?.role || '')

  function setToken(t: string) {
    token.value = t
    localStorage.setItem('token', t)
  }

  function logout() {
    token.value = ''
    userInfo.value = null
    localStorage.removeItem('token')
  }

  async function fetchUser() {
    if (!token.value) return
    try {
      userInfo.value = await getMe()
    } catch {
      logout()
    }
  }

  return { token, userInfo, isLoggedIn, role, setToken, logout, fetchUser }
})
