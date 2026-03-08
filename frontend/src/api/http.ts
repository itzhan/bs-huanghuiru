import axios from 'axios'
import { message } from 'ant-design-vue'
import router from '@/router'

const http = axios.create({
  baseURL: '/',
  timeout: 15000,
  headers: { 'Content-Type': 'application/json' }
})

http.interceptors.request.use(config => {
  const token = localStorage.getItem('token')
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

http.interceptors.response.use(
  res => {
    const { code, msg, data } = res.data
    if (code === 200) return data
    if (code === 401) {
      localStorage.removeItem('token')
      message.error('登录已过期，请重新登录')
      router.push('/login')
      return Promise.reject(new Error(msg))
    }
    message.error(msg || '请求失败')
    return Promise.reject(new Error(msg))
  },
  err => {
    message.error(err.message || '网络错误')
    return Promise.reject(err)
  }
)

export default http
